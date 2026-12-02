import ghidra.app.script.GhidraScript;

// Canonical native attract trace first; variation allocation follows that trace.
public class AnnotateMsPacManAttractInstructions extends GhidraScript {
    public void run() throws Exception {
        String tree = getScriptArgs()[0];
        setPlateComment(toAddr(0x0940), "Native end-of-life decision from0912/0919. If a second player can continue,0961 swaps saved state; remaining lives use096C. Only final game over reaches0952 to draw CREDIT/FREE PLAY via2BA1, queues GAME OVER and end wait, then0972 resets mode1. Relevant HUD cleanup belongs at this one-time0952 handoff, not the per-frame attract credit writer.");
        boolean enabled = currentProgram.getName().contains("enabled");
        setPlateComment(toAddr(0x0471), "Legacy Pac-Man ghost-name/energizer attract bodies through057B. Ms. Pac-Man's enabled03FE overlay jumps3E5C and uses its separate dispatcher. Keep live045F setup and057C demo substate dispatcher;0585/058E remain shared text/task helpers. Startup checksum reads these bytes as data, so a variation must regenerate both 6E byte-lane compensation values.");
        setPlateComment(toAddr(0xb400), "Physical6J mirror B400-B6A4 corresponds to legacy Pac-Man maze/intermission data at raw3400-36A4. Enabled low3400-36A4 instead comes from U7. Candidate variation text storage only after reference and runtime audits; preserve raw36A5 text pointer table and all startup/service text/sound tables. Never equate zero/static-unused bytes with hardware-safe spare memory.");
        if (enabled) {
            long[] addresses = {0x3e5c, 0x3e68, 0x3497, 0x35cb, 0x3ec9};
            String[] names = {"ATTRACT_MARQUEE_DISPATCH", "ATTRACT_STAGE_TABLE", "ATTRACT_MS_PAC_MAN_ANIMATION", "ATTRACT_ANIMATION_END", "ATTRACT_DEMO_ENTRY"};
            for (int i=0; i<addresses.length; i++) {createLabel(toAddr(addresses[i]), names[i], true); if (i!=1) disassemble(toAddr(addresses[i]));}
            setPlateComment(toAddr(0x3e5c), "Mode1 uses4E02 stages00..10. Stages05/07/09/0B introduce Blinky/Pinky/Inky/Sue;0D STARRING;0E Ms. Pac-Man;0F3497 moves her through the marquee. Stage10 skips bulb refresher3ED0, then table3E88 selects3EC9. Native3EC9 clears4E14 and tail-jumps057C for ordinary demo setup/updates. An instruction sequence belongs at this stage10 handoff, after all original introductions.");
            setPlateComment(toAddr(0x35cb), "All six FF animation channels complete: for attract4E02!=0, clear4F00 and JP058E to increment4E02. Thus entry to stage10 has no pending animation/end timer and4F02..03 no longer needs its channel pointer. In gameplay4E02=0, use shared2195 end wait instead.");
            setPlateComment(toAddr(0x3ed0), "Marquee bulb refresh increments4F01, masks to0F and stores it. It runs for stages00..0F, NEVER stage10. Stage02 also writes604F01. Therefore stage10 can temporarily own4F01 and retired animation pointer4F02/03; a new introduction naturally clears high marker bits before any next stage10.");
        }
        if (tree.equals("mspac-is-back")) {
            if (enabled) {
                createLabel(toAddr(0x3b1a), "ATTRACT_CHALLENGE_GATE", true);
                createLabel(toAddr(0x3cf4), "ATTRACT_CHALLENGE_DRAW", true);
                setPlateComment(toAddr(0x3b1a), "Stage0F table3E86 selects this wrapper. Only previous logical X113 calls native3497 then draws CAN YOU BEAT / ALL 54 STAGES? at x80/y184 and x72/y200, centered x128 beneath her final stop. Other frames tail-jump3497; animation ticks once per frame, no new persistent RAM. Retired low U7 fruit-history3B08-29 is bypassed by2BF4->8793. HIGH physical6J remains independent. Native help/start screen clearing owns cleanup.");
                setPlateComment(toAddr(0x3cf4), "Two native2C62 records at3B08/3CE0, white0F, draw/clear terminators. This32-byte low U7 allocation starts AFTER preserved live empty sound streams3CDE/DF; physical6J fruit helper at HIGH BCE0 is separate. Audited baseline read controls cover attract/service, gameplay and fruit. Guarded font26 question mark replaces an unused opening quote only. No decode traps or hardware writes added.");
            }
            createLabel(toAddr(0x0500), "HUD_GAME_OVER_CREDITS", true);
            setPlateComment(toAddr(0x0500), "Final-game0952 calls here once: clear6 cells in each wrapped bottom HUD row400D-4012/402D-4032 plus matching colors, exactly24 stores, then tail-JP native2BA1. Credit/life/fruit cells and original credit/free-play writer remain untouched.22FD's mode0/1 return timing stays exact; next READY restores meters.");
            createLabel(toAddr(0xb650), "HUD_CENTERED_CELL", true);
            setPlateComment(toAddr(0xb650), "21F7 redirects here. Bounded7-entry map selects upper/lower copies of native meter glyphs with4px vertical offset, giving y276-283 inside the16px HUD. Both rows have the same palette; AF/BC/DE and horizontal advance preserved.211A->B641 rewrites both speed-cap halves.14 guarded legacy5E glyphs28-2E/8C-8E/AC-AF; original instruction glyphs unchanged. No extra RAM/per-frame/I/O work.");
            createLabel(toAddr(0xb630), "ATTRACT_STARRING_NAME", true);
            setPlateComment(toAddr(0xb630), "Yellow STARRING text33: enabled370B/C points here instead of native3D95. Native record has only10 cells; this11-cell MS. PAC-MAN record adds the period AND retains a space. Header026E=x80/y128, color89 and draw/clear terminators remain native. Reuses already audited physical6J high-mirror padding; old3D95 text stays intact. No new graphics/RAM/code hooks.");
            createLabel(toAddr(0x0471), "ATTRACT_INSTRUCTIONS_GATE", true);
            setPlateComment(toAddr(0x0471), "Variation-only stage10 gate, reached by enabled U7 table3E88. 4F01=80 owns one illustrated sheet,FF passes through to original3EC9. Retired animation RAM4F02/03 holds frame delay,4F04/05 next B580 text record,4F06 eye phase,4F07 enables the sprite example. Reveal every45 frames, hold complete sheet900 frames. Native introductory bulb refresh clears the marker next cycle. No new RAM/hardware I/O or interrupt hooks; coin/service handling remains upstream. B400 animates eyes, B420 draws exact native fruit/meter/score art in regular playfield quadrant order. Eighteen audited legacy character slots60-6D/70-73 hold deduplicated native score sprite quarters. Additional audited74-76 shift the instructional speed example3px right to align visible edges. The full sheet occupies y32-255, centered between scores and credits. No wall/filler/gameplay-HUD/sprite artwork changes.");
        }
    }
}
