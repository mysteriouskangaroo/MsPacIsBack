-- Read-only evidence against the retained source-built package, from cold boot.
local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local frame,enabled,controls,reads,taps=0,false,0,{},{}
local function note(a)
 local key=string.format('%04x@%04x',a,cpu.state.PC.value)
 reads[key]=(reads[key]or 0)+1
end
emu.register_frame_done(function()
 frame=frame+1
 if frame~=1 then return end
 taps[#taps+1]=mem:install_read_tap(0x3ff8,0x3fff,'decoder_on',function()enabled=true end)
 for _,a in ipairs({0x38,0x3b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do
  taps[#taps+1]=mem:install_read_tap(a,a+7,'decoder_off_'..a,function()enabled=false end)
 end
 for _,span in ipairs({{0xb92a,0xb9d1},{0xba4f,0xbae1}})do
  taps[#taps+1]=mem:install_read_tap(span[1],span[2],'high_copy_'..span[1],function(a)note(a)end)
  taps[#taps+1]=mem:install_read_tap(span[1]-0x8000,span[2]-0x8000,'disabled_copy_'..span[1],function(a)if not enabled then note(a)end end)
 end
 taps[#taps+1]=mem:install_read_tap(0x94bd,0x94bd,'geometry_control',function()controls=controls+1 end)
end,'frame')
emu.register_stop(function()
 local f=assert(io.open('continue-allocation.json','w'))
 f:write(string.format('{"frames":%d,"controls":%d,"reads":{',frame,controls));local sep=''
 for k,n in pairs(reads)do f:write(sep..string.format('%q:%d',k,n));sep=',' end
 f:write('}}');f:close()
end)
local scenario=os.getenv('MSPAC_CONTINUE_AUDIT')or'boards'
local path=root..'/tests/'..({boards='board-start-colors',fruit='hybrid-fruit',service='attract-instructions'})[scenario]..'.lua'
local f=assert(io.open(path));local source=f:read('*a');f:close()
if scenario=='boards'then
 for _,n in ipairs({760,764,800,804,1000})do source=source:gsub('frame=='..n..'([^0-9])','frame=='..(n+10000)..'%1')end
 source=source:gsub('frame<1000','frame<11000')
end
assert(load(source,'@'..path))()
