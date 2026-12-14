-- Real IRQ/main-loop and input tests. Seeds set board, final life and credits;
-- no CPU patch or test code participates in the delivered game.
local root=debug.getinfo(1,'S').source:sub(2):gsub('\\','/'):match('^(.*)/tests/[^/]+$')
local hybrid=dofile(root..'/tests/hybrid-maze-support.lua')
local reference_power=tonumber(os.getenv('MSPAC_EYES_POWER_POINTER')or'')
if reference_power then hybrid.power_pointer=function()return reference_power end end
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local screen=manager.machine.screens[':screen']
local baseline=os.getenv('MSPAC_CONTINUE_BASELINE')=='1'
local wide=mem:read_u8(0x2aa9)==4
local action=os.getenv('MSPAC_CONTINUE_ACTION')or'resume'
local player=tonumber(os.getenv('MSPAC_CONTINUE_PLAYER')or'0')
local level=tonumber(os.getenv('MSPAC_CONTINUE_LEVEL')or'0')
local credits=tonumber(os.getenv('MSPAC_CONTINUE_CREDITS')or'1')
local two=player==1 or (action=='other-player'or action=='both-players')
local coin=manager.machine.ioport.ports[':IN0'].fields['Coin 1']
local start1=manager.machine.ioport.ports[':IN1'].fields['1 Player Start']
local start2=manager.machine.ioport.ports[':IN1'].fields['2 Players Start']
local matching=player==0 and start1 or start2
local wrong=player==0 and start2 or start1
local service=manager.machine.ioport.ports[':IN1'].fields['Service Mode']
local frame,phase,offer,seeded,resume,finish_frame=0,'boot',0,0,0,0
local failures,taps,counts,dots={},{},{},{}
local score,other,clock='','',0
local last_count,timeout_frame,coin_frame,coin_resets=0,0,0,0
local irq_start,max_irq,min_sp=nil,0,0x4fc0
local irq_detail=""
local service_seen=false;local active_since=nil
local resumes,score_resets=0,0
local p1_retired,solo_ending=false,false
local max_continue_irq,irq_continue=0,false
local prompt_on,prompt_off,prompt_coin=0,0,0
local max_eyes_irq,irq_eyes=0,false
local eyes=nil
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=s..' at frame'..frame end end
local function bytes(a,n)local s={};for i=0,n-1 do s[#s+1]=string.char(mem:read_u8(a+i))end;return table.concat(s)end
local function finish()
 if wide and resumes>0 and action~='demo'and action~='nonlast'and action~='service'then
  check(prompt_on>0 and prompt_off>0,'credited start prompt never blinked')
 end
 if wide and(action=='no-credit'or action=='coin-reset'or action=='two-coins')then
  check(prompt_coin>0,'zero-credit coin prompt never appeared')
 end
 check(max_continue_irq<50688,'continue IRQ exceeded one video frame '..irq_detail)
 check(max_eyes_irq<50688,'energizer/eyes IRQ exceeded one video frame')
 check(min_sp>=0x4f60,'stack crossed native animation guard')
 local f=assert(io.open('continue-screen-result.json','w'))
 f:write(string.format('{"passed":%s,"action":%q,"player":%d,"level":%d,"offer_frame":%d,"timeout_frame":%d,"resume_frame":%d,"resumes":%d,"coin_resets":%d,"max_irq_cycles":%d,"max_continue_irq_cycles":%d,"min_sp":%d,"countdown":[%s],"failures":[',tostring(#failures==0),action,player,level,offer,timeout_frame,resume,resumes,coin_resets,max_irq,max_continue_irq,min_sp,table.concat(counts,',')))
 for i,s in ipairs(failures)do f:write((i>1 and','or'')..string.format('%q',s))end
 f:write('],"score_resets":'..score_resets..',"max_eyes_irq_cycles":'..max_eyes_irq..',"eyes":'..(eyes and eyes.json()or'null')..'}');f:close();manager.machine:exit();phase='done'
end
local function text(a,s)
 for i=1,#s do check(mem:read_u8(a-32*(i-1))==s:byte(i),'continue text '..s)end
end
local function seed_score(a,n,anchor)
 local s=string.format(wide and '%8d'or'%06d',n)
 for i=0,(wide and 3 or 2)do local d=n%100;mem:write_u8(a+i,(d//10)*16+d%10);n=n//100 end
 for i=1,(wide and 8 or 6)do local c=s:sub(i,i);mem:write_u8(anchor-i+1,c==' 'and 0x40 or tonumber(c))end
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==1 then
  taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,'continue_irq_bound',function(_,v)
   if phase=='boot'then return end
   local now=emu.time()*3072000
   if v==0 then irq_start=now;irq_continue=mem:read_u8(0x4e00)==3 and mem:read_u8(0x4e04)==5;irq_eyes=phase=='ghost-eyes'and mem:read_u8(0x4e04)==3 elseif v==1 and irq_start then local cycles=math.floor(now-irq_start+0.5);if irq_continue then max_continue_irq=math.max(max_continue_irq,cycles)end;if irq_eyes then max_eyes_irq=math.max(max_eyes_irq,cycles)end;if cycles>max_irq then max_irq=cycles;irq_detail=phase..":"..frame..":"..mem:read_u8(0x4e04)end;irq_start=nil end
  end)
  taps[#taps+1]=mem:install_write_tap(0x4f00,0x4fbf,'continue_stack_bound',function()
   local sp=cpu.state.SP.value;if phase~='boot'and sp>=0x4c00 and sp<=0x4fc0 then min_sp=math.min(min_sp,sp)end
  end)
 end
 if frame==760 or(two and frame==775)then coin:set_value(1)
 elseif frame==764 or(two and frame==779)then coin:set_value(0)
 elseif frame==800 then(two and start2 or start1):set_value(1)
 elseif frame==804 then start1:set_value(0);start2:set_value(0)end
 local mode,state=mem:read_u8(0x4e00),mem:read_u8(0x4e04)
 if p1_retired and mode==3 then
  check(mem:read_u8(0x4e09)==1,'retired player1 rejoined player2 solo run')
  check(mem:read_u8(0x4e42)==0,'retired player1 saved run became active again')
 end
 if phase=='boot'and mode==3 and state==3 then
  -- Redraw the selected native/hybrid/rotated board through native state09.
  mem:write_u8(0x4e13,level);mem:write_u8(0x4e09,player);mem:write_u8(0x4e04,9)
  phase='redraw';seeded=frame
 elseif phase=='redraw'and frame>seeded+10 and mode==3 and state==3 then
  if not active_since then active_since=frame end
  if frame-active_since<6 then return end
  dots={}
  for a=0x4040,0x43bf do
   local glyph=mem:read_u8(a)
   if glyph==0x10 or glyph==0x14 then dots[a]=glyph end
  end
  local removed=0
  for a,glyph in pairs(dots)do if glyph==0x10 and removed<7 then mem:write_u8(a,0x40);dots[a]=0x40;removed=removed+1 end end
  local power=mem:read_u16(hybrid.power_pointer(level));if hybrid.rotated(level)then power=0x8400-power end
  mem:write_u8(power,0x40);dots[power]=0x40
  mem:write_u8(0x4e0e,8)
  -- Nonzero scores expose the old bug; retain unequal opponent/high scores
  -- and both native extra-life flag states while clearing only three bytes.
  seed_score(0x4e80,123450,wide and 0x43fd or 0x43fc);mem:write_u8(wide and 0x4fda or 0x4e83,1)
  seed_score(0x4e84,234560,wide and 0x43ea or 0x43e9);mem:write_u8(wide and 0x4fdb or 0x4e87,0)
  seed_score(0x4e88,345670,wide and 0x43f3 or 0x43f2)
  score=bytes(0x4e80,12);other=bytes(0x4e38,46)
  clock=mem:read_u16(0x4fc3+2*player)
  mem:write_u8(0x4e6e,credits)
  if action=='freeplay'then mem:write_u8(0x4e6b,0)end
  if action=='two-coins'then mem:write_u8(0x4e6b,2);mem:write_u8(0x4e6c,0)end
  if action=='eyes-control'then
   eyes=dofile(root..'/tests/returning-eyes-support.lua').new(mem,hybrid,level,tonumber(os.getenv('MSPAC_EYES_GHOST')or'0'),check,screen)
   eyes.begin(frame);phase='ghost-eyes';return
  end
  mem:write_u8(0x4e14,action=='nonlast'and 2 or action=='real-death'and 1 or 0);mem:write_u8(0x4e15,action=='nonlast'and 1 or 0)
  if action=='held-start'then matching:set_value(1)end
  if action=='demo'then mem:write_u8(0x4e00,1)end
  if action=='real-death'then mem:write_u8(0x4da5,1);mem:write_u16(0x4dc5,0)else mem:write_u8(0x4e04,4)end;seeded=frame;phase='death'
 elseif phase=='death'then
  if baseline then
   if frame>seeded+15 then finish()end
  elseif action=='nonlast'or action=='demo'then
   check(mem:read_u8(0x4fcf)==0,'continue offered outside last-life gameplay')
   if frame>seeded+12 then check(offer==0,'unexpected offer');finish()end
  elseif mode==3 and state==5 and mem:read_u8(0x4fcf)==10 then
   if action=='real-death'then check(frame-seeded>100,'native death animation skipped')end
   offer=frame;phase='offer';last_count=10;counts[#counts+1]=10
   check(bytes(0x4e80,12)==score,'scores changed on offer')
   screen:snapshot('continue-10.png')
  end
 elseif phase=='offer'then
  local elapsed=frame-offer;local n=mem:read_u8(0x4fcf)
  if mode==3 and state==5 then
   if wide then
    local role=tostring(mem:read_u8(0x4e09)+1)..'P@START'
    text(0x4399,'UP@AND@'..role)
    text(0x42bb,'NO');text(0x411b,'YES')
    -- The screen is rendered before this IRQ processes a coin/start, so
    -- permit one frame for a newly accepted credit to update its caption.
    if bytes(0x4159,1)==string.char(0x41)then
     text(0x4159,'ADD@COIN');prompt_coin=prompt_coin+1
    else
     text(0x4159,role)
     local color=mem:read_u8(0x4559)
     check(color==0 or color==15,'invalid blinking start palette')
     if color==0 then prompt_off=prompt_off+1 else prompt_on=prompt_on+1 end
    end
   else
    text(0x4294,'CONTINUE');check(mem:read_u8(0x4194)==0x26,'missing question mark')
    text(0x42b9,'INSERT@COIN');text(0x42bb,'PRESS@START')
   end
   check(bytes(0x4e80,12)==score,'scores changed while waiting')
   check(bytes(0x4e38,46)==other,'opponent changed while waiting')
   check(mem:read_u16(0x4fc3+2*player)==clock,'stage stopwatch advanced while waiting')
   if n~=last_count then
    counts[#counts+1]=n
    if n==10 and last_count<10 then coin_resets=coin_resets+1;coin_frame=frame end
    last_count=n
   end
   if action=='resume'or action=='returning-eyes'or action=='real-death'or action=='freeplay'or action=='repeat'or(action=='both-players'and player==1 and not solo_ending)then
    if elapsed==90 then matching:set_value(1)elseif elapsed==94 then matching:set_value(0)end
   elseif action=='wrong-start'or action=='both-players'then
    if elapsed==60 then wrong:set_value(1)elseif elapsed==64 then wrong:set_value(0)end
    if elapsed==90 then check(mem:read_u8(0x4e6e)==credits,'wrong start spent credit')end
    if action=='wrong-start'then
     if elapsed==150 then matching:set_value(1)elseif elapsed==154 then matching:set_value(0)end
    end
   elseif action=='coin-reset'or action=='two-coins'then
    if elapsed==210 then coin:set_value(1)elseif elapsed==280 then coin:set_value(0)end
    if elapsed==290 then check(coin_resets==1,'held coin repeatedly reset countdown')end
    if action=='two-coins'then
     if elapsed==330 then coin:set_value(1)elseif elapsed==334 then coin:set_value(0)end
     if elapsed==400 then matching:set_value(1)elseif elapsed==404 then matching:set_value(0)end
    elseif elapsed==400 then matching:set_value(1)elseif elapsed==404 then matching:set_value(0)end
   elseif action=='service'and elapsed==100 then service:set_value(1);phase='service';seeded=frame
   elseif action=='no-credit'then
    if elapsed==90 then matching:set_value(1)elseif elapsed==94 then matching:set_value(0)end
   end
   if elapsed==305 then screen:snapshot('continue-later.png')end
  else
   matching:set_value(0);wrong:set_value(0);coin:set_value(0)
   if n==0 and state==6 then
    check(bytes(0x4e80,12)==score,'timeout reset a score')
    timeout_frame=frame;check(frame-offer==600,'countdown did not last600 video ticks');phase='timeout'
   elseif n==0 and state==9 then
    resume=frame;resumes=resumes+1;phase='resume'
    local offset=4*player
    score=score:sub(1,offset)..string.rep(string.char(0),wide and 4 or 3)..score:sub(offset+(wide and 5 or 4))
    check(bytes(0x4e80,12)==score,'continue must zero only the accepting score and preserve flags/opponent/high score')
    local anchor=player==0 and 0x43fc or 0x43e9
    if wide then anchor=anchor+1 end
    check(bytes(anchor-(wide and 7 or 5),wide and 8 or 6)==(wide and string.char(0)..string.rep(string.char(0x40),7)or string.char(0,0,0x40,0x40,0x40,0x40)),'continued score header did not redraw zero')
    if wide then check(mem:read_u8(anchor-8)==0x40,'score must leave its former rightmost cell blank')end
    if wide then check(mem:read_u8(0x4fda)==1 and mem:read_u8(0x4fdb)==0,'continue changed per-player extra-life flags')end
    score_resets=score_resets+1
    check(bytes(0x4e38,46)==other,'opponent changed on continue')
    check(mem:read_u8(0x4e14)==mem:read_u8(0x4e6f),'configured lives not restored')
    local expected=(action=='freeplay'and credits)or(action=='coin-reset'or action=='two-coins')and 0 or credits==0x10 and 9 or credits-1
    check(mem:read_u8(0x4e6e)==expected,'continue did not spend exactly one BCD credit')
   else check(false,'unexpected offer exit');finish()end
  end
 elseif phase=='resume'then
  -- Native CREDIT's ones digit is in the eight-pixel gap just left of lives,
  -- outside the meter redraw. Check READY as well as the first active frame.
  if mem:read_u8(0x4006)==string.byte('S')then
   check(mem:read_u8(0x4033)==0x40,'credit digit remains beside lives after continue')
   check(mem:read_u8(0x402a)==0x40,'credit text remains beside bonus after continue')
  end
  if mode==3 and state==3 then
   check(bytes(0x4e80,12)==score,'score reset did not survive saved-maze/READY redraw')
   check(mem:read_u8(0x4e13)==level and mem:read_u8(0x4e09)==player,'stage/player changed on continue')
   for a,glyph in pairs(dots)do check(mem:read_u8(a)==glyph,'maze progress changed at'..string.format('%04x',a))end
   check(mem:read_u8(0x4006)==string.byte('S'),'stage HUD not restored')
   screen:snapshot('continued-maze.png')
   if action=='repeat'and resumes==1 then
    credits=mem:read_u8(0x4e6e);phase='redraw';seeded=frame;active_since=nil
   elseif action=='returning-eyes'then
    eyes=dofile(root..'/tests/returning-eyes-support.lua').new(mem,hybrid,level,tonumber(os.getenv('MSPAC_EYES_GHOST')or'0'),check,screen)
    eyes.begin(frame);phase='ghost-eyes'
   elseif action=='both-players'then
    -- P1 already retired; P2's one-credit continue works alone. On their
    -- next final-life loss, expire the offer and require final game over.
    solo_ending=true;credits=mem:read_u8(0x4e6e)
    check(credits==0,'player2 solo continue must spend the single credit')
    phase='redraw';seeded=frame;active_since=nil
   else finish()end
  end
 elseif phase=='ghost-eyes'then
  if eyes.tick(frame)then finish()end
 elseif phase=='timeout'then
  -- A qualifying declined run now enters initials before the native handoff.
  -- Use real matching Start edges; accepted-continue assertions stay above.
  if mem:read_u8(0x4fd2)==1 then
   matching:set_value((frame-timeout_frame)%12<4 and 1 or 0)
  else matching:set_value(0)end
  if action=='timeout'and mode==3 and state==3 and mem:read_u8(0x4e09)~=player then
   check(mem:read_u8(0x4e6e)==credits,'timeout consumed opponent credit');finish()
  elseif solo_ending then
   if mode==1 or mode==2 then
    check(mem:read_u8(0x4e6e)==credits,'solo timeout consumed credits');finish()
   end
  elseif action=='other-player'or action=='both-players'then
   if mode==3 and mem:read_u8(0x4006)==string.byte('S')then
    check(mem:read_u8(0x4033)==0x40,'credit digit remains on opponent handoff')
   end
   if mode==3 and state==3 and mem:read_u8(0x4e09)~=player then
    check(mem:read_u8(0x4e6e)==credits,'player1 timeout consumed the credit needed by player2')
    if action=='both-players'then
     check(credits==1,'two-player handoff must use exactly one available credit')
     p1_retired=true
     player=1;matching=start2;wrong=start1;phase='redraw';seeded=frame;active_since=nil
    else finish()end
   end
  elseif mode==1 or mode==2 then
   check(mem:read_u8(0x4e6e)==credits,'timeout consumed credits');finish()
  end
 elseif phase=='service'then
  local elapsed=frame-seeded
  if elapsed>100 and mode==0 then service_seen=true end
  if elapsed==500 then service:set_value(0)end
  if elapsed==600 then service:set_value(1)elseif elapsed==604 then service:set_value(0)end
  if elapsed>1200 and mode~=0 then check(service_seen,'service mode not reached');check(mem:read_u8(0x4fcf)==0,'continue state survived service exit');finish()end
 end
 if frame>6000 and phase~='done'then check(false,'scenario timeout phase '..phase..' mode '..mode..' state '..state..' player '..mem:read_u8(0x4e09)..' HSS '..mem:read_u8(0x4fd2)..' lives '..mem:read_u8(0x4e14)..' other '..mem:read_u8(0x4e42));finish()end
end,'frame')
