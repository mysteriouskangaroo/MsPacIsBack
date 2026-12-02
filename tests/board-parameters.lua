-- Execute native difficulty, energizer activation and expiry in packaged ROMs.
-- All stubs/RAM seeds are test-only; no ROM patching or delivered dependency.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local cases,records,failures,taps={},{},{},{}
for n=0,255 do for player=0,1 do for hard=0,1 do cases[#cases+1]={n=n,player=player,hard=hard} end end end
local frame,index,started,traps=0,0,0,0;local stage="";local expected_duration=0
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,v>>8)end
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function check(ok,s)if not ok and #failures<30 then failures[#failures+1]="case"..index..":"..s end end
local function finish()
 local e={};for _,s in ipairs(failures)do e[#e+1]=string.format("%q",s)end
 local f=assert(io.open("board-parameters-result.json","w"));f:write('{"passed":'..tostring(#failures==0)..',"decoder_trap_reads":'..traps..',"cases":['..table.concat(records,",")..'],"failures":['..table.concat(e,",")..']}');f:close();manager.machine:exit()
end
local function run(code)
 for _,b in ipairs({0x3e,0xa5,0x32,0xaf,0x4f,0x76})do code[#code+1]=b end
 mem:write_u8(0x4faf,0);for i,b in ipairs(code)do mem:write_u8(0x4eff+i,b)end
 mem:read_u8(0x3ff8);mem:write_u8(0x5000,0);cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;started=frame
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 for a=0x4c00,0x4fff do mem:write_u8(a,0)end
 for a=0x4000,0x47ff do mem:write_u8(a,0x40)end
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e13,c.n);mem:write_u8(0x4e09,c.player)
 word(0x4e0a,(c.hard==1 and 0x7d or 0x68)+math.min(c.n,c.hard==1 and 15 or 20))
 word(0x4fc0,0xbeef);mem:write_u8(0x4fc2,c.n~255)
 local seconds=c.n==0 and 6 or c.n<3 and 5 or c.n<5 and 4 or c.n<9 and 3 or c.n<18 and 2 or 0
 expected_duration=seconds==0 and 1 or 120*seconds
 stage="load";run({0,0xf3,0x06,0,0xcd,0x0e,0x07,0xcd,0xd0,0x97})
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,"board_trap_"..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then if frame-started>30 then failures[#failures+1]="stalled at"..cpu.state.PC.value;finish()end;return end
 check(cpu.state.SP.value==0x4fc0 and traps==0,"stack or decode trap")
 local c=cases[index]
 if stage=="load" then
  check(rw(0x4dbd)==expected_duration,"loaded duration")
  local denominator=c.n==0 and 100 or c.n<4 and 340 or c.n<5 and 380 or c.n<36 and 38 or 19
  local numerator=c.n==0 and 33 or c.n<4 and 59 or c.n<5 and 19 or c.n<18 and 7 or c.n<36 and 13 or 8
  check(cpu.state.BC.value==denominator and cpu.state.DE.value==numerator,"speed fraction")
  check(rw(0x4fc0)==0 and mem:read_u8(0x4fc2)==c.n,"both cadence bytes reset on board change")
  local difficulty=mem:read_u8(rw(0x4e0a));local group=mem:read_u8(0x796+6*difficulty);local base=0x330f+42*group
  for offset=0,7 do check(mem:read_u8(0x4d4e+offset)==mem:read_u8(base+8+offset),"native Elroy masks changed")end
  check(rw(0x4dbb)==rw(0x84f+2*mem:read_u8(0x799+6*difficulty)),"native low-dot thresholds changed")
  mem:write_u8(0x4d9d,6);stage="activation";run({0,0xf3,0xcd,0x6a,0x1a});return
 elseif stage=="activation" then
  check(rw(0x4dcb)==expected_duration and mem:read_u8(0x4da6)==1,"actual energizer duration/activation")
  for g=0,3 do check(mem:read_u8(0x4da7+g)==1 and mem:read_u8(0x4db1+g)==1,"native blue and immediate reversal")end
  check((mem:read_u8(0x4eac)&0x20)~=0,"energizer sound command")
  stage="tick";run({0,0xf3,0xcd,0x76,0x13});return
 elseif stage=="tick" then
  check(rw(0x4dcb)==expected_duration-1,"first native countdown tick")
  check(mem:read_u8(0x4da6)==(expected_duration>1 and 1 or 0),"reverse-only sentinel must expire immediately")
  if expected_duration>1 then
   local left=expected_duration-1
   stage="expired";run({0,0xf3,0x01,left&255,left>>8,0xc5,0xcd,0x76,0x13,0xc1,0x0b,0x78,0xb1,0x20,0xf6});return
  end
 end
 check(rw(0x4dcb)==0 and mem:read_u8(0x4da6)==0 and rw(0x4dbd)==expected_duration,"expiry must preserve full board duration")
 for g=0,3 do check(mem:read_u8(0x4da7+g)==0 and mem:read_u8(0x4db1+g)==1,"expiry/remaining immediate reversal")end
 records[#records+1]=string.format('{"board":%d,"player":%d,"hard":%d,"duration":%d}',c.n+1,c.player,c.hard,expected_duration)
 begin()
end,"frame")
