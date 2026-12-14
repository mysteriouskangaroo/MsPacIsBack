-- Isolated source-built routines; RAM driver is test-only, no ROM writes.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local frame,index,started,traps=0,0,0,0
local cases,failures,taps={},{},{}
local function add(t)cases[#cases+1]=t end
for t=0,4500 do add({kind="math",ticks=t})end
for _,t in ipairs({4501,5400,6000,65535})do add({kind="math",ticks=t})end
for p=0,1 do for _,t in ipairs({0,255,256,4499,65534,65535})do
 for _,s in ipairs({0,2,3,4,12,14,24,32,36})do for _,pause in ipairs({0,1,2})do add({kind="tick",p=p,ticks=t,state=s,pause=pause,mode=3})end end
 for _,mode in ipairs({0,1,2})do add({kind="tick",p=p,ticks=t,state=3,pause=0,mode=mode})end
end end
for p=0,1 do for _,level in ipairs({0,9,17,52,53,54,255})do for _,t in ipairs({0,1,2,3,4,59,60,960,1019,1020,1021,1079,1080,1800,2700,3600,4496,4497,4498,4499,4500,65535})do
 for _,initial in ipairs({0,9950,999990})do add({kind="award",p=p,level=level,ticks=t,initial=initial})end
end end end
for p=0,1 do add({kind="reset",p=p})end
add({kind="new"})
for _,c in ipairs({{owner=0,mask=3},{owner=3,mask=3},{owner=16,mask=16},{owner=3,mask=0}})do c.kind='sound';add(c)end
for mode=0,3 do add({kind='latch',mode=mode})end
for p=0,1 do add({kind='ordinary',p=p})end
local function check(ok,s)if not ok and #failures<30 then failures[#failures+1]="case"..index..":"..s end end
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function bcd(a,n)local v,m=0,1;for i=0,n-1 do local x=mem:read_u8(a+i);v=v+m*((x&15)+10*(x>>4));m=m*100 end;return v end
local function score(a,v)for i=0,3 do local d=v%100;mem:write_u8(a+i,(d//10)*16+d%10);v=v//100 end end
local function bonus(t)return math.max(0,7500-100*math.floor(t/60))end
local function finish()
 local e={};for _,s in ipairs(failures)do e[#e+1]=string.format('%q',s)end
 local f=assert(io.open('clearing-bonus-result.json','w'));f:write('{"passed":'..tostring(#failures==0)..',"cases":'..#cases..',"math_frames":4505,"decoder_trap_reads":'..traps..',"failures":['..table.concat(e,',')..']}');f:close();manager.machine:exit()
end
local function run(target,twice)
 local code={0xf3,0xcd,target&255,target>>8}
 if twice then code[#code+1]=0xcd;code[#code+1]=target&255;code[#code+1]=target>>8 end
 for _,b in ipairs({0x3e,0xa5,0x32,0xaf,0x4f,0x76})do code[#code+1]=b end
 for i,b in ipairs(code)do mem:write_u8(0x4eff+i,b)end
 mem:write_u8(0x4faf,0);mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0
 cpu.state.AF.value=0xa5d7;cpu.state.BC.value=0x1234;cpu.state.DE.value=0x5678;cpu.state.HL.value=0xabcd;cpu.state.IX.value=0x1357;cpu.state.IY.value=0x2468;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;started=frame
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 if c.kind=='math' then run(0xb8bb);cpu.state.DE.value=c.ticks;return end
 word(0x4fc3,1234);word(0x4fc5,4321);mem:write_u8(0x4e09,c.p or 0)
 if c.kind=='tick' then
  word(0x4fc3+2*c.p,c.ticks);mem:write_u8(0x4e00,c.mode);mem:write_u8(0x4e04,c.state)
  mem:write_u8(0x4da4,c.pause==1 and 1 or 0);mem:write_u8(0x4da5,c.pause==2 and 1 or 0)
  run(0xb713)
 elseif c.kind=='award' then
  for a=0x4000,0x47ff do mem:write_u8(a,0x40)end
  for a=0x4e80,0x4e8b do mem:write_u8(a,0)end;mem:write_u8(0x4fda,0);mem:write_u8(0x4fdb,0)
  score(0x4e80+4*c.p,c.initial);mem:write_u8(0x4e14,3);mem:write_u8(0x4e15,3);mem:write_u8(0x4e71,0x10)
  mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,14);mem:write_u8(0x4e13,c.level)
  mem:write_u8(0x4fce,0);mem:write_u8(0x4f00,0);mem:write_u8(0x4fc7,1);mem:write_u8(0x4ebc,0);word(0x4fc3+2*c.p,c.ticks)
  word(0x4c80,0x4cc0)
  mem:write_u8(0x4e9c,0x80) -- unrelated channel1 requests must remain intact.
  run(0xb716,true);cpu.state.BC.value=0x0102 -- both calls queue native white flash.
 elseif c.kind=='ordinary' then
  for a=0x4e80,0x4e8b do mem:write_u8(a,0)end;mem:write_u8(0x4fda,0);mem:write_u8(0x4fdb,0)
  score(0x4e80+4*c.p,9950);mem:write_u8(0x4e14,3);mem:write_u8(0x4e15,3);mem:write_u8(0x4e71,0x10)
  mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e9c,0x80)
  run(0x2a65);cpu.state.DE.value=0x0050
 elseif c.kind=='reset' then run(0xbeb0)
 elseif c.kind=='sound' then mem:write_u8(0x4fcd,c.owner);mem:write_u8(0x4ebc,c.mask);run(0xb8e9)
 elseif c.kind=='latch' then mem:write_u8(0x4e00,c.mode);mem:write_u8(0x4fc7,0);run(0xb719)
 else mem:write_u8(0x4fc7,1);mem:write_u8(0x4fcd,16);word(0x4c80,0x4cc0);run(0xbe9b)end
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,'bonus_trap'..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then if frame-started>20 then check(false,'stalled at'..cpu.state.PC.value);finish()end;return end
 local c=cases[index]
 check(cpu.state.SP.value==0x4fc0 and cpu.state.IX.value==0x1357 and cpu.state.IY.value==0x2468,'stack/index registers')
 check(traps==0,'decoder trap')
 if c.kind=='math' then
  check(cpu.state.HL.value==bonus(c.ticks),'whole-second award '..cpu.state.HL.value..' expected'..bonus(c.ticks))
  check(cpu.state.HL.value%100==0,'bonus must end in00')
 elseif c.kind=='tick' then
  local n=c.mode==3 and c.state==3 and c.pause==0 and c.ticks<65535 and 1 or 0
  check(rw(0x4fc3+2*c.p)==c.ticks+n,'pause/count/saturation')
  check(rw(0x4fc3+2*(1-c.p))==(c.p==0 and 4321 or 1234),'inactive timer')
  check(cpu.state.HL.value==0xabcd and cpu.state.BC.value==0x1234 and cpu.state.DE.value==0x5678 and (cpu.state.AF.value&255)==0xd7,'timer register/flag contract')
 elseif c.kind=='award' then
  check(mem:read_u8(0x4fce)==0,'clearing award leaves shared cutscene ownership untouched')
  local points=bonus(c.ticks);local expected=(c.initial+points)%100000000
  check(bcd(0x4e80+4*c.p,4)==expected,'award/carry/rollover/duplicate')
  check(bcd(0x4e80+4*(1-c.p),4)==0,'inactive score')
  local cue=points>0 and 2 or 16
  local earned=mem:read_u8(0x4e14)==4
  check(mem:read_u8(0x4fc7)==0 and mem:read_u8(0x4ebc)==(earned and 0 or cue) and mem:read_u8(0x4fcd)==cue and cpu.state.BC.value==0x0102,'one-shot latch/Pac-Man cue/extra-life priority/flash contract')
  local extra=c.initial<10000 and c.initial+points>=10000
  if c.initial<10000 then check(mem:read_u8(0x4e14)==(extra and 4 or 3),'extra life threshold')end
  check(mem:read_u8(0x4e9c)==(earned and 0x81 or 0x80),'clearing award must retain the priority extra-life jingle')
  check(bcd(0x4e88,4)==expected,'high score native single award')
  local anchor=c.level%18>=9 and 0x4250 or 0x424e
  local seconds=math.floor(c.ticks/60)
  local time=string.format('%4d',seconds);local award=string.format('%4d',points)
  for i=0,3 do
   local t=time:sub(i+1,i+1);local a=award:sub(i+1,i+1)
   check(mem:read_u8(anchor-32*i)==(t==' ' and 0x40 or tonumber(t)),'time digit')
   check(mem:read_u8(anchor+2-32*i)==(a==' ' and 0x40 or tonumber(a)),'award digit')
   check(mem:read_u8(anchor+1-32*i)==0x40,'blank row between results')
   for _,row in ipairs({0,2})do check(mem:read_u8(anchor+row-32*i+0x400)==0x0f,'readout color')end
  end
  check(mem:read_u8(anchor-128)==0x0a and mem:read_u8(anchor-160)==0x0b,'lowercase sec suffix')
  check(mem:read_u8(anchor+2-128)==0x0c and mem:read_u8(anchor+2-160)==0x0d,'lowercase pts! suffix')
 elseif c.kind=='reset' then check(rw(0x4fc3+2*c.p)==0 and rw(0x4fc3+2*(1-c.p))==(c.p==0 and 4321 or 1234) and cpu.state.HL.value==0x4e13,'new-board player reset')
 elseif c.kind=='ordinary' then check(bcd(0x4e80+4*c.p,4)==10000 and mem:read_u8(0x4e14)==4 and mem:read_u8(0x4e9c)==0x81,'ordinary extra-life award must retain its jingle')
 elseif c.kind=='sound' then check(cpu.state.HL.value==(c.owner~=0 and c.mask~=0 and 0xbb80 or 0x3b80) and mem:read_u8(0x4fcd)==(c.mask~=0 and c.owner or 0),'original/ordinary sound ownership')
 elseif c.kind=='latch' then check(cpu.state.HL.value==0x4e04 and mem:read_u8(0x4fc7)==(c.mode==3 and 3 or 0),'demo completion must not arm real-game award')
 else check(rw(0x4fc3)==0 and rw(0x4fc5)==0 and mem:read_u8(0x4fc7)==0 and mem:read_u8(0x4fcd)==0 and rw(0x4cc0)==0,'new-game timers and native screen clear task')end
 if #failures>=30 then finish();return end
 begin()
end,'frame')
