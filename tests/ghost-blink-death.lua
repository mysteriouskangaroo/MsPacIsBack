-- Real death sequence after test-only state seeding; no ROM modifications.
local mem=manager.machine.devices[":maincpu"].spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local frame,warm,elapsed=0,0,0;local seeded=false;local records,samples={},{};local lastshape=-1
local function finish()
 local f=assert(io.open("ghost-blink-death-result.json","w"))
 f:write('{"frames":['..table.concat(records,",")..'],"samples":['..table.concat(samples,",")..']}');f:close();manager.machine:exit()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if frame<850 or mem:read_u8(0x4e00)~=3 then return end
 local state=mem:read_u8(0x4e04)
 if not seeded and state==3 then
  warm=warm+1;if warm>=5 then
   mem:write_u8(0x4da5,1);mem:write_u8(0x4dc5,0);mem:write_u8(0x4dc6,0);seeded=true
  end
 elseif seeded then
  elapsed=elapsed+1
  local shape=mem:read_u8(0x4c0a);local color=mem:read_u8(0x4c0b);local dead=mem:read_u8(0x4da5);local timer=mem:read_u8(0x4dc5)+256*mem:read_u8(0x4dc6)
  records[#records+1]=string.format('{"elapsed":%d,"state":%d,"dead":%d,"timer":%d,"shape":%d,"color":%d,"y":%d,"x":%d}',elapsed,state,dead,timer,shape,color,mem:read_u8(0x4c1a),mem:read_u8(0x4c1b))
  if dead>0 and shape~=lastshape then
   lastshape=shape;local name="death-frame-"..elapsed..".png";screen:snapshot(name)
   samples[#samples+1]=string.format('{"elapsed":%d,"name":"%s"}',elapsed,name)
  end
  if elapsed>=500 and state==3 and dead==0 then finish();return end
  if elapsed>2000 then finish();return end
 end
end,"frame")
