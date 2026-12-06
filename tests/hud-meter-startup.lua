-- Real coin/start only: cover the first READY pause, before native070E loads.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local screen=manager.machine.screens[":screen"]
local players=tonumber(os.getenv("MSPAC_HUD_PLAYERS") or "1")
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields[players==2 and "2 Players Start" or "1 Player Start"]
local frame,ready_frames,meter_frames,first_ready,first_active=0,0,0,0,0
local failures={}
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=s.." at frame"..frame end end
local function finish()
 check(first_ready>0,"initial READY never appeared");check(ready_frames>=30,"opening READY pause not covered");check(first_active>first_ready,"active game never started")
 local e={};for _,s in ipairs(failures) do e[#e+1]=string.format("%q",s) end
 local f=assert(io.open("hud-meter-startup-result.json","w"));f:write(string.format('{"passed":%s,"players":%d,"first_ready":%d,"ready_frames":%d,"meter_frames":%d,"first_active":%d,"failures":[%s]}',tostring(#failures==0),players,first_ready,ready_frames,meter_frames,first_active,table.concat(e,",")));f:close();manager.machine:exit()
end
local function meters()
 local expected={{0x4012,0x29,1},{0x4011,0x28,1},{0x4010,0x28,0x19},{0x400f,0x2e,0x19},{0x400e,0x2a,5},{0x400d,0x28,5},{0x400c,0x28,5},{0x400b,0x28,5},{0x4032,0x8d,1},{0x4031,0x8c,1},{0x4030,0x8c,0x19},{0x402f,0xaf,0x19},{0x402e,0x8e,5},{0x402d,0x8c,5},{0x402c,0x8c,5},{0x402b,0x8c,5}}
 check(mem:read_u8(0x4006)==0x53 and mem:read_u8(0x4002)==0x45,"STAGE heading missing")
 check(mem:read_u8(0x4025)==0 and mem:read_u8(0x4024)==1,"initial STAGE01 missing")
 for _,c in ipairs(expected) do check(mem:read_u8(c[1])==c[2],"wrong/missing initial meter tile");check(mem:read_u8(c[1]+0x400)==c[3],"wrong initial meter color") end
 for _,a in ipairs({0x402a,0x4033}) do check(mem:read_u8(a)==0x40,"stale credit digit in meter padding") end
 check(mem:read_u8(0x4e13)==0,"initial board changed")
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 or (players==2 and frame==775) then coin:set_value(1) elseif frame==764 or (players==2 and frame==779) then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
 if mem:read_u8(0x4e00)==2 and mem:read_u8(0x4e03)==3 and mem:read_u8(0x4252)==string.byte("R") then
  ready_frames=ready_frames+1;meters()
  if first_ready==0 then first_ready=frame;screen:snapshot("initial-ready.png") end
 end
 if first_ready>0 then meter_frames=meter_frames+1;meters() end
 if mem:read_u8(0x4e00)==3 and mem:read_u8(0x4e04)==3 then first_active=frame;meters();screen:snapshot("first-active.png");finish() end
 if frame>=1800 then finish() end
end,"frame")
