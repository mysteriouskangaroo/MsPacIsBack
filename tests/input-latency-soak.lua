-- Extend the existing exact-ROM 54-board transition audit with real joystick
-- maze following. Host assistance:99 lives on each board and a seeded board
-- completion after360 active updates; no ghost/AI/movement or ROM changes.
local m=manager.machine;local cpu=m.devices[':maincpu'];local mem=cpu.spaces.program
local root=debug.getinfo(1,'S').source:sub(2):gsub('\\','/'):match('^(.*)/tests/[^/]+$')
local hybrid=dofile(root..'/tests/hybrid-maze-support.lua')
local fields=m.ioport.ports[':IN0'].fields
local names={[0]='P1 Right',[1]='P1 Down',[2]='P1 Left',[3]='P1 Up'}
local vectors={[0]={-1,0},[1]={0,1},[2]={1,0},[3]={0,-1}}
local taps,maximum,counts,overruns,periods={},{},{},{},{}
local last_level,visits,held=-1,{},nil
local begin,context,previous,previous_kind=nil,nil,nil,nil
local missed_live=0;local live_frames=0;local active_boards={};local polls=0
local full_start,full_context,full_first,live_index=nil,nil,false,{}
local full_max,full_samples,full_overruns={},{},{}
local phase_times={};local phase_addresses={[0x018c]='timers',[0x0192]='game',[0x019b]='sprite_prepare',[0x01a4]='coins',[0x01b9]='sound'}
local function r(a)return mem:read_u8(a)end
local function release()for _,n in pairs(names)do fields[n]:set_value(0)end;held=nil end
local function json(v)
 if type(v)=='table'then local t={}
  if #v>0 then for _,x in ipairs(v)do t[#t+1]=json(x)end;return '['..table.concat(t,',')..']'end
  for k,x in pairs(v)do t[#t+1]=string.format('%q',tostring(k))..':'..json(x)end;return '{'..table.concat(t,',')..'}'
 elseif type(v)=='string'then return string.format('%q',v)
 elseif type(v)=='boolean'then return tostring(v)
 else return tostring(v)end
end
local function kind()
 if r(0x4e00)~=3 then return 'attract'end
 if r(0x4e04)~=3 then return 'transition'end
 if r(0x4da4)~=0 or r(0x4da5)~=0 then return 'contact_pause'end
 if r(0x4e0e)>=hybrid.totals[hybrid.layout(r(0x4e13))]then return 'completion'end
 return 'live'
end
emu.register_frame_done(function()
 if #taps==0 then
  taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,'soak_irq',function(_,v)
   local ticks=emu.time()*3072000
   if v==0 then
    context=kind();begin=ticks
    if context=='live'and previous_kind=='live'then
     -- Instruction-boundary jitter is several T-states. A missed refresh is
     -- a roughly101376-cycle interval, not a50688-cycle interval plus jitter.
     local gap=ticks-previous;periods[#periods+1]=gap;if gap>76032 then missed_live=missed_live+1 end
    end
    previous=ticks;previous_kind=context
   elseif v==1 and begin then
    local cost=ticks-begin;local category=context
    if category=='live'and kind()~='live'then category='live_handoff'end
    maximum[category]=math.max(maximum[category]or 0,cost);counts[category]=(counts[category]or 0)+1
    if cost>=50688 then
     overruns[#overruns+1]={cycles=cost,category=category,board=r(0x4e13)+1,state=r(0x4e04)}
    end
    begin=nil
   end
  end)
  taps[#taps+1]=mem:install_read_tap(0x0fcd,0x0fcd,'soak_native_poll',function()
   if kind()=='live'then polls=polls+1 end
  end)
  taps[#taps+1]=mem:install_read_tap(0x008d,0x008d,'soak_full_irq_start',function()
   if cpu.state.PC.value~=0x008d then return end
   full_start=emu.time()*3072000;full_context=kind();full_first=previous_kind~='live';phase_times={entry=0}
   if full_context=='live'then local board=r(0x4e13)+1;live_index[board]=(live_index[board]or 0)+1 end
  end)
  for a,name in pairs(phase_addresses)do taps[#taps+1]=mem:install_read_tap(a,a,'soak_phase_'..name,function()
   if full_start and cpu.state.PC.value==a then phase_times[name]=emu.time()*3072000-full_start end
  end)end
  taps[#taps+1]=mem:install_read_tap(0x01db,0x01db,'soak_full_irq_end',function()
   if not full_start or cpu.state.PC.value~=0x01db then return end
   local cost=emu.time()*3072000-full_start+10 -- Z80 RET's fixed10 T-states.
   local category=full_context;if category=='live'and kind()~='live'then category='live_handoff'end
   full_max[category]=math.max(full_max[category]or 0,cost);full_samples[category]=(full_samples[category]or 0)+1
   if cost>=50688 then full_overruns[#full_overruns+1]={cycles=cost,category=category,board=r(0x4e13)+1,state=r(0x4e04),
    first_after_pause=full_first,board_live_index=live_index[r(0x4e13)+1]or 0,dots=r(0x4e0e),lives=r(0x4e14),blue=r(0x4da6),phases=phase_times}end
   full_start=nil
  end)
 end
 if r(0x4e00)~=3 or r(0x4e04)~=3 then release();return end
 local level=r(0x4e13);local grid=hybrid.tiles[hybrid.layout(level)]
 if level~=last_level then
  visits={};last_level=level;mem:write_u8(0x4e14,99);mem:write_u8(0x4e15,5)
 end
 if kind()=='live'then live_frames=live_frames+1;active_boards[level+1]=true end
 local x,y=r(0x4d09),r(0x4d08);local col,row=(x>>3)-2,y>>3
 if x%8~=4 or y%8~=4 then return end
 local best,score=nil,math.huge
 for dir=0,3 do
  local dx,dy=table.unpack(vectors[dir]);local c,s=col+dx,row+dy
  if c>=0 and c<28 and s>=1 and s<=31 then
   local tile=grid[s]:sub(c+1,c+1)
   if tile~='|'and tile~='-'then
    local key=s*32+c;local n=(visits[key]or 0)*10+(dir==(r(0x4d30)~2)and 5 or 0)
    if n<score then best=dir;score=n end
   end
  end
 end
 if best then
  visits[row*32+col]=(visits[row*32+col]or 0)+1
  local raw=hybrid.rotated(level)and(best~2)or best
  if held~=raw then release();fields[names[raw]]:set_value(1);held=raw end
 end
end,'frame')
emu.register_stop(function()
 local boards=0;for _ in pairs(active_boards)do boards=boards+1 end
 local f=assert(io.open('input-soak-result.json','w'))
 f:write(json({boards=boards,live_frames=live_frames,native_poll_calls=polls,
  max_irq_cycles=maximum,irq_samples=counts,overruns=overruns,consecutive_live_irq_periods=periods,missed_live_periods=missed_live,
  full_irq_max_cycles=full_max,full_irq_samples=full_samples,full_irq_overruns=full_overruns}));f:close()
end)
local f=assert(io.open(root..'/tests/board-start-colors.lua'));local source=f:read('*a');f:close()
source=source:gsub('active>=%(rack_skip and n==5 and 300 or 5%)','active>=360')
source=source:gsub('frame>=60000','frame>=180000')
-- Keep all-state costs in this profiler instead of applying the original
-- short transition test's frame limit to native death/pellet-save work.
source=source:gsub('irq_samples==0 or max_irq_cycles>=50688','irq_samples==0')
assert(load(source,'@'..root..'/tests/board-start-colors.lua'))()
