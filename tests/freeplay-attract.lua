-- Cold boot with the real Coinage DIP. Optional header regression seeds only
-- a retained high score and blanks its visible digits before the real start.
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local action=os.getenv('MSPAC_FREEPLAY_ACTION')or'idle'
local players=tonumber(os.getenv('MSPAC_FREEPLAY_PLAYERS')or'1')
local forced=os.getenv('MSPAC_FORCE_FREEPLAY')=='1'
local header_score=tonumber(os.getenv('MSPAC_TEST_HIGH_SCORE')or'0')
local header_checks=0
local free=forced or action~='paid'
local coin=manager.machine.ioport.ports[':IN0'].fields['Coin 1']
local in1=manager.machine.ioport.ports[':IN1']
local start=in1.fields[players==2 and '2 Players Start'or'1 Player Start']
local dips=manager.machine.ioport.ports[':DSW1'].fields
local coinage=tonumber(os.getenv('MSPAC_TEST_COINAGE')or(free and '0'or'1'))
local lives=tonumber(os.getenv('MSPAC_TEST_LIVES')or'8')
local bonus=tonumber(os.getenv('MSPAC_TEST_BONUS')or'0')
local difficulty=tonumber(os.getenv('MSPAC_TEST_DIFFICULTY')or'64')
dips['Coinage'].user_value=coinage
dips['Lives'].user_value=lives
dips['Bonus Life'].user_value=bonus
dips['Difficulty'].user_value=difficulty
local frame,pressed,active,ready,loops,previous=0,nil,nil,false,0,-1
local intro,help,demo=false,false,false
local failures,transitions={},{}
local credit_page,gate_reads,start_reads,illegal_reads=0,0,0,0
local taps={};local min_sp=0x4fc0
local high_score=nil
local function check(ok,s)if not ok and #failures<15 then failures[#failures+1]=s..' at frame '..frame end end
local function bytes(a,n)local s={};for i=0,n-1 do s[#s+1]=string.char(mem:read_u8(a+i))end;return table.concat(s)end
local function check_header()
 if header_score==0 then return end
 local expected=string.format('%8d',header_score)
 for i=1,8 do
  local c=expected:sub(i,i)
  check(mem:read_u8(0x43f4-i)==(c==' 'and 0x40 or tonumber(c)),'retained high-score digits missing after new-game start')
  check((mem:read_u8(0x47f4-i)&0x3f)==0x0f,'high-score digits have an invisible/wrong palette')
 end
 header_checks=header_checks+1
end
local function finish()
 check(intro,'introduction not seen')
 if action=='idle'then check(help and demo and loops>=2,'two complete attract loops not observed')
 else check(active~=nil and ready,'native READY/gameplay not reached')end
 if free then check(credit_page==0,'credit/start page executed')end
 if not free then check(credit_page>0,'paid credit-page control not exercised')end
 check(illegal_reads==0,'free-play helper accessed while decode disabled')
 check(min_sp>=0x4f60,'stack crossed native animation guard')
 local f=assert(io.open('freeplay-attract-result.json','w'))
 f:write(string.format('{"passed":%s,"action":%q,"players":%d,"frames":%d,"press_frame":%d,"active_frame":%d,"loops":%d,"intro":%s,"help":%s,"demo":%s,"credit_page":%d,"gate_reads":%d,"start_reads":%d,"illegal_reads":%d,"min_sp":%d,"transitions":[%s],"failures":[',tostring(#failures==0),action,players,frame,pressed or -1,active or -1,loops,tostring(intro),tostring(help),tostring(demo),credit_page,gate_reads,start_reads,illegal_reads,min_sp,table.concat(transitions,',')))
 for i,s in ipairs(failures)do f:write((i>1 and','or'')..string.format('%q',s))end
 f:write('],"retained_high_score":'..header_score..',"header_checks":'..header_checks..'}');f:close();manager.machine:exit()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==1 then
  -- Startup checksum scans every low-ROM byte too; count actual page use
  -- after boot, with the native credit mode active, not integrity-test reads.
  taps[#taps+1]=mem:install_read_tap(0x05f3,0x05f3,'credit_page',function()if frame>700 and mem:read_u8(0x4e00)==2 then credit_page=credit_page+1 end end)
  taps[#taps+1]=mem:install_read_tap(0xbacd,0xbacd,'freeplay_gate',function()gate_reads=gate_reads+1;min_sp=math.min(min_sp,cpu.state.SP.value)end)
  taps[#taps+1]=mem:install_read_tap(0xbc70,0xbc70,'freeplay_start',function()start_reads=start_reads+1 end)
  for _,span in ipairs({{0xbacd,0xbae1},{0xbc70,0xbc7f}})do
   taps[#taps+1]=mem:install_read_tap(span[1],span[2],'freeplay_bank_'..span[1],function()if mem:read_u8(0x3e5c)~=0x3a then illegal_reads=illegal_reads+1 end end)
  end
 end
 local mode=mem:read_u8(0x4e00);local stage=mem:read_u8(0x4e02)
 local state=mem:read_u8(0x4e04);local phase=mem:read_u8(0x4f01)
 local key=mode*256+stage
 if key~=previous then
  transitions[#transitions+1]=string.format('{"frame":%d,"mode":%d,"stage":%d}',frame,mode,stage)
  if mode==1 and stage==0 and previous>=256 and previous<512 then loops=loops+1 end
  previous=key
 end
 if frame>700 and mode==1 then
  intro=true
  if stage==16 and phase==0x80 then help=true end
  if stage==16 and state==3 and phase==0xff then demo=true end
 end
 if free and frame>700 and not pressed then
  check(mode==1,'idle free play left attract')
  check(mem:read_u8(0x4e6b)==0 and mem:read_u8(0x4e6e)==0xff,'real free-play DIP not applied')
  local expected_lives=({[0]=1,[4]=2,[8]=3,[12]=5})[lives]
  local expected_bonus=({[0]=0x10,[16]=0x15,[32]=0x20,[48]=0xff})[bonus]
  check(mem:read_u8(0x4e6f)==expected_lives,'Lives DIP changed')
  check(mem:read_u8(0x4e71)==expected_bonus,'Bonus Life DIP changed')
  check(mem:read_u16(0x4e73)==(difficulty==64 and 0x68 or 0x7d),'Difficulty DIP changed')
 end
 -- Coins in free play must not open the credit page. Paid cases use real coins.
 if frame==760 or (not free and players==2 and frame==775)then coin:set_value(1)end
 if frame==764 or (not free and players==2 and frame==779)then coin:set_value(0)end
 local trigger=(action=='intro'and frame>=900 and mode==1 and stage<16)
  or(action=='help'and help and phase==0x80 and mem:read_u16(0x4f04)==0)
  or(action=='demo'and demo)
  or(action=='paid'and frame==850)
 if not pressed and trigger then
  if header_score>0 then
   local n=header_score
   for i=0,3 do local v=n%100;n=n//100;mem:write_u8(0x4e88+i,(v//10)*16+v%10)end
   for i=0,7 do mem:write_u8(0x43f3-i,0x40)end
  end
  pressed=frame;high_score=bytes(0x4e88,4);start:set_value(1)
 end
 if pressed and frame==pressed+4 then start:set_value(0)end
 if pressed and mode==2 then
  if free then check(mem:read_u8(0x4e03)>=2,'free play entered waiting-for-start state')end
  if mem:read_u8(0x4e03)==3 and mem:read_u8(0x4252)==string.byte('R')then
   ready=true
   check(mem:read_u8(0x4e70)==players-1,'wrong player count')
   check(bytes(0x4e80,3)==string.rep('\0',3)and bytes(0x4e84,3)==string.rep('\0',3),'scores not reset')
   check(bytes(0x4e88,4)==high_score,'high score changed')
   check_header()
   check(mem:read_u8(0x4e13)==0,'new game did not start on board1')
   check(mem:read_u8(0x4e14)==mem:read_u8(0x4e6f),'configured lives not restored')
   check(mem:read_u8(0x4e6e)==(free and 0xff or 0),'credits incorrectly spent')
   check(mem:read_u8(0x4033)==0x40,'stale credit in gameplay HUD')
  end
 end
 if pressed and mode==3 and state==3 then
  active=frame;check(mem:read_u8(0x4e70)==players-1,'wrong active player count')
  check(bytes(0x4e88,4)==high_score,'high score changed before active gameplay');check_header()
  manager.machine.screens[':screen']:snapshot('first-active.png');finish();return
 end
 if action=='idle'and loops>=2 and demo then finish();return end
 if frame>=30000 or (pressed and frame>pressed+900)then check(false,'scenario timed out');finish()end
end,'frame')
