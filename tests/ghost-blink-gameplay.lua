local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local frame,first_warning,traps=0,-1,0;local records,events,failures,taps={},{},{},{}
local function word(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function finish()
 if #events~=2 then failures[#failures+1]="expected two actual timed reversals" end
 if first_warning~=240 then failures[#failures+1]="warning did not begin180 ticks before420" end
 local escaped={};for _,s in ipairs(failures) do escaped[#escaped+1]=string.format("%q",s) end
 local f=assert(io.open("ghost-blink-gameplay-result.json","w"))
 f:write('{"passed":'..tostring(#failures==0)..',"first_warning_counter":'..first_warning..',"decoder_trap_reads":'..traps..',"events":['..table.concat(events,",")..'],"frames":['..table.concat(records,",")..'],"failures":['..table.concat(escaped,",")..']}')
 f:close();manager.machine:exit()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if frame==850 then
  taps[#taps+1]=mem:install_write_tap(0x4dc1,0x4dc1,"real_reversal_index",function(offset,data,mask)
   if cpu.state.PC.value==0x0e62 then events[#events+1]=tostring(word(0x4dc2)) end
  end)
  taps[#taps+1]=mem:install_read_tap(0x1600,0x1607,"blink_gameplay_gap",function()traps=traps+1 end)
 end
 if frame<850 or mem:read_u8(0x4e00)~=3 then return end
 if mem:read_u8(0x4e04)==3 then
  -- Preserve the real timer, schedules, movement, ghost AI and reversal flags.
  -- Keep the player offscreen; this harness is never needed by the game.
  for _,a in ipairs({0x4d08,0x4d09,0x4d39,0x4d3a}) do mem:write_u8(a,0x20) end
  local clock=word(0x4dc2);local slot=mem:read_u8(0x4dc1)
  local delta=word(0x4d86+slot*2)-clock
  local expected=slot<7 and delta>=1 and delta<=180 and ((180-delta)%32)<8 and mem:read_u8(0x4da6)==0
  local shapes={};local blink=false
  for g=0,3 do
   local shape=mem:read_u8(0x4c02+2*g)&0x3f;shapes[#shapes+1]=shape
   local closed=shape==0x39 or shape==0x3a
   local eligible=mem:read_u8(0x4da0+g)==1 and mem:read_u8(0x4dac+g)==0 and mem:read_u8(0x4da7+g)==0
   if closed~=(expected and eligible) then failures[#failures+1]="warning mismatch counter"..clock.." ghost"..g end
   blink=blink or closed
  end
  if blink and first_warning<0 then first_warning=clock end
  if clock==239 or clock==240 or clock==248 then screen:snapshot("warning-counter-"..clock..".png") end
  records[#records+1]=string.format('{"counter":%d,"index":%d,"shapes":[%s]}',clock,slot,table.concat(shapes,","))
  if clock>=1900 then finish();return end
 end
 if frame>6000 then failures[#failures+1]="main loop stalled";finish() end
end,"frame")
