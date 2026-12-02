local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local requested=tonumber(os.getenv("MSPAC_RANDOM_BOARD") or "1")
local frame,first_warning,traps=0,-1,0;local records,events,failures,taps={},{},{},{}
local function word(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local deadline=nil;local round=1;local waiting=false;local left_active=false;local completing=false;local completed=false;local seen_events=0;local rounds,loads={},{}
local function finish()
 if (requested==1 and #events~=2) or (requested>1 and #events<6) then failures[#failures+1]="expected native two or recurring six actual timed reversals" end
 if first_warning~=(requested==1 and 240 or 120) then failures[#failures+1]="warning did not begin180 ticks before first reversal" end
 local escaped={};for _,s in ipairs(failures) do escaped[#escaped+1]=string.format("%q",s) end
 local f=assert(io.open("ghost-blink-gameplay-result.json","w"))
 f:write('{"passed":'..tostring(#failures==0)..',"first_warning_counter":'..first_warning..',"decoder_trap_reads":'..traps..',"completed_board":'..tostring(completed)..',"requested_board":'..requested..',"deadline":'..tostring(deadline or 0)..',"events":['..table.concat(events,",")..'],"life_rounds":['..table.concat(rounds,",")..'],"schedule_loads":['..table.concat(loads,",")..'],"frames":['..table.concat(records,",")..'],"failures":['..table.concat(escaped,",")..']}')
 f:close();manager.machine:exit()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if frame==850 then
  taps[#taps+1]=mem:install_write_tap(0x4dc1,0x4dc1,"real_reversal_index",function(offset,data,mask)
   if cpu.state.PC.value==0x0e62 and mem:read_u8(0x4e13)==requested-1 then events[#events+1]=tostring(word(0x4dc2)) end
  end)
  taps[#taps+1]=mem:install_read_tap(0x1600,0x1607,"blink_gameplay_gap",function()traps=traps+1 end)
 end
 if frame<850 or mem:read_u8(0x4e00)~=3 then return end
 -- Advance only by completing native boards, preserving the real difficulty
 -- pointer/task/READY loading path and intermission handoffs.
 if mem:read_u8(0x4e13)<requested-1 then
  if mem:read_u8(0x4e04)==3 then
   local n=mem:read_u8(0x4e13)
   local maze=hybrid.layout(n)
   mem:write_u8(0x4e0e,hybrid.totals[maze])
  end
  return
 end
 if completing then
  if mem:read_u8(0x4e13)==requested and mem:read_u8(0x4e04)==3 then
   if word(0x4d86)~=300 or word(0x4d88)~=1500 or word(0x4dc2)>=300 then failures[#failures+1]="next board did not restore initial native schedule" end
   completed=true;finish();return
  end
  if mem:read_u8(0x4e04)==3 then
   local n=mem:read_u8(0x4e13);local maze=hybrid.layout(n)
   mem:write_u8(0x4e0e,hybrid.totals[maze])
  end
  return
 end
 if waiting then
  if mem:read_u8(0x4e04)~=3 then left_active=true end
  if not left_active or mem:read_u8(0x4e04)~=3 then return end
  waiting=false;deadline=nil;events={};first_warning=-1;loads={};seen_events=0
 end
 if mem:read_u8(0x4e04)==3 then
  -- Preserve the real timer, schedules, movement, ghost AI and reversal flags.
  -- Keep the player offscreen; this harness is never needed by the game.
  for _,a in ipairs({0x4d08,0x4d09,0x4d39,0x4d3a}) do mem:write_u8(a,0x20) end
  if not deadline then deadline=word(0x4d88) end
  local changed=#events~=seen_events
  if requested>1 and changed then
   if #events~=seen_events+1 or word(0x4dc2)~=0 then failures[#failures+1]="timed event did not rebase once" end
   deadline=word(0x4d88);loads[#loads+1]=tostring(deadline)
   if deadline<300 or deadline>720 or deadline%60~=0 then failures[#failures+1]="chosen recurring interval out of range" end
  elseif word(0x4d88)~=deadline then failures[#failures+1]="deadline changed without a timed event" end
  seen_events=#events
  local clock=word(0x4dc2);local slot=mem:read_u8(0x4dc1)
  local delta=word(0x4d86+slot*2)-clock
  local expected=slot<7 and delta>=1 and delta<=180 and ((180-delta)%64)<16 and mem:read_u8(0x4da6)==0
  local shapes={};local blink=false
  for g=0,3 do
   local shape=mem:read_u8(0x4c02+2*g)&0x3f;shapes[#shapes+1]=shape
   local closed=shape==0x39 or shape==0x3a
   local eligible=mem:read_u8(0x4da0+g)==1 and mem:read_u8(0x4dac+g)==0 and mem:read_u8(0x4da7+g)==0
   if closed~=(expected and eligible) then failures[#failures+1]="warning mismatch counter"..clock.." ghost"..g end
   blink=blink or closed
  end
  if blink and first_warning<0 then first_warning=clock end
  if clock==239 or clock==240 or clock==248 then screen:snapshot("warning-counter-"..clock..".png") end
  records[#records+1]=string.format('{"counter":%d,"index":%d,"shapes":[%s]}',clock,slot,table.concat(shapes,","))
  if requested==1 and clock>=1900 then finish();return end
  if requested>1 and #events>=6 and clock>=200 then
   if tonumber(events[1])~=300 or first_warning~=120 or #loads~=#events then failures[#failures+1]="recurring life timing mismatch" end
   for i=2,#events do if tonumber(events[i])~=tonumber(loads[i-1]) then failures[#failures+1]="next event missed freshly selected deadline" end end
   rounds[#rounds+1]='{"first_warning":'..first_warning..',"events":['..table.concat(events,",")..'],"intervals":['..table.concat(loads,",")..']}'
   if round==1 then
    round=2;waiting=true;left_active=false;mem:write_u8(0x4da5,1);mem:write_u8(0x4dc5,0);mem:write_u8(0x4dc6,0);return
   end
   completing=true;return
  end
 end
 if frame>65000 then failures[#failures+1]="main loop stalled";finish() end
end,"frame")
