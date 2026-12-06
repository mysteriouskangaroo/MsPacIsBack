local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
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
local function maze(level)return hybrid.layout(level)-1 end
local function energizers(level,mask)
 local table=hybrid.power_pointer(level);local cells={}
 local rotated=hybrid.rotated(level)
 for i=0,3 do
  local a=mem:read_u16(table+2*i)
  if rotated then a=0x8400-a end
  cells[#cells+1]=a
  mem:write_u8(a,(mask&(1<<i))~=0 and 0x14 or 0x40)
  mem:write_u8(a+0x400,(i%2)==0 and 0 or 9) -- flashing/dark color is irrelevant.
  mem:write_u8(0x4e34+i,(mask&(1<<i))~=0 and 0x40 or 0x14) -- deliberately stale save.
 end
 return cells
end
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
for level=0,8 do for _,dots in ipairs({0x40,0xb0}) do cases[#cases+1]={kind="spawn",level=level,dots=dots,mask=0} end end
-- Every representable later board, all five remaining counts, regardless of R.
for level=9,255 do for n=0,4 do cases[#cases+1]={kind="risk",level=level,mask=(1<<n)-1,seed=level%32} end end
-- All16 spatial masks, both release thresholds, both players, every maze/orientation/phase.
for level=14,45 do for mask=0,15 do for player=0,1 do for _,dots in ipairs({0x40,0xb0}) do
 cases[#cases+1]={kind="risk",level=level,mask=mask,player=player,dots=dots,seed=(mask*13+level)%128}
end end end end
for _,level in ipairs({9,10,11,12,31,47}) do for player=0,1 do cases[#cases+1]={kind="pair",level=level,player=player} end end
for player=0,1 do for fruit=0,7 do cases[#cases+1]={kind="collect",player=player,fruit=fruit} end end
for level=0,255 do cases[#cases+1]={kind="history",level=level} end
for _,name in ipairs({"sprite-galaxian","sprite-7650","icon-galaxian","icon-risk-apple","icon-risk-pear","icon-risk-banana","icon-risk-galaxian","icon-native-apple","icon-native-pear","icon-native-banana"}) do cases[#cases+1]={kind="art",name=name} end
local function begin()
 index=index+1
 if index>#cases then
  local f=assert(io.open("galaxian-result.json","w"));f:write('{"cases":['..table.concat(results,",")..'],"samples":['..table.concat(samples,",")..']}\n');f:close();manager.machine:exit();return
 end
 current=cases[index];clear();local c=current;local code={}
 if c.kind=="spawn" or c.kind=="risk" or c.kind=="pair" then
  mem:write_u8(0x4e13,c.level);mem:write_u8(0x4e0e,c.dots or 0x40)
  mem:write_u8(0x4e09,c.player or 0)
  local cells=energizers(c.level,c.kind=="pair" and 15 or c.mask)
  for a=0x4e38,0x4e65 do mem:write_u8(a,0x5a) end -- inactive player's saved state.
  byte(code,0x3e,c.seed or 0,0xed,0x4f);call(code,0x86ee)
  if c.kind=="pair" then
   byte(code,0x3a,0xd4,0x4d,0x32,0xa0,0x4f)
   for _,a in ipairs(cells) do byte(code,0x21,a&255,a>>8,0x36,0x40) end
   call(code,0x86ee) -- an existing live fruit must keep its first sampled value.
   byte(code,0x3a,0xd4,0x4d,0x32,0xa1,0x4f,0xaf,0x32,0xd4,0x4d,0x32,0x0d,0x4c,0x3e,0xb0,0x32,0x0e,0x4e)
   call(code,0x86ee)
  end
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
  energizers(c.level,15)
  for a=0x4014,0x401d do mem:write_u8(a,0x5a);mem:write_u8(a+0x20,0x5a) end
  call(code,0x2bea)
 elseif c.kind=="art" then
  if c.name:sub(1,6)=="sprite" then
   local shape=c.name=="sprite-galaxian" and 0x38 or 0x3e
   mem:write_u8(0x4ffc,((shape<<2)|(shape>>6))&255);mem:write_u8(0x4ffd,shape==0x38 and 9 or 1)
   mem:write_u8(0x506c,130);mem:write_u8(0x506d,130)
  else
   local codes={['icon-galaxian']=0x78,['icon-risk-apple']=0x7c,['icon-risk-pear']=0x7d,['icon-risk-banana']=0x7e,['icon-risk-galaxian']=0x7f,['icon-native-apple']=0xa0,['icon-native-pear']=0xa4,['icon-native-banana']=0xa8}
   byte(code,0x21,4,0x40,0x3e,codes[c.name]);call(code,0x80f0)
   local palettes={['icon-galaxian']=9,['icon-risk-apple']=0x14,['icon-risk-pear']=0x17,['icon-risk-banana']=0x16,['icon-risk-galaxian']=9,['icon-native-apple']=0x14,['icon-native-pear']=0x17,['icon-native-banana']=0x16}
   byte(code,0x11,c.name=='icon-risk-galaxian' and 0xf4 or 0xee,0x38,0x21,4,0x44,0x3e,palettes[c.name]);call(code,0x8108)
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
 if c.kind=="spawn" or c.kind=="risk" or c.kind=="pair" then
  results[#results+1]=string.format('{"kind":"%s","level":%d,"mask":%d,"player":%d,"seed":%d,"dots":%d,"selected":%d,"first":%d,"held":%d,"sprite":%d,"color":%d,"score":%d,"flags":"%s","saved":"%s","inactive":"%s","bank_reads":%d}',c.kind,c.level,c.mask or 0,c.player or 0,c.seed or 0,c.dots or 64,mem:read_u8(0x4dd4)-6,mem:read_u8(0x4fa0)-6,mem:read_u8(0x4fa1)-6,mem:read_u8(0x4c0c),mem:read_u8(0x4c0d),mem:read_u8(0x4dd4),hex(0x4e0c,2),hex(0x4e34,4),hex(0x4e38,46),bank_reads)
 elseif c.kind=="collect" then
  results[#results+1]=string.format('{"kind":"collect","player":%d,"fruit":%d,"popup":%d,"color":%d,"active":%d,"queue":"%s","p1":"%s","p2":"%s","high":"%s","bank_reads":%d}',c.player,c.fruit,mem:read_u8(0x4c0c),mem:read_u8(0x4c0d),mem:read_u8(0x4dd4),hex(0x4cc0,2),hex(0x4e80,3),hex(0x4e84,3),hex(0x4e88,3),bank_reads)
 elseif c.kind=="history" then
  local tiles,colors={},{}
  for slot=0,0 do local a=0x4008+slot*2;tiles[#tiles+1]=hex(a,2)..hex(a+0x20,2);colors[#colors+1]=hex(a+0x400,2)..hex(a+0x420,2) end
  results[#results+1]=string.format('{"kind":"history","level":%d,"tiles":"%s","colors":"%s","lives":"%s","bank_reads":%d}',c.level,table.concat(tiles),table.concat(colors),hex(0x4014,10)..hex(0x4034,10),bank_reads)
  if c.level>=7 and c.level<=15 then pixels("history-board-"..(c.level+1)) end
 elseif c.kind=="art" then pixels(c.name) end
 begin()
end,"frame")
