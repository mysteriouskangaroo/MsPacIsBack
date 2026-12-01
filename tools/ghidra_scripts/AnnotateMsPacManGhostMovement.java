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
        createLabel(toAddr(0x0814),"COPY_MOVEMENT_AND_REVERSAL_TABLE",true);disassemble(toAddr(0x0814));
        setPlateComment(toAddr(0x0814),"Difficulty task070E selects42-byte group330F via0796. Copies28 movement bytes, repeats trailing12 bytes three times, then final14-byte LDIR at0837 loads seven absolute16-bit reversal thresholds4D86..93. Task11/26A2 clears4D00..FF including phase4DC1 and timer4DC2 at life setup; table task reloads before play. Native board14+ first300, second1500. Enabled scheduler stores phase1 after either request, so later five thresholds are not the Pac-Man phase sequence.");
        createLabel(toAddr(0x0e36),"TIMED_GHOST_REVERSALS",true);
        disassemble(toAddr(0x0e36));
        setPlateComment(toAddr(0x0e36),"Active level08FA calls once per frame after animation0E23. Global4DA6 pauses schedule during energizers.4DC1 indexes seven16-bit thresholds at4D86, loaded by difficulty070E/0814.4DC2 increments only here; equality posts4DB1..4=1 for tile-center reversals. Enabled U5 overlay8168 at0E58 contains XOR A/NOP at0E5C, so Ms.Pac-Man stores index1 after each match, unlike Pac-Man SRL A. Prediction must use enabled RAM thresholds/index and this paused counter, never a new independent wall clock. Variation recurring rearm is documented at0E62; eye rendering must not write timer or direction flags.");
        setPlateComment(toAddr(0x15b4),"Renderer has completed ordinary/blue/dead ghost-frame selection. Original three calls15E6,162D,1652 implement Pac-Man-only scene sprite overrides, guarded by4E06/07/08. Ms.Pac-Man's script-based scenes leave those counters zero (post-boot audit through93 actual board starts/all5 intermissions). Only direct callers are these three calls.15BD then applies cabinet-only artwork flips; a renderer-only eye warning belongs before that correction. Reusing legacy bodies must skip fetch-disable trap1600-1607 and preserve enabled overlay1688-168F/player entry168C.");
        createLabel(toAddr(0x12d6),"DEATH_SPRITE_FRAME_AND_TIMER",true);disassemble(toAddr(0x12d6));
        setPlateComment(toAddr(0x12d6),"Native death emits frames34..3F, including duplicate aliases38/39/3A/3E. Duplicates are live here, despite their absence from normal player/scene tables. New bonus/blink graphics must remap death selectors1317->34,131F->35,1327->36,134C->36;134C is masked by U5 overlay804C and needs both banks updated. Preserve all timers/states/colors and compare displayed pixels against source-built native death sequence.");
        if(tree.equals("mspac-is-back")) {
            createLabel(toAddr(0x2130),"RANDOM_REVERSAL_REARM",true);disassemble(toAddr(0x2130));
            setPlateComment(toAddr(0x0e62),"Recurring variation hook after native phase1 store0E5F. JP2130 gates mode3/state3/overall4E13>=0D; every timed match selects4D88=300+60*(R&7),5..12 seconds, and rebases only private scheduler counter4DC2=0 to prevent16-bit wrap. Phase1 stays native for chase AI2730/276C/27A9/27F1. First deadline300 comes from unchanged070E/0814 table; each new board/life restores it. Energizer pause and immediate pellet reversal remain native. AF/BC/DE restored, HL0101 recreated, tail-JP0E65 publishes all four native reversal flags. Eye renderer reads live chosen deadline with180-tick lead. No extra RAM or ordinary-frame work; bounded event cost<450 nominal T-states. Bypassed legacy ActI2130..2194, enabled2108->3435, decoder2120..27 and shared2195 retained. Only physical6H changes for the5..12 interval adjustment; existing6E hook retained; hardware timing unverified.");
            createLabel(toAddr(0x15e6),"GHOST_BLINK_RENDER",true);disassemble(toAddr(0x15e6));
            createLabel(toAddr(0x1608),"GHOST_BLINK_WINDOW",true);disassemble(toAddr(0x1608));
            setPlateComment(toAddr(0x15b4),"Variation renderer-only call15E6 replaces three inactive Pac-Man scene overrides before cabinet art flip15BD. Saves AF/BC/DE/HL/IX, no new RAM. Reads live scheduler4DC1/4D86/4DC2; for remaining1..180 ticks,8 closed/24 open gives six blinks. Gates gameplay3/state3, death/eaten/global energizer; each ghost must house-state1, blue0, dead0. Publishes only4C02/04/06/08 as39+4DC0, preserving feet/colors. New sprites39/3A are exact20/21 bodies with six outline-white eyelid pixels. Native death aliases remapped to identical originals. Jump at15FC skips decoder1600..1607; live1688 overlay/player168C retained.");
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
