// Stock Ms. Pac-Man static bank views. Source: MAME 0.256 pacman.cpp.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.AddressSet;
import ghidra.program.model.mem.MemoryBlock;

public class SeedMsPacMan extends GhidraScript {
    public void run() throws Exception {
        MemoryBlock flat = currentProgram.getMemory().getBlock(toAddr(0));
        currentProgram.getMemory().split(flat, toAddr(0x4000));
        MemoryBlock middle = currentProgram.getMemory().getBlock(toAddr(0x4000));
        currentProgram.getMemory().split(middle, toAddr(0x8000));
        MemoryBlock high = currentProgram.getMemory().getBlock(toAddr(0x8000));
        currentProgram.getMemory().split(high, toAddr(0xc000));
        currentProgram.getMemory().removeBlock(currentProgram.getMemory().getBlock(toAddr(0xc000)), monitor);
        currentProgram.getMemory().removeBlock(middle, monitor);
        flat.setName("ROM_LOW"); flat.setWrite(false); flat.setExecute(true);
        high.setName("ROM_HIGH"); high.setWrite(false); high.setExecute(true);
        currentProgram.getMemory().createUninitializedBlock("VIDEO_RAM",toAddr(0x4000),0x400,false).setWrite(true);
        currentProgram.getMemory().createUninitializedBlock("COLOR_RAM",toAddr(0x4400),0x400,false).setWrite(true);
        currentProgram.getMemory().createUninitializedBlock("WORK_RAM",toAddr(0x4c00),0x400,false).setWrite(true);
        currentProgram.getMemory().createUninitializedBlock("IO",toAddr(0x5000),0x100,false).setWrite(true);
        long[] io = {0x4000,0x4400,0x4c00,0x4ff0,0x5000,0x5001,0x5003,0x5007,0x5040,0x5060,0x5080,0x50c0};
        String[] names = {"VIDEO_RAM_BASE","COLOR_RAM_BASE","WORK_RAM_BASE","SPRITE_ATTRIBUTES","IN0_READ_IRQ_ENABLE_WRITE","SOUND_ENABLE","FLIP_SCREEN","COIN_COUNTER","IN1_READ_SOUND_REGS_WRITE","SPRITE_COORDINATES","DIP_SWITCHES","WATCHDOG_WRITE"};
        for(int i=0;i<io.length;i++) createLabel(toAddr(io[i]),names[i],true);
        long[] entries = {0,8,0x10,0x18,0x20,0x28,0x30,0x38,0x66,0x230b,0x3000,0x3042,0x3174,0x3ff8};
        for(long entry:entries) { addEntryPoint(toAddr(entry)); disassemble(toAddr(entry)); }
        createLabel(toAddr(0),"RESET",true);
        createLabel(toAddr(0x38),"RST38_DISABLE_DECODE",true);
        createLabel(toAddr(0x3000),"STARTUP_ROM_CHECKSUM",true);
        createLabel(toAddr(0x3042),"STARTUP_RAM_TEST",true);
        createLabel(toAddr(0x3ff8),"DECODE_ENABLE_TRAP",true);
        setPlateComment(toAddr(0),"Stock mspacman bank: " + currentProgram.getName() + ". Static view only: reads/writes at trap addresses change the live bank. Do not substitute the flat mspacmab reference.");
        setPlateComment(toAddr(0x3000),"Startup checks even and odd byte sums in base ROM blocks. Keep the conditional checksum-failure branch at 301A intact. Confirm the live bank before interpreting this routine.");
        setPlateComment(toAddr(0x38),"Access to 0038-003F disables daughterboard decoding. The bank can change during instruction fetch; a static disassembly cannot model this side effect.");
        setPlateComment(toAddr(0x3ff8),"Access to 3FF8-3FFF enables daughterboard decoding. Other disable traps: 03B0-03B7,1600-1607,2120-2127,3FF0-3FF7,8000-8007,97F0-97F7.");
    }
}
