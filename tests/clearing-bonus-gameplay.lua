local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local hybrid=dofile(root..'/tests/hybrid-maze-support.lua')
-- Real two-player coin/start, native pause/death/READY handoffs,18 real boards.
-- RAM seeds park actors, start a native ghost-eaten pause/death, and complete
-- dots; no ROM writes, emulator code patches or replacement runtime are used.
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local screen=manager.machine.screens[':screen']
local coin=manager.machine.ioport.ports[':IN0'].fields['Coin 1']
local start=manager.machine.ioport.ports[':IN1'].fields['2 Players Start']
local rack=manager.machine.ioport.ports[':IN0'].fields['Rack Test (Cheat)']
local frame,phase,age=0,'start',0
local failures,taps,records={},{},{}
local reset_seen,pause_frames,death_frames,ready_frames,tick_checks=0,0,0,0,0
local held,p2held,paused_at=0,0,0
local count,complete,awarded,flash_at=0,0,false,0
local before_score,clear_ticks,cue_writes,volume_writes=0,0,0,0
local audio_loads,hold_frames=0,0
local irq_start,max_irq,max_bonus_irq,bonus_irq=nil,0,0,false
local tick_before=nil
local effects={}
local max_irq_where,max_active_irq='',0
local irq_state=0
local readout,visible_frames,latch_at={},0,0
local dot_starts,death_starts,life_jingles,before_lives=0,0,0,0
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function bcd(a)local n,m=0,1;for i=0,2 do local d=mem:read_u8(a+i);n=n+m*((d&15)+10*(d>>4));m=m*100 end;return n end
local function check(ok,s)if not ok and #failures<30 then failures[#failures+1]=phase..':'..s end end
local function score()return bcd(0x4e80+4*mem:read_u8(0x4e09))end
local function finish()
 check(count==18,'expected18 natural clears')
 check(reset_seen==1 and pause_frames>=30 and death_frames>=30 and ready_frames>=30,'new-game/pause/death/READY coverage')
 check(max_active_irq<50688 and max_bonus_irq>0 and max_bonus_irq<50688,'active/bonus IRQ exceeded frame or no timing sample')
 print('maximum IRQ',max_irq_where,'active',max_active_irq)
 local e={};for _,s in ipairs(failures)do e[#e+1]=string.format('%q',s)end
 check(audio_loads>=18 and hold_frames>=230,'audio/visibility coverage')
 local f=assert(io.open('clearing-bonus-gameplay-result.json','w'))
 f:write(string.format('{"passed":%s,"cases":%d,"tick_checks":%d,"pause_frames":%d,"death_frames":%d,"ready_frames":%d,"max_irq_cycles":%d,"max_active_irq_cycles":%d,"original_effect_loads":%d,"result_hold_frames":%d,"max_bonus_irq_cycles":%d,"nonzero_voice3_writes":%d,"reset_seen":%d,"final_state":%d,"final_level":%d,"final_player":%d,"boards":[%s],"failures":[%s]}',tostring(#failures==0),count,tick_checks,pause_frames,death_frames,ready_frames,max_irq,max_active_irq,audio_loads,hold_frames,max_bonus_irq,volume_writes,reset_seen,mem:read_u8(0x4e04),mem:read_u8(0x4e13),mem:read_u8(0x4e09),table.concat(records,','),table.concat(e,',')))
 f:close();manager.machine:exit()
end
local function park()
 for _,a in ipairs({0x4d08,0x4d09,0x4d39,0x4d3a})do mem:write_u8(a,0x20)end
 for a=0x4dac,0x4daf do mem:write_u8(a,1)end
end
local function change(p)print('clearing phase',frame,p,mem:read_u8(0x4e04),mem:read_u8(0x4e09));phase=p;age=0 end
emu.register_frame_done(function()
 frame=frame+1;age=age+1
 if frame==1 then rack.user_value=16 end
 if frame==760 or frame==780 then coin:set_value(1)elseif frame==764 or frame==784 then coin:set_value(0)elseif frame==800 then start:set_value(1)elseif frame==804 then start:set_value(0)end
 if frame==790 then word(0x4fc3,1234);word(0x4fc5,4321);mem:write_u8(0x4fc7,1)end
 if frame==2 then
  taps[#taps+1]=mem:install_read_tap(0x0677,0x0677,'bonus_new_game_done',function()
   if frame<700 then return end -- exclude boot checksum's data read.
   reset_seen=reset_seen+1;check(rw(0x4fc3)==0 and rw(0x4fc5)==0 and mem:read_u8(0x4fc7)==0,'new game did not retire timers')
  end)
  taps[#taps+1]=mem:install_read_tap(0xb713,0xb713,'bonus_frame_entry',function()
   if frame<805 or mem:read_u8(0x4e00)~=3 then return end
   local p=mem:read_u8(0x4e09);local state=mem:read_u8(0x4e04)
   local eating=mem:read_u8(0x4da4)~=0;local dying=mem:read_u8(0x4da5)~=0
   local old=rw(0x4fc3+2*p)
   tick_before={p=p,value=old+(state==3 and not eating and not dying and old<65535 and 1 or 0),other=rw(0x4fc3+2*(1-p))}
   if eating then pause_frames=pause_frames+1 end
   if dying then death_frames=death_frames+1 end
   if state==2 or state==10 or state==11 or state==36 or state==37 then ready_frames=ready_frames+1 end
  end)
  taps[#taps+1]=mem:install_read_tap(0x06c1,0x06c1,'bonus_frame_return',function()
   if tick_before then
    check(rw(0x4fc3+2*tick_before.p)==tick_before.value,'per-frame active/pause rule')
    check(rw(0x4fc3+2*(1-tick_before.p))==tick_before.other,'other player timer changed')
    tick_checks=tick_checks+1;tick_before=nil
   end
  end)
  taps[#taps+1]=mem:install_read_tap(0xb716,0xb716,'bonus_first_flash',function()
   local state=mem:read_u8(0x4e04)
   local expected=state%4==2 and 0x0102 or 0x0100
   check(cpu.state.BC.value==expected,'white/black entry queued wrong display task')
   if mem:read_u8(0x4fc7)~=0 then
    bonus_irq=true;before_score=score();before_lives=mem:read_u8(0x4e14);clear_ticks=rw(0x4fc3+2*mem:read_u8(0x4e09));flash_at=frame;awarded=true
    check(mem:read_u8(0x4e04)==14,'award outside first flash')
    check(frame-latch_at<=20,'long frozen pause before blinking')
   end
  end)
  taps[#taps+1]=mem:install_write_tap(0x4fc7,0x4fc7,'natural_clear_time',function(_,data)if data~=0 then latch_at=frame end end)
  taps[#taps+1]=mem:install_write_tap(0x4ebc,0x4ebc,'bonus_sound_request',function(_,data)
   local pc=cpu.state.PC.value
   if pc>=0xb713 and pc<0xb7bd then cue_writes=cue_writes+1 end
  end)
  taps[#taps+1]=mem:install_write_tap(0x4ebe,0x4ebe,'bonus_sound_effect',function(_,data)
   if awarded and (data==1 or data==2 or data==16) then effects[data]=true end
  end)
  taps[#taps+1]=mem:install_read_tap(0x2e48,0x2e48,'bonus_original_effect_parameters',function()
   if awarded and cpu.state.IX.value==0x4e9c and mem:read_u8(0x4e9e)==1 then life_jingles=life_jingles+1;audio_loads=audio_loads+1 end
   if not awarded or mem:read_u8(0x4fcd)==0 or cpu.state.IX.value~=0x4ebc then return end
   local bit=mem:read_u8(0x4ebe)
   check(bit==2 or bit==16,'unexpected clearing effect')
   check(cpu.state.HL.value==0xbb80,'cue selected Ms. Pac-Man effect table')
   local params=bit==2 and {0x42,0x04,0x03,0x06,0x00,0x03,0x0c,0x00} or {0x41,0x20,0xff,0x86,0xfe,0x1c,0x0f,0xff}
   for i,v in ipairs(params)do check(mem:read_u8(0x4ebe+i)==v,'original Pac-Man effect/repeat parameter')end
   if bit==2 then dot_starts=dot_starts+1 else death_starts=death_starts+1 end
   audio_loads=audio_loads+1
  end)
  taps[#taps+1]=mem:install_read_tap(0x2ead,0x2ead,'bonus_dot_repeat',function()
   if awarded and mem:read_u8(0x4fcd)~=0 and cpu.state.IX.value==0x4ebc and mem:read_u8(0x4ebe)==2 then dot_starts=dot_starts+1 end
  end)
  taps[#taps+1]=mem:install_write_tap(0x505f,0x505f,'bonus_voice3_volume',function(_,data)if awarded and data~=0 then volume_writes=volume_writes+1 end end)
  taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,'bonus_irq_time',function(_,data)
   if frame<1000 or mem:read_u8(0x4e00)~=3 then return end
   local now=emu.time()*3072000
   if data==0 then irq_start=now;bonus_irq=false;irq_state=mem:read_u8(0x4e04) elseif data==1 and irq_start then
    local elapsed=math.floor(now-irq_start+0.5)
    if elapsed>max_irq then max_irq=elapsed;max_irq_where=frame..':'..phase..':state'..irq_state..'->'..mem:read_u8(0x4e04)end
    if irq_state==3 then max_active_irq=math.max(max_active_irq,elapsed)end
    if bonus_irq then max_bonus_irq=math.max(max_bonus_irq,elapsed)end;irq_start=nil
   end
  end)
 end
 if frame<805 or mem:read_u8(0x4e00)~=3 then return end
 local state=mem:read_u8(0x4e04);local player=mem:read_u8(0x4e09);local level=mem:read_u8(0x4e13)
 if state==3 then park()end
 if phase=='start' and state==3 then
  check(mem:read_u8(0x4e70)==1 and player==0,'two player start')
  check(rw(0x4fc5)==0,'unused P2 timer')
  change('p1_play')
 elseif phase=='p1_play' and age==30 then
  paused_at=rw(0x4fc3);mem:write_u8(0x4da4,1);mem:write_u8(0x4dd1,0);change('ghost_pause')
 elseif phase=='ghost_pause' then
  check(rw(0x4fc3)==paused_at,'ghost-eaten pause charged to timer')
  if mem:read_u8(0x4da4)==0 then change('resume')end
 elseif phase=='resume' and age==10 then
  held=rw(0x4fc3);mem:write_u8(0x4da5,1);word(0x4dc5,0);change('p1_death')
 elseif phase=='p1_death' then
  check(rw(0x4fc3)==held,'death/READY charged to P1')
  if player==1 and state==3 then check(rw(0x4fc5)==0,'P2 first READY charged');change('p2_play')end
 elseif phase=='p2_play' and age==30 then
  check(rw(0x4fc3)==held,'P1 changed during P2 play');p2held=rw(0x4fc5)
  check(p2held==30,'P2 frame count')
  mem:write_u8(0x4da5,1);word(0x4dc5,0);change('p2_death')
 elseif phase=='p2_death' then
  check(rw(0x4fc3)==held and rw(0x4fc5)==p2held,'player timers changed during handoff')
  if player==0 and state==3 then change('boards')end
 elseif phase=='boards' then
  if awarded and state>=15 and state<=29 then
   local anchor=level%18>=9 and 0x4250 or 0x424e
   if frame==flash_at+1 then
    readout={}
    for _,row in ipairs({0,2})do for col=0,5 do local a=anchor+row-32*col;readout[a]=mem:read_u8(a)end end
   end
   if frame>=flash_at+1 then
    for a,v in pairs(readout)do check(mem:read_u8(a)==v,'readout erased during blinking');check(mem:read_u8(a+0x400)==0x0f,'readout color overwritten during blinking')end
    visible_frames=visible_frames+1
   end
  end
  for i,v in ipairs({0x48,0x49,0x47,0x48,0x40,0x53,0x43,0x4f,0x52,0x45})do
   check(mem:read_u8(0x43d5-i)==v,'HIGH SCORE header erased')
  end
  if state==3 and complete==0 then
   if awarded then check(visible_frames>=230,'results vanished before four-second flash sequence');hold_frames=visible_frames end
   check(rw(0x4fc5)==p2held,'inactive timer lost on new board')
   if level>0 then check(rw(0x4fc3)<=1,'completed player timer not reset')end
   if level==18 then finish();return end
   word(0x4fc3,({0,1020,1078,4496,4500,6000})[level%6+1]);complete=frame
   -- A real first-board clear includes pellet points. Force its clearing
   -- award across10000 so the extra-life sound collision cannot be missed.
   if level==0 then mem:write_u8(0x4e80,0);mem:write_u8(0x4e81,0x75);mem:write_u8(0x4e82,0)end
   awarded=false;cue_writes=0;effects={};visible_frames=0;readout={}
   dot_starts=0;death_starts=0;life_jingles=0
  elseif state==3 and frame-complete>=5 then
   mem:write_u8(0x4e0e,hybrid.totals[hybrid.layout(level)])
  elseif awarded and frame==flash_at+3 then
   local expected=math.max(0,7500-100*math.floor(clear_ticks/60))
   check(expected%100==0,'bonus must end in00')
   check(score()==(before_score+expected)%1000000,'main-loop score award')
   if level==0 then check(mem:read_u8(0x4e14)==before_lives+1,'bonus-earned life was lost')end
   check(cue_writes==1 and mem:read_u8(0x4fc7)==0,'single cue/award ownership')
   if level==0 or level==9 then screen:snapshot('board-'..(level+1)..'-clearing.png')end
  elseif awarded and frame==flash_at+200 then
   local positive=7500-100*math.floor(clear_ticks/60)>0
   local earned=mem:read_u8(0x4e14)>before_lives
   if earned then
    check(life_jingles==1 and dot_starts==0 and death_starts==0,'extra-life jingle must take priority over clearing sounds')
   else
    check(positive and dot_starts==3 and death_starts==0 or not positive and dot_starts==0 and death_starts==1,'expected THREE dot sweeps or original death cue did not run')
    check(life_jingles==0,'unexpected extra-life jingle')
   end
   check(mem:read_u8(0x4fcd)==0,'sound ownership did not expire before next board')
   check(cue_writes==1,'cue retriggered during flashes')
   records[#records+1]=string.format('{"board":%d,"ticks":%d,"award":%d,"score":%d,"cue_writes":%d,"dot_sweeps":%d,"death_cues":%d,"extra_life_jingles":%d}',level+1,clear_ticks,score()-before_score,score(),cue_writes,dot_starts,death_starts,life_jingles)
   count=count+1
  end
  if complete>0 and level==count and state~=3 then complete=0 end
 end
 if frame%2000==0 then print('clearing progress',frame,phase,level,state,player,complete,count,mem:read_u8(0x4e0e))end
 if #failures>=30 or frame>25000 then check(false,'timeout');finish()end
end,'frame')
