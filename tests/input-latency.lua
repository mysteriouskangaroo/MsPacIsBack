-- Observe the unmodified source-built game through real IRQs and joystick
-- fields. Host RAM fixtures isolate maze geometry, turn alignment and load;
-- no instruction/PC patch, clock change or additional runtime memory.
local m=manager.machine
local cpu=m.devices[':maincpu'];local mem=cpu.spaces.program
local screen=m.screens[':screen']
local root=debug.getinfo(1,'S').source:sub(2):gsub('\\','/'):match('^(.*)/tests/[^/]+$')
local hybrid=dofile(root..'/tests/hybrid-maze-support.lua')
local reference=os.getenv('MSPAC_LATENCY_REFERENCE')=='1'
local control=os.getenv('MSPAC_LATENCY_CONTROL')=='1'
local quick=os.getenv('MSPAC_LATENCY_QUICK')=='1'
local in0=m.ioport.ports[':IN0'].fields;local in1=m.ioport.ports[':IN1'].fields
local taps,results,errors,cases={},{},{},{}
local frame,index,mark,irq=0,0,0,0
local current,first,request,irq_start,irq_context,shadow=nil,{},nil,nil,nil,nil
local capture=false;local phase='boot';local input_fields={};local request_irq=0
local maximum={live=0,other=0};local irq_samples={live=0,other=0}
local overruns={};local clocks={};local period_last=nil
local hardware_coordinates={}
local function r(a)return mem:read_u8(a)end
local function w(a,v)mem:write_u8(a,v&255)end
local function word(a,v)w(a,v);w(a+1,v>>8)end
local function now()return emu.time()*3072000 end
local function signed(v)return v<128 and v or v-256 end
local function vector(d)return signed(r(0x3300+2*d)),signed(r(0x32ff+2*d))end
local function check(ok,text)if not ok and #errors<30 then errors[#errors+1]=text..' case '..index end end
local function json(v)
 if type(v)=='table'then
  local t={};if #v>0 then for _,x in ipairs(v)do t[#t+1]=json(x)end;return '['..table.concat(t,',')..']'end
  for k,x in pairs(v)do t[#t+1]=string.format('%q',tostring(k))..':'..json(x)end;return '{'..table.concat(t,',')..'}'
 elseif type(v)=='string'then return string.format('%q',v)
 elseif type(v)=='boolean'then return tostring(v)
 elseif type(v)=='number'then return string.format('%.6f',v)
 else return 'null'end
end
local function event(name,extra)
 if not first[name]then
  first[name]={cycles=now()-request,frame=frame-mark+1,irq=irq,pc=cpu.state.PC.value,vpos=screen.vpos,hpos=screen.hpos}
  if extra then for k,v in pairs(extra)do first[name][k]=v end end
 end
end
local function release()for _,f in pairs(input_fields)do f:set_value(0)end end
local function tile(x,y)return((x>>3)+0x1e)*256+(y>>3)+0x20 end
local function player_position(c)
 word(0x4d08,c.x*256+c.y);word(0x4d39,tile(c.x,c.y))
 local dx,dy=vector(c.initial)
 word(0x4d1c,((dx&255)<<8)|(dy&255));word(0x4d26,((dx&255)<<8)|(dy&255))
 w(0x4d30,c.initial);w(0x4d3c,c.initial)
end
local function pass(grid,col,row)
 if col<0 or col>=28 or row<1 or row>31 then return false end
 local c=grid[row]:sub(col+1,col+1);return c~='|'and c~='-'
end
local function locate(c)
 local grid=hybrid.tiles[hybrid.layout(c.level)]
 local dx,dy=vector(c.direction);local ix,iy=vector(c.initial)
 for row=3,29 do for col=3,24 do
  if (row<10 or row>20)and pass(grid,col,row)and pass(grid,col+ix,row+iy)
   and pass(grid,col+dx,row+dy)~=(c.kind=='blocked')then
   c.col=col;c.row=row;c.x=(col+2)*8+4;c.y=row*8+4
   if c.kind=='early'then c.x=c.x-3*ix;c.y=c.y-3*iy end
   return
  end
 end end
 error('No suitable real maze junction')
end
local function seed(c)
 capture=false;release();shadow=nil;first={};request=nil
 for a=0x4d00,0x4dff do w(a,0)end
 for a=0x4c84,0x4cbf do w(a,0)end
 for a=0x4cc0,0x4cff do w(a,255)end
 word(0x4c80,0x4cc0);word(0x4c82,0x4cc0)
 for a=0x4e80,0x4e8b do w(a,0)end
 w(0x4e00,3);w(0x4e04,3);w(0x4e09,c.player);w(0x4e13,c.level)
 w(0x4e14,3);w(0x4e15,3);w(0x4e42,0);w(0x4e43,0)
 w(0x4e70,1);w(0x4e71,10);w(0x4e72,c.cocktail and 1 or 0)
 w(0x5003,c.cocktail and 1 or 0)
 w(0x4e0c,1);w(0x4e0d,1);w(0x4e0e,0)
 w(0x4f00,0);w(0x4fce,0);w(0x4fc0,0);w(0x4fc2,c.level)
 word(0x4dcb,0x7fff);word(0x4d88,0x7fff);word(0x4dbd,720)
 local image=hybrid.images[hybrid.layout(c.level)]
 for off=0,1023 do
  local a=0x4000+off;local value=image:byte(off+1)
  if not reference and hybrid.rotated(c.level)and off>=0x40 and off<0x3c0 and off%32~=0 then
   a=0x8400-a;if value>=0xc0 then value=hybrid.rotation[value-0xbf]end
  end
  w(a,value);w(a+0x400,0x1d)
 end
 -- Stage rules/ROM movement code remain live; all-one native masks make
 -- each movement opportunity eligible and load the four roaming handlers.
 for a=0x4d46,0x4d85 do w(a,255)end
 local blue=c.mode=='blue'or c.mode=='mixed'
 w(0x4da6,blue and 1 or 0)
 for g=0,3 do
  word(0x4d00+2*g,0xc4c4);word(0x4d31+2*g,tile(196,196));word(0x4d0a+2*g,tile(196,196))
  word(0x4d14+2*g,0x0100);word(0x4d1e+2*g,0x0100)
  w(0x4d28+g,2);w(0x4d2c+g,2);w(0x4da0+g,1);w(0x4dac+g,0)
  w(0x4da7+g,(c.mode=='blue'or(c.mode=='mixed'and g%2==0))and 1 or 0)
 end
 locate(c);player_position(c)
 for i,v in ipairs({1,3,5,7,9})do w(0x4c01+2*i,v)end
end
local function finish()
 release();local f=assert(io.open('input-latency-result.json','w'))
 f:write(json({passed=#errors==0,reference=reference,control=control,cases=results,errors=errors,
  max_irq_cycles=maximum,irq_samples=irq_samples,overruns=overruns,irq_periods=clocks,frames=frame}));f:close();m:exit()
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 current=cases[index];seed(current);phase='warm';mark=frame
end
local direction_fields={[0]='Right',[1]='Down',[2]='Left',[3]='Up'}
local function install()
 for _,port in ipairs({in0,in1})do for _,name in pairs(direction_fields)do
  local f=port[(port==in0 and 'P1 'or'P2 ')..name];if f then input_fields[#input_fields+1]=f end
 end end
 taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,'latency_irq',function(_,v)
  if v==0 then
   irq=irq+1;irq_start=now();irq_context=r(0x4e00)==3 and r(0x4e04)==3 and 'live'or'other'
   if period_last and #clocks<1000 then clocks[#clocks+1]=irq_start-period_last end;period_last=irq_start
  elseif v==1 and irq_start then
   local cost=now()-irq_start;maximum[irq_context]=math.max(maximum[irq_context],cost);irq_samples[irq_context]=irq_samples[irq_context]+1
   if cost>=50688 then overruns[#overruns+1]={cycles=cost,kind=irq_context,state=r(0x4e04),frame=frame,case=index}end
   if capture and first.turn and not shadow then shadow={x=r(0x4c1a),y=r(0x4c1b)};event('shadow',shadow)end
   irq_start=nil
  end
 end)
 for _,a in ipairs({0x5000,0x5040})do taps[#taps+1]=mem:install_read_tap(a,a,'latency_input'..a,function(_,v)
  if capture and not control and a==(current.cocktail and 0x5040 or 0x5000)then
   local pc=cpu.state.PC.value
   -- Source wrappers FD0/FD5 read the port; canonical native PCs remain
   -- 1880/1886/18C2/18C8. Exclude coin and service reads later in the IRQ.
   if (pc>=0x0fcd and pc<=0x0fd8)or(pc>=0x187d and pc<=0x18c8)then event('input',{port=a,value=v})end
  end
 end)end
 taps[#taps+1]=mem:install_write_tap(0x4d3c,0x4d3c,'latency_wanted',function(_,v)
  if capture and not control and v==current.direction then event('wanted')end
 end)
 taps[#taps+1]=mem:install_write_tap(0x4d30,0x4d30,'latency_turn',function(_,v)
  if capture and not control and v==current.direction then event('turn')end
 end)
 taps[#taps+1]=mem:install_write_tap(0x4d08,0x4d09,'latency_motion',function(a,v)
  if capture and first.turn then
   local dx,dy=vector(current.direction);local origin=a==0x4d08 and current.y or current.x
   local step=a==0x4d08 and dy or dx
   if step~=0 and(v-origin)*step>0 then event('motion')end
  end
 end)
 taps[#taps+1]=mem:install_write_tap(0x5062,0x506d,'latency_sprite',function(a,v)
  hardware_coordinates[a]=v -- Coordinate registers are write-only; reads are inputs.
  if capture and shadow and a%2==1 then
   local slot=(a-0x5063)//2
   if (r(0x4ff3+2*slot)&0x3f)==9 and hardware_coordinates[a-1]==shadow.x and v==shadow.y then event('hardware',{slot=slot})end
  end
 end)
 local levels=reference and{0}or quick and{0}or{0,9,18,27,36,45,53}
 for _,level in ipairs(levels)do
  for _,cab in ipairs(reference and{{0,false}}or{{0,false},{1,false},{1,true}})do
   for _,mode in ipairs(quick and{'normal'}or{'normal','blue','mixed'})do
    for dir=0,3 do for _,kind in ipairs({'reverse','corner','early','blocked'})do
     cases[#cases+1]={level=level,player=cab[1],cocktail=cab[2],mode=mode,direction=dir,kind=kind,initial=kind=='reverse'and(dir~2)or((dir+1)%4)}
    end end
   end
  end
 end
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==1 then install()end
 if frame==760 then in0['Coin 1']:set_value(1)elseif frame==764 then in0['Coin 1']:set_value(0)
 elseif frame==800 then in1['1 Player Start']:set_value(1)elseif frame==804 then in1['1 Player Start']:set_value(0)end
 if phase=='boot'and frame>1000 and r(0x4e00)==3 and r(0x4e04)==3 then begin();return end
 if phase=='warm'and frame==mark+2 then
  player_position(current);mark=frame;request=now();request_irq=irq;first={};shadow=nil;capture=true;phase='measure'
  if not control then
   local raw=current.direction;if not reference and hybrid.rotated(current.level)then raw=raw~2 end
   local fields=current.cocktail and in1 or in0
   fields[(current.cocktail and'P2 'or'P1 ')..direction_fields[raw]]:set_value(1)
  end
 elseif phase=='measure'then
  local age=frame-mark
  if (index<=4 or index%144==1)and age<=4 then screen:snapshot('case-'..index..'-frame-'..age..'.png')end
  if age==5 then
   capture=false
   if not control then
    check(first.input~=nil,'no native joystick read')
    check(first.wanted~=nil,'input not accepted as wanted direction')
    if current.kind~='blocked'then
     check(first.turn~=nil,'no logical turn');check(first.hardware~=nil,'no matching hardware sprite')
    end
   end
   results[#results+1]={context=current,events=first,request_cycles=request,request_irq=request_irq,final_direction=r(0x4d30),logical_x=r(0x4d09),logical_y=r(0x4d08)}
   begin()
  end
 end
 if frame>30000 then check(false,'timed out');finish()end
end,'frame')
