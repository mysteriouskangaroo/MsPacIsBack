-- Real coin/start and native last-life/game-over/credit/restart paths. Only
-- final-life state and remaining credits are seeded after actual active play.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local players=tonumber(os.getenv("MSPAC_HUD_PLAYERS") or "1")
local credits=tonumber(os.getenv("MSPAC_HUD_END_CREDITS") or "0")
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields[players==2 and "2 Players Start" or "1 Player Start"]
local frame,phase,credit_drawn,returned,ready_frames,clear_writes=0,0,0,0,0,0
local failures,taps,allowed={},{},{}
for row=0,1 do for a=0x4002+row*32,0x4012+row*32 do allowed[a]=0x40;allowed[a+0x400]=0 end end
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=s.." at frame"..frame end end
local function hidden()
 for address,value in pairs(allowed) do check(mem:read_u8(address)==value,"meter not cleared before credits") end
end
local function visible()
 for address,glyph in pairs({[0x4012]=0x29,[0x400e]=0x2a,[0x4032]=0x8d,[0x402e]=0x8e}) do check(mem:read_u8(address)==glyph,"centered meter not restored on restart READY") end
end
local function finish()
 check(credit_drawn>0,"game-over credit writer not reached")
 check(clear_writes==136,"expected68 writes for offer and68 for final credits")
 check(returned>credit_drawn,"game did not return to attract/credit selection")
 check(ready_frames>=30,"restart READY pause missing")
 local errors={};for _,s in ipairs(failures) do errors[#errors+1]=string.format("%q",s) end
 local f=assert(io.open("hud-meter-game-over-result.json","w"))
 f:write(string.format('{"passed":%s,"players":%d,"remaining_credits":%d,"credit_frame":%d,"return_frame":%d,"restart_ready_frames":%d,"clear_writes":%d,"failures":[%s]}',tostring(#failures==0),players,credits,credit_drawn,returned,ready_frames,clear_writes,table.concat(errors,",")));f:close();manager.machine:exit()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==2 then
  taps[1]=mem:install_write_tap(0x4000,0x47ff,"game_over_meter_cleanup",function(a,data)
   local pc=cpu.state.PC.value
   if phase==1 and pc>=0x0500 and pc<0x0530 then clear_writes=clear_writes+1;check(allowed[a]==data,"cleanup escaped meter rectangle") end
  end)
  taps[2]=mem:install_read_tap(0x2ba1,0x2ba1,"native_game_over_credits",function()
   if phase==1 and mem:read_u8(0x4e00)==3 and mem:read_u8(0x4e04)==6 then hidden();credit_drawn=frame end
  end)
 end
 if frame==760 or (players==2 and frame==775) then coin:set_value(1)
 elseif frame==764 or (players==2 and frame==779) then coin:set_value(0)
 elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 local mode,state=mem:read_u8(0x4e00),mem:read_u8(0x4e04)
 if phase==0 and mode==3 and state==3 then
  visible();screen:snapshot("before-game-over.png")
  mem:write_u8(0x4e14,0);mem:write_u8(0x4e15,0);mem:write_u8(0x4e42,0)
  mem:write_u8(0x4e6e,credits);if credits==255 then mem:write_u8(0x4e6b,0) end
  mem:write_u8(0x4e04,4);phase=1
 elseif phase==1 and credit_drawn>0 then
  hidden()
  if frame==credit_drawn+2 then screen:snapshot("game-over-credits.png") end
  if returned==0 and (mode==1 or mode==2) then returned=frame;screen:snapshot("return-to-credits.png") end
  if returned>0 then
   local elapsed=frame-returned
   if elapsed==180 or (players==2 and elapsed==195) then coin:set_value(1)
   elseif elapsed==184 or (players==2 and elapsed==199) then coin:set_value(0)
   elseif elapsed==240 then start:set_value(1);phase=2 end
  end
 elseif phase==2 then
  if frame==returned+244 then start:set_value(0) end
  if mode==2 and mem:read_u8(0x4e03)==3 and mem:read_u8(0x4252)==string.byte("R") then
   visible();ready_frames=ready_frames+1
   if ready_frames==1 then screen:snapshot("restart-ready.png") end
  end
  if mode==3 and state==3 then visible();finish() end
 end
 if frame>=4000 then failures[#failures+1]="game-over/restart timeout";finish() end
end,"frame")
