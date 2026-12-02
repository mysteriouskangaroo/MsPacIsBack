-- Read-only allocation evidence against the preserved source-built predecessor.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local frame,history,sound,glyph,controls=0,0,0,0,0
local taps={}
local function install()
taps={mem:install_read_tap(0x3b08,0x3b29,"old_history_candidate",function()if frame>700 then history=history+1 end end),
 mem:install_read_tap(0x3ce0,0x3cff,"sound_padding_candidate",function()if frame>700 then sound=sound+1 end end),
 mem:install_write_tap(0x4000,0x43ff,"question_candidate",function(_,v)if frame>700 and v==0x26 then glyph=glyph+1 end end),
 mem:install_read_tap(0xb630,0xb640,"native_ms_intro_control",function()if frame>700 then controls=controls+1 end end)}
end
emu.register_frame_done(function()
 frame=frame+1;if frame==800 then install()end
 assert(frame<800 or #taps==4) -- retain notifier handles through the callbacks.
 if frame==70000 then manager.machine:exit()end
end,"frame")
emu.register_stop(function()
 local f=assert(io.open("attract-challenge-allocation.json","w"))
 f:write(string.format('{"frames":%d,"history_reads":%d,"sound_padding_reads":%d,"question_glyph_writes":%d,"intro_control_reads":%d}',frame,history,sound,glyph,controls));f:close()
end)
local root=assert(os.getenv("MSPAC_PROJECT_ROOT"))
local scenario=os.getenv("MSPAC_CHALLENGE_AUDIT_SCENARIO")or"boards"
local path=root.."/tests/"..(scenario=="boards"and"board-start-colors"or scenario=="fruit"and"fruit-popup"or"attract-instructions")..".lua"
local f=assert(io.open(path));local source=f:read("*a");f:close()
if scenario=="boards"then
 for _,n in ipairs({760,764,800,804,1000})do source=source:gsub("frame=="..n.."([^0-9])","frame=="..(n+10000).."%1")end
 source=source:gsub("frame<1000","frame<11000")
end
assert(load(source,"@"..path))()
