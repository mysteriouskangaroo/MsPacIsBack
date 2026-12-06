-- Exact packaged CPU code. Board/mask/call seeds are test-only.
local root=debug.getinfo(1,'S').source:sub(2):gsub('\\','/'):match('^(.*)/tests/[^/]+$')
local hybrid=dofile(root..'/tests/hybrid-maze-support.lua')
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local screen=manager.machine.screens[':screen']
local cases,failures,taps={},{},{}
for n=0,53 do for player=0,1 do for mask=0,15 do cases[#cases+1]={n=n,player=player,mask=mask}end end end
local frame,index,started,traps,event_checks=0,0,0,0,0
local current,before,phase,queue,remaining=nil,'','render',0,0
local function check(ok,s)if not ok and #failures<30 then failures[#failures+1]=index..':'..s end end
local function word(a,v)mem:write_u16(a,v)end
local function bytes(a,n)local t={};for i=0,n-1 do t[#t+1]=string.char(mem:read_u8(a+i))end;return table.concat(t)end
local function run(address)
 local code={0,0xf3,0xcd,address&255,address>>8,0x3e,0xa5,0x32,0xaf,0x4f,0x76}
 for i,b in ipairs(code)do mem:write_u8(0x4eff+i,b)end
 mem:write_u8(0x4faf,0);mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;started=frame
end
local function finish()
 local f=assert(io.open('stage-hud-result.json','w'))
 f:write(string.format('{"passed":%s,"cases":%d,"energizer_refresh_cases":%d,"decoder_trap_reads":%d,"failures":[',tostring(#failures==0),#cases,event_checks,traps))
 for i,s in ipairs(failures)do f:write((i>1 and ','or'')..string.format('%q',s))end
 f:write(']}');f:close();manager.machine:exit()
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 current=cases[index];phase='render';local c=current
 for a=0x4000,0x43ff do mem:write_u8(a,0x40);mem:write_u8(a+0x400,0)end
 for a=0x4c00,0x4eff do mem:write_u8(a,0)end
 for a=0x4ff0,0x4fff do mem:write_u8(a,0)end
 for a=0x5060,0x506f do mem:write_u8(a,0)end
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e13,c.n);mem:write_u8(0x4e09,c.player)
 word(0x4dbd,720);word(0x4dd2,0x8080);mem:write_u8(0x4dd4,7) -- live fruit must not be changed by the stage-bonus display.
 word(0x4c80,0x4cc0);word(0x4c82,0x4cc0)
 for a=0x4e34,0x4e37 do mem:write_u8(a,0x5a)end
 for a=0x4e38,0x4e65 do mem:write_u8(a,0xa6)end
 local table=hybrid.power_pointer(c.n);remaining=0
 for i=0,3 do
  local a=mem:read_u16(table+2*i);if hybrid.rotated(c.n)then a=0x8400-a end
  local present=(c.mask&(1<<i))~=0;if present then remaining=remaining+1 end
  mem:write_u8(a,present and 0x14 or 0x40);mem:write_u8(a+0x400,i%2==0 and 0 or 9)
 end
 before=bytes(0x4d00,0x200);cpu.state.IX.value=0x1234;cpu.state.IY.value=0x5678
 run(0x22fd)
end
local function displayed()
 local c=current;local n=c.n+1
 local label='STAGE';for i=1,5 do check(mem:read_u8(0x4007-i)==label:byte(i),'stage heading');check(mem:read_u8(0x4407-i)==15,'heading palette')end
 check(mem:read_u8(0x4025)==math.floor(n/10)and mem:read_u8(0x4024)==n%10,'overall stage digits')
 check(mem:read_u8(0x4425)==15 and mem:read_u8(0x4424)==15,'digit palette')
 -- Regression: the single icon retains the original marked stage maximum,
 -- regardless of remaining energizers or an already-active moving fruit.
 local i=c.n<9 and(c.n<7 and c.n or c.n-1)or(4+((c.n-9)&3))
 local pair=({{0x90,20},{0x94,15},{0x98,21},{0x9c,7},{0xa0,20},{0xa4,23},{0xa8,22},{0x78,9}})[i+1]
 for j,a in ipairs({0x4008,0x4009,0x4028,0x4029})do
  local marked=c.n>=9 and j==2
  local glyph=marked and(0x7c+((c.n-9)&3))or(pair[1]+j-1)
  local palette=marked and i==7 and 0x13 or pair[2]
  check(mem:read_u8(a)==glyph,marked and'later-stage question-mark fruit missing'or'single stage-bonus glyph')
  check(mem:read_u8(a+0x400)==palette,'stage bonus/question-mark palette')
 end
 for _,a in ipairs({0x4007,0x4027,0x4026,0x4023,0x4022,0x400a,0x402a,0x4013,0x4033})do check(mem:read_u8(a)==0x40,'spacing/old history')end
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  for _,a in ipairs({0x38,0x3b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,'stage_trap_'..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then if frame-started>30 then check(false,'stalled');finish()end;return end
 if frame-started<2 then return end
 check(cpu.state.SP.value==0x4fc0,'stack imbalance');check(traps==0,'decoder trap')
 if phase=='render'then
  check(bytes(0x4d00,0x200)==before,'HUD changed gameplay or saved player RAM')
  check(cpu.state.IX.value==0x1234 and cpu.state.IY.value==0x5678,'index registers')
  displayed()
  if current.player==0 and current.mask==15 then screen:snapshot('stage-'..(current.n+1)..'.png')end
  -- Exercise the actual native energizer setup and its new queued task.
  if current.mask==15 then
   local a=mem:read_u16(hybrid.power_pointer(current.n));if hybrid.rotated(current.n)then a=0x8400-a end
   mem:write_u8(a,0x40);remaining=3;mem:write_u8(0x4d9d,6);phase='energizer';run(0x1a6a);return
  end
 elseif phase=='energizer'then
  check(mem:read_u8(0x4cc0)==0x1b and mem:read_u8(0x4cc1)==0,'energizer did not queue HUD task')
  check(mem:read_u16(0x4dcb)==720 and mem:read_u8(0x4da6)==1,'native frightened setup')
  phase='refresh';run(0x22fd);return
 else displayed();event_checks=event_checks+1 end
 begin()
end,'frame')
