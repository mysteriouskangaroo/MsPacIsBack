local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Execute packaged source-built palette and wall routines. Scenario seeding is
-- RAM-only; the shipped game requires none of this harness.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local cases={};for n=0,255 do cases[#cases+1]={level=n,parameter=0,mode=0,kind="board"} end
for _,n in ipairs({21,41,149,255}) do
 cases[#cases+1]={level=n,parameter=2,mode=0,kind="white"}
 cases[#cases+1]={level=n,parameter=0,mode=1,kind="logo"}
 cases[#cases+1]={level=n,parameter=0,mode=0x10,kind="demo"}
end
local frame,index,started=0,0,0;local results,failures={},{}
local function check(ok,s) if not ok then failures[#failures+1]=s end end
local function palette(n)
 if n<2 then return 0x1d elseif n<5 then return 0x16 elseif n<9 then return 0x14 elseif n<13 then return 7 end
 return ({0x18,0x1d,0x16,0x14,7})[math.floor(((n-13)%20)/4)+1]
end
local function inverted(n)return hybrid.rotated(n)end
local function mapped(a,n)
 if not inverted(n) or a%32==0 then return a end
 return (a&0xfc00)|((a~0x3e0)&0x3e0)|((-a)&31)
end
local function call(code,a)for _,b in ipairs({0xcd,a&255,a>>8}) do code[#code+1]=b end end
local function finish()
 local escaped={};for _,s in ipairs(failures) do escaped[#escaped+1]=string.format("%q",s) end
 local f=assert(io.open("maze-palette-result.json","w"))
 f:write('{"passed":'..tostring(#failures==0)..',"cases":['..table.concat(results,",")..'],"failures":['..table.concat(escaped,",")..']}')
 f:close();manager.machine:exit()
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 for a=0x4c00,0x4eff do mem:write_u8(a,0) end
 for a=0x4000,0x43ff do mem:write_u8(a,0x40);mem:write_u8(a+0x400,0x35) end
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e02,c.mode)
 mem:write_u8(0x4e13,c.level);mem:write_u8(0x4e41,0x68);mem:write_u8(0x4e09,index%2)
 for a=0x4ff0,0x4fff do mem:write_u8(a,0) end
 for a=0x5060,0x506f do mem:write_u8(a,0) end
 local code={0,0xf3}
 for _,a in ipairs({0x2400,0x24c9,0x2419,0x2448}) do call(code,a) end
 for _,b in ipairs({0x06,c.parameter}) do code[#code+1]=b end;call(code,0x24d7)
 if c.kind=="board" then call(code,0x2534) end -- door color after B0 skips tunnel markers.
 for _,b in ipairs({0x7b,0x32,0xae,0x4f,0x3e,0xa5,0x32,0xaf,0x4f,0x76}) do code[#code+1]=b end
 mem:write_u8(0x4faf,0);for i,b in ipairs(code) do mem:write_u8(0x4eff+i,b) end
 mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00
 started=frame
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then begin();return end;if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then
  if frame-started>30 then failures[#failures+1]="palette call stalled case"..index;finish() end
  return
 end
 if frame-started<3 then return end
 local c=cases[index];local p=c.kind=="white" and 0x1f or c.kind=="logo" and 1 or palette(c.level)
 local doors={};if c.kind=="board" then doors[mapped(0x45ed,c.level)]=true;doors[mapped(0x460d,c.level)]=true end
 for a=0x4400,0x47ff do
  local expected=a<0x4440 and 0x35 or a>=0x47c0 and 0x0f or doors[a] and 0x18 or p
  local actual=mem:read_u8(a)
  if actual~=expected then failures[#failures+1]=string.format("case%d %04X: %02X expected%02X",index,a,actual,expected);break end
 end
 check(mem:read_u8(0x4e13)==c.level and mem:read_u8(0x4e41)==0x68,"level/player state changed case"..index)
 check(mem:read_u8(0x4fae)==c.parameter,"E task parameter changed case"..index)
 check(cpu.state.SP.value==0x4fc0,"unbalanced stack case"..index)
 local maze=hybrid.layout(c.level)
 local snapshot=""
 if c.kind=="board" and (c.level==2 or (c.level>=13 and c.level<=173 and (c.level-13)%4==0)) then
  snapshot="board-"..(c.level+1)..".png";screen:snapshot(snapshot)
 end
 results[#results+1]=string.format('{"board":%d,"kind":"%s","maze":%d,"rotated":%s,"player":%d,"palette":%d,"snapshot":"%s"}',c.level+1,c.kind,maze,tostring(inverted(c.level)),index%2,mem:read_u8(0x4441),snapshot)
 begin()
end,"frame")
