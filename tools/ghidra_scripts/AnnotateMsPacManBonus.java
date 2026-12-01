import ghidra.app.script.GhidraScript;

// Canonical bonus trace; CPU data comes only from source-built bank images.
public class AnnotateMsPacManBonus extends GhidraScript {
    public void run() throws Exception {
        boolean enabled=currentProgram.getName().contains("enabled");
        if(!enabled) return;
        long[] addresses={0x86ee,0x875f,0x8768,0x8793,0x8818,0x2a5a,0x2bea};
        String[] names={"MOVE_AND_RELEASE_BONUS","SELECT_BONUS_TYPE","RANDOM_BONUS_REFRESH_COUNTER","CAP_BONUS_HISTORY","COLLECT_MOVING_BONUS","AWARD_PACKED_BCD_POINTS","DRAW_BONUS_HISTORY"};
        for(int i=0;i<addresses.length;i++){createLabel(toAddr(addresses[i]),names[i],true);disassemble(toAddr(addresses[i]));}
        setPlateComment(toAddr(0x875f),"Canonical: overall zero-based4E13<7 directly selects one of seven triples at879D. Later: LD A,R at8768; AND1F; repeated subtract7 gives(R&31)%7. Each of two releases (dots40/B0) selects independently. Record = moving sprite, palette, score index stored4C0C/4C0D/4DD4. Eighth unused triple87B2=07,00,0D; sprite07 is ALSO the ActIII sack, so never overwrite it to add a bonus. Geometry/path lookup87F8 via87CD remains separate from type/score.");
        setPlateComment(toAddr(0x8818),"Player logical HL checked against fruit4DD2/4DD3 within +/-3. On contact, restore A=4DD4 score index, set sprite palette01 and sprite A+2, enqueue task19 at19B2, clear active bonus via1000, schedule original points-clear task05 at19C4. Score index0D formerly maps sprite0F, ALSO the ActIII baby; new popup must avoid replacing that graphic.");
        setPlateComment(toAddr(0x2a5a),"Task19 receives the queued parameter in B; B indexes two packed-BCD bytes at2B17 viaRST18. Adds with DAA into current player score4E80 or4E84, propagates carry, draws HUD, checks extra life/high score. Index0D bytes2B31/32=00/50 are the unused eighth bonus's5000 points. Enabled U5 overlay8110->2B30 masks these bytes: change8111/8112 as well as the base6H table. Encoding7650 is50/76. Original six-digit wrap/extra-life logic should remain untouched.");
        setPlateComment(toAddr(0x8793),"History gets one-based board count from2BF3. Canonical clamps>=8 to7, then renders first seven icons using3B08. Table has eight pairs:90/14,94/0F,98/15,9C/07,A0/14,A4/17,A8/16,AC/16. Keep visible capacity seven; adding an eighth bonus must scroll the first icon away rather than drawing an eighth into the lives area.");
        setPlateComment(toAddr(0x8030),"Canonical U5 FF padding8030-8047; next overlay storage starts8048. FF8170-817F is also outside overlay source windows. Separate FF region8060-807F lies between overlay8058 and8082. FF80B0-80BF lies between80A8 overlay tail and80C0 live code. These padding ranges are outside all40 source patch windows; variation may use them without touching overlay bytes. Avoid8000-8007 decoder traps, including fetches.");
        if(getScriptArgs()[0].equals("mspac-is-back")) {
            createLabel(toAddr(0x8030),"BONUS_POINTS_FRAME",true);disassemble(toAddr(0x8030));
            createLabel(toAddr(0x803a),"GALAXIAN_HISTORY",true);disassemble(toAddr(0x803a));
            createLabel(toAddr(0x8060),"ROLLING_BONUS_HISTORY_PAIRS",true);
            createLabel(toAddr(0x80b0),"HISTORY_WINDOW",true);disassemble(toAddr(0x80b0));
            setPlateComment(toAddr(0x875f),"Variation: boards1-8 directly select cherry..banana,Galaxian; board9+ uses original refresh-counter algorithm modulo8. All32 masked values have four preimages per bonus (conditional on uniform R). Eighth triple = sprite38,palette09,score0D. Both spawn thresholds/routes remain stock.");
            setPlateComment(toAddr(0x8030),"Entry8030 tail-jumps8170, which preserves score index in C; index0D returns popup frame3E, other indices A+2. U6 at8833 CALLs8030, stores4C0C, restores A=C for original queued award19B2. No new RAM. Physical5F slots38/3E replace duplicate alias artwork34/36, never the intermission sack07,baby0F,blank1F. Source-built frame tests retain all normal player/death and scene frames. Score table0D = BCD50/76 for7650.");
            setPlateComment(toAddr(0x8060),"Rolling HUD table at8060 holds eight fixed-stage pairs then seven7C/09 question-mark pairs. Entry8793 clamps one-based count to15;8033 maps count0 (board256 wrap) to15;803A draws the original prefix for counts1-7, otherwise80B0 computes table+2*(count-7) and draws exactly seven. Board8 strawberry..Galaxian; board9 orange..Galaxian,?; board15+ seven question marks. Galaxian icon uses spare5E chars78-7B;question mark7C-7F, palette09. The moving Galaxian uses5F38;7650 uses5F3E. No PROM change is needed: palette09 already supplies blue/red/yellow, popup01 white.");
        }
    }
}
