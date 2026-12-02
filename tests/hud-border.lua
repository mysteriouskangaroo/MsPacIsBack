local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Real source-built maze/HUD routines; RAM-only scenario seeding, no ROM writes.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local cases={};for maze=0,3 do for _,rotated in ipairs({false,true}) do for _,color in ipairs({0x1d,0x16,0x14,7,0x18}) do
 cases[#cases+1]={maze=maze+1,level=(rotated and 4 or 0)+maze,rotated=rotated,color=color}
end end end
local frame,index,started,phase=0,0,0,"init";local results={};local before=nil
local function call(code,a)for _,v in ipairs({0xcd,a&255,a>>8}) do code[#code+1]=v end end
local function run(code)
 local stub={0,0xf3};for _,v in ipairs(code) do stub[#stub+1]=v end
 for _,v in ipairs({0x3e,0xa5,0x32,0xaf,0x4f,0x76}) do stub[#stub+1]=v end
 mem:write_u8(0x4faf,0)
 for i,v in ipairs(stub) do mem:write_u8(0x4eff+i,v) end
 mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00
 started=frame
end
local function state()local t={};for a=0x4000,0x47ff do t[#t+1]=string.char(mem:read_u8(a)) end;return table.concat(t)end
local function pixels(name)
 -- Snapshot is the completed upright raster; screen:pixels() can expose a
 -- partially updated native buffer when called from a frame-done callback.
 screen:snapshot(name..".png")
 return 224,288
end
local function begin()
 index=index+1
 if index>#cases then local f=assert(io.open("hud-border-result.json","w"));f:write('{"cases":['..table.concat(results,",")..']}');f:close();manager.machine:exit();return end
 local c=cases[index]
 for a=0x4c00,0x4eff do mem:write_u8(a,0) end
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e13,c.level)
 for a=0x4000,0x43ff do mem:write_u8(a,0x40);mem:write_u8(a+0x400,c.color) end
 for a=0x4ff0,0x4fff do mem:write_u8(a,0) end
 for a=0x5060,0x506f do mem:write_u8(a,0) end
 local code={};for _,a in ipairs({0x2400,0x2419}) do call(code,a) end
 run(code);phase="before"
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then begin();return end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then assert(frame-started<30,"HUD border call stalled");return end
 if frame-started<3 then return end
 local c=cases[index];local name=string.format("maze%d-%s-color%02x",c.maze,c.rotated and "rotated" or "normal",c.color)
 if phase=="before" then
  before=state();pixels(name.."-before");local code={};call(code,0x2bea);run(code);phase="after"
 else
  local changed={};local after=state()
  for i=1,#before do if before:byte(i)~=after:byte(i) then changed[#changed+1]=tostring(0x3fff+i) end end
  local w,h=pixels(name.."-after")
  results[#results+1]=string.format('{"name":"%s","maze":%d,"level":%d,"rotated":%s,"color":%d,"width":%d,"height":%d,"changed_addresses":[%s]}',name,c.maze,c.level,tostring(c.rotated),c.color,w,h,table.concat(changed,","))
  begin()
 end
end,"frame")
