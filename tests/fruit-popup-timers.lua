-- Isolated helper calls: test-only RAM stubs, never runtime requirements.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local cases={};for slot=0,15 do for id=0,9 do for _,timer in ipairs({0,1,0x54,0xff})do cases[#cases+1]={slot=slot,id=id,timer=timer}end end end
cases[#cases+1]={all=true};cases[#cases+1]={none=true}
local frame,index,started,traps=0,0,0,0;local failures,taps={},{};local expected={}
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]="case"..index..":"..s end end
local function finish()
 local e={};for _,s in ipairs(failures)do e[#e+1]=string.format("%q",s)end
 local f=assert(io.open("fruit-popup-timers-result.json","w"));f:write('{"passed":'..tostring(#failures==0)..',"cases":'..#cases..',"decoder_trap_reads":'..traps..',"failures":['..table.concat(e,",")..']}');f:close();manager.machine:exit()
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 for a=0x4c00,0x4eff do mem:write_u8(a,0x5a)end
 for j=0,15 do
  local a=0x4c90+3*j;local id=c.all and 5 or c.none and 4 or (j+3)%10
  local timer=(j*17+23)%255+1;if c.slot==j then id=c.id;timer=c.timer end
  mem:write_u8(a,timer);mem:write_u8(a+1,id);mem:write_u8(a+2,(j*19+index)%256)
 end
 mem:write_u8(0x4ebc,index%256) -- cover every mask, including mixed sound priorities.
 expected={};for a=0x4c00,0x4eff do expected[a]=mem:read_u8(a)end
 expected[0x4ebc]=expected[0x4ebc]&0xfb
 for a=0x4c90,0x4cbd,3 do if mem:read_u8(a+1)==5 then expected[a]=0 end end
 local code={0xf3,0xcd,0xea,0x04,0x32,0xaf,0x4f,0x76}
 for i,b in ipairs(code)do mem:write_u8(0x4eff+i,b)end
 mem:write_u8(0x4faf,0);mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0
 cpu.state.AF.value=0xa5d7;cpu.state.BC.value=0x1234;cpu.state.DE.value=0x5678;cpu.state.HL.value=0xabcd;cpu.state.IX.value=0x1357;cpu.state.IY.value=0x2468;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;started=frame
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,"timer_helper_trap"..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then if frame-started>20 then check(false,"helper stalled");finish()end;return end
 if frame-started<2 then return end
 check(cpu.state.AF.value==0xa5d7 and cpu.state.BC.value==0x1234 and cpu.state.DE.value==0x5678,"AF/BC/DE changed")
 check(cpu.state.HL.value==0x87f8,"missing native fruit path table")
 check(cpu.state.IX.value==0x1357 and cpu.state.IY.value==0x2468 and cpu.state.SP.value==0x4fc0,"index registers/stack changed")
 for a=0x4c00,0x4eff do check(mem:read_u8(a)==expected[a],"unexpected RAM write at"..string.format("%04x",a))end
 check(traps==0,"decoder trap read");begin()
end,"frame")
