-- Natural attract/input flow; no RAM seeds or ROM patches.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local baseline=os.getenv("MSPAC_CHALLENGE_BASELINE")=="1"
local scenario=os.getenv("MSPAC_CHALLENGE_SCENARIO")or"attract"
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local service=manager.machine.ioport.ports[":IN1"].fields["Service Mode"]
local frame,round,last,message_count,message_frames=0,0,-1,0,0
local input_frame,service_seen,start_seen,cleared=0,false,false,0
local failures,timeline,samples,taps={},{},{},{}
local irq_start,max_irq,traps=nil,0,0
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=s.." at"..frame end end
local function word(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function hex(a,n)local t={};for i=0,n-1 do t[#t+1]=string.format("%02x",mem:read_u8(a+i))end;return table.concat(t)end
local function present()return mem:read_u8(0x4275)==0x43 and mem:read_u8(0x40f7)==0x26 end
local function snapshot(name)screen:snapshot(name..".png");samples[#samples+1]=string.format('"%s"',name)end
local function finish()
 if not baseline then
  check(message_count>=1,"prompt never written");check(message_frames>=3,"prompt hold not observed")
  check(traps==0 and max_irq<50688,"decoder trap or intro IRQ over frame budget")
  if scenario=="attract"then check(message_count>=2 and cleared>=1,"repeat or cleanup missing")end
  if scenario=="start"then check(start_seen,"coin/start did not reach gameplay")end
  if scenario=="service"then check(service_seen,"service mode not reached")end
 end
 local e={};for _,s in ipairs(failures)do e[#e+1]=string.format("%q",s)end
 local f=assert(io.open("attract-challenge-result.json","w"))
 f:write(string.format('{"passed":%s,"baseline":%s,"scenario":"%s","frames":%d,"message_count":%d,"message_frames":%d,"cleared":%d,"started":%s,"service_seen":%s,"max_intro_irq_cycles":%d,"decoder_trap_reads":%d,"timeline":[%s],"samples":[%s],"failures":[%s]}',tostring(#failures==0),tostring(baseline),scenario,frame,message_count,message_frames,cleared,tostring(start_seen),tostring(service_seen),max_irq,traps,table.concat(timeline,","),table.concat(samples,","),table.concat(e,",")));f:close();manager.machine:exit()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==800 then
  taps[#taps+1]=mem:install_write_tap(0x4000,0x43ff,"challenge_only",function(a,v)
   if v==0x26 then
    check(a==0x40f7 and mem:read_u8(0x4e00)==1 and mem:read_u8(0x4e02)==15 and mem:read_u8(0x4d09)==114,"question glyph escaped centered intro")
    message_count=message_count+1
   end
  end)
  taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,"challenge_irq",function(_,v)
   if mem:read_u8(0x4e00)~=1 or mem:read_u8(0x4e02)~=15 then irq_start=nil;return end
   local now=emu.time()*3072000
   if v==0 then irq_start=now elseif v==1 and irq_start then max_irq=math.max(max_irq,math.floor(now-irq_start+0.5));irq_start=nil end
  end)
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do
   taps[#taps+1]=mem:install_read_tap(a,a+7,"challenge_trap_"..a,function()if input_frame==0 and mem:read_u8(0x4e00)==1 and mem:read_u8(0x4e02)==15 then traps=traps+1 end end)
  end
 end
 local mode,stage=mem:read_u8(0x4e00),mem:read_u8(0x4e02)
 if mode==1 and stage==15 and last~=15 then round=round+1 end
 if round==1 and mode==1 and stage==15 then
  timeline[#timeline+1]=string.format('{"frame":%d,"positions":"%s","sprites":"%s","script":"%s"}',frame,hex(0x4d00,12),hex(0x4c02,12),hex(0x4f0c,80))
 end
 if frame==1400 or frame==1480 or frame==1520 or frame==1650 or frame==2000 then snapshot("frame-"..frame)end
 if present()then
  message_frames=message_frames+1
  -- Input and next-page states publish one frame before their screen clear.
  if not baseline and message_frames==1 then check(mode==1 and stage==15 and mem:read_u8(0x4d09)==114,"prompt before centered Ms Pac-Man")end
  if message_frames==3 then snapshot("challenge-visible")end
  if scenario~="attract" and input_frame==0 and message_frames==4 then input_frame=frame end
 end
 if mode==1 and stage==16 and not present()and last==15 then cleared=cleared+1 end
 if mode==1 and stage==16 and not present()and frame>1 then cleared=math.max(cleared,1)end
 if input_frame>0 then
  local elapsed=frame-input_frame
  if scenario=="start"then
   if elapsed==0 then coin:set_value(1)elseif elapsed==4 then coin:set_value(0)elseif elapsed==40 then start:set_value(1)elseif elapsed==44 then start:set_value(0)end
   if mode==3 and mem:read_u8(0x4e04)==3 then start_seen=true;check(not present(),"prompt leaked into gameplay");snapshot("gameplay");finish();return end
  elseif scenario=="service"then
   if elapsed==0 then service:set_value(1)elseif elapsed==500 then service:set_value(0)end
   if elapsed>100 and mode==0 then service_seen=true end
   if elapsed==1300 then snapshot("service-return");finish();return end
  end
  if elapsed>1500 then failures[#failures+1]="input flow stalled";finish();return end
 end
 last=stage
 if frame==10000 then finish()end
end,"frame")
