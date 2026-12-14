-- Exact shipped ROMs. Optional test fixture models the documented added SRAM;
-- it is not a ROM patch and is never required for session-only operation.
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local screen=manager.machine.screens[':screen']
local action=os.getenv('MSPAC_HSS_ACTION')or'decline'
local player=tonumber(os.getenv('MSPAC_HSS_PLAYER')or'0')
local level=tonumber(os.getenv('MSPAC_HSS_LEVEL')or'0')
local score=tonumber(os.getenv('MSPAC_HSS_SCORE')or'123450')
local preserved_high=score==320 and 320 or 900000
local model=os.getenv('MSPAC_HSS_MODEL')=='1'
local expect_entry=os.getenv('MSPAC_HSS_QUALIFY')~='0'
local continuing=action:sub(1,9)=='continue-'
local save_count,qualifies=0,false
local holding=action=='hold'or action=='hold-cocktail'
local coining=action:sub(1,5)=='coins'
local hold_address=nil
local expected_credit=action=='cancel-no-credit'and 0 or action=='cancel-freeplay'and 0xff or 1
if action=='continue-repeat'then expected_credit=2 end
if coining then expected_credit=action=='coins-bcd'and 9 or 0 end
local two=action=='two-player'or player==1
local coin=manager.machine.ioport.ports[':IN0'].fields['Coin 1']
local in1=manager.machine.ioport.ports[':IN1'].fields
local cocktail=action:find('cocktail',1,true)~=nil
if cocktail then in1['Cabinet'].user_value=0 end
local start1,start2=in1['1 Player Start'],in1['2 Players Start']
local service=in1['Service Mode']
local matching=player==0 and start1 or start2
local wrong=player==0 and start2 or start1
local joy=cocktail and in1 or manager.machine.ioport.ports[':IN0'].fields
local up,down=joy[cocktail and'P2 Up'or'P1 Up'],joy[cocktail and'P2 Down'or'P1 Down']
assert(up and down,'MAME P1 joystick fields missing')
local frame,phase,mark,offer,entry,round=0,'boot',0,0,0,1
local failures,taps,nv={}, {},{}
local writes,max_irq,min_sp=0,0,0x4fc0
local irq_start,irq_owned=nil,false
local before,after,boot_table,retired=nil,nil,nil,false
local service_seen=false
local nvfile=assert(os.getenv('MSPAC_HSS_NVRAM'))
do
 local f=assert(io.open(nvfile,'rb'));local s=f:read('*a');f:close()
 assert(#s==39);for i=1,39 do nv[i]=s:byte(i)end
end
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=s..' frame '..frame..' phase '..phase end end
local function bytes(a,n)local t={};for i=0,n-1 do t[#t+1]=string.char(mem:read_u8(a+i))end;return table.concat(t)end
local function hex(s)return(s:gsub('.',function(c)return string.format('%02x',c:byte())end))end
local function bcd(a)local n=0;for i=3,0,-1 do local v=mem:read_u8(a+i);n=n*100+(v>>4)*10+(v&15)end;return n end
local function seed(a,n)
 for i=0,3 do local v=n%100;n=n//100;mem:write_u8(a+i,(v//10)*16+v%10)end
end
local function check_table()
 if mem:read_u8(0x4fd2)==1 then
  for _,line in ipairs({{0x435d,'UP:DOWN'..string.char(0x8f)..'@CHANGE@LETTER'},
                        {0x431f,'1P:2P'..string.char(0x8f)..'@ENTER@LETTER'}})do
   for i=1,#line[2]do check(mem:read_u8(line[1]-32*(i-1))==line[2]:byte(i),'two-line initials instructions')end
  end
  check(mem:read_u8(0x411e)==0x40 and mem:read_u8(0x40fe)==0x40,'old inline countdown must be blank')
 end
 for row=0,4 do
  local expected=string.format('%8d',bcd(0x4c44+7*row))
  check(mem:read_u8(0x42ca+4*row)==row+1,'rank/centered left column')
  for i=1,8 do
   local c=expected:sub(i,i)
   check(mem:read_u8(0x428a+4*row-32*(i-1))==(c==' 'and 0x40 or tonumber(c)),'zero-suppressed eight-digit score field')
  end
 end
end
local function finish()
 check(min_sp>=0x4f60,'HSS stack crossed native scene guard')
 check(max_irq<50688,'HSS IRQ exceeded one video frame: '..max_irq)
 local f=assert(io.open('high-scores-result.json','w'))
 f:write(string.format('{"passed":%s,"action":%q,"player":%d,"frames":%d,"writes":%d,"max_irq_cycles":%d,"min_sp":%d,"boot_table":%q,"table":%q,"failures":[',tostring(#failures==0),action,player,frame,writes,max_irq,min_sp,hex(boot_table or''),hex(bytes(0x4c44,35))))
 for i,s in ipairs(failures)do f:write((i>1 and','or'')..string.format('%q',s))end
 f:write(']}');f:close()
 f=assert(io.open('nvram-output.bin','wb'));for i=1,39 do f:write(string.char(nv[i]))end;f:close()
 screen:snapshot('result.png');phase='done';manager.machine:exit()
end
local function death()
 qualifies=score>bcd(0x4c60)
 seed(0x4e80+4*player,score)
 seed(0x4e88,preserved_high)
 if round==1 then mem:write_u8(0x4e6e,expected_credit)end
 if action=='coins-ratio'then mem:write_u8(0x4e6b,2);mem:write_u8(0x4e6c,0)end
 if action=='cancel-freeplay'then mem:write_u8(0x4e6b,0)end
 mem:write_u8(0x4e14,0);mem:write_u8(0x4e15,0)
 mem:write_u8(0x4e04,4)
 before=bytes(0x4e80,12);phase='offer';offer=0
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==1 then
  if model then
   taps[#taps+1]=mem:install_read_tap(0x4b00,0x4b26,'dallas_adapter_read',function(a)return nv[a-0x4b00+1]end)
  end
  taps[#taps+1]=mem:install_write_tap(0x4b00,0x4b26,'dallas_adapter_write',function(a,v)
   writes=writes+1;if model then nv[a-0x4b00+1]=v end
  end)
  taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,'hss_irq_bound',function(_,v)
   local now=emu.time()*3072000
   if v==0 then irq_start=now;irq_owned=mem:read_u8(0x4fd2)==1 or mem:read_u8(0x4f01)==0xfe or (mem:read_u8(0x4e00)==3 and (mem:read_u8(0x4e04)==6 or mem:read_u8(0x4e04)==5))
   elseif v==1 and irq_start then if irq_owned then max_irq=math.max(max_irq,math.floor(now-irq_start+0.5))end;irq_start=nil end
  end)
  taps[#taps+1]=mem:install_write_tap(0x4c44,0x4c66,'hss_table_writers',function(a,v)
   if frame>350 and frame<701 then check(false,'native startup/attract wrote high-score RAM')end
  end)
  taps[#taps+1]=mem:install_write_tap(0x4f00,0x4fbf,'hss_stack',function()
   local sp=cpu.state.SP.value;if mem:read_u8(0x4fd2)==1 and sp>=0x4c00 and sp<=0x4fc0 then min_sp=math.min(min_sp,sp)end
  end)
 end
 local mode,state,p=mem:read_u8(0x4e00),mem:read_u8(0x4e04),mem:read_u8(0x4e09)
 if frame==700 then
  boot_table=bytes(0x4c44,35)
  check(writes==0,'boot overwrote persistent SRAM')
  local high=bcd(0x4e88)
  local text=string.format('%8d',high)
  for i=1,8 do check(mem:read_u8(0x43f4-i)==(text:sub(i,i)==' 'and 0x40 or tonumber(text:sub(i,i))),'saved high-score header not rendered')end
  if action=='boot'then finish();return end
 end
 if action=='service'then
  if frame==760 or frame==1200 then service:set_value(1)
  elseif frame==764 or frame==1204 then service:set_value(0)end
  if frame>800 and frame<1100 and mode==0 then service_seen=true end
  if frame>1900 and mode==1 then
   check(service_seen,'service screen not reached')
   check(bytes(0x4c44,35)==boot_table,'service reboot lost table')
   check(writes==0,'service reboot wrote saved SRAM');finish()
  end
  if frame>4000 then check(false,'service reboot did not finish');finish()end
  return
 end
 if action=='attract'then
  if mem:read_u8(0x4f01)==0xfe and mode==1 then
   if mark==0 then mark=frame end
   if frame==mark+5 then check_table();screen:snapshot('table.png')end
   if frame==mark+60 then
    screen:snapshot('table-steady.png')
    local f=assert(io.open('table-memory.json','w'));f:write('{"rows":[')
    for row=0,4 do
     if row>0 then f:write(',')end;f:write('[')
     for col=0,11 do
      local a=0x42aa+row*4-col*32
      f:write((col>0 and','or'')..string.format('[%d,%d]',mem:read_u8(a),mem:read_u8(a+0x400)))
     end
     f:write(']')
    end
    f:write('],"actors":'..string.format('%q',hex(bytes(0x4d00,10)))..',"scene":'..mem:read_u8(0x4f00)..'}');f:close()
   end
  elseif mark>0 then
   check(frame-mark==600,'attract table did not last ten seconds: '..(frame-mark))
   check(writes==0,'attract changed persistent SRAM');finish()
  end
 elseif frame==760 or(two and frame==775)then coin:set_value(1)
 elseif frame==764 or(two and frame==779)then coin:set_value(0)
 elseif frame==800 then(two and start2 or start1):set_value(1)
 elseif frame==804 then start1:set_value(0);start2:set_value(0)
 end
 if action=='attract'then
  if frame>11000 then check(false,'attract table never completed');finish()end
  return
 end
 if retired and mode==3 then check(p==1 and mem:read_u8(0x4e42)==0,'retired P1 rejoined')end
 if phase=='boot'and mode==3 and state==3 then
  mem:write_u8(0x4e09,player);mem:write_u8(0x4e13,level);mem:write_u8(0x4e04,9)
  if action~='two-player'then mem:write_u8(0x4e42,0)end
  phase='redraw';mark=frame
 elseif phase=='redraw'and frame>mark+10 and mode==3 and state==3 then
  if action=='win'then
   seed(0x4e80+4*player,score);mem:write_u8(0x4e0e,244);phase='win'
  else death()end
 elseif phase=='offer'then
  if mode==3 and state==5 and mem:read_u8(0x4fcf)==10 and offer==0 then offer=frame end
  if offer>0 then
   if action:sub(1,6)=='cancel'then
    local t=frame-offer
    if t==20 then up:set_value(1)end
    if t==24 then wrong:set_value(1)elseif t==28 then wrong:set_value(0)end
    if t==30 then check(state==5 and mem:read_u8(0x4e6e)==expected_credit,'wrong Start cancelled/spent credit')end
    if t==40 then matching:set_value(1)end
    if mem:read_u8(0x4fd2)==1 then
     check(t==42,'Up+matching Start did not cancel promptly')
     check(mem:read_u8(0x4e6e)==expected_credit,'cancel spent credit')
     check(bytes(0x4e80,12)==before,'cancel reset scores')
     up:set_value(0);matching:set_value(0);wrong:set_value(0)
     entry=frame;phase='entry'
    end
   elseif action=='accept'or(continuing and (round==1 or(action=='continue-repeat'and round==2)))or(action=='two-player'and round==2)then
    if frame==offer+60 then matching:set_value(1)elseif frame==offer+64 then matching:set_value(0)end
    check(mem:read_u8(0x4fd2)==0,'accepted continue entered initials')
    if state==9 then
     check(bcd(0x4e80+4*player)==0,'accepted continue score not zero')
     check(bcd(0x4e88)==preserved_high,'accepted continue reset high score')
     expected_credit=expected_credit-1
     check(mem:read_u8(0x4e6e)==expected_credit,'continue did not cost one credit')
     if qualifies then save_count=save_count+1 end
     check(writes==39*save_count,'accepted continue must save exactly once iff qualifying')
     phase='resumed';mark=frame
    end
   elseif mem:read_u8(0x4fd2)==1 then
    check(expect_entry,'unexpected qualifying score')
    check(frame-offer==601,'initials before or late after full continue countdown')
    check(bytes(0x4e80,12)==before,'declined continue changed player/high scores')
    entry=frame;phase='entry';screen:snapshot('entry.png')
   elseif mode~=3 then
    check(not expect_entry,'qualifying score did not enter initials');finish()
   end
  end
 elseif phase=='win'then
  check(state~=5,'board54 winner offered continue')
  if mem:read_u8(0x4fd2)==1 then
   check(bcd(0x4e80+4*player)==score+107500,'winner score missed clearing7500 plus100000 award')
   score=score+107500;entry=frame;phase='entry';screen:snapshot('win-entry.png')
  end
 elseif phase=='entry'then
  local t=frame-entry
  if t==5 then check_table();screen:snapshot('entry.png')end
  if t>1 and mem:read_u8(0x4fd2)==1 then
   local left=mem:read_u16(0x4fd6)
   check(left==3600-t,'editing reset or skipped the absolute initials deadline')
   local seconds=math.ceil(left/60)
   check(mem:read_u8(0x4207)==seconds//10 and mem:read_u8(0x41e7)==seconds%10,'countdown centered below heading')
   check(mem:read_u8(0x4607)==15 and mem:read_u8(0x45e7)==15,'countdown uses visible white palette')
  end
  if mem:read_u8(0x4fd2)==1 then check(mem:read_u8(0x4e09)==player,'other player started before initials finished')end
  if action=='hold-timeout'then
   if t==10 then up:set_value(1)end
   if t==3599 then check(mem:read_u8(mem:read_u16(0x4fd4))==0x43,'continuous hold lost letter sequence before deadline')end
  elseif coining then
   if t==10 then up:set_value(1)elseif t==14 then up:set_value(0)end
   if t==20 or t==140 then coin:set_value(1)elseif t==80 or t==144 then coin:set_value(0)end
   if t==100 or t==180 then
    local expected=action=='coins-ratio'and(t==100 and 0 or 1)or action=='coins-bcd'and(t==100 and 0x10 or 0x11)or(t==100 and 1 or 2)
    check(mem:read_u8(0x4e6e)==expected,'coin credit conversion or held coin counted repeatedly')
    check(mem:read_u8(0x4033)==0x30+(expected&15),'initials credit ones display stale; RAM credit='..mem:read_u8(0x4e6e))
    if expected>=0x10 then check(mem:read_u8(0x4034)==0x30+(expected>>4),'initials credit tens display stale')end
    expected_credit=expected
    check(mem:read_u8(0x4fd3)==3 and mem:read_u8(mem:read_u16(0x4fd4))==0x42,'coin interrupted initials')
   end
   if t==220 or t==240 or t==260 then matching:set_value(1)elseif t==224 or t==244 or t==264 then matching:set_value(0)end
  elseif holding then
   if action=='hold-cocktail'then
    local other_up=manager.machine.ioport.ports[':IN0'].fields['P1 Up']
    if t==2 then other_up:set_value(1)elseif t==6 then other_up:set_value(0)end
    if t==8 then check(mem:read_u8(mem:read_u16(0x4fd4))==0x41,'wrong cocktail joystick changed initials')end
   end
   if not hold_address then hold_address=mem:read_u16(0x4fd4)end
   -- Real held inputs: initial pause, repeats, release, immediate reversal,
   -- alphabet wrap, a single tap, and held Start accepting only one letter.
   if t==10 or t==230 then up:set_value(1)
   elseif t==70 or t==210 or t==410 then up:set_value(0)
   elseif t==90 or t==510 then down:set_value(1)
   elseif t==150 then down:set_value(0);up:set_value(1)
   elseif t==570 then down:set_value(0)
   elseif t==430 then down:set_value(1)elseif t==434 then down:set_value(0)
   elseif t==640 then up:set_value(1)elseif t==644 then up:set_value(0)
   elseif t==450 or t==590 or t==660 then matching:set_value(1)
   elseif t==490 or t==620 or t==664 then matching:set_value(0)end
   local first={[12]='B',[34]='B',[36]='C',[42]='D',[72]='H',[88]='H',
                [92]='G',[114]='G',[116]='F',[148]='A',[152]='B',[174]='B',
                [176]='C',[212]='H',[232]='I',[254]='I',[256]='J',[412]='H',
                [432]='G',[448]='G',[492]='G'}
   if first[t]then check(mem:read_u8(hold_address)==first[t]:byte(),'held direction delay/repeat/release/wrap at tick '..t)end
   if t==492 then check(mem:read_u8(0x4fd3)==2,'held Start accepted multiple letters')end
   local second={[512]=0x5b,[534]=0x5b,[536]=0x40,[542]=0x5a,[572]=0x56}
   if second[t]then check(mem:read_u8(hold_address+1)==second[t],'held Down blank/back/wrap at tick '..t)end
   if t==622 then check(mem:read_u8(0x4fd3)==1,'second held Start accepted multiple letters')end
   if t==646 then check(bytes(hold_address,3)=='GVB','held-input final initials')end
  elseif action=='edit'or action=='edit-cocktail'or action=='timeout-back'then
   local presses={[10]=up,[20]=matching,[30]=down}
   if action~='timeout-back'then
    for n,f in pairs({[50]=matching,[60]=up,[70]=matching,[80]=matching,[90]=down,[110]=matching,[120]=up,[130]=down,[140]=matching,[150]=up,[160]=up,[170]=up,[180]=matching})do presses[n]=f end
   end
   for n,f in pairs(presses)do if t==n then f:set_value(1)elseif t==n+4 then f:set_value(0)end end
   if t==35 then check(mem:read_u8(mem:read_u16(0x4fd4))==0x5b,'one Down from A must select back')end
   if t==49 then
    check(mem:read_u8(0x4fd3)==2 and mem:read_u8(mem:read_u16(0x4fd4))==0x5b,'second-letter back option missing')
    local pointer=mem:read_u16(0x4fd4);local row=(pointer-0x4c48)//7
    check(mem:read_u8(0x42ca+4*row-12*32)==0x85,'back selector must display an inline left arrow')
    for i=1,4 do check(mem:read_u8(0x423c-(i-1)*32)==0x40,'separate BACK caption must stay absent')end
    screen:snapshot('back-arrow.png')
   end
   if action~='timeout-back'then
    if t==55 then
     check(mem:read_u8(0x4fd3)==3 and mem:read_u8(mem:read_u16(0x4fd4))==0x42,'second-letter back did not preserve first initial')
     for i=1,4 do check(mem:read_u8(0x423c-(i-1)*32)==0x40,'BACK caption must clear after returning')end
    end
    if t==105 then check(mem:read_u8(0x4fd3)==1 and mem:read_u8(mem:read_u16(0x4fd4))==0x5b,'third-letter back option missing')end
    if t==115 then check(mem:read_u8(0x4fd3)==2 and mem:read_u8(mem:read_u16(0x4fd4))==0x40,'third-letter back did not return to second initial')end
    if t==125 or t==155 then check(mem:read_u8(mem:read_u16(0x4fd4))==0x5b,'Up from blank must select back')end
    if t==135 then check(mem:read_u8(mem:read_u16(0x4fd4))==0x40,'Down from back must select blank')end
    if t==165 then check(mem:read_u8(mem:read_u16(0x4fd4))==0x41,'Up from back must select A')end
   end
  elseif action=='order'then
   local presses={[10]=start1,[20]=down,[30]=down,[40]=down,[50]=up,[60]=up,[70]=up,[80]=start2,[90]=down,[100]=down,[110]=down,[120]=up,[130]=up,[140]=up,[150]=up,[160]=matching}
   for n,f in pairs(presses)do if t==n then f:set_value(1)elseif t==n+4 then f:set_value(0)end end
   local expected={[25]=0x5b,[35]=0x40,[45]=0x5a,[55]=0x40,[65]=0x5b,[75]=0x41,[95]=0x5b,[105]=0x40,[115]=0x5a,[125]=0x40,[135]=0x5b,[145]=0x41,[155]=0x42}
   if expected[t]then check(mem:read_u8(mem:read_u16(0x4fd4))==expected[t],'blank/back/A..Z boundary at tick '..t)end
  elseif action=='blank-first'then
   for n,f in pairs({[10]=down,[20]=down,[30]=up,[40]=matching,[50]=up,[60]=matching,[70]=down,[80]=down,[90]=matching})do
    if t==n then f:set_value(1)elseif t==n+4 then f:set_value(0)end
   end
   if t==25 then check(mem:read_u8(0x4fd3)==3 and mem:read_u8(mem:read_u16(0x4fd4))==0x5a,'first letter must wrap blank to Z, without back')end
  elseif action=='timeout-edit'then
   if t==3590 then up:set_value(1)elseif t==3594 then up:set_value(0)end
  elseif action~='idle'then
   if t==10 then up:set_value(1)elseif t==14 then up:set_value(0)end
   local confirm=action=='start1'and start1 or action=='start2'and start2 or matching
   if t==20 or t==30 or t==70 then
    confirm:set_value(1);if action=='both-starts'then start1:set_value(1);start2:set_value(1)end
   elseif t==24 or t==34 or t==74 then start1:set_value(0);start2:set_value(0)end
   if t==40 or t==50 or t==60 then down:set_value(1)elseif t==44 or t==54 or t==64 then down:set_value(0)end
  end
  if mem:read_u8(0x4fd2)==0 then
   matching:set_value(0);wrong:set_value(0);up:set_value(0);down:set_value(0)
   if action=='idle'or action=='timeout-edit'or action=='timeout-back'or action=='hold-timeout'then check(t==3600,'initials idle timeout not60 seconds')end
   save_count=save_count+1
   check(writes==39*save_count,'one save must write exactly39 SRAM bytes')
   if action~='win'then check(bcd(0x4e88)==preserved_high,'initials changed native high score')end
   after=bytes(0x4c44,35);phase='handoff';mark=frame
  end
 elseif phase=='resumed'then
  if mode==3 and state==3 then
   matching:set_value(0)
   check(mem:read_u8(0x4033)==0x40,'credit digit survived continue')
   if action=='accept'then finish()
   elseif continuing then
    round=round+1
    score=action=='continue-higher'and 700000 or action=='continue-tie'and 600000 or action=='continue-repeat'and round==2 and 350000 or action=='continue-lower-nonqual'and 10000 or score==320 and 310 or 123450
    expect_entry=score>bcd(0x4c60);death()
   else
    round=3;score=179000;expect_entry=true;death()
   end
  end
 elseif phase=='handoff'then
  if action=='two-player'and round==1 and mode==3 and state==3 and p==1 then
   check(mem:read_u8(0x4e6e)==1,'P1 decline/initials consumed P2 credit')
   check(mem:read_u8(0x4e42)==0,'P1 not retired')
   retired=true;round=2;player=1;matching=start2;wrong=start1;score=234560;death()
  elseif mode~=3 then
   check(bytes(0x4c44,35)==after,'attract reset session table')
   if action~='win'then check(mem:read_u8(0x4e6e)==(round==3 and 0 or expected_credit),'decline/initials spent a credit')end
   finish()
  end
 end
 if frame>12000 and phase~='done'then check(false,'scenario timed out');finish()end
end,'frame')
