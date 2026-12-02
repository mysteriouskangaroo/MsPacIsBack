-- Runs only against the source-built archive selected by project.py.
local cpu = manager.machine.devices[":maincpu"]
local mem = cpu.spaces["program"]
local frames = 0
local samples = {}
local coin = manager.machine.ioport.ports[":IN0"].fields["Coin 1"]
local start = manager.machine.ioport.ports[":IN1"].fields["1 Player Start"]
local function digest(first, count)
    local value = 0
    for i=first,first+count-1 do value = (value * 33 + mem:read_u8(i)) % 2147483647 end
    return value
end
emu.register_frame_done(function()
    frames = frames + 1
    if frames == 720 then
        local region = manager.machine.memory.regions[":maincpu"]
        local checksum = 0
        for address=0x18800,0x197ff do checksum=(checksum*33+region:read_u8(address))%2147483647 end
        samples.loaded_u6_checksum = checksum
        checksum=0
        for address=0x18000,0x187ff do checksum=(checksum*33+region:read_u8(address))%2147483647 end
        samples.loaded_u5=checksum
        checksum=0
        for address=0x10000,0x13fff do checksum=(checksum*33+region:read_u8(address))%2147483647 end
        samples.loaded_base_cpu=checksum
        checksum=0
        for address=0x1b000,0x1bfff do checksum=(checksum*33+region:read_u8(address))%2147483647 end
        samples.loaded_6j_mirror=checksum
        checksum=0
        local proms=manager.machine.memory.regions[":proms"]
        local lookup_checksum=0
        for address=32,287 do lookup_checksum=(lookup_checksum*33+proms:read_u8(address))%2147483647 end
        samples.loaded_color_lookup=lookup_checksum
        local rgb_checksum=0
        for address=0,31 do rgb_checksum=(rgb_checksum*33+proms:read_u8(address))%2147483647 end
        samples.loaded_rgb_palette=rgb_checksum
        local sprite_graphics=manager.machine.memory.regions[":gfx1"]
        local sprite_checksum=0
        for address=4096,8191 do sprite_checksum=(sprite_checksum*33+sprite_graphics:read_u8(address))%2147483647 end
        samples.loaded_sprite_graphics=sprite_checksum
        local graphics=manager.machine.memory.regions[":gfx1"]
        for address=0,4095 do checksum=(checksum*33+graphics:read_u8(address))%2147483647 end
        samples.loaded_character_graphics=checksum

        samples.attract_pc = cpu.state["PC"].value
        samples.attract_ram = digest(0x4c00, 0x400)
        samples.attract_video = digest(0x4000, 0x400)
        samples.credits_before = mem:read_u8(0x4e6e)
        manager.machine.video:snapshot()
    end
    if frames == 760 then coin:set_value(1) end
    if frames == 764 then coin:set_value(0) end
    if frames == 800 then
        samples.credits_after = mem:read_u8(0x4e6e)
        start:set_value(1)
    end
    if frames == 804 then start:set_value(0) end
    if frames == 1100 then
        samples.game_pc = cpu.state["PC"].value
        samples.game_ram = digest(0x4c00, 0x400)
        samples.game_video = digest(0x4000, 0x400)
        samples.main_mode = mem:read_u8(0x4e00)
        manager.machine.video:snapshot()
        local checks = {
            startup = samples.attract_ram ~= 0 and samples.attract_video ~= 0,
            coin = samples.credits_after > samples.credits_before,
            start = samples.main_mode == 3,
            ram_changed = samples.attract_ram ~= samples.game_ram,
            video_changed = samples.attract_video ~= samples.game_video
        }
        local passed = true
        for key,value in pairs(checks) do if not value then passed = false end end
        local f = assert(io.open("smoke-result.json", "w"))
        f:write('{"passed":' .. tostring(passed) .. ',"frames":' .. frames .. ',"checks":{')
        local sep = ""
        for key,value in pairs(checks) do f:write(sep .. '"' .. key .. '":' .. tostring(value)); sep="," end
        f:write('},"samples":{'); sep=""
        for key,value in pairs(samples) do f:write(sep .. '"' .. key .. '":' .. tostring(value)); sep="," end
        f:write('}}\n'); f:close()
        manager.machine:exit()
    end
end, "frame")
