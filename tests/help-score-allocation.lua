-- Audit the preserved SOURCE-BUILT pre-instruction package. A full histogram
-- covers10000 attract frames and93 actual board transitions/all intermissions.
-- Keep the tap alive and install after reset, which discards earlier taps.
local mem=manager.machine.devices[":maincpu"].spaces.program
local histogram,tap,frame={},nil,0
emu.register_frame_done(function()
 frame=frame+1
 if frame==2 then
  tap=mem:install_write_tap(0x4000,0x43ff,"help_score_candidates",function(_,data)
   if frame>700 then histogram[data]=(histogram[data] or 0)+1 end
  end)
 end
end,"frame")
emu.register_stop(function()
 local f=assert(io.open("help-score-allocation.json","w"))
 f:write('{"frames":'..frame..',"glyph_writes":{')
 for i=0,255 do
  if i>0 then f:write(",") end
  f:write(string.format('"%02x":%d',i,histogram[i] or 0))
 end
 f:write("}}\n");f:close()
end)
local root=assert(os.getenv("MSPAC_PROJECT_ROOT"))
local f=assert(io.open(root.."/tests/board-start-colors.lua","r"))
local source=f:read("*a");f:close()
-- Delay the ordinary real coin/start inputs by10000 frames; retain all93
-- transitions, color/glyph checks, and intermission handoffs unchanged.
for _,n in ipairs({760,764,800,804,1000}) do
 source=source:gsub("frame=="..n.."([^0-9])","frame=="..(n+10000).."%1")
end
source=source:gsub("frame<1000","frame<11000")
assert(load(source,"board-start-colors"))()
