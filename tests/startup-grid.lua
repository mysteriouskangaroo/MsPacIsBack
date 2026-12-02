-- Read-only CPU/video observation, real service switch; no CPU/RAM patches.
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local screen=manager.machine.screens[':screen']
local service=manager.machine.ioport.ports[':IN1'].fields['Service Mode']
local frame,ready,service_ready=0,nil,nil
local grids,taps,failures={}, {},{}
local function hex(a,n)local t={};for i=0,n-1 do t[#t+1]=string.format('%02x',mem:read_u8(a+i))end;return table.concat(t)end
local function finish()
 if #grids~=2 then failures[#failures+1]='expected cold boot and service-exit grids' end
 local f=assert(io.open('startup-grid-result.json','w'))
 f:write('{"passed":'..tostring(#failures==0)..',"frames":'..frame..',"service_seen":'..tostring(service_ready~=nil)..',"service_ready":'..tostring(service_ready or 0)..',"ready":'..tostring(ready or 0)..',"grids":['..table.concat(grids,',')..'],"failures":[')
 for i,s in ipairs(failures)do if i>1 then f:write(',')end;f:write(string.format('%q',s))end
 f:write(']}');f:close();manager.machine:exit()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==1 then
  taps[#taps+1]=mem:install_read_tap(0x327c,0x327c,'native_grid_complete',function()ready=frame end)
  taps[#taps+1]=mem:install_read_tap(0x3188,0x3188,'native_service_loop',function()if frame>1000 and not service_ready then service_ready=frame end end)
 end
 -- Service is a toggle: pulse once to enter, pulse again to leave.
 if frame==1000 then service:set_value(1)elseif frame==1004 then service:set_value(0)end
 if service_ready and frame==service_ready+60 then service:set_value(1)elseif service_ready and frame==service_ready+64 then service:set_value(0)end
 if ready and frame==ready+1 then screen:snapshot('grid-warmup.png')end
 if ready and frame==ready+3 then
  local index=#grids+1;screen:snapshot('grid-'..index..'.png')
  local counts={};for a=0x4000,0x43ff do local g=mem:read_u8(a);counts[g]=(counts[g]or 0)+1 end
  for _,g in ipairs({0x3c,0x3d,0x3e,0x3f})do if not counts[g]then failures[#failures+1]=string.format('missing native grid tile%02x',g)end end
  grids[#grids+1]=string.format('{"frame":%d,"video":"%s","colors":"%s","pc":%d}',frame,hex(0x4000,1024),hex(0x4400,1024),cpu.state.PC.value)
  if #grids==2 then finish()end
 end
 if frame>=4000 then failures[#failures+1]='startup/service grid timeout';finish()end
end,'frame')
