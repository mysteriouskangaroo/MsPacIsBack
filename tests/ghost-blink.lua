local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- RAM-seeded, source-built renderer/scheduler checks; never patches a ROM.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local cases={};local results,failures,taps={},{},{}
local frame,index,started,traps=0,0,0,0
local function add(n,slot,remaining,phase,kind,cabinet,full)
 cases[#cases+1]={level=n,slot=slot,remaining=remaining,foot=phase,kind=kind or "normal",cabinet=cabinet or 0,full=full or false}
end
for _,n in ipairs({0,13,29,45}) do for slot=0,1 do for remaining=0,240 do add(n,slot,remaining,remaining%2) end end end
for n=0,255 do for _,remaining in ipairs({96,97}) do add(n,0,remaining,n%2) end end
for slot=0,7 do for _,remaining in ipairs({0,1,8,12,13,20,21,80,81,96,97,255,256,512}) do add(29,slot,remaining,slot%2) end end
for _,kind in ipairs({"blue","mixed_blue","eyes","house","exiting","dead_player","eating","attract","ready","intermission"}) do add(29,0,96,0,kind) end
for _,n in ipairs({0,29,45,61}) do for cabinet=0,1 do for foot=0,1 do for _,remaining in ipairs({96,80,64,0}) do add(n,0,remaining,foot,"normal",cabinet,true) end end end end
for _,n in ipairs({0,29}) do for _,remaining in ipairs({96,95,81,80,64,1,0}) do add(n,0,remaining,0,"tick",0,true) end end
for slot=0,7 do add(29,slot,96,0,"tick-paused") end
-- Complete MAME rasters for exact contrasting3x2 eyelids, native bodies and both foot phases.
for _,n in ipairs({0,29}) do for foot=0,1 do add(n,0,96,foot,"art-closed",0,true);add(n,0,97,foot,"art-open",0,true) end end
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function readword(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function call(code,a)for _,b in ipairs({0xcd,a&255,a>>8}) do code[#code+1]=b end end
local function check(ok,s)if not ok then failures[#failures+1]="case"..index..":"..s end end
local function hex(a,count)local t={};for i=0,count-1 do t[#t+1]=string.format("%02x",mem:read_u8(a+i)) end;return table.concat(t)end
local function phase(n)return hybrid.rotated(n)end
local function finish()
 local f=assert(io.open("ghost-blink-result.json","w"));local escaped={}
 for _,s in ipairs(failures) do escaped[#escaped+1]=string.format("%q",s) end
 f:write('{"passed":'..tostring(#failures==0)..',"decoder_trap_reads":'..traps..',"cases":['..table.concat(results,",")..'],"failures":['..table.concat(escaped,",")..']}');f:close();manager.machine:exit()
end
local before=nil;local clock,target=0,0
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 for a=0x4c00,0x4eff do mem:write_u8(a,0) end
 for a=0x4000,0x43ff do mem:write_u8(a,0x40);mem:write_u8(a+0x400,0) end
 mem:write_u8(0x4e00,c.kind=="attract" and 1 or 3);mem:write_u8(0x4e04,c.kind=="ready" and 2 or c.kind=="intermission" and 0x20 or 3)
 mem:write_u8(0x4f00,c.kind=="intermission" and 1 or 0);mem:write_u8(0x4e13,c.level)
 mem:write_u8(0x4e09,c.cabinet);mem:write_u8(0x4e72,c.cabinet)
 mem:write_u8(0x4dc0,c.foot);mem:write_u8(0x4dc1,c.slot)
 local difficulty=mem:read_u8(0x68+math.min(c.level,20));local group=mem:read_u8(0x796+6*difficulty)
 for i=0,13 do mem:write_u8(0x4d86+i,mem:read_u8(0x330f+42*group+28+i)) end
 target=c.slot<7 and readword(0x4d86+2*c.slot) or readword(0x4d86)
 clock=(target-c.remaining)&0xffff;word(0x4dc2,clock)
 mem:write_u8(0x4da6,(c.kind=="blue" or c.kind=="tick-paused") and 1 or 0);mem:write_u8(0x4da4,c.kind=="eating" and 1 or 0);mem:write_u8(0x4da5,c.kind=="dead_player" and 1 or 0)
 for ghost=0,3 do
  mem:write_u8(0x4da0+ghost,c.kind=="house" and 0 or c.kind=="exiting" and 2 or 1)
  mem:write_u8(0x4da7+ghost,(c.kind=="blue" or c.kind=="mixed_blue" and ghost%2==0) and 1 or 0)
  mem:write_u8(0x4dac+ghost,c.kind=="eyes" and 1 or 0)
  mem:write_u8(0x4d2c+ghost,ghost);word(0x4d00+2*ghost,0x8064+ghost*0x1800)
  c.stale_color=c.kind=="normal" and c.level==0 and c.remaining==95
  mem:write_u8(0x4c02+2*ghost,0x20+2*ghost+c.foot);mem:write_u8(0x4c03+2*ghost,c.stale_color and 0x11 or ({1,3,5,7})[ghost+1])
 end
 word(0x4d08,0x8080);mem:write_u8(0x4c0b,9)
 before=hex(0x4d00,0x200)
 local code={0,0xf3}
 if c.kind=="tick" or c.kind=="tick-paused" then call(code,0x0e36) end
 if c.full then call(code,0x1490);call(code,0x141f) else call(code,0x15b4) end
 -- Execute the real native sprite copy followed by its new color filter.
 for _,b in ipairs({0x21,0x02,0x4c,0x11,0x22,0x4c,0x01,0x1c,0,0xed,0xb0})do code[#code+1]=b end
 call(code,0x2145)
 for _,b in ipairs({0x3e,0xa5,0x32,0xaf,0x4f,0x76}) do code[#code+1]=b end
 mem:write_u8(0x4faf,0);for i,b in ipairs(code) do mem:write_u8(0x4eff+i,b) end
 mem:read_u8(0x3ff8);mem:write_u8(0x5000,0);cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;cpu.state.IX.value=0x4c00;cpu.state.BC.value=c.cabinet<<8
 started=frame
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  taps[#taps+1]=mem:install_read_tap(0x1600,0x1607,"blink_decoder_gap",function()traps=traps+1 end)
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then
  if frame-started>30 then failures[#failures+1]="stalled at"..cpu.state.PC.value;finish() end;return
 end
 if frame-started<3 then return end
 local c=cases[index];local now=readword(0x4dc2);local current_slot=mem:read_u8(0x4dc1)
 if c.kind=="tick" then
  local event=((clock+1)&0xffff)==target
  local recurring=event
  check(now==(recurring and 0 or ((clock+1)&0xffff)),"native increment or matched recurring rebase")
  check(current_slot==(event and 1 or c.slot),"enabled Ms.Pac-Man reversal index")
  for g=0,3 do check(mem:read_u8(0x4db1+g)==(event and 1 or 0),"native reversal request") end
 elseif c.kind=="tick-paused" then
  check(now==clock and current_slot==c.slot,"energizer did not pause actual reversal timer")
  for g=0,3 do check(mem:read_u8(0x4db1+g)==0,"energizer pause posted reversal") end
 else check(hex(0x4d00,0x200)==before,"renderer modified gameplay RAM") end
 local next_target=current_slot<7 and readword(0x4d86+current_slot*2) or -1
 local delta=next_target-now;local closed=delta>=1 and delta<=96 and (delta>32 and ((96-delta)%32)<16 or delta<=32 and ((32-delta)%16)<8)
 closed=closed and c.kind~="tick-paused" and c.kind~="blue" and c.kind~="dead_player" and c.kind~="eating" and c.kind~="attract" and c.kind~="ready" and c.kind~="intermission"
 local actual={};local palettes={}
 for ghost=0,3 do
  local eligible=c.kind~="house" and c.kind~="exiting" and c.kind~="eyes" and not(c.kind=="mixed_blue" and ghost%2==0)
  local direction=ghost
  if c.full and phase(c.level) then direction=direction~2 end
  local expected=closed and eligible and 0x39+c.foot or 0x20+2*direction+c.foot
  if c.cabinet==1 then expected=expected|0xc0 end
  local value=mem:read_u8(0x4c02+2*ghost);actual[#actual+1]=value
  check(value==expected,string.format("ghost%d frame%02X expected%02X",ghost,value,expected))
  local native=({1,3,5,7})[ghost+1]
  check(mem:read_u8(0x4c03+2*ghost)==(c.stale_color and 0x11 or native),"persistent ghost color changed")
  local palette=mem:read_u8(0x4c23+2*ghost);palettes[#palettes+1]=palette
  local blinking=(value&0x3f)==0x39 or (value&0x3f)==0x3a
  check(palette==(blinking and native+3 or c.stale_color and 0x11 or native),"copied blink-only palette")
 end
 check(cpu.state.SP.value==0x4fc0,"stack imbalance");check(traps==0,"decoder gap accessed")
 local snapshot=""
 if c.kind:sub(1,4)=="art-" then
  if not c.art_ready then
  for a=0x4ff0,0x4fff do mem:write_u8(a,0) end
  for a=0x5060,0x506f do mem:write_u8(a,0) end
  -- Native hardware attribute encoding; all four body colors side by side.
  for g=0,3 do local shape=actual[g+1];mem:write_u8(0x4ff2+2*g,((shape<<2)|(shape>>6))&255);mem:write_u8(0x4ff3+2*g,palettes[g+1]);mem:write_u8(0x5062+2*g,100);mem:write_u8(0x5063+2*g,40+32*g) end
  c.art_ready=true;return
  end
  snapshot=string.format("%s-level%d-foot%d.png",c.kind,c.level,c.foot);screen:snapshot(snapshot)
 end
 results[#results+1]=string.format('{"level":%d,"slot":%d,"remaining":%d,"foot":%d,"kind":"%s","frames":[%s],"palettes":[%s],"snapshot":"%s"}',c.level,c.slot,c.remaining,c.foot,c.kind,table.concat(actual,","),table.concat(palettes,","),snapshot)
 begin()
end,"frame")
