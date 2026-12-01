-- Execute only source-built game code from the exact packaged merged archive.
-- RAM-resident call stubs isolate routines; these are seeded integration tests.
local cpu=manager.machine.devices[":maincpu"]
local mem=cpu.spaces["program"]
local frame=0
local waiting_since=0
local rotation={192,193,206,207,240,241,250,251,200,201,202,203,204,205,194,195,213,212,211,210,209,208,217,216,215,214,220,220,218,218,228,228,227,226,225,224,222,222,235,234,233,232,231,230,239,238,237,236,196,197,245,244,243,242,235,234,231,230,198,199,252,253,254,255}
local cases={}
local failures={}
local tables={0x9474,0x9499,0x94b5,0x951c,0x9578,0x87f8,0x8800}
local pointers={
    {0x88c1,0x8bae,0x8ea8,0x9179},
    {0x8a3b,0x8d27,0x9018,0x92ec},
    {0x8b2c,0x8e17,0x9109,0x93f9},
    {0x8b35,0x8e20,0x9112,0x93fa},
    {0x8b2d,0x8e18,0x910a,0x9402},
    {0x8b4f,0x8e40,0x911a,0x940a},
    {0x8b82,0x8e73,0x9142,0x943c}}
local totals={224,244,242,238}
local phase="lookup"
local level=0
local render_stage=0
local shapes={}
local glyph_usage={}
local expected_image=nil
local function word(a) return mem:read_u8(a)+256*mem:read_u8(a+1) end
local function writeword(a,v) mem:write_u8(a,v%256); mem:write_u8(a+1,math.floor(v/256)%256) end
local function layout(n)
    if n<2 then return 1 elseif n<5 then return 2 elseif n<9 then return 3 elseif n<13 then return 4 end
    return math.floor(((n-13)%16)/4)+1
end
local function check(ok,name)
    if not ok then failures[#failures+1]=name.." at zero-based level "..level end
end
local function call(a,code)
    code[#code+1]=0xcd; code[#code+1]=a%256; code[#code+1]=math.floor(a/256)
end
local function run(code)
    waiting_since=frame
    table.insert(code,1,0x00) -- keep original intermission indicator 4F00 zero.
    -- Interrupts disabled in the stub; the host services the watchdog.
    mem:write_u8(0x4faf,0)
    for _,b in ipairs({0x3e,0xa5,0x32,0xaf,0x4f}) do code[#code+1]=b end
    code[#code+1]=0x76 -- HALT after DI: host resumes at a clean instruction boundary.
    assert(#code<0x80)
    for i,b in ipairs(code) do mem:write_u8(0x4eff+i,b) end
    mem:read_u8(0x3ff8) -- enable daughterboard before executing U6.
    mem:write_u8(0x5000,0)
    if cpu.state["IFF1"] then cpu.state["IFF1"].value=0 end
    if cpu.state["IFF2"] then cpu.state["IFF2"].value=0 end
    if cpu.state["HALT"] then cpu.state["HALT"].value=0 end
    cpu.state["SP"].value=0x4fc0
    cpu.state["PC"].value=0x4f00
end
local function lookup()
    mem:write_u8(0x4e13,level)
    local code={0xf3,0x11,0xef,0xbe} -- DI; LD DE,BEEF
    for i,address in ipairs(tables) do
        code[#code+1]=0x21; code[#code+1]=address%256; code[#code+1]=math.floor(address/256)
        call(0x94bd,code)
        local result=0x4f80+(i-1)*4
        for _,b in ipairs({0xed,0x43,result%256,math.floor(result/256),0x22,(result+2)%256,math.floor((result+2)/256)}) do code[#code+1]=b end
    end
    run(code)
end
local function render()
    for a=0x4c00,0x4eff do mem:write_u8(a,0) end
    mem:write_u8(0x4e13,level)
    mem:write_u8(0x4e00,3)
    for a=0x4000,0x43ff do mem:write_u8(a,0x40) end
    local code={0xf3}
    for _,a in ipairs({0x2400,0x24c9,0x2419,0x2448}) do call(a,code) end
    run(code)
end
local function image()
    local values={}
    for a=0x4000,0x43ff do values[#values+1]=string.char(mem:read_u8(a)) end
    return table.concat(values)
end
local function serialize(v)
    if type(v)=="boolean" or type(v)=="number" then return tostring(v) end
    if type(v)=="string" then return string.format("%q",v) end
    local parts={}
    for _,item in ipairs(v) do parts[#parts+1]=serialize(item) end
    return "["..table.concat(parts,",").."]"
end
local function finish()
    local f=assert(io.open("maze-cycle-result.json","w"))
    f:write('{"passed":'..tostring(#failures==0)..',"lookup_levels":256,"tables_per_level":7,"rendered_levels":93,"cases":'..serialize(cases)..',"glyph_usage":'..serialize(glyph_usage)..',"failures":'..serialize(failures)..'}\n')
    f:close(); manager.machine:exit()
end
emu.register_frame_done(function()
    frame=frame+1
    mem:write_u8(0x50c0,0)
    if frame<1100 then return end
    if frame==1100 then lookup(); return end
    if mem:read_u8(0x4faf)~=0xa5 or cpu.state["HALT"].value==0 then
        if frame-waiting_since>30 then
            print(string.format("STALLED phase=%s level=%d stage=%d PC=%04X SP=%04X HL=%04X BC=%04X",phase,level,render_stage,cpu.state["PC"].value,cpu.state["SP"].value,cpu.state["HL"].value,cpu.state["BC"].value))
            failures[#failures+1]="routine did not return"
            finish()
        end
        return
    end
    if phase=="lookup" then
        local maze=layout(level)
        for i,address in ipairs(tables) do
            local result=0x4f80+(i-1)*4
            check(word(result)==pointers[i][maze],"wrong table pointer "..string.format("%04X",address))
            check(word(result+2)==address+(maze-1)*2+1,"HL contract")
        end
        check(cpu.state["DE"].value==0xbeef,"DE preservation")
        check(mem:read_u8(0x4e13)==level,"overall level preservation")
        check(cpu.state["SP"].value==0x4fc0,"stack balance")
        cases[#cases+1]={"lookup",level+1,maze}
        level=level+1
        if level<256 then lookup(); return end
        phase="render"; level=0; render(); return
    end
    if phase=="render" then
        local maze=layout(level)
        if render_stage==0 then
            local dots={}; local energizers={}
            for a=0x4000,0x43ff do
                if mem:read_u8(a)==0x10 then dots[#dots+1]=a end
                if mem:read_u8(a)==0x14 then energizers[#energizers+1]=a end
            end
            check(#dots+ #energizers==totals[maze] and #energizers==4,"dot/energizer count")
            local usage={}
            for a=0x4000,0x43ff do
                local code=mem:read_u8(a)
                usage[code]=(usage[code] or 0)+1
            end
            local entries={}
            for code=0,255 do if usage[code] then entries[#entries+1]={code,usage[code]} end end
            glyph_usage[#glyph_usage+1]={level,entries}
            local screen=image()
            if not shapes[maze] then shapes[maze]=screen end
            local expected=shapes[maze]
            if level>=29 and math.floor((level-29)/16)%2==0 then
                local rotated={}
                for i=1,#expected do
                    local value=expected:byte(i)
                    if i>=65 and i<=960 and (i-1)%32~=0 then
                        if value>=0xc0 then value=rotation[value-0xbf] end
                        rotated[1026-i]=string.char(value)
                    else rotated[i]=string.char(value) end
                end
                expected=table.concat(rotated)
            end
            check(screen==expected,"rendered maze must match its orientation and first appearance")
            mem:write_u8(dots[1],0x40); mem:write_u8(energizers[1],0x40)
            expected_image=image()
            local code={0xf3}
            for _,a in ipairs({0x2487,0x2400,0x2419,0x2448}) do call(a,code) end
            run(code); render_stage=1; return
        elseif render_stage==1 then
            check(image()==expected_image,"partial dot/energizer save and restore")
            mem:write_u8(0x4e00,3); mem:write_u8(0x4e04,3)
            mem:write_u8(0x4e0e,totals[maze])
            local code={0xf3}; call(0x08cd,code); run(code)
            render_stage=2; return
        elseif render_stage==2 then
            check(mem:read_u8(0x4e04)==0x0c,"maze completion handoff")
            mem:write_u8(0x4e04,0x18)
            writeword(0x4e0a,0x4ed0); mem:write_u8(0x4ed0,0x13)
            local code={0xf3}; call(0x0a7c,code); run(code)
            render_stage=3; return
        end
        check(mem:read_u8(0x4e13)==level+1,"level advance must not reset difficulty or fruit level")
        check(word(0x4e0a)==0x4ed1,"normal difficulty advance")
        check(mem:read_u8(0x4e04)==0x19,"next-board task handoff")
        cases[#cases+1]={"render_restore_complete_advance",level+1,maze}
        level=level+1; render_stage=0
        if level<=92 then render(); return end
        -- A stock 2P exchange must select the incoming player's maze.
        phase="two_player"; level=13
        mem:write_u8(0x4e13,13); mem:write_u8(0x4e41,42)
        local code={0xf3}; call(0x0aa6,code)
        for _,b in ipairs({0x21,0x74,0x94}) do code[#code+1]=b end
        call(0x94bd,code)
        for _,b in ipairs({0xed,0x43,0x80,0x4f}) do code[#code+1]=b end
        run(code); return
    end
    if phase=="two_player" then
        check(mem:read_u8(0x4e13)==42 and mem:read_u8(0x4e41)==13,"two-player level exchange")
        check(word(0x4f80)==pointers[1][layout(42)],"incoming player maze")
        cases[#cases+1]={"two_player",43,layout(42)}
        finish()
    end
end,"frame")
