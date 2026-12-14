-- Seed only game RAM after real coin/start. All scene, score, music, sprite,
-- closing-timer and player-handoff work executes the packaged CPU program.
local root=debug.getinfo(1,'S').source:sub(2):gsub('\\','/'):match('^(.*)/tests/[^/]+$')
local hybrid=dofile(root..'/tests/hybrid-maze-support.lua')
local cpu=manager.machine.devices[':maincpu'];local mem=cpu.spaces.program
local screen=manager.machine.screens[':screen']
local case=os.getenv('MSPAC_ACT6_CASE') or 'one'
local players=(case=='one' or case=='rack') and 1 or 2
local rack=manager.machine.ioport.ports[':IN0'].fields['Rack Test (Cheat)']
local coin=manager.machine.ioport.ports[':IN0'].fields['Coin 1']
local start=manager.machine.ioport.ports[':IN1'].fields[players==1 and '1 Player Start' or '2 Players Start']
local frame,phase,phase_frame=0,'start',0
local failures,taps,scenes,notes,ends={},{},{},{},{}
local current,pending,poses=nil,{},{}
local irq_max_detail={}
local max_scene_irq,irq_owned=0,false
local max_irq,irq_start,min_sp,awards,other_frames=0,nil,0x4fc0,0,0
local function check(ok,s)if not ok and #failures<30 then failures[#failures+1]=s..' frame '..frame end end
local function hex(a,n)local t={};for i=0,n-1 do t[#t+1]=string.format('%02x',mem:read_u8(a+i))end;return table.concat(t)end
local function bcd(a)local n,m=0,1;for i=0,3 do local v=mem:read_u8(a+i);n=n+((v>>4)*10+(v&15))*m;m=m*100 end;return n end
local function score(a,n)for i=0,3 do local d=n%100;mem:write_u8(a+i,(d//10)*16+d%10);n=n//100 end end
local function encode(v)
 if type(v)=='string' then return string.format('%q',v) end
 if type(v)~='table' then return tostring(v) end
 local t={};if #v>0 then for _,n in ipairs(v)do t[#t+1]=encode(n)end;return '['..table.concat(t,',')..']'end
 for k,n in pairs(v)do t[#t+1]=encode(k)..':'..encode(n)end;return '{'..table.concat(t,',')..'}'
end
local function finish()
 check(#scenes==(case=='both' and 2 or 1),'scene count')
 check(awards==20*#scenes,'exactly twenty native awards per winner')
 check(max_scene_irq>0 and max_scene_irq<50688,'Act6 IRQ exceeds frame budget')
 check(min_sp>=0x4f60,'stack exceeds scene scratch guard')
 local result={passed=#failures==0,case=case,failures=failures,scenes=scenes,notes=notes,ends=ends,
  awards=awards,max_scene_irq_cycles=max_scene_irq,irq_max_detail=irq_max_detail,max_irq_cycles=max_irq,min_sp=min_sp,other_active_frames=other_frames,frames=frame}
 local f=assert(io.open('act6-gameplay-result.json','w'));f:write(encode(result));f:close();manager.machine:exit()
end
local function seed(base)
 local p=mem:read_u8(0x4e09)
 mem:write_u8(0x4e13,53)
 if case=='rack' then rack.user_value=0 else mem:write_u8(0x4e0e,hybrid.totals[hybrid.layout(53)])end
 score(0x4e80+4*p,base)
 local elapsed=case=='p1' and 4500 or 0
 mem:write_u8(0x4fc3+2*p,elapsed&255);mem:write_u8(0x4fc4+2*p,elapsed>>8)
 current={player=p,initial=base,expected=(base+100000+(elapsed==0 and case~='rack' and 7500 or 0))%100000000,start=0,frames=0,poses={},tiles={}}
 phase='win';phase_frame=frame
end
local function digits()
 local t={};for i=0,7 do local v=mem:read_u8(0x427a-32*i);t[#t+1]=v==0x40 and ' ' or tostring(v)end;return table.concat(t)
end
local function gameover_check()
 local elapsed=frame-current.finish
 if elapsed<3 then return end -- allow the native task queue and sprite buffers to publish.
 current.gameover_frames=(current.gameover_frames or 0)+1
 check(digits()==string.format('%8d',current.expected),'game over retains winner final score')
 check(hex(0x4d00,10)==string.rep('00',10)and hex(0x4dd2,2)=='0000','game over retires all actors')
 check(mem:read_u8(0x4f00)==0,'game over stops scene publication')
 local allowed={}
 for _,line in ipairs({{72,160,'GAME  OVER'},{64,208,'FINAL SCORE:'}})do
  for i=1,#line[3]do
   local c=line[3]:sub(i,i);local g=c==' 'and 0x40 or c==':'and 0x8f or c:byte()
   local a=0x4000+((232-line[1])//8)*32+(line[2]-16)//8-32*(i-1)
   allowed[a]=true;check(mem:read_u8(a)==g,'game over text '..line[3])
  end
 end
 for i=0,7 do allowed[0x427a-32*i]=true end
 for a=0x4040,0x43bf do check(allowed[a]or mem:read_u8(a)==0x40,'game over contains leftover tile '..string.format('%04x',a))end
 if current.gameover_frames==4 or current.gameover_frames==30 then screen:snapshot('gameover-player-'..(current.player+1)..'-'..current.gameover_frames..'.png')end
end
local function scene_owned()return frame>900 and mem:read_u8(0x4fce)>=0x40 and mem:read_u8(0x4fce)<=0x80 end
local function install()
taps[#taps+1]=mem:install_read_tap(0xb30f,0xb30f,'finale_init_irq',function()if frame>900 then irq_owned=true end end)
for voice,base in ipairs({0x4ecc,0x4edc})do
 taps[#taps+1]=mem:install_write_tap(base+12,base+12,'finale_note_'..voice,function(a,data)
  if scene_owned() and cpu.state.PC.value==0x95bd and mem:read_u8(base)~=0 then
   local ptr=mem:read_u8(base+6)+256*mem:read_u8(base+7)
   pending[base]={scene=#scenes+1,voice=voice,frame=frame,note=mem:read_u8(ptr-1)&31,duration=data,pointer=ptr,
    wave=mem:read_u8(base+3),octave=mem:read_u8(base+4),volume=mem:read_u8(base+9),kind=mem:read_u8(base+11)}
  end
 end)
 taps[#taps+1]=mem:install_write_tap(base,base,'finale_music_end_'..voice,function(a,data)
  if scene_owned() and data==0 and cpu.state.PC.value==0x2fb7 then ends[#ends+1]={scene=#scenes+1,voice=voice,frame=frame}end
 end)
end
taps[#taps+1]=mem:install_read_tap(0x2efe,0x2efe,'finale_pitch',function()
 local base=cpu.state.IX.value;local n=pending[base]
 if n then n.frequency=hex(cpu.state.IY.value,4);notes[#notes+1]=n;pending[base]=nil end
end)
taps[#taps+1]=mem:install_read_tap(0x2a65,0x2a65,'finale_award',function()
 local flag=mem:read_u8(0x4fce)
 if frame>900 and flag>=0x40 and flag<0x54 then awards=awards+1 end
end)
taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,'finale_irq',function(a,data)
 if frame<900 or mem:read_u8(0x4e00)~=3 then irq_start=nil;return end
 local now=emu.time()*3072000
 if data==0 then irq_start=now;irq_owned=scene_owned() elseif data==1 and irq_start then local cycles=math.floor(now-irq_start+0.5);if irq_owned then max_scene_irq=math.max(max_scene_irq,cycles)end;if cycles>max_irq then max_irq=cycles;irq_max_detail={frame=frame,state=mem:read_u8(0x4e04),phase=phase,flag=mem:read_u8(0x4fce),pc=cpu.state.PC.value}end;irq_start=nil end
end)
taps[#taps+1]=mem:install_write_tap(0x4f00,0x4fbf,'finale_stack',function()
 if frame>900 then local sp=cpu.state.SP.value;if sp>=0x4c00 then min_sp=math.min(min_sp,sp)end end
end)
end
emu.register_frame_done(function()
 frame=frame+1
 if frame==900 then install()end
 if frame==760 or (players==2 and frame==775)then coin:set_value(1)
 elseif frame==764 or (players==2 and frame==779)then coin:set_value(0)
 elseif frame==800 then start:set_value(1)elseif frame==804 then start:set_value(0)end
 if frame<900 then return end
 local mode,state,p=mem:read_u8(0x4e00),mem:read_u8(0x4e04),mem:read_u8(0x4e09)
 local flag=mem:read_u8(0x4fce)
 if case=='rack' and state~=3 then rack.user_value=16 end
 if phase=='start' and mode==3 and state==3 then
  if case=='p2' then mem:write_u8(0x4e13,6);mem:write_u8(0x4e04,4);phase='switch'
  else
   if players==2 then mem:write_u8(0x4e41,6);mem:write_u8(0x4e42,2);mem:write_u8(0x4e43,2)end
   seed((case=='one' or case=='rack') and 123450 or case=='both' and 899990 or 9950)
  end
 elseif phase=='switch' and mode==3 and state==3 and p==1 then seed(543210)
 elseif phase=='win' then
  if flag==0x80 and state==32 then
   current.intro_frames=(current.intro_frames or 0)+1
   if current.intro_frames==30 then screen:snapshot('intro-warmup.png')end
   if current.intro_frames==40 or current.intro_frames==60 then
    screen:snapshot('act6-clapper-'..current.intro_frames..'.png')
    check(mem:read_u8(0x42ac)==6,'native clapper ACT6 numeral')
    local title={0x54,0x48,0x45,0x40,0x45,0x4e,0x44}
    for i,g in ipairs(title)do check(mem:read_u8(0x426b-32*(i-1))==g,'THE END title')end
   end
  elseif flag>=0x40 and flag<0x80 and state==32 then
   if current.start==0 then current.start=frame end
   current.frames=current.frames+1
   if flag==0x40 and current.frames>25 then
    check(bcd(0x4e80+4*p)==current.expected,'score includes clear bonus and win award')
    check(digits()==string.format('%8d',current.expected),'dedicated final score readout')
    check(hex(0x4f50,12)=='20012203240526072d091909','six cast sprite frames/palettes')
    check(hex(0x4ff2,12)=='8001880390059807b4096409','six actual hardware sprite selectors/palettes')
    for _,item in ipairs({{0x42d2,0x1b,0x16},{0x42b2,0x1d,9},{0x4252,nil,0x18}})do
     local found=0
     for row=0,4 do
      local g=mem:read_u8(item[1]+row)
      check(mem:read_u8(item[1]+0x400+row)==item[3],'family tile column palette')
      if (item[2] and g==item[2])or(not item[2]and(g==0x27 or g==0x11 or g==0x1f or g==0x2f))then
       found=found+1
       current.tiles[item[1]..':'..row..':'..g]=true
      end
     end
     check(found==1,'one clean child pose in owned column')
    end
    for _,line in ipairs({{24,32,'CONGRATS MS. PAC MASTER!'},{40,56,'100,000 POINT BONUS!'},{64,208,'FINAL SCORE:'},{32,248,'TRY FOR HIGHER SCORE!'},{24,264,'THANK YOU FOR PLAYING!'}})do
     for i=1,#line[3]do
      local c=line[3]:sub(i,i);local g=c==' 'and 0x40 or c=='.'and 0x25 or c=='!'and 0x5b or c==','and 0x77 or c==':'and 0x8f or tonumber(c)or c:byte()
      local address=0x4000+((232-line[1])//8)*32+(line[2]-16)//8-32*(i-1)
      check(mem:read_u8(address)==g and (mem:read_u8(address+0x400)&0x1f)==0x0f,string.format('finale message %s char%d at%04x expected%02x got%02x color%02x',line[3],i,address,g,mem:read_u8(address),mem:read_u8(address+0x400)))
     end
    end
    local remaining=mem:read_u8(0x4f02)+256*mem:read_u8(0x4f03)
    local jump=remaining&63;if jump>=32 then jump=63-jump end
    check(mem:read_u8(0x4d08)==176-jump and mem:read_u8(0x4dd2)==176-jump,'both parents follow full jump arc')
    local row=3-(jump//8)
    check(mem:read_u8(0x42d2+row)==0x1b and mem:read_u8(0x42b2+row)==0x1d,'Junior and Missy follow jump arc')
    local spin={0x27,0x11,0x1f,0x2f}
    local baby_phase=(remaining+20)&127
    local baby_height,baby_orientation,baby_stage
    if baby_phase>=96 then baby_height=(127-baby_phase)//8;baby_orientation=1;baby_stage='up'
    elseif baby_phase>=32 then baby_height=3;baby_orientation=((baby_phase>>3)&3)+1;baby_stage='spin'
    else baby_height=baby_phase//8;baby_orientation=1;baby_stage='down'end
    local baby_row=3-baby_height
    check(mem:read_u8(0x4252+baby_row)==spin[baby_orientation],'baby upright ascent, two spins held at top, upright descent')
    current.animation=current.animation or {};if #current.animation<128 then current.animation[#current.animation+1]={remaining=remaining,parent_y=176-jump,child_row=row,baby_phase=baby_phase,baby_row=baby_row,baby_stage=baby_stage,baby=spin[baby_orientation]}end
    current.poses[hex(0x4d08,2)..hex(0x4dd2,2)]=true
    if current.frames==58 then screen:snapshot('render-warmup.png')end
    if current.frames==30 or current.frames==46 or current.frames==60 or current.frames==68 or current.frames==84 or current.frames==100 or current.frames==116 or current.frames==132 or current.frames==148 then screen:snapshot('act6-player-'..(p+1)..'-frame-'..current.frames..'.png')end
   end
  elseif current.start>0 and flag==0 then
   check(current.frames>=1280 and current.frames<=1282,'full scene duration')
   local count=0;for _ in pairs(current.poses)do count=count+1 end;check(count==32,'parents traverse full31-pixel jump arc');check(current.intro_frames and current.intro_frames>=90 and current.intro_frames<=100,'native clapper opening duration')
   check(bcd(0x4e80+4*current.player)==current.expected,'no duplicate award on close')
   current.finish=frame;current.pose_count=count;current.poses=nil;scenes[#scenes+1]=current
   phase='handoff';phase_frame=frame
  end
 elseif phase=='handoff' then
  -- Save default initials through real Start inputs before checking the
  -- original winner-only game-over/opponent handoff below.
  local hss_start=manager.machine.ioport.ports[':IN1'].fields[p==0 and '1 Player Start'or'2 Players Start']
  if mem:read_u8(0x4fd2)==1 then hss_start:set_value((frame-phase_frame)%12<4 and 1 or 0)
  else hss_start:set_value(0)end
  check(not(mode==3 and state==3 and p==current.player),'finished winner resumed')
  if mode==3 and state==7 then gameover_check()end
  if mode==3 and state==3 and p~=current.player then
   check(mem:read_u8(0x4e13)==6,'other board preserved')
   check(mem:read_u8(0x4e42)==0 and mem:read_u8(0x4e43)==0,'winner retired after any extra life')
   check(mem:read_u8(0x4f00)==0,'scene publication retired')
   other_frames=other_frames+1
   if other_frames==30 then
    if case=='both' and #scenes==1 then seed(595990)
    else mem:write_u8(0x4e14,0);mem:write_u8(0x4e15,0);mem:write_u8(0x4e04,4);phase='gameover' end
   end
  elseif mode~=3 then
   check((current.gameover_frames or 0)>=30,'winner game over screen observed')
   phase='restart';phase_frame=frame
  end
 elseif phase=='gameover' and mode~=3 then phase='restart';phase_frame=frame
 elseif phase=='restart' then
  local elapsed=frame-phase_frame
  if elapsed==180 or (players==2 and elapsed==195)then coin:set_value(1)
  elseif elapsed==184 or (players==2 and elapsed==199)then coin:set_value(0)
  elseif elapsed==240 then start:set_value(1)
  elseif elapsed==244 then start:set_value(0)end
  if mode==3 and state==3 then
   check(flag==0 and mem:read_u8(0x4e13)==0 and bcd(0x4e80)==0,'new game resets finale and score');finish()
  end
 end
 if mode==3 and state==3 and mem:read_u8(0x4e13)==54 then check(false,'board55 initialized')end
 if frame>=10000 then check(false,'scenario timeout phase '..phase);finish()end
end,'frame')

