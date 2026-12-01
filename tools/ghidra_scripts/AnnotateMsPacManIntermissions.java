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
        setPlateComment(toAddr(0x0a0e),"Native end-board setup queues00/01 maze clear,06/00 full color clear240D, RAM/sprite reset, then10/13 difficulty070E. Increments state to1F before foreground work resumes.070E final0792 restores history colors after the full color clear, making native fruit history visible during scenes.20 animates,21..23 closes/advances,24 initializes the next board. Palette00 is all black; preserve difficulty/script/music initialization when hiding HUD in a variation.");
        setPlateComment(toAddr(0x2c2e),"Native last-seven fruit-window selection through2C43;2C44 begins separate scoring helper. The enabled U5 overlay at2BF4 JP8793 replaces native CP8/JP2C2E. Native2C19 clear loop RET M or JR2C19 cannot fall into this tail. A variation whose8793 selector always goes through8033/HISTORY_POINTER directly to2BFD bypasses2C2E entirely.");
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
            setPlateComment(toAddr(0x22a7),"The enabled U5 overlay at229A unconditionally JP3469, bypassing the legacy Pac-Man ActIII table/body22A7-230A. Its table targets22A7/22BE/22DD/22F5/22FE belong to that inactive dispatcher. Startup230B is a live boundary and must remain intact.");
            setPlateComment(toAddr(0x35cb),"Mark per-channel completion4F1F+B; when all six complete and4E02=0, JP2195 schedules ordinary end wait. Preserve scoring, sound shutdown and next-board handoff.");
        }
        if(tree.equals("mspac-is-back")) {
            long[] helpers={0x21a8,0x21d0,0x2200,0x22c9};
            String[] helperNames={"MISSY_TEXT_GATE","MISSY_ACT_ENTRY","MISSY_DECORATIONS","MISSY_ACTIVE"};
            for(int i=0;i<helpers.length;i++) {createLabel(toAddr(helpers[i]),helperNames[i],true);disassemble(toAddr(helpers[i]));}
            createLabel(toAddr(0x2c2e),"CUTSCENE_HUD_GATE",true);disassemble(toAddr(0x2c2e));
            setPlateComment(toAddr(0x2c2e),"Mode>=2 reaches here after22FD retains original history/mode gate. Unsigned(4E04-1F)<5 selects C9/HL4002 and JP2C19: native bounded clear removes36 video/36 color cells4002..4013/4022..4033, covering fruit/meters but no life slots. Other states JP166D for stats.24 restores before play even with stale4F00; do not gate solely on that flag. Original attract/service instruction path remains exact: an early state check changed introduction raster timing. No new RAM/I/O/per-frame work or changes to070E difficulty/scripts/music. Old seven-fruit tail bypassed by2BF4->8793->8033->2BFD; scoring2C44 intact. Five real scenes:3293 hidden active/closing frames,29 black bottom rasters,5 restores;3140 native script/pose/music-command frames unchanged. Only physical6H changes, startup compensation retained.");
            setPlateComment(toAddr(0x219e),"Variation reuses previously unreachable Pac-Man cutscene-II body21A8-2296 for Missy helpers. Enabled overlay at21A1 still JP344F for Act II; shared finish2195 and entry2297 retained. Canonical tree preserves the original inactive body.");
            setPlateComment(toAddr(0x21a8),"Text hook from BFB1: original title15, mode3/state20/4F00=1, board0C selects MISSY@@@@@ and board10 SURPRISE@@ at026B. Other titles and READY resume BFB4 with A=B&7F; B/clear bit preserved.");
            setPlateComment(toAddr(0x21d0),"CALL3469 preserves the six original scripts and timing. Custom gate accepts only board0C/10. Original numeral03 at42AC becomes04/05, respectively; F8 clear remains authoritative. No script or logical sprite state changes.");
            setPlateComment(toAddr(0x2200),"Post-copy hook at97A9, after original4F50..4F5B ->4C02..4C0D LDIR. Preserve BC/DE/HL and tail-JP BE7D to reproduce original cabinet-art A/flags. Board0C: mirrored boy16/17 at42D7/42D8 color16, tiny bow18 at4237 color09 after0F reveal; original Missy body unchanged. Board10: require sack pointer4F0A >=C5 (past84C2 reveal) AND frame4F58&3F=0F; show both older children facing right at56..62 and64..70 beside Ms Pac-Man. Boy1B/1C uses palette16; girl1D/1E uses palette09 with tiny red bow. Hide only published baby by4C0B=0 and draw tiny7x8 Galaga chars19/1A at4237/4238, palette02. While mode3 and4238=1A, suppress baby even after state20 advances to21/23 and board increments. Ordinary background clear ends ownership. Original state20-only gate let9797 restore0F/16 during the closing pause. Stale0F during initial setup is rejected. No new RAM, sprite slot or 5F change. All scripts/frames/colors/positions/music commands in4Fxx remain stock.");
            setPlateComment(toAddr(0x22a7),"Variation-only SURPRISE title at22A7, alien records22B7, boy22BD, girl22C3, shared gate22C9, tile writer22E3. Reuses inactive legacy ActIII body through230A; overlay2297-22A6 and startup230B preserved. Original text location026B and ten-cell width retained. Graphics5E slots19/1A carry baby-sized7x8 Galaga at96..102,206..213. Slots1B-1E hold both outward-facing siblings. Physical lookup PROM4A palette02 entries0008-000B become00/05/07/09; other palette entries and primary7F PROM unchanged.");
            setPlateComment(toAddr(0x22c9),"Shared custom-scene gate: mode4E00=3, state4E04=20, flag4F00=1 and completed board4E13=0C or10. Returns Z with A=overall board for an eligible scene. No persistent flag; ordinary next-board clear removes all custom art.");
        }
    }
}
