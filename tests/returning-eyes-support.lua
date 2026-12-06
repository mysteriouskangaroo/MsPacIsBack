-- Test-only placements; all pickups, contacts, pauses, returns and regeneration
-- run through the native IRQ/main loop. No ROM patches or runtime dependency.
local M={}
function M.new(mem,hybrid,level,ghost,check,screen)
 local phase,started,pause,second,home,regenerated='first-power',0,0,0,false,false
 local samples,hardware_samples,bad,previous=0,0,0,nil
 local safe,safetile,power,power_pos,second_pos,second_tile
 local other=(ghost+1)%4
 local function position(a,v)mem:write_u16(a,v)end
 local function power_location(index)
  local a=mem:read_u16(hybrid.power_pointer(level)+2*index)
  local h,l=0x20+((a-0x4040)//32),0x20+((a-0x4040)%32)
  return a,((h-0x1e)*8+4)*256+(l-0x20)*8+4,h*256+l
 end
 local function place_player(pos,tile,delta,dir)
  position(0x4d08,pos);position(0x4d39,tile)
  position(0x4d1c,delta);position(0x4d26,delta)
  mem:write_u8(0x4d30,dir);mem:write_u8(0x4d3c,dir);mem:write_u8(0x4d9d,0)
 end
 local function place_ghost(g,pos,tile,delta,dir)
  position(0x4d00+2*g,pos);position(0x4d31+2*g,tile);position(0x4d0a+2*g,tile)
  position(0x4d14+2*g,delta);position(0x4d1e+2*g,delta)
  mem:write_u8(0x4d28+g,dir);mem:write_u8(0x4d2c+g,dir)
  mem:write_u8(0x4da0+g,1);mem:write_u8(0x4dac+g,0)
 end
 local function video(a)return hybrid.rotated(level)and 0x8400-a or a end
 local self={};local hardware={}
 --5062..506D are write-only sprite coordinates; reads alias input ports.
 self.tap=mem:install_write_tap(0x5062,0x506d,'returning_eye_coordinates',function(a,v)hardware[a]=v end)
 function self.begin(frame)
  started=frame;power,power_pos,safetile=power_location(1);safe=power_pos
  -- Later rules intentionally have no useful frightened interval. Seed the
  -- board1 duration so this renderer fixture can cover every speed tier and
  -- geometry; production difficulty/timers remain unchanged.
  mem:write_u16(0x4dbd,720)
  check(mem:read_u8(video(power))==0x14,'first energizer missing')
  place_player(safe,safetile,0,0)
 end
 function self.tick(frame)
  -- The IRQ copies last frame's logical sprites to hardware, then computes
  -- this frame's state. Match by coordinates because native priority swaps
  -- change hardware slot ownership while frightened or showing an award.
  if previous then
   local found=false
   for slot=0,5 do
    local a=0x5062+2*slot
    if hardware[a]and hardware[a+1]and hardware[a]+256*hardware[a+1]==previous.position then
     local code=mem:read_u8(0x4ff2+2*slot)
     if code==previous.code and mem:read_u8(0x4ff3+2*slot)==0x19 then found=true end
    end
   end
   check(found,'returning eyes missing from hardware sprites');hardware_samples=hardware_samples+1
  end
  previous=nil
  local state=mem:read_u8(0x4dac+ghost)
  if state~=0 then
   local code=mem:read_u8(0x4c02+2*ghost)
   local ok=(code&0x3f)>=0x20 and (code&0x3f)<=0x27
   check(ok,'returning ghost has body artwork '..string.format('%02x',code))
   check(mem:read_u8(0x4c03+2*ghost)==0x19,'returning ghost has body palette')
   if not ok then bad=bad+1 end
   samples=samples+1
   previous={position=mem:read_u16(0x4c12+2*ghost),code=((code<<2)|(code>>6))&255}
   if state>=2 then home=true end
  end
  if phase=='first-power'then
   if mem:read_u8(0x4da6)~=0 then
    check(mem:read_u8(video(power))==0x40,'first energizer not consumed')
    place_player(0x7864,0x2d2c,0,0)
    place_ghost(ghost,0x7864,0x2d2c,0x100,2)
    check(mem:read_u8(0x4da7+ghost)==1,'first ghost not frightened')
    phase='first-contact'
   end
  elseif phase=='first-contact'then
   check(mem:read_u8(0x4da4)==ghost+1,'native first contact missed')
   pause=frame;phase='first-pause'
  elseif phase=='first-pause'then
   place_player(safe,safetile,0,0)
   if state==1 and mem:read_u8(0x4da4)==0 then
    check(frame-pause>=20,'native first score pause skipped')
    phase='first-return';pause=frame
   end
  elseif phase=='first-return'then
   place_player(safe,safetile,0,0)
   if frame-pause==6 then
    -- A second blue ghost sits four pixels ahead: no contact before the
    -- player moves, then an energizer and post-player contact in one slice.
    power,second_pos,second_tile=power_location(2)
    check(mem:read_u8(video(power))==0x14,'second energizer missing')
    local delta,dir,tile_delta=1,1,1
    local ahead=mem:read_u8(video(power+1))
    if ahead~=0x10 and ahead~=0x40 and ahead~=0x14 then delta,dir,tile_delta=0x100,2,0x100 end
    place_player(second_pos,second_tile,delta,dir)
    place_ghost(other,second_pos+4*delta,second_tile+tile_delta,delta,dir)
    mem:write_u8(0x4da7+other,1)
    check(state==1,'first ghost already home before second pickup')
    phase='second-contact'
   end
  elseif phase=='second-contact'then
   check(mem:read_u8(video(power))==0x40,'second energizer not consumed')
   check(mem:read_u8(0x4da4)==other+1,'energizer/contact did not share a slice')
   second=frame;phase='second-pause'
   screen:snapshot('energizer-return-eyes.png')
  elseif phase=='second-pause'then
   if frame==second+2 then screen:snapshot('return-eyes-during-popup.png')end
   place_player(safe,safetile,0,0)
   if mem:read_u8(0x4da4)==0 then
    check(frame-second>=20,'native second score pause skipped');phase='home'
   end
  elseif phase=='home'then
   place_player(safe,safetile,0,0)
   if home and state==0 then regenerated=true end
   local palette=({1,3,5,7})[ghost+1]
   if regenerated and mem:read_u8(0x4c03+2*ghost)==palette then
    check(samples>5 and hardware_samples>5,'insufficient returning-eye samples')
    return true
   end
  end
  check(mem:read_u8(0x4da5)==0,'unexpected player death')
  if frame-started>2600 then check(false,'eyes lifecycle timeout '..phase);return true end
  return false
 end
 function self.json()
  return string.format('{"ghost":%d,"return_samples":%d,"hardware_samples":%d,"body_frames":%d,"same_slice_contact":%s,"home_entry":%s,"regenerated":%s}',ghost,samples,hardware_samples,bad,tostring(second>0),tostring(home),tostring(regenerated))
 end
 return self
end
return M
