-- Executes source-built loader and scheduler in the exact complete ROM set.
-- Test-only RAM stubs/seeding never form part of the delivered game.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local cases,results,failures,taps={},{},{},{}
local frame,index,started,traps=0,0,0,0
for n=0,255 do cases[#cases+1]={n=n,seed=n%128,player=n%2,mode=3} end
for _,n in ipairs({0,4,5,8,9,17,18,53,255}) do for player=0,1 do for seed=0,127 do cases[#cases+1]={n=n,seed=seed,player=player,mode=3} end end end
for mode=0,2 do for _,n in ipairs({0,12,13,29,255}) do cases[#cases+1]={n=n,seed=77,player=1,mode=mode} end end
for _,state in ipairs({2,0x20}) do for _,n in ipairs({13,29,255}) do cases[#cases+1]={n=n,seed=55,player=0,mode=3,state=state} end end
for _,n in ipairs({0,5,9,18}) do for player=0,1 do cases[#cases+1]={n=n,seed=127,player=player,mode=3,wrap=true} end end
local function minimum(n)return n<5 and 1620 or n<9 and 1140 or n<18 and 720 or 300 end
local function in_range(v,n)local low=minimum(n);return v>=low and v<=low+420 and v%60==0 end
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function bytes(a,n)local b={};for i=0,n-1 do b[#b+1]=mem:read_u8(a+i) end;return b end
local function same(a,b)for i,v in ipairs(a) do if b[i]~=v then return false end end;return #a==#b end
local function check(ok,s)if not ok then failures[#failures+1]="case"..index..":"..s end end
local function finish()
 local f=assert(io.open("ghost-reversal-random-result.json","w"));local escaped={}
 for _,s in ipairs(failures) do escaped[#escaped+1]=string.format("%q",s) end
 f:write('{"passed":'..tostring(#failures==0)..',"decoder_trap_reads":'..traps..',"cases":['..table.concat(results,",")..'],"failures":['..table.concat(escaped,",")..']}');f:close();manager.machine:exit()
end
local function run(code)
 for _,b in ipairs({0x3e,0xa5,0x32,0xaf,0x4f,0x76}) do code[#code+1]=b end
 mem:write_u8(0x4faf,0);for i,b in ipairs(code) do mem:write_u8(0x4eff+i,b) end
 mem:read_u8(0x3ff8);mem:write_u8(0x5000,0);cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0
 cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;started=frame
end
local before,expected,table_after,target,stage,step,first,schedule,event_number,event_target,event_before,delays
local cycles=4
local opening_ticks={{clock=238,phase=0},{clock=239,phase=0,pause=true},
 {clock=239,phase=1},{clock=240,phase=1},{clock=240,phase=0,pause=true}}
local ticks={{slot=0,left=97},{slot=0,left=96},{slot=0,left=80},{slot=0,left=1},{slot=0,left=0},
 {slot=1,left=97},{slot=1,left=96},{slot=1,left=80},{slot=1,left=1},{slot=1,left=0},{slot=1,left=96,pause=true}}
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 for a=0x4c00,0x4eff do mem:write_u8(a,(a*7+index)&255) end
 mem:write_u8(0x4e00,c.mode);mem:write_u8(0x4e04,c.state or 3);mem:write_u8(0x4e13,c.n);mem:write_u8(0x4e09,c.player)
 before=bytes(0x4d00,0x200)
 local difficulty=mem:read_u8(0x68+math.min(c.n,20));local group=mem:read_u8(0x796+6*difficulty)
 local base=0x330f+42*group
 expected={};for i=0,27 do expected[#expected+1]=mem:read_u8(base+i) end
 for copy=1,3 do for i=16,27 do expected[#expected+1]=mem:read_u8(base+i) end end
 for i=28,41 do expected[#expected+1]=mem:read_u8(base+i) end
 cpu.state.HL.value=base;cpu.state.IX.value=0x1234;cpu.state.IY.value=0x5678
 -- Set R immediately before the real source-built copy; all128 seeds are covered.
 stage="load";run({0,0xf3,0x3e,c.seed,0xed,0x4f,0xcd,0x14,0x08})
 target=base+42
end
local function event()
 local c=cases[index];local slot=event_number==1 and 0 or 1
 if c.wrap and event_number==1 then slot=1;word(0x4d88,0) end
 event_target=rw(0x4d86+2*slot)
 word(0x4dc2,(event_target-1)&0xffff);mem:write_u8(0x4dc1,slot);mem:write_u8(0x4da6,0)
 for g=0,3 do mem:write_u8(0x4db1+g,0) end
 event_before=bytes(0x4d00,0x200);cpu.state.BC.value=0x1234;stage="event"
 run({0,0xf3,0x3e,(c.seed+event_number-1)&127,0xed,0x4f,0xcd,0x36,0x0e})
end
local function tick()
 local t=ticks[step];word(0x4dc2,rw(0x4d86+2*t.slot)-t.left-1);mem:write_u8(0x4dc1,t.slot)
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3)
 for a=0x4da4,0x4daf do mem:write_u8(a,0) end;mem:write_u8(0x4da6,t.pause and 1 or 0)
 for g=0,3 do mem:write_u8(0x4da0+g,1);mem:write_u8(0x4db1+g,0);mem:write_u8(0x4c02+2*g,0x20) end
 mem:write_u8(0x4dc0,0);cpu.state.BC.value=0;stage="tick";run({0,0xf3,0xcd,0x36,0x0e,0xcd,0xb4,0x15})
end
local function opening_tick()
 local t=opening_ticks[step]
 word(0x4dc2,t.clock);mem:write_u8(0x4dc1,(t.clock==240 and not t.pause) and 1 or 0);mem:write_u8(0x4da6,t.pause and 1 or 0)
 for g=0,3 do mem:write_u8(0x4db1+g,0) end
 event_before=bytes(0x4d00,0x200)
 cpu.state.BC.value=0x1234;stage="opening";run({0,0xf3,0xcd,0x36,0x0e})
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  taps[#taps+1]=mem:install_read_tap(0x2120,0x2127,"random_decoder_gap",function()traps=traps+1 end)
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then
  if frame-started>30 then failures[#failures+1]="stalled at"..cpu.state.PC.value;finish() end;return
 end
 local c=cases[index]
 check(cpu.state.SP.value==0x4fc0,"stack imbalance");check(traps==0,"decoder trap")
 if stage=="load" then
  check(cpu.state.HL.value==target and cpu.state.DE.value==0x4d94 and cpu.state.BC.value==0,"native copy register contract")
  check(cpu.state.IX.value==0x1234 and cpu.state.IY.value==0x5678,"index register changed")
  first=rw(0x4d86);schedule=rw(0x4d88)
  local eligible=c.mode==3 -- setup runs during READY, before active-state3
  for i,v in ipairs(expected) do
   local a=0x4d45+i
   if not(eligible and a>=0x4d86 and a<=0x4d89) then check(mem:read_u8(a)==v,"native table byte changed "..a) end
  end
  for i,v in ipairs(before) do local a=0x4cff+i;if (a<0x4d46 or a>0x4d93) and not(eligible and (a==0x4dc2 or a==0x4dc3)) then check(mem:read_u8(a)==v,"RAM outside copy changed "..a) end end
  table_after=bytes(0x4d86,14)
  if eligible then check(first==420 and first==schedule and rw(0x4dc2)==0,"fixed opening deadline") end
  if eligible and (c.state or 3)==3 and c.seed==0 then step=1;opening_tick();return end
  event_number=1;delays={};event();return
 elseif stage=="opening" then
  local t=opening_ticks[step]
  check(rw(0x4dc2)==t.clock+(t.pause and 0 or 1),"opening paused counter")
  check(mem:read_u8(0x4dc1)==t.phase,"pursuit must still start at240")
  check(rw(0x4d86)==420 and rw(0x4d88)==420,"pursuit must not reroll opening deadline")
  check(cpu.state.BC.value==0x1234,"opening transition register contract")
  for g=0,3 do check(mem:read_u8(0x4db1+g)==0,"pursuit must not request early reversal") end
  for i,v in ipairs(event_before) do
   local a=0x4cff+i
   if a<0x4dc1 or a>0x4dc3 then check(mem:read_u8(a)==v,"opening changed unrelated RAM "..a) end
  end
  step=step+1;if step<=#opening_ticks then opening_tick();return end
  event_number=1;delays={};event();return
 elseif stage=="event" then
  local eligible=c.mode==3 and (c.state or 3)==3
  check(mem:read_u8(0x4dc1)==1,"chase phase must remain1")
  check(cpu.state.BC.value==0x1234 and cpu.state.DE.value==event_target and cpu.state.HL.value==0x0101,"native event registers")
  check((cpu.state.AF.value&255)==0,"native event flags")
  local next_deadline=rw(0x4d88)
  check(rw(0x4dc2)==(eligible and 0 or event_target),"event-only counter rebase")
  if eligible then
   check(in_range(next_deadline,c.n),"new board-tier interval after each event")
   delays[#delays+1]=next_deadline
  end
  for g=0,3 do check(mem:read_u8(0x4db1+g)==1,"original reversal flags") end
  for i,v in ipairs(event_before) do
   local a=0x4cff+i
   local allowed=(a>=0x4db1 and a<=0x4db4) or (a>=0x4dc1 and a<=0x4dc3) or (eligible and a>=0x4d86 and a<=0x4d89)
   if not allowed then check(mem:read_u8(a)==v,"event changed unrelated RAM "..a) end
  end
  event_number=event_number+1;if event_number<=cycles then event();return end
  table_after=bytes(0x4d86,14)
  if eligible and c.player==0 and c.seed==0 then step=1;tick();return end
 else
  local t=ticks[step];local threshold=table_after[t.slot*2+1]+256*table_after[t.slot*2+2]
  local event=t.left==0 and not t.pause
  check(rw(0x4dc2)==(event and 0 or threshold-t.left-(t.pause and 1 or 0)),"paused clock or recurring rebase")
  local pursuit=t.slot==0 and not t.pause and rw(0x4dc2)==240
  check(mem:read_u8(0x4dc1)==((event or pursuit) and 1 or t.slot),"native index / pursuit onset")
  for g=0,3 do
   check(mem:read_u8(0x4db1+g)==(event and 1 or 0),"native reversal flags")
   local left=t.left+(t.pause and 1 or 0)
   local closed=left>=1 and left<=96 and (left>32 and ((96-left)%32)<16 or left<=32 and ((32-left)%16)<8) and not t.pause
   if event then closed=false end
   check(mem:read_u8(0x4c02+2*g)==(closed and 0x39 or 0x20),"eye warning at chosen deadline")
  end
  if event then
   local chosen=rw(0x4d88);check(in_range(chosen,c.n),"boundary event did not rearm")
   for i,v in ipairs(table_after) do if i>4 then check(mem:read_u8(0x4d85+i)==v,"event changed other threshold") end end
   table_after=bytes(0x4d86,14)
  else check(same(bytes(0x4d86,14),table_after),"deadline rerolled before reversal") end
  step=step+1;if step<=#ticks then tick();return end
 end
 results[#results+1]=string.format('{"board":%d,"seed":%d,"player":%d,"mode":%d,"state":%d,"wrap":%s,"first":%d,"second":%d,"delays":[%s]}',c.n+1,c.seed,c.player,c.mode,c.state or 3,tostring(c.wrap or false),first,schedule,table.concat(delays,","))
 begin()
end,"frame")
