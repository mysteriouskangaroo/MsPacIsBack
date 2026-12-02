-- Read-only sound tracing around the existing real-IRQ fruit lifecycle cases.
-- Only the existing fixture seeds scenario RAM; no shipped ROM changes.
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local frame,events,ticks,taps,releases=0,{},{},{},{}
local function hex(a,n)local t={};for i=0,n-1 do t[#t+1]=string.format('%02x',mem:read_u8(a+i))end;return table.concat(t)end
emu.register_frame_done(function()
 frame=frame+1
 if frame==2 then
  taps[#taps+1]=mem:install_read_tap(0x8787,0x8787,'fruit_sound_release',function()
   if fruit_sound_case then releases[#releases+1]=string.format('{"frame":%d,"case":%d,"requests":%d}',frame,fruit_sound_case,mem:read_u8(0x4ebc))end
  end)
  for _,a in ipairs({0x4ebc,0x4ebe,0x4ec4})do
   taps[#taps+1]=mem:install_write_tap(a,a,'fruit_sound_'..a,function(address,value)
    if fruit_sound_case and(value~=mem:read_u8(address)or cpu.state.PC.value==0x19cd)then
     events[#events+1]=string.format('{"frame":%d,"case":%d,"address":%d,"old":%d,"value":%d,"pc":%d,"voice":"%s"}',frame,fruit_sound_case,address,mem:read_u8(address),value,cpu.state.PC.value,hex(0x4ebc,16))
    end
   end)
  end
 end
 if fruit_sound_case and mem:read_u8(0x4ebe)==4 then
  ticks[#ticks+1]=string.format('{"frame":%d,"case":%d,"voice":"%s","output":"%s"}',frame,fruit_sound_case,hex(0x4ebc,16),hex(0x4e97,5))
 end
end,'frame')
emu.register_stop(function()
 local f=assert(io.open('fruit-sound-trace.json','w'))
 f:write('{"events":['..table.concat(events,',')..'],"ticks":['..table.concat(ticks,',')..'],"releases":['..table.concat(releases,',')..']}');f:close()
end)
local root=debug.getinfo(1,'S').source:sub(2):gsub('\\','/'):match('^(.*)/tests/[^/]+$')
local path=root..'/tests/fruit-popup.lua';local f=assert(io.open(path));local source=f:read('*a');f:close()
source=source:gsub('local c=cases%[index%];started=frame','local c=cases[index];fruit_sound_case=index;started=frame')
if os.getenv('MSPAC_FRUIT_SOUND_FULL')~='1'then
 source=source:gsub('local frame,index,phase,started=',[[do
 local selected={}
 for _,c in ipairs(cases)do
  if(c.level==0 or c.level==7 or c.level==29)and(c.action=='collect'or c.action=='none')and(c.delay==0 or c.delay==8 or c.delay==15)then selected[#selected+1]=c end
 end
 cases=selected
end
local frame,index,phase,started=]])
end
assert(load(source,'@'..path))()
