-- Read-only allocation audit against the source-built predecessor.
local mem=manager.machine.devices[':maincpu'].spaces.program
local frame,taps=0,{}
local candidates={[4]=true,[6]=true,[8]=true,[10]=true}
local tile_writes,sprite_writes,diagnostic_writes=0,0,0
local hits={};local cpu=manager.machine.devices[':maincpu']
-- Canonical disabled-bank304F LD(HL),A deliberately tests all RAM patterns.
-- Its write tap sees PC3050; this is not a rendered palette allocation.
local function diagnostic()local pc=cpu.state.PC.value;return pc==0x3050 and mem:read_u8(0x3e5c)==0xc3 end
emu.register_frame_done(function()
 frame=frame+1
 if frame==2 then
  taps[1]=mem:install_write_tap(0x4400,0x47ff,'blink_spare_tile_palettes',function(_,data)
   if frame>700 and candidates[data&31] then if diagnostic()then diagnostic_writes=diagnostic_writes+1 else tile_writes=tile_writes+1;if #hits<8 then hits[#hits+1]=cpu.state.PC.value end end end
  end)
  taps[2]=mem:install_write_tap(0x4ff0,0x4fff,'blink_spare_sprite_palettes',function(a,data)
   if frame>700 and a%2==1 and candidates[data&31] then if diagnostic()then diagnostic_writes=diagnostic_writes+1 else sprite_writes=sprite_writes+1;if #hits<8 then hits[#hits+1]=cpu.state.PC.value end end end
  end)
 end
end,'frame')
emu.register_stop(function()
 local f=assert(io.open('blink-palette-allocation-result.json','w'))
 f:write(string.format('{"frames":%d,"candidate_tile_writes":%d,"candidate_sprite_writes":%d,"diagnostic_writes":%d,"other_pcs":[%s],"passed":%s}',frame,tile_writes,sprite_writes,diagnostic_writes,table.concat(hits,","),tostring(tile_writes==0 and sprite_writes==0)))
 f:close()
end)
local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local scenario=os.getenv('MSPAC_BLINK_AUDIT_SCENARIO')or'boards'
local name=scenario=='boards'and'board-start-colors'or'attract-instructions'
local f=assert(io.open(root..'/tests/'..name..'.lua'));local source=f:read('*a');f:close()
if scenario=='boards' then
 for _,n in ipairs({760,764,800,804,1000})do source=source:gsub('frame=='..n..'([^0-9])','frame=='..(n+10000)..'%1')end
 source=source:gsub('frame<1000','frame<11000')
end
assert(load(source,'@'..root..'/tests/'..name..'.lua'))()
