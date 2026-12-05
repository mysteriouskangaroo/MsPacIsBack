local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Execute the real fruit release, native29-step house circuit and exit in
-- every geometry/orientation. Registers isolate random choice only; ROM exact.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local frame,index,started,waiting=0,0,0,0
local cases,records,failures,taps={},{},{},{}
local choice_calls,centers,min_sp,traps=0,0,0x4fc0,0
local previous_center,before_previous_center,route_steps,continuous_cases=nil,nil,0,0
local appeared=false
local visited_waypoints,tour_cases={},0
for n=0,17 do for entry=0,3 do for exit=0,3 do
 cases[#cases+1]={n=n,entry=entry,exit=exit}
end end end
local function check(ok,s)if not ok and #failures<30 then failures[#failures+1]="case"..index..":"..s end end
local function finish()
 local escaped={};for _,s in ipairs(failures)do escaped[#escaped+1]=string.format("%q",s)end
 local f=assert(io.open("hybrid-fruit-result.json","w"))
 f:write(string.format('{"passed":%s,"frames":%d,"centers":%d,"route_steps":%d,"continuous_cases":%d,"tour_cases":%d,"minimum_sp":%d,"decoder_trap_reads":%d,"cases":[%s],"failures":[%s]}',tostring(#failures==0),frame,centers,route_steps,continuous_cases,tour_cases,min_sp,traps,table.concat(records,","),table.concat(escaped,",")))
 f:close();manager.machine:exit()
end
local function call(code,a)for _,v in ipairs({0xcd,a&255,a>>8})do code[#code+1]=v end end
local function run(setup)
 local code={0,0xf3}
 if setup then for _,a in ipairs({0x2400,0x24c9,0x2419,0x2448})do call(code,a)end end
 call(code,0x86ee)
 for _,v in ipairs({0x3e,0xa5,0x32,0xaf,0x4f,0x76})do code[#code+1]=v end
 for i,v in ipairs(code)do mem:write_u8(0x4eff+i,v)end
 mem:write_u8(0x4faf,0);mem:read_u8(0x3ff8);mem:write_u8(0x5000,0)
 cpu.state.IFF1.value=0;cpu.state.IFF2.value=0;cpu.state.HALT.value=0
 cpu.state.SP.value=0x4fc0;cpu.state.PC.value=0x4f00;waiting=frame
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index];started=frame;choice_calls=0;appeared=false
 previous_center=nil;before_previous_center=nil
 visited_waypoints={}
 for a=0x4c00,0x4eff do mem:write_u8(a,0)end
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e13,c.n)
 mem:write_u8(0x4e0e,64);mem:write_u8(0x4e0d,1)
 for a=0x4000,0x47ff do mem:write_u8(a,0x40)end
 run(true)
end
emu.register_frame_done(function()
 frame=frame+1;mem:write_u8(0x50c0,0)
 if frame==1100 then
  taps[1]=mem:install_read_tap(0x87d4,0x87d4,"hybrid_fruit_choice",function()
   local c=cases[index]
   if c and cpu.state.PC.value==0x87d4 then
    local choice=choice_calls==0 and c.entry or c.exit
    cpu.state.AF.value=(choice<<8)|(cpu.state.AF.value&255);choice_calls=choice_calls+1
   end
  end)
  taps[2]=mem:install_read_tap(0xb7d1,0xb7d1,"hybrid_wall_stack",function()
   if cpu.state.PC.value==0xb7d1 then min_sp=math.min(min_sp,cpu.state.SP.value)end
  end)
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,"hybrid_trap"..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 if mem:read_u8(0x4faf)~=0xa5 or cpu.state.HALT.value==0 then
  if frame-waiting>20 then check(false,"native routine stalled");finish()end
  return
 end
 local c=cases[index];local active=mem:read_u8(0x4dd4)
 if active~=0 then appeared=true end
 if appeared and active==0 then
  check(choice_calls==2,"entrance/exit choice count"..choice_calls)
  local points=hybrid.entrance_waypoints[hybrid.layout(c.n)][c.entry+1]
  if #points>0 then
   tour_cases=tour_cases+1
   for _,p in ipairs(points)do check(visited_waypoints[string.format('%d,%d',p[1],p[2])],"missed entrance tour waypoint "..p[1]..","..p[2])end
  end
  if hybrid.layout(c.n)>=5 then continuous_cases=continuous_cases+1 end
  records[#records+1]=string.format('{"stage":%d,"maze":%d,"rotated":%s,"entry":%d,"exit":%d,"frames":%d}',c.n+1,hybrid.layout(c.n),tostring(hybrid.rotated(c.n)),c.entry,c.exit,frame-started)
  begin();return
 end
 if frame-started>3200 then check(false,"fruit did not exit");finish();return end
 if appeared and mem:read_u8(0x4c41)%16==0 then
  local y=(mem:read_u8(0x4dd2)-12)/8;local x=(236-mem:read_u8(0x4dd3))/8
  check(x%1==0 and y%1==0,"unaligned bounce center")
  if x%1==0 and y%1==0 and y>=0 and y<31 then
   local row=hybrid.tiles[hybrid.layout(c.n)][y+1]
   if x>=0 and x<28 then
    check(row:sub(x+1,x+1):find('[ .o]')~=nil,"path crossed blocked source tile"..x..","..y)
    local a=0x4000+(29-x)*32+y+1;if hybrid.rotated(c.n)then a=0x8400-a end
    check(mem:read_u8(a)<0xc0,"path crossed rendered wall"..x..","..y)
   else
    check(row:sub(1,1):find('[ .o]')and row:sub(-1):find('[ .o]'),"outside a paired tunnel")
   end
   centers=centers+1
   if choice_calls==1 then visited_waypoints[string.format('%d,%d',x,y)]=true end
   -- Inspect the actual native fruit positions across BOTH script handoffs.
   -- Retain all stock scripts: only generated classic/hybrid paths must be
   -- reversal-free. Duplicate observations of the same center are harmless.
   if hybrid.layout(c.n)>=5 and (not previous_center or x~=previous_center.x or y~=previous_center.y) then
    if previous_center then
     check(math.abs(x-previous_center.x)+math.abs(y-previous_center.y)==1,"fruit skipped a corridor tile")
     route_steps=route_steps+1
    end
    if before_previous_center then
     check(x~=before_previous_center.x or y~=before_previous_center.y,"fruit reversed and retraced at "..previous_center.x..","..previous_center.y)
    end
    before_previous_center=previous_center;previous_center={x=x,y=y}
   end
  else check(false,"outside vertical maze bounds")end
 end
 if #failures>0 then finish();return end
 run(false)
end,"frame")
