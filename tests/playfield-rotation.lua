local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Calls real source-built Z80 code, with no CPU-ROM patches or original inputs.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces["program"]
local tasks,failures={},{}
local index,frame,started=0,0,0
local raster_bounds={}
local input=nil
local taps={}
local function check(ok,name) if not ok then failures[#failures+1]=name end end
local function word(a,v) mem:write_u8(a,v&255);mem:write_u8(a+1,(v>>8)&255) end
local function call(code,a) for _,b in ipairs({0xcd,a&255,a>>8}) do code[#code+1]=b end end
local function add(name,prepare,verify) tasks[#tasks+1]={name=name,prepare=prepare,verify=verify} end
local function reg(k,v) cpu.state[k].value=v end
local function phase(n)return hybrid.rotated(n) and 1 or 0 end
for n=0,255 do
    add("phase_"..n,function(code) mem:write_u8(0x4e13,n);call(code,0x0f3c) end,
        function() check(cpu.state.AF.value>>8==phase(n),"phase board "..(n+1)) end)
end
for _,mode in ipairs({0,1,2}) do
    add("mode_"..mode,function(code) mem:write_u8(0x4e00,mode);call(code,0x0f3c) end,
        function() check(cpu.state.AF.value>>8==0,"non-game orientation") end)
end
add("intermission",function(code) mem:write_u8(0x4f00,1);call(code,0x0f3c) end,
    function() check(cpu.state.AF.value>>8==0,"intermission orientation") end)
-- Exhaust both tile and color address ranges, including every fixed HUD cell.
for _,n in ipairs({9,0}) do
    for address=0x4000,0x47ff do
        local a=address
        add("map_"..n.."_"..a,function(code)
            mem:write_u8(0x4e13,n);reg("HL",a);reg("AF",0x5a93);reg("BC",0xbeef);reg("DE",0xabcd)
            call(code,0x0f3f)
        end,function()
            local field=(a>=0x4040 and a<=0x43bf) or (a>=0x4440 and a<=0x47bf)
            field=field and (a&31)~=0
            local expected=(field and phase(n)==1) and ((a&0xfc00)|((a~0x3e0)&0x3e0)|((-a)&31)) or a
            check(cpu.state.HL.value==expected,"mapped address "..string.format("%04X",a).." board "..(n+1))
            check(cpu.state.AF.value==0x5a93 and cpu.state.BC.value==0xbeef and cpu.state.DE.value==0xabcd,"mapper register preservation")
        end)
    end
end
for _,n in ipairs({9,0}) do
    for _,entry in ipairs({0x0f4b,0x0f4e}) do
        for nibble=0,15 do
            add("joystick_"..n.."_"..entry.."_"..nibble,function(code)
                mem:write_u8(0x4e13,n);input=0xa0|nibble;call(code,entry)
            end,function()
                local low=nibble
                if phase(n)==1 then low=((nibble&1)<<3)|((nibble&2)<<1)|((nibble&4)>>1)|((nibble&8)>>3) end
                check(cpu.state.AF.value>>8==(0xa0|low),"joystick board "..(n+1).." port "..entry.." nibble "..nibble.." expected "..(0xa0|low).." actual "..(cpu.state.AF.value>>8))
            end)
        end
    end
end
-- Exercise the actual shared converter used by walls/dots and ghost AI.
for column=0,27 do for row=0,31 do
    local tile=((column+0x20)<<8)|(row+0x20)
    add("collision_tile_"..tile,function(code)
        reg("HL",tile);reg("AF",0x5a93);call(code,0x0065)
    end,function()
        local logical=0x4040+column*32+row
        check(cpu.state.HL.value==(row==0 and logical or 0x8400-logical),"logical collision tile maps to rotated wall/dot")
        check(cpu.state.AF.value==0x5a93,"collision converter preserves AF")
    end)
end end
for _,n in ipairs({9,0}) do
    local colors={}
    add("flash_"..n,function(code)
        mem:write_u8(0x4e13,n)
        for a=0x4400,0x47ff do mem:write_u8(a,9) end
        -- Ask the shared table selector for this board's four real addresses.
        reg("HL",0x951c);call(code,0x94bd)
    end,function()
        local pointer=cpu.state.BC.value
        for i=0,3 do
            local a=mem:read_u8(pointer+2*i)+256*mem:read_u8(pointer+2*i+1)+0x400
            if phase(n)==1 then a=0x8c00-a end
            colors[i+1]=a
        end
    end)
    add("flash_off_"..n,function(code) mem:write_u8(0x4e13,n);call(code,0x9524) end,function()
        for _,a in ipairs(colors) do check(mem:read_u8(a)==0,"rotated energizer flash off") end
        check(mem:read_u8(0x4404)==9 and mem:read_u8(0x47e0)==9,"flash preserves HUD colors")
    end)
    add("flash_on_"..n,function(code) mem:write_u8(0x4e13,n);call(code,0x9524) end,function()
        for _,a in ipairs(colors) do check(mem:read_u8(a)==9,"rotated energizer flash on") end
    end)
end
add("two_player_phase",function(code)
    mem:write_u8(0x4e13,0);mem:write_u8(0x4e41,9)
    call(code,0x0aa6);call(code,0x0f3c)
end,function() check(mem:read_u8(0x4e13)==9 and cpu.state.AF.value>>8==1,"incoming player selects inverted phase") end)
local hud=nil
for _,mode in ipairs({2,3}) do
    add("hud_"..mode,function(code)
        for a=0x4000,0x47ff do mem:write_u8(a,0x40) end
        mem:write_u8(0x4e00,mode);mem:write_u8(0x4e15,3)
        -- Original score initialization, fruit-history and remaining-lives tasks.
        for _,a in ipairs({0x2ae0,0x2bea,0x2b6a}) do call(code,a) end
    end,function()
        local values={}
        for a=0x4000,0x47ff do values[#values+1]=string.char(mem:read_u8(a)) end
        local image=table.concat(values)
        if mode==2 then hud=image else check(image==hud,"score/lives/fruit HUD identical upright and inverted") end
        local fruit,lives,score=0,0,0
        for a=0x4002,0x400b do if mem:read_u8(a)~=0x40 then fruit=fruit+1 end end
        for a=0x4014,0x401d do if mem:read_u8(a)~=0x40 then lives=lives+1 end end
        for a=0x43c0,0x43ff do if mem:read_u8(a)~=0x40 then score=score+1 end end
        check(fruit>0 and lives>0 and score>0,"HUD tasks drew fruit/lives at bottom and scores at top")
        for a=0x4040,0x43bf do check(mem:read_u8(a)==0x40,"HUD write escaped fixed rows") end
    end)
end
-- The original cocktail coordinate paths rotate all six actors, including fruit.
for _,n in ipairs({9,0}) do
    for cabinet=0,1 do for player=0,1 do
        add("sprites_"..n.."_"..cabinet.."_"..player,function(code)
            mem:write_u8(0x4e13,n);mem:write_u8(0x4e72,cabinet);mem:write_u8(0x4e09,player)
            for actor=0,5 do
                local a=actor<5 and 0x4d00+actor*2 or 0x4dd2
                word(a,(0x80+actor*3)*256+0x51+actor*5)
            end
            call(code,0x1490);call(code,0x141f)
        end,function()
            local flipped=(cabinet&player)~phase(n)
            for actor=0,5 do
                local y,x=0x51+actor*5,0x80+actor*3
                local sx,sy
                if flipped==1 then sx=((~x)+(actor<2 and 7 or 8))&255;sy=(y+8-(phase(n)*8))&255
                else sx=(x+(actor<2 and 6 or 7))&255;sy=((~y)+9+(phase(n)*8))&255 end
                check(mem:read_u8(0x4c12+actor*2)==sx and mem:read_u8(0x4c13+actor*2)==sy,"sprite coordinate actor "..actor)
            end
        end)
    end end
end
-- Compare complete sprite frame/flip bytes with the original upright path,
-- including every facing, blue ghosts, fruit and cabinet presentation.
for _,blue in ipairs({0,1}) do for direction=0,3 do for cabinet=0,1 do
    local reference=nil
    for _,mode in ipairs({2,3}) do
        add("upright_art_"..blue.."_"..direction.."_"..cabinet.."_"..mode,function(code)
            for a=0x4c00,0x4eff do mem:write_u8(a,0) end
            mem:write_u8(0x4e00,mode);mem:write_u8(0x4e13,9)
            mem:write_u8(0x4e72,cabinet);mem:write_u8(0x4e09,1)
            mem:write_u8(0x4c0c,0x10) -- a fruit frame, not an empty sprite.
            local logical=mode==3 and (direction~2) or direction
            mem:write_u8(0x4d30,logical)
            word(0x4d08,mode==2 and 0x8686 or 0x8080)
            for ghost=0,3 do mem:write_u8(0x4d2c+ghost,logical);mem:write_u8(0x4da7+ghost,blue) end
            call(code,0x1490);call(code,0x141f)
        end,function()
            local frames={}
            for _,a in ipairs({0x4c02,0x4c04,0x4c06,0x4c08,0x4c0a,0x4c0c}) do frames[#frames+1]=string.char(mem:read_u8(a)) end
            local rendered=table.concat(frames)
            if mode==2 then reference=rendered else check(rendered==reference,"upright frame/flip bytes blue "..blue.." direction "..direction.." cabinet "..cabinet) end
        end)
    end
end end end
local screen=manager.machine.screens[":screen"]
local function video_image()
    local values={};for a=0x4000,0x47ff do values[#values+1]=string.char(mem:read_u8(a)) end
    return table.concat(values)
end
-- Render every layout in both presentations. Compare real raster bounds,
-- independently of the address transform, then exercise READY show/clear.
for maze=0,8 do
    local n=({9,10,11,12,14,15,16,17,13})[maze+1]
    local normal_bounds=nil
    for _,mode in ipairs({2,3}) do
        local before=nil
        add("presentation_draw_"..maze.."_"..mode,function(code)
            for a=0x4c00,0x4eff do mem:write_u8(a,0) end
            mem:write_u8(0x4e00,mode);mem:write_u8(0x4e13,n)
            for a=0x4400,0x47ff do mem:write_u8(a,9) end
            -- Hide real sprite RAM so raster bounds measure only the maze.
            for a=0x4ff0,0x4fff do mem:write_u8(a,0) end
            for a=0x5060,0x506f do mem:write_u8(a,0) end
            for _,a in ipairs({0x2400,0x24c9,0x2419,0x2448}) do call(code,a) end
        end,function() before=video_image() end)
        -- A separate halted frame lets the completed tilemap reach the raster.
        add("presentation_bounds_"..maze.."_"..mode,function(code) mem:write_u8(0x4e00,mode);mem:write_u8(0x4e13,n) end,function()
            local raw,width,height=screen:pixels()
            local left,right,top,bottom=width,-1,height,-1
            local rgb={}
            for y=0,height-1 do for x=16,271 do
                local pen=string.unpack("I4",raw,4*(y*width+x)+1)
                if rgb[pen]==nil then rgb[pen]=pen>=screen.palette.entries and (pen&0xffffff) or (screen.palette:pen_color(pen)&0xffffff) end
                if rgb[pen]~=0 then left=math.min(left,x);right=math.max(right,x);top=math.min(top,y);bottom=math.max(bottom,y) end
            end end
            check(right>=left and bottom>=top,"nonempty maze raster")
            local bounds=string.format("%d,%d,%d,%d",left,right,top,bottom)
            raster_bounds[#raster_bounds+1]=string.format("layout %d mode %d: %s",maze+1,mode,bounds)
            if mode==2 then normal_bounds=bounds else check(bounds==normal_bounds,"raster maze centering layout "..(maze+1).." normal "..normal_bounds.." rotated "..bounds) end
            screen:snapshot("layout-"..(maze+1)..(mode==3 and "-rotated" or "-normal")..".png")
        end)
        add("ready_show_"..maze.."_"..mode,function(code)
            mem:write_u8(0x4e00,mode);mem:write_u8(0x4e13,n)
            -- Use real initial actor positions and the original sprite renderer.
            code[#code+1]=0x06;code[#code+1]=0
            call(code,0x253d);call(code,0x1490);call(code,0x141f)
            -- Publish sprite shadows with the same bit rotation/copy as vblank.
            -- Interrupts stay disabled while the RAM test stub runs.
            for _,b in ipairs({0x21,0x02,0x4c,0x11,0xf2,0x4f,0x06,6,
                0x7e,0x07,0x07,0x12,0x23,0x13,0x7e,0x12,0x23,0x13,0x10,0xf4,
                0x21,0x12,0x4c,0x11,0x62,0x50,0x01,12,0,0xed,0xb0}) do code[#code+1]=b end
            code[#code+1]=0x06;code[#code+1]=6;call(code,0x95e3)
        end,function()
            local first=mode==3 and 0x424e or 0x4252
            local text_top=16+(first&31)*8
            if mode==3 then check(text_top+7<140,"flipped READY above ghost house") end
            for actor=0,4 do
                local sprite_top=272-mem:read_u8(0x4c13+actor*2)
                check(sprite_top+15<text_top or sprite_top>text_top+7,
                    "READY overlaps initial actor "..actor.." layout "..(maze+1).." mode "..mode)
            end
            for j=0,5 do
                check(mem:read_u8(first-32*j)==("READY["):byte(j+1),"READY placement layout "..(maze+1))
                check(before:byte(first-32*j-0x3fff)==0x40,"READY corridor was empty layout "..(maze+1).." tile "..j.." value "..before:byte(first-32*j-0x3fff))
            end
        end)
        add("ready_visible_"..maze.."_"..mode,function(code) mem:write_u8(0x4e00,mode);mem:write_u8(0x4e13,n) end,function()
            screen:snapshot("layout-"..(maze+1)..(mode==3 and "-rotated-ready" or "-normal-ready")..".png")
        end)
        add("ready_clear_"..maze.."_"..mode,function(code)
            mem:write_u8(0x4e00,mode);mem:write_u8(0x4e13,n);reg("BC",0x8600);call(code,0x95e3)
        end,function()
            local first=mode==3 and 0x424e or 0x4252
            local allowed={};for j=0,5 do allowed[first-32*j+0x400]=true end
            for a=0x4000,0x47ff do
                if not allowed[a] then check(mem:read_u8(a)==before:byte(a-0x3fff),"READY clear preserved maze layout "..(maze+1)) end
            end
        end)
    end
end
-- Execute the real board-start tasks and watch all sprite color bytes.
for n=0,92 do
    add("start_palette_"..n,function(code)
        for a=0x4c00,0x4eff do mem:write_u8(a,0) end
        mem:write_u8(0x4e00,3);mem:write_u8(0x4e13,n)
        for _,b in ipairs({0x06,0}) do code[#code+1]=b end;call(code,0x253d)
        for _,b in ipairs({0x06,1}) do code[#code+1]=b end;call(code,0x24d7)
        for _,a in ipairs({0x24c9,0x2419,0x2448,0x1490,0x141f}) do call(code,a) end
    end,function()
        for j,expected in ipairs({1,3,5,7,9,0}) do
            local address=0x4c01+j*2
            check(mem:read_u8(address)==expected,"board-start color level "..n.." address "..string.format("%04X",address).." actual "..mem:read_u8(address).." expected "..expected)
        end
    end)
end
-- Match original mouth opening at every subpixel phase, not just facing.
local opposite_mouth={[0x37]=0x35,[0x35]=0x37,[0x2d]=0xad,[0xad]=0x2d,[0x2f]=0xaf,[0xaf]=0x2f,
    [0x34]=0x36,[0x36]=0x34,[0x31]=0xf1,[0xf1]=0x31,[0x33]=0xf3,[0xf3]=0x33}
for direction=0,3 do for x=0,7 do for y=0,7 do
    local mouth=nil
    for _,mode in ipairs({2,3}) do
        add("mouth_phase_"..direction.."_"..x.."_"..y.."_"..mode,function(code)
            for a=0x4c00,0x4eff do mem:write_u8(a,0) end
            mem:write_u8(0x4e00,mode);mem:write_u8(0x4e13,9);mem:write_u8(0x4d30,direction)
            word(0x4d08,((0x80+x)<<8)|(0x80+y))
            call(code,0x1490);call(code,0x141f)
        end,function()
            local current=mem:read_u8(0x4c0a)
            if mode==2 then mouth=current else check(current==opposite_mouth[mouth],"mouth opening dir "..direction.." phase "..x..","..y.." original "..mouth.." rotated "..current) end
            check(mem:read_u8(0x4d08)==0x80+y and mem:read_u8(0x4d09)==0x80+x,"animation preserves logical position")
        end)
    end
end end end
for _,mode in ipairs({1,3}) do for _,state in ipairs({3,0x20,0x24}) do
    add("intermission_handoff_"..mode.."_"..state,function(code)
        for a=0x4c00,0x4eff do mem:write_u8(a,0) end
        mem:write_u8(0x4e00,mode);mem:write_u8(0x4e04,state)
        mem:write_u8(0x4f00,1);reg("BC",0);call(code,0x253d)
    end,function()
        check(mem:read_u8(0x4f00)==((mode==3 and state==0x24) and 0 or 1),"retire intermission only at gameplay board handoff")
        for j,expected in ipairs({1,3,5,7,9,0}) do check(mem:read_u8(0x4c01+j*2)==expected,"initialize actor color after handoff") end
    end)
end end
local function finish()
    local f=assert(io.open("playfield-rotation-result.json","w"))
    local errors={};for _,v in ipairs(failures) do errors[#errors+1]=string.format("%q",v) end
    local bounds={};for _,v in ipairs(raster_bounds) do bounds[#bounds+1]=string.format("%q",v) end
    f:write('{"raster_bounds":['..table.concat(bounds,",")..'],"passed":'..tostring(#failures==0)..',"cases":'..#tasks..',"failures":['..table.concat(errors,",")..']}\n')
    f:close();manager.machine:exit()
end
local function start()
    index=index+1;if index>#tasks then finish();return end
    input=nil
    mem:write_u8(0x4e00,3);mem:write_u8(0x4e13,9);mem:write_u8(0x4f00,0)
    mem:write_u8(0x5000,0);mem:read_u8(0x3ff8)
    reg("IFF1",0);reg("IFF2",0);reg("HALT",0);reg("SP",0x4fc0)
    local code={0xf3};tasks[index].prepare(code)
    -- Retain AF while posting completion. HALT gives a clean host boundary.
    for _,b in ipairs({0xf5,0x3e,0xa5,0x32,0xaf,0x4f,0xf1,0x76}) do code[#code+1]=b end
    assert(#code<0x70)
    for i,b in ipairs(code) do mem:write_u8(0x4f00+i,b) end
    mem:write_u8(0x4faf,0);reg("PC",0x4f01);started=frame
end
emu.register_frame_done(function()
    frame=frame+1;mem:write_u8(0x50c0,0)
    if frame<1100 then return end
    if frame==1100 then
        for _,port in ipairs({0x5000,0x5040}) do
            taps[#taps+1]=mem:install_read_tap(port,port,"input_"..port,function(offset,data,mask)
                if input~=nil then return input end
            end)
        end
        start();return
    end
    if mem:read_u8(0x4faf)==0xa5 and cpu.state.HALT.value~=0 then
        tasks[index].verify();check(cpu.state.SP.value==0x4fc0,"stack "..tasks[index].name);start()
    elseif frame-started>30 then
        failures[#failures+1]="routine timeout: "..tasks[index].name;finish()
    end
end,"frame")
