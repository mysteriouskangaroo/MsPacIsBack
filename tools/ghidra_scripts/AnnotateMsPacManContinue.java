import ghidra.app.script.GhidraScript;

// Variation-only annotations from source-built images; no canonical edits.
public class AnnotateMsPacManContinue extends GhidraScript {
    public void run() throws Exception {
        if (!getScriptArgs()[0].equals("mspac-is-back") || !currentProgram.getName().contains("enabled")) return;
        long[] addresses={0x0919,0x092b,0x0934,0xb92a,0xb957,0xba4f,0xba6a,0xba80,0xbaa2};
        String[] names={"CONTINUE_DEATH_GATE","CONTINUE_TIMEOUT","CONTINUE_REQUEST","CONTINUE_INIT","CONTINUE_TICK","CONTINUE_SCREEN","CONTINUE_DIGITS","CONTINUE_ACCEPTED_COIN","CONTINUE_PRINT"};
        for(int i=0;i<addresses.length;i++){createLabel(toAddr(addresses[i]),names[i],true);disassemble(toAddr(addresses[i]));}
        createLabel(toAddr(0x4fcf),"CONTINUE_SECONDS",true);
        createLabel(toAddr(0x4fd0),"CONTINUE_FRAME_DIVIDER",true);
        createLabel(toAddr(0x4fd1),"CONTINUE_PREVIOUS_START",true);
        setPlateComment(toAddr(0x0919),"After native090D/0912 saves dead-player flag and dot/energizer state, main4E04 is5. Real mode3 with zero4E14 enters0934; other deaths/demo retain093E/0940. Completed stage54 enters0940 through finale0456 and never sees this death gate. No win-continue or stage55.");
        setPlateComment(toAddr(0x0934),"Retire logical actors2675, set divider4FD0=0 and return. State5 dispatch word06CC now pointsB957. UI drawing is deliberately deferred to the following IRQ, separated from the existing expensive dot serializer2487/BEF1.");
        setPlateComment(toAddr(0xb92a),"HIGH physical6J only. Hide actors/clear middle,0500 replaces meter/stage HUD with native credits. Native text3/4 identifies current player,5 shows GAME OVER. BA4F adds CONTINUE?,INSERT COIN,PRESS START. Capture held start bits5040&60; set count10/divider60. Draw first10 immediately. LOW U7 diagnostics392A-39D1 remain unchanged.");
        setPlateComment(toAddr(0xb957),"Only mainstate5: divider0 initializes offer. Otherwise refresh credits/count, detect active-low start press edges from5040 bits5/6 and prior4FD1; match4E09. Spend one credit with native ADD99/DAA unless free-play4E6B=0. Restore configured lives4E6F into4E14 and spare count-1 into4E15, clear offer, state9 redraws saved maze for SAME player. Preserve scores,stage,extra-life-earned flag,timer and opponent. Each60 video ticks decrements count; zero092B clears offer and state6 resumes original0940 handoff/game-over. No timers/RAM code/extra interrupt masking.");
        setPlateComment(toAddr(0xba80),"02DF CALL replaces original LD A,(4E6B). Native0267 debounces physical/service coin;02AD drives original meter and02DF coin-to-credit arithmetic. Only real mode3/state5 with active offer resets seconds10/divider60; restore displaced A=(4E6B), preserve BC/DE/HL. Partial coins on2-coins-per-credit reset too. Held switch does not repeatedly invoke conversion. LOW U7 Easter-egg data3A4F remains exact; physical startup stack table3AE2 and renderer3AF4 remain intact.");
        setPlateComment(toAddr(0xbe9b),"New-game clear grows12->15 bytes4FC3..4FD1: both clearing clocks,format/sound/finale plus all three continue bytes. Retain original native task00/00 and all downward-growing stack state.");
        createLabel(toAddr(0x1aa1),"ENERGIZER_GHOST_FRAMES",true);
        disassemble(toAddr(0x1aa1));
        setPlateComment(toAddr(0x1aa1),"Returning-eyes visual repair: native energizer1A6A previously wrote frightened1C to ALL ghosts. A subsequent capture makes score-popup4DA4 skip154B at1509, while1094..10B4 still move existing eyes: hollow frightened body with eyes palette19.1047 can capture immediately, but the defect also reproduces27 body frames in source-built unchanged speedup-originals and pre-contact-fix variation: native08EB/08EE calls1017 twice before rendering, allowing second-slice1039/103C contact after first-slice pickup. Predates continues/collision changes. Reuse same16 bytes: preserve BC/DE, BE7D cabinet art intoB, CALL154B state-aware frames, restore BC/DE. Alive ghosts become frightened; nonzero4DAC..4DAF retain directional20..27 eyes. Keep native1AB1 palettes/0900->0BD6 eye recolor, movement, house regeneration and score-pause timing. Actual continued-game pickups/contact/return checked in logical/hardware sprites for all ghosts and orientations. Only physical6F and its two startup compensation bytes change from retained source-built ghost-eyes-baseline.");
    }
}
