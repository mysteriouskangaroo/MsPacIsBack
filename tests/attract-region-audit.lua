-- Read-only baseline allocation audit; real boot, attract, coin/start and service.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local taps,events={},{}
local frame,high_reads,disabled_reads,legacy_reads=0,0,0,0
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local service=manager.machine.ioport.ports[":IN1"].fields["Service Mode"]
local function record(kind,address)
 if #events<30 then events[#events+1]=string.format('{"kind":"%s","address":%d,"pc":%d,"frame":%d}',kind,address,cpu.state.PC.value,frame) end
end
taps[1]=mem:install_read_tap(0xb400,0xb6a4,"instruction_text_candidate",function(offset)
 high_reads=high_reads+1;record("high",offset)
end)
taps[2]=mem:install_read_tap(0x3400,0x36a4,"instruction_text_disabled_candidate",function(offset)
 if mem:read_u8(0x3e5c)~=0x3a then disabled_reads=disabled_reads+1;record("disabled",offset) end
end)
taps[3]=mem:install_read_tap(0x0471,0x057b,"legacy_attract_candidate",function(offset)
 -- The native startup checksum must and does read this block as data.
 if cpu.state.PC.value<0x3000 or cpu.state.PC.value>=0x3031 then legacy_reads=legacy_reads+1;record("legacy",offset) end
end)
emu.register_frame_done(function()
 frame=frame+1
 if frame==10000 then coin:set_value(1) end
 if frame==10004 then coin:set_value(0) end
 if frame==10040 then start:set_value(1) end
 if frame==10044 then start:set_value(0) end
 if frame==11000 then assert(service,"Service Mode field missing");service:set_value(1) end
 if frame==11700 then service:set_value(0) end
 if frame==12300 then
  local f=assert(io.open("attract-region-audit.json","w"))
  f:write(string.format('{"frames":%d,"high_reads":%d,"disabled_reads":%d,"legacy_reads":%d,"events":[%s]}',frame,high_reads,disabled_reads,legacy_reads,table.concat(events,",")));f:close()
  manager.machine:exit()
 end
end,"frame")
