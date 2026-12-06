-- Read-only pre-change audit. These table contents were replaced by the keyed
-- selector; their ADDRESSES remain identifiers and must stay unchanged.
local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local spans={{0x8800,0x8807},{0x9474,0x947b},{0x9499,0x94a0},{0x94b5,0x94bc},
 {0x951c,0x9523},{0x9578,0x957f},{0x95df,0x95e2}}
if os.getenv('MSPAC_GEOMETRY_AUDIT_DISTINCTIVE')=='1'then spans={{0x87f8,0x87ff},{0x97f8,0x97ff},{0xbe4f,0xbe5b}}end
if os.getenv('MSPAC_STAGE_HUD_AUDIT')=='1'then spans={{0x38d6,0x3909}}end
local frame,controls,reads,taps=0,0,{},{}
emu.register_frame_done(function()
 frame=frame+1
 if frame==1 then
  for _,s in ipairs(spans)do taps[#taps+1]=mem:install_read_tap(s[1],s[2],'retired_geometry_words_'..s[1],function(a)
   local key=string.format('%04x@%04x',a,cpu.state.PC.value);reads[key]=(reads[key]or 0)+1
  end)end
  taps[#taps+1]=mem:install_read_tap(0x94bd,0x94bd,'live_geometry_lookup',function()controls=controls+1 end)
 end
end,'frame')
emu.register_stop(function()
 local f=assert(io.open('fruit-table-allocation.json','w'))
 f:write('{"frames":'..frame..',"controls":'..controls..',"reads":{');local sep=''
 for a,n in pairs(reads)do f:write(sep..string.format('"%s":%d',a,n));sep=',' end
 f:write('}}');f:close()
end)
local scenario=os.getenv('MSPAC_FRUIT_TABLE_AUDIT')or'boards'
local path=root..'/tests/'..({boards='board-start-colors',fruit='hybrid-fruit',service='attract-instructions'})[scenario]..'.lua'
local f=assert(io.open(path));local source=f:read('*a');f:close()
-- Expectations must describe the saved package, even after current generation
-- changes pointer locations or adds scenic waypoints to the ordinary fixture.
source=source:gsub('local hybrid_root=[^\r\n]+', 'local hybrid_root='..string.format('%q',root..'/src/mspac-is-back/build/'..(os.getenv('MSPAC_GEOMETRY_AUDIT_BASE')or'scenic-fruit-baseline')))
if scenario=='boards'then
 for _,n in ipairs({760,764,800,804,1000})do source=source:gsub('frame=='..n..'([^0-9])','frame=='..(n+10000)..'%1')end
 source=source:gsub('frame<1000','frame<11000')
end
assert(load(source,'@'..path))()
