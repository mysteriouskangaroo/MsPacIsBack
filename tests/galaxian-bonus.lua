-- Source-built bonus integration calls; no ROM writes or runtime requirement.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local frame,index,waiting=0,0,0
local cases,results,samples={},{},{}
local current=nil
local read_r,chosen=nil,nil
local measured=false
local bank_reads=0
local taps={}
local function hex(a,n)local t={};for i=0,n-1 do t[#t+1]=string.format("%02x",mem:read_u8(a+i)) end;return table.concat(t) end
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,v>>8) end
local function byte(code,...)for _,v in ipairs({...}) do code[#code+1]=v end end
local function call(code,a)byte(code,0xcd,a&255,a>>8)end
local function pixels(name)
 local raw,w,h=screen:pixels();local t,colors={},{}
 for i=1,w*h do
  local p=string.unpack("I4",raw,4*(i-1)+1)
  if colors[p]==nil then colors[p]=p>=screen.palette.entries and (p&0xffffff) or (screen.palette:pen_color(p)&0xffffff) end
  t[i]=string.pack("I4",colors[p])
 end
 local f=assert(io.open(name..".rgb","wb"));f:write(table.concat(t));f:close()
 screen:snapshot(name..".png")
 samples[#samples+1]=string.format('{"name":"%s","width":%d,"height":%d}',name,w,h)
end
local function clear()
 for a=0x4c00,0x4eff do mem:write_u8(a,0) end
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e71,0xff)
 for a=0x4000,0x43ff do mem:write_u8(a,0x40) end
 for a=0x4400,0x47ff do mem:write_u8(a,0) end
 for a=0x4ff0,0x4fff do mem:write_u8(a,0) end
 for a=0x5060,0x506f do mem:write_u8(a,0) end
 word(0x4c80,0x4cc0);word(0x4c82,0x4cc0)
end
-- Random test path: LD R,seed; CALL875F. Seven M1 cycles through LD A,R
-- give sampledR=(seed+7)&7F, exhausting all32 masked inputs with32 seeds.
local function run(code)
 local program={0,0xf3} --4F00 stays zero; original intermission flag.
 for _,v in ipairs(code) do program[#program+1]=v end
 byte(program,0x3e,0xa5,0x32,0xaf,0x4f,0x76)
 assert(#program<0x80)
 mem:write_u8(0x4faf,0)
 for i,v in ipairs(program) do mem:write_u8(0x4eff+i,v) end
 mem:read_u8(0x3ff8)
 mem:write_u8(0x5000,0)
 cpu.state["IFF1"].value=0;cpu.state["IFF2"].value=0;cpu.state["HALT"].value=0
 cpu.state["SP"].value=0x4fc0;cpu.state["PC"].value=0x4f00
 waiting=frame;read_r=nil;chosen=nil;bank_reads=0;measured=true
end
for _,range in ipairs({{0x0038,0x003f},{0x03b0,0x03b7},{0x1600,0x1607},{0x2120,0x2127},{0x3ff0,0x3ff7},{0x8000,0x8007},{0x97f0,0x97f7}}) do
 taps[#taps+1]=mem:install_read_tap(range[1],range[2],"bonus_bank_"..range[1],function()if measured then bank_reads=bank_reads+1 end end)
end
for level=0,7 do for _,dots in ipairs({0x40,0xb0}) do cases[#cases+1]={kind="spawn",level=level,dots=dots} end end
for _,level in ipairs({8,13,29,45,61,254}) do for seed=0,31 do cases[#cases+1]={kind="random",level=level,seed=seed} end end
for player=0,1 do for fruit=0,7 do cases[#cases+1]={kind="collect",player=player,fruit=fruit} end end
for level=0,20 do cases[#cases+1]={kind="history",level=level} end
for _,level in ipairs({29,45,61,254,255}) do cases[#cases+1]={kind="history",level=level} end
for _,name in ipairs({"sprite-galaxian","sprite-7650","icon-galaxian","icon-random"}) do cases[#cases+1]={kind="art",name=name} end
local function begin()
 index=index+1
 if index>#cases then
  local f=assert(io.open("galaxian-result.json","w"));f:write('{"cases":['..table.concat(results,",")..'],"samples":['..table.concat(samples,",")..']}\n');f:close();manager.machine:exit();return
 end
 current=cases[index];clear();local c=current;local code={}
 if c.kind=="spawn" or c.kind=="random" then
  mem:write_u8(0x4e13,c.level);mem:write_u8(0x4e0e,c.dots or 0x40)
  byte(code,0x3e,c.seed or 0,0xed,0x4f);call(code,c.kind=="random" and 0x875f or 0x86ee)
 elseif c.kind=="collect" then
  local types={{0,0x14,6},{1,15,7},{2,0x15,8},{3,7,9},{4,0x14,10},{5,0x15,11},{6,0x16,12},{0x38,9,13}}
  local t=types[c.fruit+1]
  mem:write_u8(0x4e09,c.player);mem:write_u8(0x4e70,1)
  mem:write_u8(0x4c0c,t[1]);mem:write_u8(0x4c0d,t[2]);mem:write_u8(0x4dd4,t[3])
  word(0x4dd2,0x8080);word(0x4d08,0x8080);word(0x4d39,0x3030)
  byte(code,0x3e,t[3],0x21,0x80,0x80);call(code,0x8818)
  -- Dispatch the actual score index enqueued by the real collection path.
  byte(code,0x3a,0xc1,0x4c,0x47);call(code,0x2a5a)
 elseif c.kind=="history" then
  mem:write_u8(0x4e13,c.level)
  for a=0x4012,0x401b do mem:write_u8(a,0x5a);mem:write_u8(a+0x20,0x5a) end
  call(code,0x2bea)
 elseif c.kind=="art" then
  if c.name:sub(1,6)=="sprite" then
   local shape=c.name=="sprite-galaxian" and 0x38 or 0x3e
   mem:write_u8(0x4ffc,((shape<<2)|(shape>>6))&255);mem:write_u8(0x4ffd,shape==0x38 and 9 or 1)
   mem:write_u8(0x506c,130);mem:write_u8(0x506d,130)
  else
   byte(code,0x21,4,0x40,0x3e,c.name=="icon-galaxian" and 0x78 or 0x7c);call(code,0x2b8f)
   byte(code,0x21,4,0x44,0x3e,9);call(code,0x2b80)
  end
 end
 run(code)
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then begin();return end
 if frame<1100 or not current then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state["HALT"].value==0 then
  assert(frame-waiting<30,"Bonus routine stalled at"..string.format("%04X",cpu.state["PC"].value));return
 end
 if frame-waiting<2 then return end -- let exact physical graphics reach a complete frame.
 measured=false;local c=current
 if c.kind=="spawn" or c.kind=="random" then
  results[#results+1]=string.format('{"kind":"%s","level":%d,"seed":%d,"dots":%d,"r":%d,"selected":%d,"sprite":%d,"color":%d,"score":%d,"flags":"%s","path":"%s","bank_reads":%d}',c.kind,c.level,c.seed or 0,c.dots or 64,c.kind=="random" and ((c.seed+7)&0x7f) or -1,mem:read_u8(0x4dd4)-6,mem:read_u8(0x4c0c),mem:read_u8(0x4c0d),mem:read_u8(0x4dd4),hex(0x4e0c,2),hex(0x4c42,2),bank_reads)
 elseif c.kind=="collect" then
  results[#results+1]=string.format('{"kind":"collect","player":%d,"fruit":%d,"popup":%d,"color":%d,"active":%d,"queue":"%s","p1":"%s","p2":"%s","high":"%s","bank_reads":%d}',c.player,c.fruit,mem:read_u8(0x4c0c),mem:read_u8(0x4c0d),mem:read_u8(0x4dd4),hex(0x4cc0,2),hex(0x4e80,3),hex(0x4e84,3),hex(0x4e88,3),bank_reads)
 elseif c.kind=="history" then
  local tiles,colors={},{}
  for slot=0,6 do local a=0x4004+slot*2;tiles[#tiles+1]=hex(a,2)..hex(a+0x20,2);colors[#colors+1]=hex(a+0x400,2)..hex(a+0x420,2) end
  results[#results+1]=string.format('{"kind":"history","level":%d,"tiles":"%s","colors":"%s","lives":"%s","bank_reads":%d}',c.level,table.concat(tiles),table.concat(colors),hex(0x4012,10)..hex(0x4032,10),bank_reads)
  if c.level==7 or c.level==8 or c.level==14 then pixels("history-board-"..(c.level+1)) end
 elseif c.kind=="art" then pixels(c.name) end
 begin()
end,"frame")
