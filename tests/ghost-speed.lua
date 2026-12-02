-- Seeded movement measurement. No ROM bytes are changed by this scenario.
-- RAM seeding holds a straight segment away from Pac-Man and tile centers;
-- taps measure the actual Z80's position writes, not a host speed calculation.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces["program"]
local frame=0
local coin=manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start=manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local measured=false
local bank_switch_reads=0
local results={}
local counts={0,0,0,0}
local updates={0,0,0,0}
local slots={0,0,0,0,0,0,0,0,0,0,0,0,0,0}
local modes={}
local levels={}
for value in (os.getenv("MSPAC_TEST_LEVELS") or "0,1,4,12,13"):gmatch("%d+") do levels[#levels+1]=tonumber(value) end
for _,level in ipairs(levels) do
    for _,mode in ipairs({"normal","frightened","tunnel","elroy1","elroy2","frightened_tunnel","mixed"}) do
        for _,pattern in ipairs({0xffffffff,0xaaaaaaaa,0xeeeeeeee}) do
            modes[#modes+1]={mode=mode,pattern=pattern,frames=64,level=level,stock_patterns=false}
        end
    end
    for _,mode in ipairs({"returning_eyes","house"}) do
        modes[#modes+1]={mode=mode,pattern=0xffffffff,frames=64,level=level,stock_patterns=false}
    end
    for _,mode in ipairs({"collision_normal","collision_frightened"}) do
        modes[#modes+1]={mode=mode,pattern=0xffffffff,frames=1,level=level,stock_patterns=false}
    end
    modes[#modes+1]={mode="blue_transition",pattern=0xffffffff,frames=64,level=level,stock_patterns=false}
end
-- Actual ROM speed masks over complete scheduler AND mask periods. Boundaries
-- include the stock board-5 increase, board 14, rotation changes and last byte level.
local table_levels=os.getenv("MSPAC_TABLE_LEVELS") or "0,1,3,4,12,13,29,45,61,255"
for value in table_levels:gmatch("%d+") do
    local level=tonumber(value)
    local denominator=level==0 and 100 or level<4 and 340 or level<5 and 380 or level<36 and 38 or 19
    for _,mode in ipairs({"normal","elroy1","elroy2","frightened","tunnel"}) do
        modes[#modes+1]={mode=mode,pattern=0,frames=16*denominator,level=level,stock_patterns=true}
    end
end
local taps={}
for ghost=0,3 do
    local index=ghost+1
    taps[index]=mem:install_write_tap(0x4d00+ghost*2,0x4d00+ghost*2,"ghost_pixels_"..index,function(offset,data,mask)
        if measured then counts[index]=counts[index]+1 end
    end)
end
-- Every normal/blue/tunnel high-word low byte is written once per consumed
-- pattern bit, irrespective of whether that bit causes a pixel movement.
local gate_slots={0x4d56,0x4d5a,0x4d5e,0x4d62,0x4d66,0x4d6a,0x4d6e,0x4d72,0x4d76,0x4d7a,0x4d7e,0x4d82,0x4d4e,0x4d52}
for index,slot in ipairs(gate_slots) do
    local ghost=math.floor((index-1)/3)+1
    if index>12 then ghost=1 end
    taps[4+index]=mem:install_write_tap(slot,slot,"ghost_gate_"..index,function(offset,data,mask)
        if measured then updates[ghost]=updates[ghost]+1; slots[index]=slots[index]+1 end
    end)
end
taps[#taps+1]=mem:install_read_tap(0x97f0,0x97f7,"ghost_speed_decode_trap",function(offset,data,mask)
    if measured then bank_switch_reads=bank_switch_reads+1 end
end)
local current=0
local elapsed=0
local function write16(address,value)
    mem:write_u8(address,value%256)
    mem:write_u8(address+1,math.floor(value/256)%256)
end
local function seed(test,first)
    mem:write_u8(0x4e13,test.level)
    mem:write_u8(0x4f00,0)
    measured=false
    mem:write_u8(0x4e00,3)
    mem:write_u8(0x4e04,3)
    mem:write_u8(0x4e0e,0)
    for _,address in ipairs({0x4da4,0x4da5,0x4dab,0x4db1,0x4db2,0x4db3,0x4db4}) do mem:write_u8(address,0) end
    local transition_blue=test.mode=="blue_transition" and math.floor(elapsed/16)%2==1
    local frightened=test.mode=="frightened" or test.mode=="collision_frightened" or test.mode=="frightened_tunnel" or test.mode=="mixed" or transition_blue
    mem:write_u8(0x4da6,frightened and 1 or 0)
    write16(0x4dcb,0x7fff)
    -- Reset the normal/frightened timers without progressing score or levels.
    mem:write_u8(0x4db6,test.mode=="elroy1" and 1 or 0)
    mem:write_u8(0x4db7,test.mode=="elroy2" and 1 or 0)
    for ghost=0,3 do
        mem:write_u8(0x4da0+ghost,test.mode=="house" and 0 or 1)
        mem:write_u8(0x4dac+ghost,test.mode=="returning_eyes" and 1 or 0)
        local blue=frightened and (test.mode~="mixed" or ghost%2==0)
        mem:write_u8(0x4da7+ghost,blue and 1 or 0)
        write16(0x4d00+ghost*2,0x8065) -- Y=101 (mod 8=5), X=128: no AI tile center in 3 steps.
        write16(0x4d14+ghost*2,1)
        write16(0x4d1e+ghost*2,1)
        write16(0x4d0a+ghost*2,0x3030)
        write16(0x4d31+ghost*2,0x3030)
        mem:write_u8(0x4d28+ghost,3)
        mem:write_u8(0x4d2c+ghost,3)
    end
    -- The effective Ms. Pac-Man slowdown patch tests color bit 6.
    -- Four identical bytes per write preserve the same complete color-RAM seed,
    -- reducing Lua/C boundary overhead during full scheduler periods.
    for address=0x4400,0x47fc,4 do mem:write_u32(address,(test.mode=="tunnel" or test.mode=="frightened_tunnel") and 0x40404040 or 0) end
    write16(0x4d39,0x2020) -- collision tile safely away from the seeded ghosts.
    write16(0x4d08,0x2020) -- pixel collision safely away as well.
    if first then
        write16(0x4fc0,0)
        mem:write_u8(0x4fc2,test.level)
        mem:write_u8(0x4dd0,0)
        for index,slot in ipairs(gate_slots) do
            local p=test.pattern
            -- Rotation code shifts low word first, then high word. All test
            -- patterns use repeating bytes so byte order is unambiguous.
            for i=0,3 do mem:write_u8(slot+i,(p>>(i*8))&255) end
            if test.stock_patterns then
                local difficulty=mem:read_u8(0x68+math.min(test.level,20))
                local group=mem:read_u8(0x796+6*difficulty)
                local offset= index==13 and 8 or index==14 and 12 or 16+4*((index-1)%3)
                local source=0x330f+group*42+offset
                for i=0,3 do mem:write_u8(slot+i,mem:read_u8(source+i)) end
            end
        end
    end
    if test.mode:find("collision") then
        write16(0x4d08,0x8066) -- approach the ghosts' first-step tile; initial tile stays distant.
        write16(0x4d1c,1)
        write16(0x4d26,1)
    end
    measured=true
end
local function finish()
    local f=assert(io.open("ghost-speed-result.json","w"))
    f:write('{"seeded":true,"scenarios":[')
    for index,test in ipairs(results) do
        if index>1 then f:write(',') end
        f:write(string.format('{"mode":"%s","pattern":%d,"frames":%d,"level":%d,"stock_patterns":%s,"bank_switch_reads":%d,"pixels":[%s],"gate_updates":[%s],"slots":[%s],"dead":%d,"collision":%d,"ghost_chain":%d,"score":%d}',
            test.mode,test.pattern,test.frames,test.level,tostring(test.stock_patterns),test.bank_switch_reads,table.concat(test.pixels,','),table.concat(test.gate_updates,','),table.concat(test.slots,','),test.dead,test.collision,test.ghost_chain,test.score))
    end
    f:write(']}\n'); f:close()
    manager.machine:exit()
end
emu.register_frame_done(function()
    assert(#taps > 0) -- retain tap userdata for the lifetime of the frame callback.
    frame=frame+1
    if frame==760 then coin:set_value(1) end
    if frame==764 then coin:set_value(0) end
    if frame==800 then start:set_value(1) end
    if frame==804 then start:set_value(0) end
    if frame<1100 then return end
    measured=false
    if current>0 then
        elapsed=elapsed+1
        if elapsed==modes[current].frames then
            local test=modes[current]
            test.pixels=counts; test.gate_updates=updates; test.slots=slots
            test.bank_switch_reads=bank_switch_reads
            bank_switch_reads=0
            test.dead=mem:read_u8(0x4da5)
            test.collision=mem:read_u8(0x4da4)
            test.ghost_chain=mem:read_u8(0x4dd0)
            local function bcd(value) return math.floor(value/16)*10+(value%16) end
            test.score=bcd(mem:read_u8(0x4e80))+100*bcd(mem:read_u8(0x4e81))+10000*bcd(mem:read_u8(0x4e82))
            results[#results+1]=test
            current=current+1
            if current>#modes then finish(); return end
            counts={0,0,0,0}; updates={0,0,0,0}; slots={0,0,0,0,0,0,0,0,0,0,0,0,0,0}; elapsed=0
        end
    else current=1 end
    seed(modes[current],elapsed==0)
end,"frame")
