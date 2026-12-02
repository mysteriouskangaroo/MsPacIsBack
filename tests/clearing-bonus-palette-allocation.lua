-- Read-only evidence for retired Pac-Man-only attract dispatch words0420-045E.
local mem=manager.machine.devices[':maincpu'].spaces.program
local frame,reads,tap=0,0,nil
local hits={}
emu.register_frame_done(function()
 frame=frame+1
 if frame==2 then tap=mem:install_read_tap(0x0420,0x045e,'retired_attract_table',function(a)if frame>700 then reads=reads+1;hits[#hits+1]=string.format('{"address":%d,"pc":%d,"frame":%d}',a,manager.machine.devices[':maincpu'].state.PC.value,frame)end end)end
end,'frame')
emu.register_stop(function()
 local f=assert(io.open('clearing-bonus-palette-allocation-result.json','w'))
 f:write('{"passed":'..tostring(reads==0)..',"frames":'..frame..',"reads":'..reads..',"hits":['..table.concat(hits,',')..']}');f:close()
end)
local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local f=assert(io.open(root..'/tests/board-start-colors.lua','r'));local source=f:read('*a');f:close()
for _,n in ipairs({760,764,800,804,1000})do source=source:gsub('frame=='..n..'([^0-9])','frame=='..(n+10000)..'%1')end
source=source:gsub('frame<1000','frame<11000')
source=source:gsub('frame>=60000','frame>=70000')
assert(load(source,'@'..root..'/tests/board-start-colors.lua'))()
