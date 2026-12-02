-- Real board transitions, including intermissions and the hardware sprite buffer.
-- Only the dots-eaten counter is seeded to complete a board after five active
-- frames. ROM code, color RAM, intermission flags and sprite colors are untouched.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces.program
local frame,lastlevel,active=0,-1,0
local records,failures,writes,taps={},{},{},{}
local early_handoffs=0
local legacy_counter_writes=0
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local function colors(base)
    local result={};for i=0,4 do result[#result+1]=mem:read_u8(base+2*i) end
    return table.concat(result,",")
end
local function finish()
    if #records~=93 then failures[#failures+1]="expected 93 active board starts; observed "..#records end
    if early_handoffs~=92 then failures[#failures+1]="expected 92 next-board handoffs; observed "..early_handoffs end
    local escaped={};for _,v in ipairs(failures) do escaped[#escaped+1]=string.format("%q",v) end
    local f=assert(io.open("board-start-colors-result.json","w"))
    f:write('{"passed":'..tostring(#failures==0)..',"boards":'..#records..',"frames":'..frame..',"early_handoffs":'..early_handoffs..',"legacy_counter_writes":'..legacy_counter_writes..',"starts":['..table.concat(records,",")..'],"color_writes":['..table.concat(writes,",")..'],"failures":['..table.concat(escaped,",")..']}\n')
    f:close();manager.machine:exit()
end
emu.register_frame_done(function()
    frame=frame+1
    if frame==760 then coin:set_value(1) elseif frame==764 then coin:set_value(0) elseif frame==800 then start:set_value(1) elseif frame==804 then start:set_value(0) end
    if frame==1 then
        taps[#taps+1]=mem:install_write_tap(0x4e06,0x4e08,"legacy_cutscene_counters",function(offset,data,mask)
            if frame>700 and data~=0 then legacy_counter_writes=legacy_counter_writes+1;failures[#failures+1]="nonzero legacy Pac-Man scene counter" end
        end)
    end
    if frame==1000 then
        taps[#taps+1]=mem:install_write_tap(0x4f00,0x4f00,"intermission_handoff",function(offset,data,mask)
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
            local expected_palette=n<2 and 0x1d or n<5 and 0x16 or n<9 and 0x14 or n<13 and 7 or ({0x18,0x1d,0x16,0x14,7})[math.floor(((n-13)%20)/4)+1]
            local actual_palette=mem:read_u8(0x4441)&0x3f
            if actual_palette~=expected_palette then failures[#failures+1]=string.format("board%d maze palette%02X expected%02X",n+1,actual_palette,expected_palette) end
            local shadow,buffer,hardware=colors(0x4c03),colors(0x4c23),colors(0x4ff3)
            records[#records+1]=string.format('{"board":%d,"frame":%d,"shadow":"%s","buffer":"%s","hardware":"%s"}',n+1,frame,shadow,buffer,hardware)
            for _,value in ipairs({shadow,buffer,hardware}) do
                if value~="1,3,5,7,9" then failures[#failures+1]="board "..(n+1).." character colors "..value end
            end
        end
        if active==3 and (n<14 or (n>=13 and (n-13)%4==0) or (n>=29 and n<=44)) then
            manager.machine.screens[":screen"]:snapshot("board-"..(n+1).."-background.png")
        end
        if active>=5 then
            local maze=n<2 and 1 or n<5 and 2 or n<9 and 3 or n<13 and 4 or math.floor(((n-13)%16)/4)+1
            mem:write_u8(0x4e0e,({224,244,242,238})[maze])
        end
    end
    if frame>=60000 then finish() end
end,"frame")
