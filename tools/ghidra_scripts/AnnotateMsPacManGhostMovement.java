import ghidra.app.script.GhidraScript;

public class AnnotateMsPacManGhostMovement extends GhidraScript {
    public void run() throws Exception {
        String tree=getScriptArgs()[0];
        long[] entries={0x008d,0x018c,0x03c8,0x08cd,0x08eb,0x1017,0x1044,
            0x171d,0x1789,0x1806,0x1b36,0x1bd8,0x1c4b,0x1caf,0x1d22,
            0x1d86,0x1df9,0x1e5d,0x2018,0x205a,0x366f};
        String[] labels={"VBLANK_BODY","VBLANK_TIMERS_AND_GAME","DISPATCH_GAME_MODE",
            "ACTIVE_LEVEL_LOOP","TWO_MOVEMENT_SLICES_PER_FRAME","MOVEMENT_SLICE",
            "PLAYER_MOVEMENT_CALL","TILE_GHOST_CONTACT","FRIGHTENED_PIXEL_CONTACT",
            "PLAYER_MOVEMENT_GATE","BLINKY_SPEED_GATE","BLINKY_PIXEL_STEP",
            "PINKY_SPEED_GATE","PINKY_PIXEL_STEP","INKY_SPEED_GATE","INKY_PIXEL_STEP",
            "SUE_SPEED_GATE","SUE_PIXEL_STEP","PIXELS_TO_TILE","CHECK_TUNNEL_SLOWDOWN",
            "MSPAC_TUNNEL_COLOR_BIT6"};
        for(int i=0;i<entries.length;i++) {
            createLabel(toAddr(entries[i]),labels[i],true);
            disassemble(toAddr(entries[i]));
        }
        setPlateComment(toAddr(0x018c),"Vblank advances timers once, dispatches mode at 0192->03C8, then updates sprite shadows. The active-level path 08EB/08EE calls movement slice 1017 twice per frame. Do not accelerate the whole vblank or frame clock.");
        setPlateComment(toAddr(0x1017),"Death/eaten-ghost handling precedes tile/pixel collision at 1039/103C. Player movement is called at 1044. Four living, outside-house ghost speed gates follow at 1047-1050. Returning-eye handlers run at 1022-102B, and house movement at 08F4->0C42; neither belongs to the roaming multiplier.");
        setPlateComment(toAddr(0x1b36),"Blinky must have nonzero outside-house substate 4DA0 and alive state 4DAC=0. Tunnel flag is computed by 205A using patched color-bit-6 test 366F. Select tunnel 4D5E, blue 4D5A, Elroy2 4D4E, Elroy1 4D52, or normal 4D56 pattern. Shift/rotate one 32-bit pattern bit; only carry schedules the one-pixel step 1BD8. Other ghosts have equivalent mode gates.");
        setPlateComment(toAddr(0x171d),"Writes collision ghost ID to 4DA4 and death state 4DA5. For edible contact, clears death, increments chain 4DD0, calls stock score handler 2A5A, and sets sound bit 3 at 4EBC. New substeps must stop on 4DA4 to avoid duplicate awards or moving past lethal contact.");
        if(!tree.equals("originals")) {
            setPlateComment(toAddr(0x180b),"Original mspacmnf speedup chip: BE becomes 01 at 180B, consuming CA 11 as LD BC,11CA; bytes 18 35 at 180E branch to 1845. Pac-Man bypasses the old wait/pattern gate. Initial fast chip also changes odd checksum compensation at 1FFD to BD. Preserve this player behavior.");
        }
        if(tree.equals("mspac-is-back")) {
            createLabel(toAddr(0x1f9a),"GHOSTS_BY_BOARD",true);
            createLabel(toAddr(0x4fc0),"ROAMING_GHOST_PHASE",true);
            disassemble(toAddr(0x1f9a));
            setPlateComment(toAddr(0x1047),"Variation replaces four CALLs with CALL 1F9A and nine NOP bytes, retaining continuation 1053. The helper always performs the original pass, then schedules fractional non-blue-only extra passes based on overall board. Player call 1044 and per-frame timers remain unchanged.");
            createLabel(toAddr(0x4fc1),"ROAMING_GHOST_PREVIOUS_BOARD",true);
            setPlateComment(toAddr(0x1f9a),"Normal ghost targets relative to stock board 1: +33% board 1, +50% boards 2-13, +70% board 14+. Active mode 4E00=3/substate 4E04=3 only. 97D0 selects fractional bonus numerator/denominator: 33/100, 11/34, 7/38, 13/38, cancelling stock normal-mask acceleration at boards 2 and 5. 4FC0 accumulates the fraction; 4FC1 tracks the board so changing denominator resets phase. Both bytes are above downward-growing SP=4FC0. Original ghost pass is 97C4. Per-ghost blue flags exclude blue ghosts from extra passes, including tunnels. Stock Elroy masks keep Blinky's per-board low-dot ratios. Collision handlers bracket extra steps; eyes/house/player cadence unchanged.");
            createLabel(toAddr(0x1fe6),"LATE_GHOST_SPEED_TIER",true);
            disassemble(toAddr(0x1fe6));
            String bank=currentProgram.getName();
            if(bank.contains("enabled")) {
                createLabel(toAddr(0x97c4),"ORIGINAL_GHOST_PASS",true);
                createLabel(toAddr(0x97d0),"GHOST_SPEED_TIER",true);
                disassemble(toAddr(0x97c4));
                disassemble(toAddr(0x97d0));
                setPlateComment(toAddr(0x97c4),"Variation reuses unreachable trailer 97C4-97EF: FF padding and unused credit text after terminal JP at 97C1. Selector jumps at 97ED to fixed-ROM tail 1FE6, avoiding decoder-disable read traps 97F0-97F7; original greeting at 97F0 is retained but never executed. Canonical source retains the original metadata. No live cutscene instruction or script bytes are reused.");
                setPlateComment(toAddr(0x97d0),"Read zero-based overall board 4E13, reset phase 4FC0 when prior board 4FC1 differs, return B=denominator and C=bonus numerator. Thresholds 0/4/13 select 33/100, 11/34, 7/38, 13/38 extra original-mask passes. Maze selector and orientation do not reset the overall board.");
            }
        }
    }
}
