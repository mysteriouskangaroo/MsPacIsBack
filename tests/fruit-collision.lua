-- Test-only RAM scenarios; all pickup/item code is the packaged physical ROM.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local old=os.getenv("MSPAC_COLLISION_OLD")=="1"
local cases={}
for _,x in ipairs({4,16,128,240})do for flag=0,1 do for phase=0,1 do for player=0,1 do
 for dx=-7,7 do for dy=-7,7 do cases[#cases+1]={x=x,dx=dx,dy=dy,flag=flag,phase=phase,player=player,kind="fruit"}end end
end end end end
for _,kind in ipairs({"popup","absent","zero_position","dot","energizer","fruit_dot","fruit_energizer"})do
 for flag=0,1 do for phase=0,1 do for player=0,1 do cases[#cases+1]={x=128,dx=0,dy=0,flag=flag,phase=phase,player=player,kind=kind}end end end
end
-- These call the real player movement entry, which sets4DBF itself from X.
for _,x in ipairs({4,16,128,240})do for phase=0,1 do for player=0,1 do
 cases[#cases+1]={x=x,dx=0,dy=0,flag=(x<24 or x>=232)and 1 or 0,phase=phase,player=player,kind="movement"}
end end end
local frame,index,started=0,0,0;local failures,taps={},{};local traps=0
local picks,edge_picks,protected_items,cycles,max_cycles=0,0,0,0,0
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=string.format('"case%d:%s"',index,s)end end
local function finish()
 local f=assert(io.open("fruit-collision-result.json","w"))
 f:write(string.format('{"passed":%s,"old":%s,"cases":%d,"pickups":%d,"edge_pickups":%d,"protected_items":%d,"decoder_trap_reads":%d,"max_call_cycles":%d,"failures":[%s]}',tostring(#failures==0),tostring(old),#cases,picks,edge_picks,protected_items,traps,max_cycles,table.concat(failures,",")));f:close();manager.machine:exit()
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index];local item=c.kind:find("energizer")and 0x14 or c.kind:find("dot")and 0x10 or 0x40
 for a=0x4000,0x43ff do mem:write_u8(a,item)end
 for a=0x4c00,0x4eff do mem:write_u8(a,0)end
 for a=0x4f00,0x4fdf do mem:write_u8(a,0)end
 word(0x4c80,0x4cc0);word(0x4d08,((c.x+c.dx)&255)*256+128+c.dy)
 word(0x4dd2,c.x*256+128);word(0x4d39,0x3030)
 mem:write_u8(0x4dd4,6);mem:write_u8(0x4dbf,c.flag);mem:write_u8(0x4d9d,0x7b)
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e09,c.player)
 mem:write_u8(0x4e13,c.phase==1 and 9 or 0);mem:write_u8(0x4f00,c.phase);word(0x4dbd,720)
 if c.kind=="popup"then mem:write_u8(0x4dd4,0)
 elseif c.kind=="absent"or c.kind=="dot"or c.kind=="energizer"then mem:write_u8(0x4dd4,0);word(0x4dd2,0)
 elseif c.kind=="zero_position"then word(0x4dd2,0)end
 local entry=0x198e
 if c.kind=="movement"then
  entry=0x1806;mem:write_u8(0x4dbf,0)
  word(0x4d08,c.x*256+132);word(0x4dd2,((c.x+1)&255)*256+132)
  word(0x4d1c,0x0100);mem:write_u8(0x4d30,0);mem:write_u8(0x4d3a,(c.x>>3)+0x1e)
  for a=0x4d46,0x4d4d do mem:write_u8(a,255)end
 end
 local code={0xf3,0xcd,entry&255,entry>>8,0x3e,0xa5,0x32,0xaf,0x4f,0x76}
 for i,b in ipairs(code)do mem:write_u8(0x4f3f+i,b)end
 mem:write_u8(0x4faf,0);mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0
 cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f40;started=frame
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  taps[#taps+1]=mem:install_read_tap(0x4f41,0x4f41,"collision_call_start",function()cycles=emu.time()*3072000 end)
  taps[#taps+1]=mem:install_read_tap(0x4f44,0x4f44,"collision_call_end",function()max_cycles=math.max(max_cycles,math.floor(emu.time()*3072000-cycles+0.5))end)
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,"collision_trap"..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then
  if frame-started>20 then check(false,"stalled");finish()end;return
 end
 local c=cases[index];local radius=old and 3 or 5
 local edible=c.kind=="fruit"or c.kind=="fruit_dot"or c.kind=="fruit_energizer"or c.kind=="movement"
 local expected=edible and(not old or c.flag==0)and c.dx>=-radius and c.dx<radius and c.dy>=-radius and c.dy<radius
 local got=edible and mem:read_u8(0x4dd4)==0
 check(got==expected,"pickup boundary/tunnel mismatch");check(mem:read_u8(0x4dbf)==0,"tunnel flag not consumed")
 check(cpu.state.SP.value==0x4fc0,"stack changed")
 if c.kind=="movement"then check(mem:read_u8(0x4d09)==((c.x+1)&255),"native tunnel movement changed")end
 local awards,timers=0,0
 for a=0x4cc0,0x4cfe,2 do if mem:read_u8(a)==0x19 and mem:read_u8(a+1)==6 then awards=awards+1 end end
 for a=0x4c90,0x4cbd,3 do if mem:read_u8(a)~=0 and mem:read_u8(a+1)==5 then timers=timers+1 end end
 check(awards==(expected and 1 or 0),"award count");check(timers==(expected and 1 or 0),"popup timer count")
 check((mem:read_u8(0x4ebc)&4~=0)==expected,"pickup sound request")
 if got then picks=picks+1;if c.flag~=0 then edge_picks=edge_picks+1 end end
 local item=c.kind:find("energizer")or c.kind:find("dot")
 if item then
  if c.flag~=0 then
   protected_items=protected_items+1
   check(mem:read_u8(0x4e0e)==0 and mem:read_u8(0x4da6)==0,"tunnel consumed maze item")
   check(mem:read_u8(0x4d9d)==0x7b,"tunnel changed dot delay")
  else
   check(mem:read_u8(0x4e0e)==1,"interior item not eaten")
   if c.kind:find("energizer")then check(mem:read_u8(0x4da6)==1,"interior energizer inactive")end
  end
 end
 check(traps==0,"decoder trap read");begin()
end,"frame")
