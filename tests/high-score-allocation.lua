-- Read/write discovery only; runs the unchanged source-built predecessor.
local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local frame,reads,writes,taps,glyph_writes=0,{},{},{},{}
local enabled=false
local function note(t,a)
 local k=string.format('%04x@%04x',a,cpu.state.PC.value)
 t[k]=(t[k]or 0)+1
end
emu.register_frame_done(function()
 frame=frame+1
 if frame~=1 then return end
 taps[#taps+1]=mem:install_read_tap(0x3ff8,0x3fff,'hss_decoder_on',function()enabled=true end)
 for _,a in ipairs({0x38,0x3b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do
  taps[#taps+1]=mem:install_read_tap(a,a+7,'hss_decoder_off_'..a,function()enabled=false end)
 end
 taps[#taps+1]=mem:install_read_tap(0xbc80,0xbcdd,'hss_legacy_music',function(a)note(reads,a)end)
 taps[#taps+1]=mem:install_read_tap(0x3c80,0x3cdd,'hss_disabled_legacy_music',function(a)if not enabled then note(reads,a)end end)
 taps[#taps+1]=mem:install_read_tap(0xbbb0,0xbbff,'hss_legacy_intro_music',function(a)note(reads,a)end)
 taps[#taps+1]=mem:install_read_tap(0x3bb0,0x3bff,'hss_disabled_legacy_intro',function(a)if not enabled then note(reads,a)end end)
 taps[#taps+1]=mem:install_read_tap(0xbb30,0xbb7f,'hss_legacy_effects',function(a)note(reads,a)end)
 taps[#taps+1]=mem:install_read_tap(0x3b30,0x3b7f,'hss_disabled_legacy_effects',function(a)if not enabled then note(reads,a)end end)
 taps[#taps+1]=mem:install_read_tap(0xbb90,0xbb9f,'hss_unused_effects',function(a)note(reads,a)end)
 taps[#taps+1]=mem:install_read_tap(0x3b90,0x3b9f,'hss_disabled_unused_effects',function(a)if not enabled then note(reads,a)end end)
 for _,s in ipairs({{0x039d,0x03c7},{0x0580,0x0584},{0x0593,0x05e4},{0x15b7,0x15e5},{0x1687,0x171c},{0x37c7,0x37fc},{0x39a3,0x39af},{0x39d2,0x3a4e},{0x3e4f,0x3e5b},{0x3d00,0x3da4}})do
  taps[#taps+1]=mem:install_read_tap(s[1],s[2],'hss_candidate_'..s[1],function(a)note(reads,a)end)
 end
 taps[#taps+1]=mem:install_write_tap(0x4000,0x43ff,'hss_arrow_character_audit',function(a,v)
  local k=string.format('%02x@%04x',v,cpu.state.PC.value)
  glyph_writes[k]=(glyph_writes[k]or 0)+1
 end)
 for _,s in ipairs({{0x4c44,0x4c7f},{0x4fd2,0x4fef}})do
  taps[#taps+1]=mem:install_write_tap(s[1],s[2],'hss_ram_'..s[1],function(a)note(writes,a)end)
 end
end,'frame')
emu.register_stop(function()
 local f=assert(io.open('high-score-allocation.json','w'))
 f:write(string.format('{"audit_version":9,"frames":%d',frame))
 for name,t in pairs({reads=reads,writes=writes,glyph_writes=glyph_writes})do
  f:write(',"'..name..'":{');local sep=''
  for k,n in pairs(t)do f:write(sep..string.format('%q:%d',k,n));sep=',' end
  f:write('}')
 end
 f:write('}');f:close()
end)
local scenario=os.getenv('MSPAC_CONTINUE_AUDIT')or'boards'
local path=root..'/tests/'..({boards='board-start-colors',fruit='hybrid-fruit',service='attract-instructions'})[scenario]..'.lua'
local f=assert(io.open(path));local source=f:read('*a');f:close()
if scenario=='boards'then
 for _,n in ipairs({760,764,800,804,1000})do source=source:gsub('frame=='..n..'([^0-9])','frame=='..(n+10000)..'%1')end
 source=source:gsub('frame<1000','frame<11000')
end
assert(load(source,'@'..path))()
