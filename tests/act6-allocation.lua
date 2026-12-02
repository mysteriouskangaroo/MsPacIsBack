-- Read-only allocation audit against the retained source-built pre-update finale.
-- Observe from first frame, including the cold-boot grid. Exclude only the
-- native RAM-test pattern store304F/PC3050, which is not character rendering.
-- Three real fixture flows provide attract/54-board/all-scene,fruit and service coverage.
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local frame,reads,writes,controls=0,{},{},0
local writers={}
local grid_controls=0
local taps={}
local gameover=os.getenv('MSPAC_GAMEOVER_AUDIT')=='1'
local function install()
 taps[#taps+1]=mem:install_read_tap(gameover and 0x38bc or 0x3818,gameover and 0x38db or 0x38bb,'unused_native_text',function(a)if frame>1 then reads[a]=(reads[a]or 0)+1 end end)
 taps[#taps+1]=mem:install_read_tap(0x37fd,0x3817,'live_title_control',function()if frame>1 then controls=controls+1 end end)
 taps[#taps+1]=mem:install_write_tap(0x4000,0x43ff,'live_startup_grid_control',function(a,v)if frame>1 and cpu.state.PC.value~=0x3050 and v>=0x3c and v<=0x3f then grid_controls=grid_controls+1 end end)
 taps[#taps+1]=mem:install_write_tap(0x4000,0x43ff,'legacy_glyph_candidates',function(a,v)if not gameover and frame>1 and cpu.state.PC.value~=0x3050 and (v==0x27 or v==0x11 or v==0x1f or v==0x2f or v==0x77 or v==0x8f) then writes[v]=(writes[v]or 0)+1;local key=string.format('%02x:%04x',v,cpu.state.PC.value);writers[key]=(writers[key]or 0)+1 end end)
end
emu.register_frame_done(function()frame=frame+1;if frame==1 then install()end end,'frame')
emu.register_stop(function()
 local f=assert(io.open('celebration-allocation.json','w'));f:write('{"frames":'..frame..',"grid_controls":'..grid_controls..',"controls":'..controls..',"reads":{');local sep='';for a,n in pairs(reads)do f:write(sep..string.format('"%04x":%d',a,n));sep=',' end;f:write('},"glyph_writes":{');sep='';for a,n in pairs(writes)do f:write(sep..string.format('"%02x":%d',a,n));sep=',' end;f:write('},\"writers\":{');sep='';for k,n in pairs(writers)do f:write(sep..string.format('\"%s\":%d',k,n));sep=',' end;f:write('}}');f:close()
end)
local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local scenario=os.getenv('MSPAC_CELEBRATION_AUDIT')or'boards'
local path=root..'/tests/'..(scenario=='boards'and'board-start-colors'or scenario=='fruit'and'fruit-popup'or'attract-instructions')..'.lua'
local f=assert(io.open(path));local source=f:read('*a');f:close()
if scenario=='boards'then
 for _,n in ipairs({760,764,800,804,1000})do source=source:gsub('frame=='..n..'([^0-9])','frame=='..(n+10000)..'%1')end
 source=source:gsub('frame<1000','frame<11000')
end
assert(load(source,'@'..path))()
