-- Real coin/start and normal main-loop spawn/collision/task/timer progression.
-- Seed only scenario RAM; never modify program ROM or use a delivered runtime patch.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local cases={};for _,level in ipairs({7,29,45}) do for player=0,1 do cases[#cases+1]={level=level,player=player} end end
local frame,index,age,attempts=0,1,0,0
local phase="setup";local results={};local snapshot=false
local function word(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function bcd(a)return (mem:read_u8(a)&15)+10*(mem:read_u8(a)>>4)+100*(mem:read_u8(a+1)&15)+1000*(mem:read_u8(a+1)>>4)+10000*(mem:read_u8(a+2)&15)+100000*(mem:read_u8(a+2)>>4)end
local function retry()
 mem:write_u8(0x4dd4,0);mem:write_u8(0x4c0d,0);mem:write_u8(0x4dd2,0);mem:write_u8(0x4dd3,0)
 mem:write_u8(0x4e0c,0);mem:write_u8(0x4e0d,0);mem:write_u8(0x4e0e,64)
 attempts=attempts+1;assert(attempts<80,"No Galaxian selected from actual random pool")
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if frame<1000 or mem:read_u8(0x4e00)~=3 or mem:read_u8(0x4e04)~=3 then return end
 local c=cases[index];age=age+1;assert(age<700,"Galaxian scenario timed out in"..phase)
 -- Keep non-target contacts out of this isolated scoring scenario.
 for a=0x4dac,0x4daf do mem:write_u8(a,1) end
 if phase=="setup" then
  age=0;attempts=0;snapshot=false
  mem:write_u8(0x4e13,c.level);mem:write_u8(0x4e09,c.player);mem:write_u8(0x4e70,1)
  for a=0x4e80,0x4e8b do mem:write_u8(a,0) end
  local score=0x4e80+4*c.player;mem:write_u8(score,0x50);mem:write_u8(score+1,0x23)
  mem:write_u8(0x4e71,0x10);mem:write_u8(0x4e14,3);mem:write_u8(0x4e15,3)
  -- Remove incidental dots; the seeded threshold still drives real release logic.
  for a=0x4040,0x43bf do mem:write_u8(a,0x40) end
  retry();phase="spawn"
 elseif phase=="spawn" then
  local active=mem:read_u8(0x4dd4)
  if active~=0 then
   if active~=13 then retry() else
    assert(mem:read_u8(0x4c0c)==0x38 and mem:read_u8(0x4c0d)==9,"Wrong moving Galaxian frame/color")
    phase="collect"
   end
  end
 elseif phase=="collect" then
  if mem:read_u8(0x4dd4)~=0 then
   mem:write_u8(0x4d08,mem:read_u8(0x4dd2));mem:write_u8(0x4d09,mem:read_u8(0x4dd3))
  else phase="award" end
 elseif phase=="award" then
  if bcd(0x4e80+4*c.player)==10000 then
   assert(bcd(0x4e88)==10000,"High score must include all7650 points")
   assert(mem:read_u8(0x4e14)==4 and mem:read_u8(0x4e83+4*c.player)&1==1,"7650 must retain original10000 extra-life check")
   assert(mem:read_u8(0x4c0c)==0x3e and mem:read_u8(0x4c0d)==1,"7650 popup must use its own white sprite")
   screen:snapshot("case-"..index.."-7650.png");snapshot=true;phase="clear"
  end
 elseif phase=="clear" and word(0x4dd2)==0 then
  assert(snapshot and bcd(0x4e80+4*c.player)==10000,"Award must happen once")
  results[#results+1]=string.format('{"level":%d,"player":%d,"attempts":%d,"award":7650,"score":10000,"high_score":10000,"extra_life":true,"popup_cleared":true,"frames":%d}',c.level,c.player,attempts,age)
  index=index+1
  if index>#cases then local f=assert(io.open("galaxian-gameplay-result.json","w"));f:write('{"passed":true,"cases":['..table.concat(results,",")..']}\n');f:close();manager.machine:exit();return end
  phase="setup"
 end
end,"frame")
