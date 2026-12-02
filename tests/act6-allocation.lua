-- Read-only allocation audit against the retained source-built pre-update finale.
-- Three real fixture flows provide attract/54-board/all-scene,fruit and service coverage.
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local frame,reads,writes,controls=0,{},{},0
local writers={}
local taps={}
local function install()
 taps[#taps+1]=mem:install_read_tap(0x3818,0x38bb,'unused_native_text',function(a)if frame>800 then reads[a]=(reads[a]or 0)+1 end end)
 taps[#taps+1]=mem:install_read_tap(0x37fd,0x3817,'live_title_control',function()if frame>800 then controls=controls+1 end end)
 taps[#taps+1]=mem:install_write_tap(0x4000,0x43ff,'legacy_glyph_candidates',function(a,v)if frame>800 and (v==0x27 or v==0x3c or v==0x3d or v==0x3e or v==0x77 or v==0x8f) then writes[v]=(writes[v]or 0)+1;local key=string.format('%02x:%04x',v,cpu.state.PC.value);writers[key]=(writers[key]or 0)+1 end end)
end
emu.register_frame_done(function()frame=frame+1;if frame==800 then install()end end,'frame')
emu.register_stop(function()
 local f=assert(io.open('celebration-allocation.json','w'));f:write('{"frames":'..frame..',"controls":'..controls..',"reads":{');local sep='';for a,n in pairs(reads)do f:write(sep..string.format('"%04x":%d',a,n));sep=',' end;f:write('},"glyph_writes":{');sep='';for a,n in pairs(writes)do f:write(sep..string.format('"%02x":%d',a,n));sep=',' end;f:write('},\"writers\":{');sep='';for k,n in pairs(writers)do f:write(sep..string.format('\"%s\":%d',k,n));sep=',' end;f:write('}}');f:close()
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
