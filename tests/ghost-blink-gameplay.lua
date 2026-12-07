local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local requested=tonumber(os.getenv("MSPAC_RANDOM_BOARD") or "1")
local frame,first_warning,traps=0,-1,0;local records,events,failures,taps={},{},{},{}
local function word(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function minimum(board)return board<=5 and 1620 or board<=9 and 1140 or board<=18 and 720 or 300 end
local function in_range(value,board)return value>=minimum(board) and value<=minimum(board)+420 and value%60==0 end
local initial=nil;local deadline=nil;local pursuit_start=-1;local round=1;local waiting=false;local left_active=false;local completing=false;local completed=false;local seen_events=0;local rounds,loads={},{}
local irq_start,max_irq,irq_samples,irq_reversal,max_any_irq=nil,0,0,false,0
local function finish()
 if #events<6 then failures[#failures+1]="expected six actual timed reversals" end
 if first_warning~=initial-96 then failures[#failures+1]="warning did not begin96 ticks before first reversal" end
 if irq_samples<12 or max_irq>=50688 then failures[#failures+1]="IRQ frame budget exceeded or unmeasured" end
 local escaped={};for _,s in ipairs(failures) do escaped[#escaped+1]=string.format("%q",s) end
 local f=assert(io.open("ghost-blink-gameplay-result.json","w"))
 f:write('{"passed":'..tostring(#failures==0)..',"first_warning_counter":'..first_warning..',"decoder_trap_reads":'..traps..',"completed_board":'..tostring(completed)..',"requested_board":'..requested..',"initial_deadline":'..tostring(initial or 0)..',"max_irq_cycles":'..max_irq..',"irq_samples":'..irq_samples..',"max_any_irq_cycles":'..max_any_irq..',"deadline":'..tostring(deadline or 0)..',"events":['..table.concat(events,",")..'],"life_rounds":['..table.concat(rounds,",")..'],"schedule_loads":['..table.concat(loads,",")..'],"frames":['..table.concat(records,",")..'],"failures":['..table.concat(escaped,",")..']}')
 f:close();manager.machine:exit()
end
taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,"reversal_irq",function(_,data)
 if frame<850 or mem:read_u8(0x4e00)~=3 then irq_start=nil;return end
 local now=emu.time()*3072000
 if data==0 then irq_start=now;irq_reversal=false elseif data==1 and irq_start then
  local cycles=math.floor(now-irq_start+0.5);max_any_irq=math.max(max_any_irq,cycles)
  if irq_reversal then max_irq=math.max(max_irq,cycles);irq_samples=irq_samples+1 end
  irq_start=nil
 end
end)
-- Measure the IRQs containing this rule change separately from native
-- foreground clear/setup work, which may intentionally span frame boundaries.
taps[#taps+1]=mem:install_write_tap(0x4d88,0x4d88,"reversal_event_irq",function()
 local pc=cpu.state.PC.value
 if irq_start and mem:read_u8(0x4e04)==3 and pc>=0xbc00 and pc<0xbc50 then irq_reversal=true end
end)
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if frame==850 then
  taps[#taps+1]=mem:install_write_tap(0x4dc1,0x4dc1,"real_reversal_index",function(offset,data,mask)
   if cpu.state.PC.value==0xbc6e and irq_start then irq_reversal=true end -- include pursuit-onset IRQ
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
   if word(0x4d86)~=420 or word(0x4d88)~=420 or word(0x4dc2)>=240 or mem:read_u8(0x4dc1)~=0 then failures[#failures+1]="next board did not reset fixed opening timing" end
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
  waiting=false;initial=nil;deadline=nil;events={};first_warning=-1;pursuit_start=-1;loads={};seen_events=0
 end
 if mem:read_u8(0x4e04)==3 then
  -- Preserve the real timer, schedules, movement, ghost AI and reversal flags.
  -- Keep the player offscreen; this harness is never needed by the game.
  for _,a in ipairs({0x4d08,0x4d09,0x4d39,0x4d3a}) do mem:write_u8(a,0x20) end
  if not deadline then initial=word(0x4d86);deadline=word(0x4d88);if initial~=420 or initial~=deadline then failures[#failures+1]="opening interval must be420 ticks" end end
  local changed=#events~=seen_events
  if changed then
   if #events~=seen_events+1 or word(0x4dc2)~=0 then failures[#failures+1]="timed event did not rebase once" end
   deadline=word(0x4d88);loads[#loads+1]=tostring(deadline)
   if not in_range(deadline,requested) then failures[#failures+1]="chosen recurring interval out of range" end
  elseif word(0x4d88)~=deadline then failures[#failures+1]="deadline changed without a timed event" end
  seen_events=#events
  local clock=word(0x4dc2);local slot=mem:read_u8(0x4dc1)
  if #events==0 then
   if slot~=(clock>=240 and 1 or 0) then failures[#failures+1]="pursuit did not start at240 ticks" end
   if slot==1 and pursuit_start<0 then pursuit_start=clock end
  elseif slot~=1 then failures[#failures+1]="pursuit lost after reversal" end
  local delta=word(0x4d86+slot*2)-clock
  local expected=slot<7 and delta>=1 and delta<=96 and (delta>32 and ((96-delta)%32)<16 or delta<=32 and ((32-delta)%16)<8) and mem:read_u8(0x4da6)==0
  local shapes={};local blink=false
  for g=0,3 do
   local shape=mem:read_u8(0x4c02+2*g)&0x3f;shapes[#shapes+1]=shape
   local closed=shape==0x39 or shape==0x3a
   local eligible=mem:read_u8(0x4da0+g)==1 and mem:read_u8(0x4dac+g)==0 and mem:read_u8(0x4da7+g)==0
   if closed~=(expected and eligible) then failures[#failures+1]="warning mismatch counter"..clock.." ghost"..g end
   blink=blink or closed
   -- Hardware attrs contain the PREVIOUS rendered frame. Check the actual
   -- published shape's palette instead of comparing it to this frame's timer.
   if mem:read_u8(0x4da6)==0 and mem:read_u8(0x4da4)==0 and mem:read_u8(0x4da5)==0 then
    local hw=mem:read_u8(0x4ff2+2*g);local hwshape=(hw>>2)&0x3f
    local hwclosed=hwshape==0x39 or hwshape==0x3a
    if hwclosed and mem:read_u8(0x4ff3+2*g)~=({4,6,8,10})[g+1] then failures[#failures+1]="hardware blink palette mismatch" end
   end
  end
  if blink and first_warning<0 then first_warning=clock end
  if clock==239 or clock==240 or clock==323 or clock==324 or clock==332 or clock==387 or clock==388 or clock==395 or clock==396 or clock==403 or clock==404 or clock==411 or clock==412 then screen:snapshot("warning-counter-"..clock..".png") end
  records[#records+1]=string.format('{"counter":%d,"index":%d,"shapes":[%s]}',clock,slot,table.concat(shapes,","))
  if #events>=6 and clock>=200 then
   if tonumber(events[1])~=initial or first_warning~=initial-96 or #loads~=#events then failures[#failures+1]="recurring life timing mismatch" end
   for i=2,#events do if tonumber(events[i])~=tonumber(loads[i-1]) then failures[#failures+1]="next event missed freshly selected deadline" end end
   if pursuit_start~=240 or first_warning~=324 then failures[#failures+1]="pursuit240 / warning324 / reversal420 timing mismatch" end
   rounds[#rounds+1]='{"initial_deadline":'..initial..',"first_warning":'..first_warning..',"pursuit_start":'..pursuit_start..',"events":['..table.concat(events,",")..'],"intervals":['..table.concat(loads,",")..']}'
   if round==1 then
    round=2;waiting=true;left_active=false;mem:write_u8(0x4da5,1);mem:write_u8(0x4dc5,0);mem:write_u8(0x4dc6,0);return
   end
   completing=true;return
  end
 end
 if frame>65000 then failures[#failures+1]="main loop stalled";finish() end
end,"frame")
