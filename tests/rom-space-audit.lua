-- Read-only ROM-ownership evidence against the exact current source-built set.
-- The reused scenarios may seed game RAM; this wrapper never writes ROM or RAM.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local frame,taps,hits=0,{},{}
local controls={help_text=0,fruit_release=0,fruit_helper=0}
local function note(address)
 local h=hits[address]
 if not h then h={count=0,pcs={}};hits[address]=h end
 h.count=h.count+1
 local pc=cpu.state.PC.value
 if #h.pcs<4 then
  for _,p in ipairs(h.pcs)do if p==pc then return end end
  h.pcs[#h.pcs+1]=pc
 end
end
-- In both banks high B000 is raw6J. Low3000 is6J ONLY while decoding is off.
-- Probe3E5C is outside both taps: current U7=3A, physical6J=C3.
-- Access has no decoder-latch side effects; never probe a decoder trap.
local function install()
 taps[1]=mem:install_read_tap(0xb6a5,0xbe5b,"space_high_6j",function(a)note(a-0x8000)end)
 taps[2]=mem:install_read_tap(0x36a5,0x3e5b,"space_disabled_6j",function(a)
  if mem:read_u8(0x3e5c)==0xc3 then note(a)end
 end)
 taps[3]=mem:install_read_tap(0xb580,0xb625,"space_control_text",function()controls.help_text=controls.help_text+1 end)
 taps[4]=mem:install_read_tap(0x8784,0x8784,"space_control_release",function()controls.fruit_release=controls.fruit_release+1 end)
 taps[5]=mem:install_read_tap(0xbce0,0xbce0,"space_control_helper",function()controls.fruit_helper=controls.fruit_helper+1 end)
end
emu.register_frame_done(function()frame=frame+1;if frame==2 then install()end end,"frame")
emu.register_stop(function()
 local entries={}
 for a=0x36a5,0x3e5b do
  local h=hits[a]
  if h then entries[#entries+1]=string.format('"%d":{"count":%d,"pcs":[%s]}',a,h.count,table.concat(h.pcs,","))end
 end
 local f=assert(io.open("rom-space-reads.json","w"))
 f:write(string.format('{"frames":%d,"controls":{"help_text":%d,"fruit_release":%d,"fruit_helper":%d},"physical_6j_reads":{%s}}',frame,controls.help_text,controls.fruit_release,controls.fruit_helper,table.concat(entries,",")))
 f:close()
end)
local root=assert(os.getenv("MSPAC_PROJECT_ROOT"))
local scenario=os.getenv("MSPAC_SPACE_SCENARIO")or"boards"
local filename=scenario=="boards"and"board-start-colors"or scenario=="fruit"and"fruit-popup"or"attract-instructions"
local f=assert(io.open(root.."/tests/"..filename..".lua","r"))
local source=f:read("*a");f:close()
if scenario=="boards" and os.getenv("MSPAC_SPACE_HYBRID")~="1" then
 for _,n in ipairs({760,764,800,804,1000})do source=source:gsub("frame=="..n.."([^0-9])","frame=="..(n+10000).."%1")end
 source=source:gsub("frame<1000","frame<11000")
end
assert(load(source,"@"..root.."/tests/"..filename..".lua"))()
