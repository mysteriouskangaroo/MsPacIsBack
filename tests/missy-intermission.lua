-- Exercise real intermission entry/exit, seeding only overall board and dots.
-- No program ROM, animation script, sprite, palette or video RAM is patched.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local variant=os.getenv("MSPAC_MISSY_VARIATION")=="1"
local levels={1,4,8,12,16}
local index,frame,warm,elapsed=1,0,0,0
local seeded,started,ended=false,false,false
local frames,scenes,handoffs,samples,tails={},{},{},{},{}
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
 f:write('{"frames":['..table.concat(frames,",")..'],"scenes":['..table.concat(scenes,",")..'],"handoffs":['..table.concat(handoffs,",")..'],"samples":['..table.concat(samples,",")..'],"tails":['..table.concat(tails,",")..'],"outside_scene_writes":'..guard_writes..',"hud_hidden_frames":'..hud_hidden_frames..',"hud_restored":'..hud_restored..',"hud_failures":['..table.concat(errors,",")..']}\n')
 f:close();manager.machine:exit()
end
-- Any custom glyph write must come from the intended Act IV/V scenes only.
for _,address in ipairs({0x42d7,0x42d8,0x42b7,0x42b8,0x4237,0x4238}) do
 taps[#taps+1]=mem:install_write_tap(address,address,"missy_guard_"..address,function(offset,data,mask)
  if data>=0x16 and data<=0x1e then
   local level=mem:read_u8(0x4e13)
   local correct=(data<=0x18 and level==12) or (data>=0x19 and level==16)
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
  if elapsed==40 or elapsed==160 or elapsed==220 or elapsed==300 or elapsed==400 then pixels("case-"..index.."-frame-"..elapsed) end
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
   if fruit==0 or mem:read_u8(0x4012)~=0x1f or mem:read_u8(0x400f)~=0x24 then hud_failures[#hud_failures+1]="HUD not restored after scene"..index else hud_restored=hud_restored+1 end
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
   local maze=n<2 and 1 or n<5 and 2 or (variant and n>=13) and (math.floor(((n-13)%16)/4)+1) or (3+math.floor((n-5)/4)%2)
   mem:write_u8(0x4e13,n);mem:write_u8(0x4e0e,({224,244,242,238})[maze]);seeded=true
  end
 end
end,"frame")
