-- Exact packaged code/graphics. RAM call stubs and board seeds are test-only.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local cases,records,failures,taps={},{},{},{}
for n=0,255 do for player=0,1 do cases[#cases+1]={n=n,player=player,lives=(n+player)%6,mode=3} end end
for _,duration in ipairs({0,1,119,120,240,360,480,600,720,840,960}) do cases[#cases+1]={n=29,player=0,lives=5,mode=3,duration=duration} end
for mode=0,2 do cases[#cases+1]={n=29,player=0,lives=5,mode=mode} end
for state=0x1e,0x24 do for player=0,1 do cases[#cases+1]={n=29,player=player,lives=5,mode=3,state=state} end end
local frame,index,started,traps=0,0,0,0;local phase="";local before,video,ix,iy,duration=nil,nil,0,0,0
local function check(ok,s)if not ok then failures[#failures+1]="case"..index..":"..s end end
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function rw(a)return mem:read_u8(a)+256*mem:read_u8(a+1)end
local function hex(a,n)local t={};for i=0,n-1 do t[#t+1]=string.format("%02x",mem:read_u8(a+i)) end;return table.concat(t)end
local function run(code)
 for _,b in ipairs({0x3e,0xa5,0x32,0xaf,0x4f,0x76}) do code[#code+1]=b end
 mem:write_u8(0x4faf,0);for i,b in ipairs(code) do mem:write_u8(0x4eff+i,b) end
 mem:read_u8(0x3ff8);mem:write_u8(0x5000,0);cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0;cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;started=frame
end
local function finish()
 local e={};for _,s in ipairs(failures) do e[#e+1]=string.format("%q",s) end
 local f=assert(io.open("hud-meters-result.json","w"));f:write('{"passed":'..tostring(#failures==0)..',"decoder_trap_reads":'..traps..',"cases":['..table.concat(records,",")..'],"failures":['..table.concat(e,",")..']}');f:close();manager.machine:exit()
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index]
 for a=0x4c00,0x4eff do mem:write_u8(a,0) end
 for a=0x4000,0x43ff do mem:write_u8(a,0x40);mem:write_u8(a+0x400,0) end
 for a=0x4ff0,0x4fff do mem:write_u8(a,0) end;for a=0x5060,0x506f do mem:write_u8(a,0) end
 mem:write_u8(0x4e00,c.mode);mem:write_u8(0x4e04,c.state or 2);mem:write_u8(0x4e13,c.n);mem:write_u8(0x4e09,c.player);mem:write_u8(0x4e72,1);mem:write_u8(0x4e15,c.lives)
 word(0x4e0a,0x68+math.min(c.n,20));phase="load"
 -- Real native difficulty hook plus life drawing: no ROM or duration patch.
 run({0,0xf3,0x06,0,0xcd,0x0e,0x07,0xcd,0x6a,0x2b})
end
local function expect_meter(base,icon,fill,palette)
 local halves={[0x15]={0x28,0x8c},[0x1f]={0x29,0x8d},[0x24]={0x2a,0x8e},[0x2f]={0x2b,0xac},[0x77]={0x2c,0xad},[0x8f]={0x2d,0xae},[0x11]={0x2e,0xaf}}
 local function cell(address,glyph,color)
  for i=1,2 do
   local a=address+(i-1)*0x20
   check(mem:read_u8(a)==halves[glyph][i],"centered upper/lower meter glyph")
   check(mem:read_u8(a+0x400)==color,"centered upper/lower meter palette")
  end
 end
 cell(base,icon,palette)
 for i=1,3 do
  local amount=math.min(fill,8);local glyph=amount==2 and 0x2f or (amount==3 or amount==4) and 0x77 or amount==5 and 0x8f or 0x15
  if base==0x4012 and i==3 and amount~=2 then glyph=0x11 end
  cell(base-i,glyph,amount==0 and 0x19 or palette)
  fill=math.max(fill-8,0)
 end
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0}) do taps[#taps+1]=mem:install_read_tap(a,a+7,"meter_trap_"..a,function()traps=traps+1 end) end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then if frame-started>30 then failures[#failures+1]="stalled at"..cpu.state.PC.value;finish() end;return end
 if frame-started<3 then return end
 local c=cases[index]
 check(cpu.state.SP.value==0x4fc0,"stack imbalance");check(traps==0,"decoder trap accessed")
 if phase=="load" then
  duration=rw(0x4dbd)
  if c.mode>=2 and not (c.state and c.state>=0x1f and c.state<=0x23) then
   expect_meter(0x4012,0x1f,c.n<5 and 8 or c.n<18 and 13 or c.n<36 and 18 or 21,1)
   local seconds=c.n==0 and 6 or c.n<3 and 5 or c.n<5 and 4 or c.n<9 and 3 or c.n<18 and 2 or c.n<27 and 1 or 0
   check(duration==(seconds==0 and 1 or seconds*120),"board-table energizer duration")
   expect_meter(0x400e,0x24,(c.mode==2 and 24 or math.min(24,math.floor(duration/30))),5)
  end -- native life writer must preserve the meters drawn by real070E hook
  if c.duration then word(0x4dbd,c.duration);duration=c.duration end
  -- These state flags must never turn a board-stat meter into a live countdown
  -- or Blinky/blue-speed indicator. Leave real full-duration4DBD unchanged.
  mem:write_u8(0x4da6,c.n%2);mem:write_u8(0x4db6,c.n%2);mem:write_u8(0x4db7,(c.n+1)%2);word(0x4dcb,c.n+17)
  before=hex(0x4d00,0x200);video=hex(0x4000,0x800);ix=cpu.state.IX.value;iy=cpu.state.IY.value
  phase="render";run({0,0xf3,0xcd,0xfd,0x22});return
 end
 check(hex(0x4d00,0x200)==before,"HUD modified gameplay RAM")
 check(cpu.state.IX.value==ix and cpu.state.IY.value==iy,"HUD modified index registers")
 local speed=c.n<5 and 8 or c.n<18 and 13 or c.n<36 and 18 or 21;local energy=math.min(24,math.floor(duration/30))
 if c.mode>=2 and not (c.state and c.state>=0x1f and c.state<=0x23) then expect_meter(0x4012,0x1f,speed,1);expect_meter(0x400e,0x24,(c.mode==2 and 24 or energy),5)
 else check(mem:read_u8(0x4012)==0x40 and mem:read_u8(0x400e)==0x40,"meters leaked outside gameplay") end
 local after=hex(0x4000,0x800)
 if c.state and c.state>=0x1f and c.state<=0x23 then check(after==video,"intermission gate wrote video/color RAM") end
 for i=0,0x7ff do
  if before==nil then break end
  local a=0x4000+i;local allowed=(a>=0x4002 and a<=0x4012) or (a>=0x4022 and a<=0x4032) or (a>=0x4402 and a<=0x4412) or (a>=0x4422 and a<=0x4432)
  if not allowed then check(video:sub(2*i+1,2*i+2)==after:sub(2*i+1,2*i+2),"HUD write escaped fixed history/meters") end
 end
 local snapshot=""
 if c.mode==3 and c.player==0 and (c.n<21 or c.n==26 or c.n==27 or c.n==29 or c.n==35 or c.n==36 or c.n==37 or c.n==45 or c.n==55 or c.n==56 or c.n==255) and not c.duration and not c.state then snapshot="meters-board-"..(c.n+1)..".png";screen:snapshot(snapshot) end
 records[#records+1]=string.format('{"board":%d,"player":%d,"lives":%d,"mode":%d,"state":%d,"duration":%d,"speed_pixels":%d,"energy_pixels":%d,"snapshot":"%s"}',c.n+1,c.player,c.lives,c.mode,c.state or 2,duration,speed,energy,snapshot)
 begin()
end,"frame")
