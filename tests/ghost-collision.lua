-- Isolated calls execute real1017/player/ghost movement; RAM seeds are test-only.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local old=os.getenv("MSPAC_GHOST_COLLISION_OLD")=="1"
local small=os.getenv("MSPAC_GHOST_COLLISION_SMALL")=="1"
local cases={};local levels={}
if small then levels={0}else for i=0,53 do levels[#levels+1]=i end end
for _,level in ipairs(levels)do for player=0,1 do for ghost=0,3 do for dir=0,3 do for _,mode in ipairs({"normal","blue","mixed"})do for bonus=0,1 do
 cases[#cases+1]={level=level,player=player,ghost=ghost,dir=dir,mode=mode,bonus=bonus,kind="swap"}
end end end end end end
for _,level in ipairs(small and{0}or{0,9,18,36,53})do for player=0,1 do for ghost=0,3 do for dir=0,3 do for _,kind in ipairs({"apart","parallel","eyes","same_tile"})do for _,mode in ipairs({"normal","blue"})do
 cases[#cases+1]={level=level,player=player,ghost=ghost,dir=dir,mode=mode,bonus=0,kind=kind}
end end end end end end
local frame,index,started=0,0,0;local failures,taps={},{};local traps=0
local max_call,call_start,elapsed=0,0,0;local caught,missed,scored,duplicates=0,0,0,0
local samples={};local stage=0;local before={};local ghost_steps=0;local measured=false
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function tile(x,y)return((x>>3)+0x1e)*256+(y>>3)+0x20 end
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=string.format('"case%d L%d P%d G%d D%d %s %s B%d:%s"',index,cases[index].level,cases[index].player,cases[index].ghost,cases[index].dir,cases[index].mode,cases[index].kind,cases[index].bonus,s)end end
local function bcd(a)local n,m=0,1;for i=0,2 do local x=mem:read_u8(a+i);n=n+m*((x&15)+10*(x>>4));m=m*100 end;return n end
local function finish()
 local f=assert(io.open("ghost-collision-result.json","w"))
 f:write(string.format('{"passed":%s,"old":%s,"cases":%d,"caught":%d,"missed_swaps":%d,"blue_awards":%d,"duplicate_awards":%d,"decoder_trap_reads":%d,"max_call_cycles":%d,"timing_samples":[%s],"failures":[%s]}',tostring(#failures==0),tostring(old),#cases,caught,missed,scored,duplicates,traps,max_call,table.concat(samples,","),table.concat(failures,",")));f:close();manager.machine:exit()
end
local function invoke()
 local code={0xf3,0xcd,0x17,0x10,0x3e,0xa5,0x32,0xaf,0x4f,0x76}
 for i,b in ipairs(code)do mem:write_u8(0x4f3f+i,b)end
 mem:write_u8(0x4faf,0);mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0
 cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f40;started=frame
end
local function begin()
 measured=false;index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 for a=0x4000,0x43ff do mem:write_u8(a,0x40)end
 for a=0x4400,0x47ff do mem:write_u8(a,0)end
 for a=0x4c00,0x4eff do mem:write_u8(a,0)end
 for a=0x4f00,0x4fdf do mem:write_u8(a,0)end
 word(0x4c80,0x4cc0)
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e09,c.player);mem:write_u8(0x4e13,c.level)
 mem:write_u8(0x4e70,1);mem:write_u8(0x4e71,10);mem:write_u8(0x4e14,3);mem:write_u8(0x4e15,3)
 mem:write_u8(0x4f00,c.level%18>=9 and 1 or 0)
 word(0x4dcb,0x7fff);word(0x4dbd,720)
 mem:write_u8(0x4da6,c.mode=="normal"and 0 or 1)
 for a=0x4d46,0x4d85 do mem:write_u8(a,255)end
 for g=0,3 do word(0x4d00+2*g,0x4040);word(0x4d31+2*g,tile(64,64));word(0x4d0a+2*g,tile(64,64))end
 local px,py,gx,gy=132,132,132,132
 local dx,dy=0,0
 if c.dir==0 then px=127;gx=128;dx=1 elseif c.dir==2 then px=128;gx=127;dx=-1
 elseif c.dir==3 then py=127;gy=128;dy=1 else py=128;gy=127;dy=-1 end
 if c.kind=="apart"then gx=64;gy=64 elseif c.kind=="parallel"then gx=px+8;gy=py+8
 elseif c.kind=="same_tile"then gx=px;gy=py end
 word(0x4d08,px*256+py);word(0x4d39,tile(px,py))
 word(0x4d1c,(dx&255)*256+(dy&255));word(0x4d26,(dx&255)*256+(dy&255));mem:write_u8(0x4d30,c.dir);mem:write_u8(0x4d3c,c.dir)
 local g=c.ghost;word(0x4d00+2*g,gx*256+gy);word(0x4d31+2*g,tile(gx,gy));word(0x4d0a+2*g,tile(gx,gy))
 local gd=c.kind=="parallel"and 1 or -1
 word(0x4d14+2*g,((gd*dx)&255)*256+((gd*dy)&255));word(0x4d1e+2*g,((gd*dx)&255)*256+((gd*dy)&255))
 mem:write_u8(0x4d28+g,c.kind=="parallel"and c.dir or c.dir~2);mem:write_u8(0x4d2c+g,c.kind=="parallel"and c.dir or c.dir~2)
 mem:write_u8(0x4da0+g,1);mem:write_u8(0x4dac+g,c.kind=="eyes"and 1 or 0)
 mem:write_u8(0x4da7+g,c.mode=="blue"and 1 or 0)
 local denominator=c.level==0 and 100 or c.level<4 and 340 or c.level<5 and 380 or c.level<36 and 38 or 19
 word(0x4fc0,c.bonus==1 and denominator-1 or 0);mem:write_u8(0x4fc2,c.level)
 before={px=px,py=py,gx=gx,gy=gy,ptile=tile(px,py),gtile=tile(gx,gy)}
 stage=1;ghost_steps=0;measured=true;invoke()
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  taps[#taps+1]=mem:install_read_tap(0x4f41,0x4f41,"ghost_contact_start",function()call_start=emu.time()*3072000 end)
  taps[#taps+1]=mem:install_read_tap(0x4f44,0x4f44,"ghost_contact_end",function()elapsed=math.floor(emu.time()*3072000-call_start+0.5);max_call=math.max(max_call,elapsed)end)
  for g=0,3 do taps[#taps+1]=mem:install_write_tap(0x4d00+2*g,0x4d01+2*g,"ghost_step_count"..g,function()if measured and g==cases[index].ghost then ghost_steps=ghost_steps+1 end end)end
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,"ghost_collision_trap"..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then if frame-started>20 then check(false,"stalled");finish()end;return end
 local c=cases[index];local score=bcd(0x4e80+4*c.player)
 check(cpu.state.SP.value==0x4fc0,"stack changed");check(traps==0,"decoder trap read")
 if stage==2 then
  check(score==before.score and mem:read_u8(0x4dd0)==before.chain,"duplicate ghost award")
  if score~=before.score then duplicates=duplicates+1 end
  begin();return
 end
 local contact=mem:read_u8(0x4da4)
 local pre_pixel=c.mode~="normal"and((before.gx-before.px)&255)<4 and((before.gy-before.py)&255)<4
 local expected=c.kind=="same_tile"or(c.kind=="swap"and(not old or pre_pixel or(c.mode~="normal"and c.bonus==1)))
 check((contact~=0)==expected,"contact result")
 if expected then
  caught=caught+1;check(contact==c.ghost+1,"wrong ghost selected")
  if not old or pre_pixel or c.kind=="same_tile"then check(ghost_steps==0,"ghost moved after contact")end
  check((mem:read_u8(0x4da5)==0)==(c.mode=="blue"),"death versus edible outcome")
  if c.mode=="blue"then
   scored=scored+1;check(score==200 and mem:read_u8(0x4dd0)==1,"native200-point award/chain")
   check(mem:read_u8(0x4ebc)&8~=0,"missing native ghost-eat sound")
   check(bcd(0x4e80+4*(1-c.player))==0,"inactive player scored")
   before.score=score;before.chain=mem:read_u8(0x4dd0);stage=2;invoke();return
  else check(score==0,"lethal contact scored")end
 elseif c.kind=="swap"then
  missed=missed+1
  check(rw(0x4d39)==before.gtile and rw(0x4d31+2*c.ghost)==before.ptile,"predecessor did not actually swap tiles")
 end
 if c.kind=="apart"then samples[#samples+1]=string.format('{"level":%d,"player":%d,"ghost":%d,"dir":%d,"mode":"%s","cycles":%d}',c.level,c.player,c.ghost,c.dir,c.mode,elapsed)end
 begin()
end,"frame")
