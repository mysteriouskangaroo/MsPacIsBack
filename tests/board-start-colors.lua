local hybrid_root=debug.getinfo(1,"S").source:sub(2):gsub("\\","/"):match("^(.*)/tests/[^/]+$")
local hybrid=dofile(hybrid_root.."/tests/hybrid-maze-support.lua")
-- Real board transitions, including intermissions and the hardware sprite buffer.
-- Only the dots-eaten counter is seeded to complete a board after five active
-- frames. ROM code, color RAM, intermission flags and sprite colors are untouched.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local rack_skip=os.getenv("MSPAC_RACK_SKIP")=="1"
local rack=manager.machine.ioport.ports[":IN0"].fields["Rack Test (Cheat)"]
local frame,lastlevel,active=0,-1,0
local records,failures,writes,taps={},{},{},{}
local min_sp,max_irq_cycles,irq_samples,max_irq_level=0x4fc0,0,0,-1
local min_sp_pc,min_sp_level=0,-1
local irq_start=nil
local cutscene_boards={}
local flag_writes={}
local early_handoffs=0
local legacy_counter_writes=0
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local function colors(base)
    local result={};for i=0,4 do result[#result+1]=mem:read_u8(base+2*i) end
    return table.concat(result,",")
end
local function finish()
    if table.concat(cutscene_boards,",")~="2,5,9,14,18,54" then failures[#failures+1]="cutscene schedule: "..table.concat(cutscene_boards,",") end
    if #records~=54 then failures[#failures+1]="unexpected active board starts: "..#records end
    if early_handoffs~=53 then failures[#failures+1]="unexpected next-board handoffs: "..early_handoffs end
    -- Native animation state ends at4F5B; leave a four-byte guard below stack.
    if min_sp<0x4f60 then failures[#failures+1]="stack exceeded reviewed scratch range: "..min_sp end
    if irq_samples==0 or max_irq_cycles>=50688 then failures[#failures+1]="interrupt exceeded one frame or no samples: "..max_irq_cycles end
    local escaped={};for _,v in ipairs(failures) do escaped[#escaped+1]=string.format("%q",v) end
    local f=assert(io.open("board-start-colors-result.json","w"))
    f:write('{"passed":'..tostring(#failures==0)..',"min_sp":'..min_sp..',"min_sp_pc":'..min_sp_pc..',"min_sp_level":'..min_sp_level..',"max_irq_cycles":'..max_irq_cycles..',"irq_samples":'..irq_samples..',"max_irq_level":'..max_irq_level..',"boards":'..#records..',"frames":'..frame..',"early_handoffs":'..early_handoffs..',"legacy_counter_writes":'..legacy_counter_writes..',"cutscene_boards":['..table.concat(cutscene_boards,',')..'],"flag_writes":['..table.concat(flag_writes,',')..'],"starts":['..table.concat(records,",")..'],"color_writes":['..table.concat(writes,",")..'],"failures":['..table.concat(escaped,",")..']}\n')
    f:close();manager.machine:exit()
end
emu.register_frame_done(function()
    frame=frame+1
    if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
    if rack_skip and mem:read_u8(0x4e04)~=3 then rack.user_value=16 end
    if frame==1 then
        rack.user_value=16
        taps[#taps+1]=mem:install_write_tap(0x4e06,0x4e08,"legacy_cutscene_counters",function(offset,data,mask)
            if frame>700 and data~=0 then legacy_counter_writes=legacy_counter_writes+1;failures[#failures+1]="nonzero legacy Pac-Man scene counter" end
        end)
    end
    if frame==1000 then
        taps[#taps+1]=mem:install_write_tap(0x4f00,0x4fbf,"observed_stack",function(offset,data,mask)
            local sp=cpu.state.SP.value
            if sp>=0x4c00 and sp<=0x4fc0 and sp<min_sp then min_sp=sp;min_sp_pc=cpu.state.PC.value;min_sp_level=mem:read_u8(0x4e13) end
        end)
        taps[#taps+1]=mem:install_write_tap(0x5000,0x5000,"observed_irq",function(offset,data,mask)
            if mem:read_u8(0x4e00)~=3 then irq_start=nil;return end
            local ticks=emu.time()*3072000
            if data==0 then irq_start=ticks elseif data==1 and irq_start then
                local cycles=math.floor(ticks-irq_start+0.5);irq_samples=irq_samples+1
                if cycles>max_irq_cycles then max_irq_cycles=cycles;max_irq_level=mem:read_u8(0x4e13) end
                irq_start=nil
            end
        end)
        taps[#taps+1]=mem:install_write_tap(0x4f00,0x4f00,"intermission_handoff",function(offset,data,mask)
            if data==1 and mem:read_u8(0x4f00)~=1 and mem:read_u8(0x4e00)==3 then cutscene_boards[#cutscene_boards+1]=mem:read_u8(0x4e13)+1 end
            if mem:read_u8(0x4e13)<18 and #flag_writes<400 then flag_writes[#flag_writes+1]=string.format('{"n":%d,"state":%d,"pc":%d,"data":%d}',mem:read_u8(0x4e13),mem:read_u8(0x4e04),cpu.state.PC.value,data) end
            if data==0 and cpu.state.PC.value==0x93f0 and mem:read_u8(0x4e00)==3 and mem:read_u8(0x4e04)==0x24 then early_handoffs=early_handoffs+1 end
        end)
        for _,address in ipairs({0x4c03,0x4c05,0x4c07,0x4c09,0x4c0b}) do
            taps[#taps+1]=mem:install_write_tap(address,address,"color_"..address,function(offset,data,mask)
                if #writes<2000 and data~=mem:read_u8(offset) then
                    writes[#writes+1]=string.format('{"level":%d,"state":%d,"pc":%d,"address":%d,"value":%d,"frame":%d}',mem:read_u8(0x4e13),mem:read_u8(0x4e04),cpu.state.PC.value,offset,data,frame)
                end
            end)
        end
    end
    if frame<1000 or mem:read_u8(0x4e00)~=3 then return end
    if #records==54 and mem:read_u8(0x4e04)==7 and mem:read_u8(0x4fce)==0 then finish();return end
    local n=mem:read_u8(0x4e13)
    if n~=lastlevel then lastlevel=n;active=0 end
    if n>=93 then finish();return end
    if mem:read_u8(0x4e04)==3 then
        active=active+1
        if active==1 then
            -- Shared blank maze glyphs are not safe HUD storage. Check real starts,
            -- including normal/rotated mazes and post-intermission handoffs.
            for a=0x4000,0x43ff do
                local code=mem:read_u8(a)
                if (code>=0x60 and code<=0x6d) or (code>=0x70 and code<=0x76) then failures[#failures+1]="instruction artwork escaped into gameplay at"..a end
                local hud=(a>=0x4002 and a<=0x400b) or (a>=0x4022 and a<=0x402b)
                local meter=(a>=0x400d and a<=0x4012) or (a>=0x402d and a<=0x4032)
                local centered=(code>=0x28 and code<=0x2e) or (code>=0x8c and code<=0x8e) or (code>=0xac and code<=0xaf)
                if centered and not meter then failures[#failures+1]="centered meter glyph escaped fixed stats at"..a end
                if code==0x11 or code==0x15 or code==0x1f or code==0x24 or code==0x2f or code==0x77 or code==0x8f then failures[#failures+1]="old uncentered meter glyph in gameplay at"..a end
                if not hud and (code==0x6e or code==0x6f or (code>=0x78 and code<=0x7f)) then
                    failures[#failures+1]=string.format("board%d HUD glyph%02X outside history at%04X",n+1,code,a)
                end
            end
            if mem:read_u8(0x4012)~=0x29 or mem:read_u8(0x400f)~=0x2a or mem:read_u8(0x4032)~=0x8d or mem:read_u8(0x402f)~=0x8e then failures[#failures+1]="board "..(n+1).." centered meters missing" end
            -- Check the real queued draw, including post-cutscene flag lifetime.
            local expected=hybrid.images[hybrid.layout(n)]
            for offset=0x40,0x3bf do
                local value=expected:byte(offset+1);local a=0x4000+offset
                if hybrid.rotated(n) and offset%32~=0 then
                    a=0x8400-a
                    if value>=0xc0 then value=hybrid.rotation[value-0xbf] end
                end
                local actual=mem:read_u8(a)
                if (actual>=0xc0 or value>=0xc0) and actual~=value then
                    failures[#failures+1]=string.format("board%d real maze orientation at%04X:%02X/%02X",n+1,a,actual,value)
                    break
                end
            end
            local expected_palette=({0x1d,0x16,0x14,0x07,0x10,0x18})[n%6+1]
            local actual_palette=mem:read_u8(0x4441)&0x3f
            if actual_palette~=expected_palette then failures[#failures+1]=string.format("board%d maze palette%02X expected%02X",n+1,actual_palette,expected_palette) end
            local shadow,buffer,hardware=colors(0x4c03),colors(0x4c23),colors(0x4ff3)
            records[#records+1]=string.format('{"board":%d,"frame":%d,"shadow":"%s","buffer":"%s","hardware":"%s"}',n+1,frame,shadow,buffer,hardware)
            for _,value in ipairs({shadow,buffer,hardware}) do
                if value~="1,3,5,7,9" then failures[#failures+1]="board "..(n+1).." character colors "..value end
            end
        end
        if rack_skip and n==5 and (active==30 or active==120 or active==240) then manager.machine.screens[":screen"]:snapshot("board-6-active-"..active..".png") end
        if active==3 and (n<18 or n%18==0) then
            manager.machine.screens[":screen"]:snapshot("board-"..(n+1).."-background.png")
        end
        if active>=(rack_skip and n==5 and 300 or 5) then
            local maze=hybrid.layout(n)
            if rack_skip then rack.user_value=0 else mem:write_u8(0x4e0e,hybrid.totals[maze]) end
        end
    end
    if frame>=60000 then finish() end
end,"frame")
