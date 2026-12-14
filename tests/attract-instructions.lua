-- Real unseeded attract cycles, optional coin/start or service interruption.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local action=os.getenv("MSPAC_HELP_ACTION") or "cycles"
local baseline=os.getenv("MSPAC_HELP_BASELINE")=="1"
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local service=manager.machine.ioport.ports[":IN1"].fields["Service Mode"]
local frame,cycles,last_phase,last_mode,last_stage=0,0,-1,-1,-1
local transitions,pages,failures,reveals={},{},{},{}
local seen_intro,seen_demo,active_page,ready_at=false,false,nil,nil
local action_at,service_seen=nil,false
local first_intro_exit=nil
local taps={};local forbidden=0
local irq_start,max_irq_cycles,irq_samples=nil,0,0
local last_pointer,open_saved,closed_saved=-1,false,false
local function bytes(first,count)
 local t={};for i=0,count-1 do t[#t+1]=string.char(mem:read_u8(first+i)) end;return table.concat(t)
end
local function save(name)
 screen:snapshot(name..".png")
 for _,region in ipairs({{"video",0x4000},{"color",0x4400}}) do
  local f=assert(io.open(name.."-"..region[1]..".bin","wb"));f:write(bytes(region[2],0x400));f:close()
 end
end
local function finish()
 local f=assert(io.open("attract-instructions-result.json","w"))
 f:write(string.format('{"frames":%d,"cycles":%d,"intro_exit":%d,"seen_demo":%s,"service_seen":%s,"forbidden_reads":%d,"max_irq_cycles":%d,"irq_samples":%d,"transitions":[%s],"reveals":[%s],"pages":[%s],"failures":[%s]}',frame,cycles,first_intro_exit or -1,tostring(seen_demo),tostring(service_seen),forbidden,max_irq_cycles,irq_samples,table.concat(transitions,","),table.concat(reveals,","),table.concat(pages,","),table.concat(failures,",")))
 f:close();manager.machine:exit()
end
-- Low3400..36A4 is live U7. The physical6J replacement must never be read in
-- this range while disabled, including service/startup and game starts.
local function install_taps()
taps[1]=mem:install_read_tap(0x3400,0x36a4,"help_disabled_bank_guard",function()
 if mem:read_u8(0x3e5c)~=0x3a then forbidden=forbidden+1 end
end)
taps[2]=mem:install_write_tap(0x5000,0x5000,"help_irq_duration",function(_,data)
 local ok,ticks=pcall(function() return emu.time()*3072000 end)
 if not ok or type(ticks)~="number" then return end
 if data==0 then irq_start=ticks
 elseif data==1 and irq_start and mem:read_u8(0x4e00)==1 and mem:read_u8(0x4e02)==16 and mem:read_u8(0x4f01)==0x80 then
  max_irq_cycles=math.max(max_irq_cycles,math.floor(ticks-irq_start+0.5));irq_samples=irq_samples+1
 end
end)
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==2 then install_taps() end
 local mode=mem:read_u8(0x4e00)
 local stage=mem:read_u8(0x4e02)
 local phase=mem:read_u8(0x4f01)
 if mode~=last_mode or (mode==1 and stage~=last_stage) then
  transitions[#transitions+1]=string.format('{"frame":%d,"mode":%d,"stage":%d}',frame,mode,stage)
  last_mode,last_stage=mode,stage
 end
 if mode==1 and stage==15 then seen_intro=true end
 if seen_intro and mode==1 and stage==16 and not first_intro_exit then first_intro_exit=frame end
 if mode==1 and stage==16 and phase==0x80 and not baseline then
  if not seen_intro then failures[#failures+1]='"help before Ms Pac introduction"' end
  if phase~=last_phase then
   if active_page and ready_at then
    pages[#pages+1]=string.format('{"cycle":%d,"page":%d,"ready":%d,"end":%d,"hold":%d}',cycles+1,active_page,ready_at,frame,frame-ready_at)
   end
   active_page=phase-0x7f;ready_at=nil;last_phase=phase
  end
  if mem:read_u16(0x4f04)==0 and not ready_at then
   ready_at=frame
   save("cycle-"..(cycles+1).."-page-"..active_page)
  end
  local pointer=mem:read_u16(0x4f04)
  if pointer~=last_pointer then
   reveals[#reveals+1]=string.format('{"cycle":%d,"frame":%d,"pointer":%d}',cycles+1,frame,pointer);last_pointer=pointer
  end
  if ready_at and cycles==0 and (mem:read_u8(0x4f06)&15)==8 then
   local eyes=mem:read_u8(0x4c02)&0x3f
   if eyes==0x20 and not open_saved then save("eyes-open");open_saved=true end
   if eyes==0x39 and not closed_saved then save("eyes-closed");closed_saved=true end
  end
  local trigger=(action:find("reveal") and not ready_at and frame>=first_intro_exit+100) or (action:find("hold") and ready_at and frame>=ready_at+30)
  if trigger and not action_at then
   action_at=frame
   if action:sub(1,4)=="coin" then coin:set_value(1) else service:set_value(1) end
  end
 elseif mode==1 and stage==16 and (baseline or phase==0xfe or phase==0xff) then
  if active_page then
   pages[#pages+1]=string.format('{"cycle":%d,"page":%d,"ready":%d,"end":%d,"hold":%d}',cycles+1,active_page,ready_at or -1,frame,ready_at and frame-ready_at or -1)
   active_page=nil;ready_at=nil;cycles=cycles+1;last_phase=-1;last_pointer=-1
  end
  if mem:read_u8(0x4e04)==3 then seen_demo=true end
 end
 -- Compare real introductory rasters before the help hook, on both packages.
 if frame==500 or frame==1000 or frame==1500 then save("intro-"..frame) end
 if action_at then
  local elapsed=frame-action_at
  if action:sub(1,4)=="coin" then
   if elapsed==4 then coin:set_value(0) end
   if elapsed==60 then start:set_value(1) end
   if elapsed==64 then start:set_value(0) end
   if elapsed==360 then
    if mode~=3 then failures[#failures+1]='"coin/start did not reach gameplay"' end
    finish()
   end
  else
   if elapsed>100 and mode==0 then service_seen=true end
   if elapsed==500 then service:set_value(0) end
   if elapsed==1300 then
    if not service_seen then failures[#failures+1]='"service mode not reached"' end
    finish()
   end
  end
 end
 if action=="cycles" and ((baseline and seen_demo) or (cycles>=2 and seen_demo)) then finish() end
 if frame>=30000 then failures[#failures+1]='"attract sequence timeout"';finish() end
end,"frame")
