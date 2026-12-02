-- Read-use audit of SOURCE-BUILT pre-fix padding, not original ROM inputs.
local mem=manager.machine.devices[":maincpu"].spaces.program
local frame,reads=0,0;local tap
emu.register_frame_done(function()
 frame=frame+1
 if frame==2 then tap=mem:install_read_tap(0xbce0,0xbcff,"fruit_helper_padding_audit",function()if frame>700 then reads=reads+1 end end)end
end,"frame")
emu.register_stop(function()
 local f=assert(io.open("fruit-popup-allocation-result.json","w"));f:write('{"passed":'..tostring(reads==0)..',"frames":'..frame..',"reads":'..reads..',"failures":[]}');f:close()
end)
local root=assert(os.getenv("MSPAC_PROJECT_ROOT"))
local f=assert(io.open(root.."/tests/board-start-colors.lua","r"));local source=f:read("*a");f:close()
-- Keep10000 unseeded attract frames, then all93 real board starts/cutscenes.
for _,n in ipairs({760,764,800,804,1000})do source=source:gsub("frame=="..n.."([^0-9])","frame=="..(n+10000).."%1")end
source=source:gsub("frame<1000","frame<11000")
assert(load(source,"board-start-colors"))()
