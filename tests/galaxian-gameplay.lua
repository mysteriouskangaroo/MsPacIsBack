local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Real coin/start and normal main-loop spawn/collision/task/timer progression.
-- Seed only scenario RAM; never modify program ROM or use a delivered runtime patch.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local cases={};for _,level in ipairs({8,9,10,11,12,31,47}) do for player=0,1 do for n=0,4 do
 if level~=8 or n==4 then cases[#cases+1]={level=level,player=player,remaining=n} end
end end end
local awards={100,200,500,700,1000,2000,5000,7650}
local function set_energizers(level,n)
 local table=hybrid.power_pointer(level)
 for i=0,3 do local a=mem:read_u16(table+2*i)
  if hybrid.rotated(level) then a=0x8400-a end
  mem:write_u8(a,i<n and 0x14 or 0x40)
 end
end
local frame,index,age,attempts=0,1,0,0
local phase="setup";local results={};local snapshot=false
local awards_seen={};local audit_tap

local function word(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function bcd(a)return (mem:read_u8(a)&15)+10*(mem:read_u8(a)>>4)+100*(mem:read_u8(a+1)&15)+1000*(mem:read_u8(a+1)>>4)+10000*(mem:read_u8(a+2)&15)+100000*(mem:read_u8(a+2)>>4)end
local function retry()
 mem:write_u8(0x4dd4,0);mem:write_u8(0x4c0d,0);mem:write_u8(0x4dd2,0);mem:write_u8(0x4dd3,0)
 mem:write_u8(0x4e0c,0);mem:write_u8(0x4e0d,0);mem:write_u8(0x4e0e,64)
 attempts=attempts+1;assert(attempts<80,"Deterministic bonus did not appear")
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==1100 then audit_tap=mem:install_read_tap(0x2a5a,0x2a5a,"bonus_award_audit",function()
  if index==24 then awards_seen[#awards_seen+1]=string.format("%d:%s:%d",frame,phase,cpu.state.B.value)end
 end)end
 if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if frame<1000 or mem:read_u8(0x4e00)~=3 or mem:read_u8(0x4e04)~=3 then return end
 local c=cases[index];age=age+1
 if age>=700 then
  local f=assert(io.open("galaxian-gameplay-result.json","w"));f:write(string.format('{"passed":false,"cases":[],"failure":"case%d phase%s score%d expected10000 awards%s"}',index,phase,bcd(0x4e80+4*c.player),table.concat(awards_seen,",")));f:close();manager.machine:exit();return
 end
 -- Keep the previous pickup's player position away from freshly seeded
 -- energizers while the next release samples them. No game code is patched.
 if phase=="setup" or phase=="spawn" then
  mem:write_u8(0x4d08,0xc4);mem:write_u8(0x4d09,0x80)
  mem:write_u8(0x4d39,0x38);mem:write_u8(0x4d3a,0x2e)
 end
 -- Keep non-target contacts out of this isolated scoring scenario.
 for a=0x4dac,0x4daf do mem:write_u8(a,1) end
 if phase=="setup" then
  age=0;attempts=0;snapshot=false
  mem:write_u8(0x4e13,c.level);mem:write_u8(0x4e09,c.player);mem:write_u8(0x4e70,1)
  for a=0x4e80,0x4e8b do mem:write_u8(a,0) end
  c.fruit=c.level<9 and (c.level<7 and c.level or c.level-1) or (c.level-1)%4+c.remaining;c.award=awards[c.fruit+1]
  local score=0x4e80+4*c.player;local base=10000-c.award
  for i=0,2 do local pair=base%100;mem:write_u8(score+i,(pair//10)*16+pair%10);base=base//100 end
  mem:write_u8(0x4e71,0x10);mem:write_u8(0x4e14,3);mem:write_u8(0x4e15,3)
  -- Remove incidental dots; the seeded threshold still drives real release logic.
  for a=0x4040,0x43bf do mem:write_u8(a,0x40) end
  set_energizers(c.level,c.remaining);retry();phase="spawn"
 elseif phase=="spawn" then
  local active=mem:read_u8(0x4dd4)
  if active~=0 then
   assert(active==c.fruit+6,"Wrong energizer-selected bonus")
   set_energizers(c.level,0) -- selection is latched; prevent incidental50-point contacts while teleporting to fruit.
   do
    assert(mem:read_u8(0x4c0c)==(c.fruit==7 and 0x38 or c.fruit),"Wrong moving bonus frame")
    phase="collect"
   end
  end
 elseif phase=="collect" then
  if mem:read_u8(0x4dd4)~=0 then
   -- A real player cannot collect outside the visible maze. Upper tunnels
   -- share tilemap wrapping with HUD storage; teleport only once fully inside.
   local x=mem:read_u8(0x4dd3)
   if x>=32 and x<=216 then mem:write_u8(0x4d08,mem:read_u8(0x4dd2));mem:write_u8(0x4d09,x)end
  else phase="award" end
 elseif phase=="award" then
  if bcd(0x4e80+4*c.player)==10000 then
   assert(bcd(0x4e88)==10000,"High score must include the complete award")
   assert(mem:read_u8(0x4e14)==4 and mem:read_u8(0x4e83+4*c.player)&1==1,"Bonus must retain original10000 extra-life check")
   assert(mem:read_u8(0x4c0c)==(c.fruit==7 and 0x3e or c.fruit+8) and mem:read_u8(0x4c0d)==1,"Bonus popup must use its own white sprite")
   screen:snapshot("case-"..index.."-bonus.png");snapshot=true;phase="clear"
  end
 elseif phase=="clear" and word(0x4dd2)==0 then
  assert(snapshot and bcd(0x4e80+4*c.player)==10000,"Award must happen once")
  results[#results+1]=string.format('{"level":%d,"player":%d,"attempts":%d,"remaining":%d,"award":%d,"score":10000,"high_score":10000,"extra_life":true,"popup_cleared":true,"frames":%d}',c.level,c.player,attempts,c.remaining,c.award,age)
  index=index+1
  if index>#cases then local f=assert(io.open("galaxian-gameplay-result.json","w"));f:write('{"passed":true,"cases":['..table.concat(results,",")..']}\n');f:close();manager.machine:exit();return end
  phase="setup"
 end
end,"frame")
