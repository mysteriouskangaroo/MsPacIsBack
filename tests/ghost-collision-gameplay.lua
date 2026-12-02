-- Real IRQ/main-loop deaths and eaten pauses after coin/start; no ROM patches.
local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local control=os.getenv("MSPAC_GHOST_COLLISION_LIFECYCLE_CONTROL")=="1"
local cases={};for _,level in ipairs({0,5,9,18,29,36,53})do for ghost=0,3 do for _,mode in ipairs({"normal","blue"})do cases[#cases+1]={level=level,ghost=ghost,mode=mode,player=(level+ghost)%2,dir=(level+ghost)%4}end end end
for _,mode in ipairs({"normal","blue","mixed","tunnel"})do for player=0,1 do cases[#cases+1]={level=53,ghost=0,mode=mode,player=player,dir=0,stress=true}end end
local frame,index,started=0,0,0;local failures,taps,records={},{},{}
local irq_start,contact_time,post_start=0,0,0;local irq_active=false
local max_irq,max_active_irq,max_checkpoint,irq_samples,post_samples=0,0,0,0,0
local checkpoint_hits,initial_lives=0,3;local phase="";local traps,unsafe_interrupts=0,0
local function word(a,v)mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255)end
local function tile(x,y)return((x>>3)+0x1e)*256+(y>>3)+0x20 end
local function bcd(a)local n,m=0,1;for i=0,2 do local x=mem:read_u8(a+i);n=n+m*((x&15)+10*(x>>4));m=m*100 end;return n end
local function check(ok,s)if not ok and #failures<20 then failures[#failures+1]=string.format('"case%d:%s"',index,s)end end
local function finish()
 check(irq_samples>0 and max_active_irq<50688,"active-play IRQ exceeded frame budget")
 check(post_samples>0 and unsafe_interrupts==0,"checkpoint outside native IRQ DI")
 check(traps==0,"decoder trap read")
 local f=assert(io.open("ghost-collision-gameplay-result.json","w"))
 f:write(string.format('{"passed":%s,"cases":%d,"irq_samples":%d,"max_irq_cycles":%d,"max_active_irq_cycles":%d,"checkpoint_samples":%d,"max_checkpoint_no_contact_cycles":%d,"checkpoint_iff1_nonzero":%d,"decoder_trap_reads":%d,"records":[%s],"failures":[%s]}',tostring(#failures==0),#cases,irq_samples,max_irq,max_active_irq,post_samples,max_checkpoint,unsafe_interrupts,traps,table.concat(records,","),table.concat(failures,",")));f:close();manager.machine:exit()
end
local function stress_positions(c)
 word(0x4d08,0x2020);word(0x4d39,tile(32,32))
 for g=0,3 do
  word(0x4d00+2*g,0x8065);word(0x4d31+2*g,tile(128,101));word(0x4d0a+2*g,tile(128,101))
  word(0x4d14+2*g,1);word(0x4d1e+2*g,1);mem:write_u8(0x4d28+g,3);mem:write_u8(0x4d2c+g,3)
  mem:write_u8(0x4da0+g,1);mem:write_u8(0x4dac+g,0)
  mem:write_u8(0x4da7+g,(c.mode=="blue"or(c.mode=="mixed"and g%2==0))and 1 or 0)
 end
end
local function begin()
 index=index+1;if index>#cases then finish();return end
 local c=cases[index];started=frame;phase="contact";contact_time=0;checkpoint_hits=0
 for a=0x4000,0x43ff do mem:write_u8(a,0x40)end
 for a=0x4400,0x47ff do mem:write_u8(a,c.mode=="tunnel"and 0x40 or 0)end
 for a=0x4c90,0x4cbf do mem:write_u8(a,0)end
 for a=0x4d00,0x4dff do mem:write_u8(a,0)end
 for a=0x4e80,0x4e8b do mem:write_u8(a,0)end
 mem:write_u8(0x4e00,3);mem:write_u8(0x4e04,3);mem:write_u8(0x4e09,c.player);mem:write_u8(0x4e13,c.level)
 mem:write_u8(0x4e70,1);mem:write_u8(0x4e71,10);mem:write_u8(0x4e72,0);mem:write_u8(0x4e14,3);mem:write_u8(0x4e15,3)
 mem:write_u8(0x4e42,0);mem:write_u8(0x4e43,0) -- opponent finished; active owner must retain its remaining lives.
 mem:write_u8(0x4e0c,1);mem:write_u8(0x4e0d,1);mem:write_u8(0x4e0e,0)
 mem:write_u8(0x4f00,c.level%18>=9 and 1 or 0);mem:write_u8(0x4fce,0)
 for a=0x4fc0,0x4fcd do mem:write_u8(a,0)end
 mem:write_u8(0x4fc2,c.level);word(0x4dcb,0x7fff);word(0x4dbd,720);word(0x4d88,0x7fff)
 mem:write_u8(0x4da6,(c.mode=="blue"or c.mode=="mixed")and 1 or 0)
 for a=0x4d46,0x4d85 do mem:write_u8(a,255)end
 for g=0,3 do word(0x4d00+2*g,0x4040);word(0x4d31+2*g,tile(64,64));word(0x4d0a+2*g,tile(64,64))end
 local px,py,gx,gy=132,132,132,132;local dx,dy=0,0
 if c.dir==0 then px=127;gx=128;dx=1 elseif c.dir==2 then px=128;gx=127;dx=-1 elseif c.dir==3 then py=127;gy=128;dy=1 else py=128;gy=127;dy=-1 end
 if control then gx=px;gy=py end -- preexisting contact gives an identical old/new death/pause control.
 word(0x4d08,px*256+py);word(0x4d39,tile(px,py));word(0x4d1c,(dx&255)*256+(dy&255));word(0x4d26,(dx&255)*256+(dy&255));mem:write_u8(0x4d30,c.dir);mem:write_u8(0x4d3c,c.dir)
 local g=c.ghost;word(0x4d00+2*g,gx*256+gy);word(0x4d31+2*g,tile(gx,gy));word(0x4d0a+2*g,tile(gx,gy))
 word(0x4d14+2*g,((-dx)&255)*256+((-dy)&255));word(0x4d1e+2*g,((-dx)&255)*256+((-dy)&255))
 mem:write_u8(0x4d28+g,c.dir~2);mem:write_u8(0x4d2c+g,c.dir~2);mem:write_u8(0x4da0+g,1);mem:write_u8(0x4da7+g,c.mode=="blue"and 1 or 0)
 if c.stress then phase="stress";stress_positions(c)end
end
local function record()
 local c=cases[index];records[#records+1]=string.format('{"level":%d,"player":%d,"ghost":%d,"dir":%d,"mode":"%s","stress":%s,"frames":%d,"post_player_checks":%d,"score":%d,"lives":%d}',c.level,c.player,c.ghost,c.dir,c.mode,tostring(c.stress or false),frame-started,checkpoint_hits,bcd(0x4e80+4*c.player),mem:read_u8(0x4e14));begin()
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==760 then coin:set_value(1)elseif frame==764 then coin:set_value(0)elseif frame==800 then start:set_value(1)elseif frame==804 then start:set_value(0)end
 if frame==1100 then
  taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,"contact_irq_cycles",function(_,data)
   local now=emu.time()*3072000
   if data==0 then irq_start=now;irq_active=mem:read_u8(0x4e00)==3 and mem:read_u8(0x4e04)==3
   elseif data==1 and irq_start>0 then
    local cost=math.floor(now-irq_start+0.5);max_irq=math.max(max_irq,cost)
    if irq_active then max_active_irq=math.max(max_active_irq,cost)end
    irq_samples=irq_samples+1;irq_start=0
   end
  end)
  taps[#taps+1]=mem:install_read_tap(0x1047,0x1047,"post_player_contact_start",function()
   checkpoint_hits=checkpoint_hits+1;post_start=emu.time()*3072000
   if cpu.state.IFF1.value~=0 then unsafe_interrupts=unsafe_interrupts+1 end
  end)
  taps[#taps+1]=mem:install_read_tap(0x104f,0x104f,"post_player_contact_end",function()
   post_samples=post_samples+1;max_checkpoint=math.max(max_checkpoint,math.floor(emu.time()*3072000-post_start+0.5));post_start=0
  end)
  for _,a in ipairs({0x0038,0x03b0,0x1600,0x2120,0x3ff0,0x8000,0x97f0})do taps[#taps+1]=mem:install_read_tap(a,a+7,"contact_irq_trap"..a,function()traps=traps+1 end)end
  begin();return
 end
 if frame<1100 then return end
 local c=cases[index];if not c then return end
 if frame-started>1200 then check(false,"native lifecycle timed out in"..phase);finish();return end
 if phase=="stress"then
  check(mem:read_u8(0x4da4)==0 and mem:read_u8(0x4da5)==0,"false stress contact")
  check(mem:read_u8(0x4e00)==3 and mem:read_u8(0x4e04)==3,"stress left gameplay")
  if frame-started>=120 then record()else stress_positions(c)end
 elseif phase=="contact"then
  check(mem:read_u8(0x4da4)==c.ghost+1,"first IRQ missed/wrong contact")
  if c.mode=="blue"then
   check(mem:read_u8(0x4da5)==0 and bcd(0x4e80+4*c.player)==200,"blue contact result")
   phase="eaten_pause"
  else
   check(mem:read_u8(0x4da5)~=0 and bcd(0x4e80+4*c.player)==0,"lethal contact result")
   if not control then check(checkpoint_hits>0,"no intermediate-position check")end;phase="death"
  end
  contact_time=frame
 elseif phase=="eaten_pause"then
  check(bcd(0x4e80+4*c.player)==200 and mem:read_u8(0x4dd0)==1,"ghost awarded repeatedly")
  check(mem:read_u8(0x4e14)==3 and mem:read_u8(0x4da5)==0,"blue contact lost life")
  if mem:read_u8(0x4da4)==0 and mem:read_u8(0x4dac+c.ghost)~=0 then check(frame-contact_time>=20,"eaten pause skipped");record()end
 elseif phase=="death"then
  check(bcd(0x4e80+4*c.player)==0,"death awarded score")
  if mem:read_u8(0x4e04)~=3 then phase="restart"end
 elseif phase=="restart"then
  if mem:read_u8(0x4e04)==3 then
   check(mem:read_u8(0x4e14)==2 and mem:read_u8(0x4da5)==0 and mem:read_u8(0x4e09)==c.player,"death did not restart with one fewer life for the same player")
   check(frame-contact_time>100,"death animation skipped");record()
  end
 end
end,"frame")
