local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Test-only RAM seeds: real coin/start, main-loop releases, collisions and IRQ timers.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local canonical=os.getenv("MSPAC_FRUIT_CANONICAL")=="1"
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local cases={}
local function add(level,player,delay,action)cases[#cases+1]={level=level,player=player,delay=delay,action=action}end
if canonical then
 for _,delay in ipairs({0,8,60,130}) do for _,action in ipairs({"leave","collect"}) do add(0,0,delay,action)end end
else
 for level=0,11 do for _,action in ipairs({"leave","collect"}) do add(level,level%2,0,action)end end
 for _,level in ipairs({13,29,45,61,255}) do for player=0,1 do for _,action in ipairs({"leave","collect"}) do add(level,player,8,action)end end end
 for _,delay in ipairs({1,15,31,59,90,110,119,120,121,130}) do for _,action in ipairs({"leave","collect"}) do add(7,0,delay,action)end end
end
for _,level in ipairs(canonical and {0} or {0,7})do for _,action in ipairs({"leave","collect"})do add(level,level%2,0,action);cases[#cases].same_irq=true end end
for _,level in ipairs(canonical and {0} or {0,7,29}) do add(level,0,0,"none")end
local frame,index,phase,started=0,0,"",0
local collected,spawned,second_collected,pending_before,second_timers,first_index,second_index=0,0,0,0,0,0,0
local first_cleared,irq_start,release_start,release_in_irq=nil,nil,nil,false
local release_samples,release_irq_samples,max_release_cycles,max_irq_cycles,max_release_irq_cycles,release_iff1=0,0,0,0,0,0
local clears,spare_reads,traps=0,0,0;local taps,records,failures,awards={},{},{},{}
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function bcd(a,n)local v,m=0,1;for i=0,n-1 do local x=mem:read_u8(a+i);v=v+m*((x&15)+10*(x>>4));m=m*100 end;return v end
local function pending()local n=0;for a=0x4c90,0x4cbd,3 do if mem:read_u8(a)~=0 and mem:read_u8(a+1)==5 then n=n+1 end end;return n end
local function check(ok,s)if not ok and #failures<30 then failures[#failures+1]="case"..index..":"..s end end
local function finish()
 local f=assert(io.open("fruit-popup-result.json","w"));local e={};for _,s in ipairs(failures)do e[#e+1]=string.format("%q",s)end
 f:write('{"passed":'..tostring(#failures==0)..',"canonical":'..tostring(canonical)..',"spare_region_reads":'..spare_reads..',"decoder_trap_reads":'..traps..',"release_timing_samples":'..release_samples..',"release_irq_samples":'..release_irq_samples..',"release_iff1_nonzero":'..release_iff1..',"max_release_cycles":'..max_release_cycles..',"max_irq_cycles":'..max_irq_cycles..',"max_release_irq_cycles":'..max_release_irq_cycles..',"cases":['..table.concat(records,",")..'],"failures":['..table.concat(e,",")..']}');f:close();manager.machine:exit()
end
local function energizers(level,n)
 local maze=level<2 and 0 or level<5 and 1 or level<9 and 2 or level<13 and 3 or ((level-13)//4)%4
 local table=canonical and mem:read_u16(0x951c+2*maze) or hybrid.power_pointer(level)
 for i=0,3 do local a=mem:read_u16(table+2*i);if not canonical and hybrid.rotated(level) then a=0x8400-a end;mem:write_u8(a,i<n and 0x14 or 0x40)end
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index];started=frame;collected=0;spawned=0;second_collected=0;pending_before=0;second_timers=0;clears=0;first_index=0;second_index=0;awards={};first_cleared=nil
 -- Isolate each scenario; only this setup, never the running game, resets old timers.
 for a=0x4c90,0x4cbd,3 do if mem:read_u8(a+1)==5 then mem:write_u8(a,0)end end
 for a=0x4e80,0x4e8b do mem:write_u8(a,0)end
 mem:write_u8(0x4e13,c.level);mem:write_u8(0x4e09,c.player);mem:write_u8(0x4e70,1)
 mem:write_u8(0x4da4,0);mem:write_u8(0x4da5,0);mem:write_u8(0x4da6,0)
 mem:write_u8(0x4dd4,0);word(0x4dd2,0);mem:write_u8(0x4c0d,0)
 mem:write_u8(0x4e0c,0);mem:write_u8(0x4e0d,0);mem:write_u8(0x4e0e,0x40)
 for a=0x4000,0x43ff do mem:write_u8(a,0x40)end
 energizers(c.level,0);phase="first_spawn"
end
local function record(vanished,popup_age)
 local c=cases[index];local score=bcd(0x4e80+4*c.player,3)
 local expected=bcd(0x2b17+2*first_index,2)
 if second_collected>0 then expected=expected+bcd(0x2b17+2*second_index,2)end
 check(score==expected,"fruit awarded incorrectly or twice")
 check(bcd(0x4e80+4*(1-c.player),3)==0,"inactive player score changed")
 records[#records+1]=string.format('{"level":%d,"player":%d,"delay":%d,"action":"%s","same_irq":%s,"first_index":%d,"second_index":%d,"pending_before_spawn":%d,"second_popup_timers":%d,"vanished":%s,"cleanup_calls":%d,"popup_frames":%d,"second_fruit_frames":%d,"score":%d,"award_indices":[%s]}',c.level,c.player,c.delay,c.action,tostring(c.same_irq or false),first_index,second_index,pending_before,second_timers,tostring(vanished),clears,popup_age or 0,spawned>0 and frame-spawned or 0,score,table.concat(awards,","))
 begin()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 then coin:set_value(1)elseif frame==764 then coin:set_value(0)elseif frame==800 then start:set_value(1)elseif frame==804 then start:set_value(0)end
 if frame==1100 then
  taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,"fruit_irq_duration",function(_,data)
   local ticks=emu.time()*3072000
   if data==0 then irq_start=ticks;release_in_irq=false
   elseif data==1 and irq_start then
    local elapsed=math.floor(ticks-irq_start+0.5);max_irq_cycles=math.max(max_irq_cycles,elapsed)
    if release_in_irq then max_release_irq_cycles=math.max(max_release_irq_cycles,elapsed);release_irq_samples=release_irq_samples+1 end
    irq_start=nil
   end
  end)
  taps[#taps+1]=mem:install_read_tap(0x8784,0x8784,"fruit_release_start",function()
   release_start=emu.time()*3072000;release_in_irq=true
   if cpu.state.IFF1.value~=0 then release_iff1=release_iff1+1 end
   local c=cases[index]
   if c and c.same_irq and first_cleared then pending_before=pending();spawned=frame end
  end)
  taps[#taps+1]=mem:install_read_tap(0x8787,0x8787,"fruit_release_end",function()
   if release_start then max_release_cycles=math.max(max_release_cycles,math.floor(emu.time()*3072000-release_start+0.5));release_samples=release_samples+1;release_start=nil end
  end)
  taps[#taps+1]=mem:install_write_tap(0x4dd4,0x4dd4,"same_irq_fruit_pickup",function(_,data)
   local c=cases[index]
   if data==0 and phase=="first_collect" and c and c.same_irq and not first_cleared and cpu.state.PC.value==0x1004 then first_cleared=frame end
  end)
  taps[#taps+1]=mem:install_read_tap(0x2a5a,0x2a5a,"fruit_score_tasks",function()awards[#awards+1]=cpu.state.B.value end)
  taps[#taps+1]=mem:install_read_tap(0x3678,0x3678,"old_fruit_cleanup",function()clears=clears+1 end)
  taps[#taps+1]=mem:install_read_tap(0xbce0,0xbcff,"fruit_spare",function()spare_reads=spare_reads+1 end)
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,"fruit_trap"..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 or index>#cases then return end
 if frame-started>2500 then check(false,"timeout in"..phase);finish();return end
 local c=cases[index];local active=mem:read_u8(0x4dd4)
 check(mem:read_u8(0x4e00)==3 and mem:read_u8(0x4e04)==3,"left active gameplay")
 for a=0x4dac,0x4daf do mem:write_u8(a,1)end
 word(0x4d08,0x8080) -- keep ordinary ghost/fruit contacts out of the isolated case
 if phase=="first_spawn" then
  if active~=0 then first_index=active;if c.same_irq then mem:write_u8(0x4e0e,0xb0)end;phase="first_collect"end
 elseif phase=="first_collect"then
  if c.same_irq and first_cleared and mem:read_u8(0x4e0d)==1 then
   check(active~=0 and spawned==first_cleared,"second fruit must spawn in the SAME IRQ as first pickup")
   collected=first_cleared;second_index=active;phase="second_active"
  elseif active~=0 then
   if mem:read_u8(0x4dd3)>=0x40 and mem:read_u8(0x4dd3)<=0xc0 then word(0x4d08,rw(0x4dd2))end
  else collected=frame;mem:write_u8(0x4e0e,0xaf);phase="delay"end
 elseif phase=="delay"then
  if c.action=="none"then
   if rw(0x4dd2)==0 then check(clears==1,"ordinary score popup must expire once");record(false,frame-collected)end
  elseif frame-collected>c.delay then
   pending_before=pending();energizers(c.level,0);mem:write_u8(0x4e0e,0xb0);phase="second_spawn"
  end
 elseif phase=="second_spawn"then
  if active~=0 then second_index=active;spawned=frame;phase="second_active"end
 elseif phase=="second_active"then
  if active~=0 and rw(0x4dd2)==0 then record(true,0);return end
  if c.action=="leave"then
   if active==0 then check(mem:read_u8(0x4c0d)==0,"fruit should leave via native offscreen exit");record(false,0)end
  elseif frame-spawned>=5 then
   if active~=0 then
    if mem:read_u8(0x4dd3)>=0x40 and mem:read_u8(0x4dd3)<=0xc0 then word(0x4d08,rw(0x4dd2))end
   else second_collected=frame;phase="second_popup"end
  end
 elseif phase=="second_popup"then
  if frame-second_collected==2 then second_timers=pending()end
  if rw(0x4dd2)==0 then record(false,frame-second_collected)end
 end
 if frame>180000 then check(false,"test exceeded frame limit");finish()end
end,"frame")
