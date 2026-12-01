import ghidra.app.script.GhidraScript;

// Initial canonical intermission trace, cross-checked in the source-built MAME set.
public class AnnotateMsPacManIntermissions extends GhidraScript {
    public void run() throws Exception {
        String tree=getScriptArgs()[0];
        boolean enabled=currentProgram.getName().contains("enabled");
        long[] entries={0x0a2c,0x0a44,0x2108,0x2195,0x219e,0x2297,0x2c5e,0x3469,0x349c,0x3515,0x3577,0x35cb,0x3611,0x9797};
        String[] names={"END_BOARD_INTERMISSION_DISPATCH","INTERMISSION_BOARD_TABLE","ACT_I_ENTRY","END_INTERMISSION_WAIT","ACT_II_ENTRY","ACT_III_ENTRY","TEXT_TASK_ENTRY","ACT_III_SCRIPT_ENTRY","ANIMATION_INTERPRETER","ANIMATION_FRAME_SEQUENCE","ANIMATION_SET_FRAME_LIST","ANIMATION_END","INITIALIZE_ANIMATION_SCRIPTS","PUBLISH_ANIMATION_SPRITES"};
        for(int i=0;i<entries.length;i++) {
            // U7 interpreter/U6 publisher exist only with decoding enabled.
            // In the disabled view these addresses are unrelated data/mirrors.
            if(entries[i]>=0x3000 && !enabled) continue;
            createLabel(toAddr(entries[i]),names[i],true);disassemble(toAddr(entries[i]));
        }
        setPlateComment(toAddr(0x0a2c),"After completed boards 2/5, run Acts I/II; after completed boards 9/13/17, run Act III. 4E13 is zero-based and has not yet advanced. Live source-built MAME: intermission is gameplay mode 4E00=3, level substate 4E04=20 hex. Inherited comments calling this state 16 do not describe the live patched Ms. Pac-Man dispatcher.");
        setPlateComment(toAddr(0x2108),"Enabled U5 overlay replaces Pac-Man's first cutscene dispatcher with JP 3435. Legacy body/tables after the jump are unreachable in the Ms. Pac-Man path. Preserve separate shared completion helper at 2195.");
        setPlateComment(toAddr(0x219e),"LD A,(4E07), then enabled U5 overlay at 21A0 replaces dispatcher with JP 344F at 21A1. Bytes 21A8-2296 are unreachable legacy Pac-Man cutscene-II tables/body, not Ms. Pac-Man script data. Overlay through 21A7 and entry 2297 are live boundaries.");
        setPlateComment(toAddr(0x2297),"LD A,(4E08), then enabled U5 overlay supplies JP 3469 at 229A. Ms. Pac-Man uses interpreter scripts, leaving Pac-Man cutscene counters zero.");
        if(enabled) {
            setPlateComment(toAddr(0x3469),"If 4F00!=1, enqueue text task 1C/15 (JUNIOR), write numeral 03 at 42AC and color16 at46AC, C=18 selects six script pointers at8208. Then JP349C. Reentries while running go straight to349C.");
            setPlateComment(toAddr(0x349c),"Six animation channels B=6..1: pointer slots4F0C..4F02, frame/color pairs4F5A..4F50. F1 sets position, F2 repeats, F3 selects a frame list, F0 advances one pixel/fractional step; FF completes each channel. 9797 copies 4F50..4F5B to 4C02..4C0D before normal sprite hardware buffering.");
            setPlateComment(toAddr(0x3611),"Copy twelve bytes from81F0+C to4F02. Act III C=18 points to8451(stork head),846D(wing),84CF(parent at C0,C0),84FD(parent at D0,C0),8489(sack/baby),857C(sign). Positions of channels1..5 are4D00..4D09; channel6 uses4DD2/4DD3. Stock action and music cadences remain distinct from gameplay speed hooks.");
            createLabel(toAddr(0x8489),"STORK_SACK_AND_BABY_SCRIPT",true);
            createLabel(toAddr(0x84c2),"REVEAL_JUNIOR_FRAME",true);
            createLabel(toAddr(0x869a),"JUNIOR_FRAME_LIST",true);
            setPlateComment(toAddr(0x8489),"Sign setup then sack starts at(05,60), frame07. Preserve all F2/F0 fall and bounce segments. At84C2 F3 selects869A=[0F,FF]; then stationary F0 color16, 32-frame pause and FF. Live reveal position4D08=BE,4D09=8C. Upright native sprite origin(91,199); actual seven-pixel yellow baby occupies x96..102,y207..213.");
            setPlateComment(toAddr(0x35cb),"Mark per-channel completion4F1F+B; when all six complete and4E02=0, JP2195 schedules ordinary end wait. Preserve scoring, sound shutdown and next-board handoff.");
        }
        if(tree.equals("mspac-is-back")) {
            long[] helpers={0x21a8,0x21d0,0x2200,0x2270};
            String[] helperNames={"MISSY_TEXT_GATE","MISSY_ACT_ENTRY","MISSY_DECORATIONS","MISSY_ACTIVE"};
            for(int i=0;i<helpers.length;i++) {createLabel(toAddr(helpers[i]),helperNames[i],true);disassemble(toAddr(helpers[i]));}
            setPlateComment(toAddr(0x219e),"Variation reuses previously unreachable Pac-Man cutscene-II body21A8-2296 for Missy helpers. Enabled overlay at21A1 still JP344F for Act II; shared finish2195 and entry2297 retained. Canonical tree preserves the original inactive body.");
            setPlateComment(toAddr(0x21a8),"Text hook from BFB1: for original title code15, only mode3/state20/board0C/4F00=1 selects MISSY@@@@@ at the original026B ten-cell title position. Other titles and READY resume BFB4 with A=B&7F. B/clear bit preserved.");
            setPlateComment(toAddr(0x21d0),"Wrapper for229A U5 overlay. CALL3469 runs original Act III setup and six scripts; only the second appearance (completed board13) changes the numeral03 at42AC to04. Original F8 clear is respected. Frames, positions, colors, music commands and return path remain stock.");
            setPlateComment(toAddr(0x2200),"Replaces LD A,(4F00) at9797. Preserve BC/DE/HL; finish with original A=(4F00) before stock CP00. Only Missy scene: after parent frame37 reaches logical(C0,C0), draw two static child tiles16/17 at42D7/42D8 color16. Boy mirrors the original seven-pixel baby horizontally, placed40 pixels left at x56..62,y207..213, close to his parents. When original sack script publishes frame0F, add tiny red bow tile18 at4237 color09. Original baby/stork/sack sprites and 5F ROM unchanged; no new RAM or sprite slot.");
            setPlateComment(toAddr(0x2270),"Authoritative scene gate: mode4E00=3, substate4E04=20, overall completed board4E13=0C, intermission4F00=1. No persistent flag. New board clears background naturally; no custom glyph writes are allowed in attract, other scenes or gameplay.");
        }
    }
}
