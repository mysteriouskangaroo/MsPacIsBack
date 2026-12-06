local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Exercise real intermission entry/exit, seeding only overall board and dots.
-- No program ROM, animation script, sprite, palette or video RAM is patched.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local variant=os.getenv("MSPAC_MISSY_VARIATION")=="1"
local levels=variant and {1,4,8,13,17} or {1,4,8,12,16}
local index,frame,warm,elapsed=1,0,0,0
local seeded,started,ended=false,false,false
local frames,scenes,handoffs,samples,tails={},{},{},{},{}
local chase_ticks,chase_finishes={},0
local music,music_ends,pending_music={},{},{}
local tail_elapsed=0
local taps,guard_writes={},0
local hud_hidden_frames,hud_restored,hud_failures=0,0,{}
local function hud_hidden()
 hud_hidden_frames=hud_hidden_frames+1
 for _,base in ipairs({0x4402,0x4422}) do for a=base,base+17 do if mem:read_u8(a)~=0 and #hud_failures<20 then hud_failures[#hud_failures+1]="visible HUD color at"..a.." frame"..frame end end end
end
local function readhex(address,count)
 local t={};for i=0,count-1 do t[#t+1]=string.format("%02x",mem:read_u8(address+i)) end;return table.concat(t)
end
local function pixels(name)
 local raw,width,height=screen:pixels()
 local t,colors={},{ }
 for i=1,width*height do
  local pen=string.unpack("I4",raw,4*(i-1)+1)
  if colors[pen]==nil then colors[pen]=pen>=screen.palette.entries and (pen&0xffffff) or (screen.palette:pen_color(pen)&0xffffff) end
  t[i]=string.pack("I4",colors[pen])
 end
 local file=assert(io.open(name..".rgb","wb"));file:write(table.concat(t));file:close()
 screen:snapshot(name..".png")
 samples[#samples+1]=string.format('{"case":%d,"elapsed":%d,"name":"%s","width":%d,"height":%d}',index,elapsed,name,width,height)
end
local function finish()
 local errors={};for _,s in ipairs(hud_failures) do errors[#errors+1]=string.format("%q",s) end
 local f=assert(io.open("missy-result.json","w"))
 f:write('{"frames":['..table.concat(frames,",")..'],"scenes":['..table.concat(scenes,",")..'],"handoffs":['..table.concat(handoffs,",")..'],"samples":['..table.concat(samples,",")..'],"tails":['..table.concat(tails,",")..'],"chase_ticks":['..table.concat(chase_ticks,",")..'],"chase_finishes":'..chase_finishes..',"outside_scene_writes":'..guard_writes..',"hud_hidden_frames":'..hud_hidden_frames..',"hud_restored":'..hud_restored..',"hud_failures":['..table.concat(errors,",")..']}\n')
 local m=assert(io.open("music-result.json","w"))
 m:write('{"notes":['..table.concat(music,",")..'],"ends":['..table.concat(music_ends,",")..']}\n');m:close()
 f:close();manager.machine:exit()
end
local function in_music_scene()
 local state=mem:read_u8(0x4e04)
 return frame>=900 and index<=5 and mem:read_u8(0x4e13)==levels[index] and state>=0x20 and state<=0x23
end
-- Observe note loads, then the actual computed frequency shadows before volume
-- handling. Read-only taps do not drive the music or patch the loaded ROM set.
for voice,base in ipairs({0x4ecc,0x4edc}) do
 taps[#taps+1]=mem:install_write_tap(base+12,base+12,"music_duration_"..voice,function(offset,data)
  if in_music_scene() and cpu.state.PC.value==(variant and 0x95bd or 0x2dc9) and mem:read_u8(base)~=0 then
   local pointer=mem:read_u8(base+6)+256*mem:read_u8(base+7)
   pending_music[base]={frame=frame,case=index,voice=voice,note=mem:read_u8(pointer-1)&0x1f,duration=data,pointer=pointer,
    wave=mem:read_u8(base+3),octave=mem:read_u8(base+4),volume=mem:read_u8(base+9),kind=mem:read_u8(base+11)}
  end
 end)
 taps[#taps+1]=mem:install_write_tap(base,base,"music_end_"..voice,function(offset,data)
  -- FF clears W_NUM at2FB4 (PC already2FB7); later task clears aren't song ends.
  if in_music_scene() and data==0 and cpu.state.PC.value==0x2fb7 then music_ends[#music_ends+1]=string.format('{"case":%d,"voice":%d,"frame":%d}',index,voice,frame) end
 end)
end
taps[#taps+1]=mem:install_read_tap(0x2efe,0x2efe,"music_frequency",function()
 local base=cpu.state.IX.value
 local n=pending_music[base]
 if n then
  music[#music+1]=string.format('{"case":%d,"voice":%d,"frame":%d,"note":%d,"duration":%d,"pointer":%d,"wave":%d,"octave":%d,"volume":%d,"kind":%d,"frequency":"%s"}',
   n.case,n.voice,n.frame,n.note,n.duration,n.pointer,n.wave,n.octave,n.volume,n.kind,readhex(cpu.state.IY.value,4))
  pending_music[base]=nil
 end
end)
-- Observe every interpreter entry, including ticks between displayed frames.
-- Comparing this whole stream proves double speed still executes every native
-- command with identical counters/fractions/frame lists/positions, in order.
taps[#taps+1]=mem:install_read_tap(0x349c,0x349c,"chase_ticks",function()
 if frame>=900 and index==2 and mem:read_u8(0x4e04)==0x20 and mem:read_u8(0x4f00)==1 then
  chase_ticks[#chase_ticks+1]=string.format('{"frame":%d,"state":"%s"}',frame,readhex(0x4f02,0x5a)..readhex(0x4d00,12)..readhex(0x4dd2,2))
 end
end)
taps[#taps+1]=mem:install_read_tap(0x2195,0x2195,"chase_finish",function()
 if frame>=900 and index==2 then chase_finishes=chase_finishes+1 end
end)
-- Any custom glyph write must come from the intended Act IV/V scenes only.
for _,address in ipairs({0x42d7,0x42d8,0x42b7,0x42b8,0x4237,0x4238}) do
 taps[#taps+1]=mem:install_write_tap(address,address,"missy_guard_"..address,function(offset,data,mask)
  if data>=0x16 and data<=0x1e then
   local level=mem:read_u8(0x4e13)
   local correct=(data<=0x18 and level==13) or (data>=0x19 and level==17)
   if not correct or mem:read_u8(0x4e00)~=3 or mem:read_u8(0x4e04)~=0x20 or mem:read_u8(0x4f00)~=1 then guard_writes=guard_writes+1 end
  end
 end)
end
emu.register_frame_done(function()
 assert(#taps>0)
 frame=frame+1
 if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if frame<900 or mem:read_u8(0x4e00)~=3 then return end
 local level,state,flag=mem:read_u8(0x4e13),mem:read_u8(0x4e04),mem:read_u8(0x4f00)
 if variant and ((state==0x20 and flag==1) or (started and state>=0x21 and state<=0x23)) then hud_hidden() end
 if started and state==0x20 and flag==1 then
  elapsed=elapsed+1
  local poses=readhex(0x4d00,10)..readhex(0x4dd2,2)
  local title={};for j=0,9 do title[#title+1]=string.format("%02x",mem:read_u8(0x426b-j*32)) end
  frames[#frames+1]=string.format('{"case":%d,"elapsed":%d,"pointers":"%s","counters":"%s","sprites":"%s","poses":"%s","sound":"%s","number":%d,"title":"%s","boy":"%s","boy_colors":"%s","bow":%d,"bow_color":%d,"published":"%s","alien":"%s","alien_colors":"%s","girl":"%s","girl_colors":"%s"}',
   index,elapsed,readhex(0x4f02,12),readhex(0x4f17,7),readhex(0x4f50,12),poses,readhex(0x4ecc,1)..readhex(0x4edc,1),mem:read_u8(0x42ac),table.concat(title),readhex(0x42d7,2),readhex(0x46d7,2),mem:read_u8(0x4237),mem:read_u8(0x4637),readhex(0x4c02,12),readhex(0x4237,2)..readhex(0x4217,2),readhex(0x4637,2)..readhex(0x4617,2),readhex(0x42b7,2),readhex(0x46b7,2))
  local sample_elapsed=elapsed
  -- Two-frame native sprite buffering: the 2x scene's visible raster trails
  -- its logical state by two additional native ticks relative to the reference.
  if index==2 and not variant then sample_elapsed=(elapsed+1)/2 end
  if sample_elapsed==40 or sample_elapsed==160 or sample_elapsed==220 or sample_elapsed==300 or sample_elapsed==400 then pixels("case-"..index.."-frame-"..math.floor(sample_elapsed)) end
 elseif started and not ended then
  ended=true
  scenes[#scenes+1]=string.format('{"case":%d,"board":%d,"duration":%d,"exit_state":%d}',index,levels[index]+1,elapsed,state)
 end
 if ended then
  tail_elapsed=tail_elapsed+1
  tails[#tails+1]=string.format('{"case":%d,"elapsed":%d,"state":%d,"flag":%d,"level":%d,"published":"%s","buffer":"%s","hardware":"%s","alien":%d}',index,tail_elapsed,state,flag,level,readhex(0x4c0a,2),readhex(0x4c2a,2),readhex(0x4ffa,2),mem:read_u8(0x4237))
  if index==5 and (tail_elapsed==1 or tail_elapsed==16 or tail_elapsed==30 or tail_elapsed==31) then
   local saved=elapsed;elapsed=400+tail_elapsed;pixels("case-5-tail-"..tail_elapsed);elapsed=saved
  end
 end
 if seeded and not started and state==0x20 and flag==1 then started=true end
 if ended and state==3 and level==levels[index]+1 then
  if variant then
   local fruit=0;for a=0x4002,0x400b do if mem:read_u8(a)~=0x40 then fruit=fruit+1 end end
   if fruit==0 or mem:read_u8(0x4012)~=0x29 or mem:read_u8(0x400e)~=0x2a or mem:read_u8(0x4032)~=0x8d or mem:read_u8(0x402e)~=0x8e then hud_failures[#hud_failures+1]="HUD not restored after scene"..index else hud_restored=hud_restored+1 end
  end
  local colors={};for actor=0,4 do colors[#colors+1]=mem:read_u8(0x4ff3+2*actor) end
  local leaked=0;for a=0x4040,0x43bf do local v=mem:read_u8(a);if v>=0x16 and v<=0x1e then leaked=leaked+1 end end
  handoffs[#handoffs+1]=string.format('{"case":%d,"board":%d,"flag":%d,"colors":"%s","leaked_glyphs":%d}',index,level+1,flag,table.concat(colors,","),leaked)
  index=index+1
  if index>#levels then finish();return end
  seeded,started,ended=false,false,false;warm=0;elapsed=0;tail_elapsed=0
 end
 if not seeded and state==3 then
  warm=warm+1
  if warm==5 then
   local n=levels[index]
   local maze=variant and hybrid.layout(n) or (n<2 and 1 or n<5 and 2 or (3+math.floor((n-5)/4)%2))
   mem:write_u8(0x4e13,n);mem:write_u8(0x4e0e,(variant and hybrid.totals or {224,244,242,238})[maze]);seeded=true
  end
 end
end,"frame")
