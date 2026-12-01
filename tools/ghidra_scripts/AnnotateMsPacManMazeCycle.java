import ghidra.app.script.GhidraScript;

public class AnnotateMsPacManMazeCycle extends GhidraScript {
    public void run() throws Exception {
        // Only the enabled daughterboard view contains this routine.
        if (getByte(toAddr(0x94bd)) != (byte)0x3a || getByte(toAddr(0x94be)) != (byte)0x13) return;
        String tree=getScriptArgs()[0];
        long[] entries={0x946a,0x947c,0x94a1,0x94bd,0x94ec,0x9504,0x9524,0x9561,0x87cd,0x95c3};
        String[] names={"MAZE_WALL_STREAM","MAZE_DOT_STREAM","MAZE_COMPLETION_COUNT","MAZE_TABLE_LOOKUP",
            "MAZE_DRAW_ENERGIZERS","MAZE_SAVE_ENERGIZERS","MAZE_FLASH_ENERGIZERS","MAZE_SCATTER_TARGETS",
            "MAZE_FRUIT_PATH","EARLY_LEVEL_TUNNEL_MARKERS"};
        for(int i=0;i<entries.length;i++) {
            createLabel(toAddr(entries[i]),names[i],true);
            disassemble(toAddr(entries[i]));
        }
        createLabel(toAddr(0x4e13),"CURRENT_PLAYER_LEVEL_ZERO_BASED",true);
        createLabel(toAddr(0x94df),"OPENING_MAZE_ORDER",true);
        setPlateComment(toAddr(0x94bd),"Shared maze selector. Input HL is a four-word pointer table; output BC is the selected pointer, HL advances to its high byte, DE is preserved. Reads current-player zero-based level 4E13, never changes it. Main task 241C->946A chooses walls; 244B/248A->9484 chooses dot save/restore stream; active loop completion uses 94A1; energizer draw/save/flash use 94EC/9504/9524; random scatter destinations use 9561; fruit entrance/exit paths use 87CD. Caller 95CE has a two-word early-level tunnel table gated by 95C3. Stock 94C3/94D8 use signed JP P, producing unsafe high-level indices. The first thirteen entries at 94DF are 0,0,1,1,1,2,2,2,2,3,3,3,3. Later stock indices repeat layouts 3/4 in groups of four.");
        setPlateComment(toAddr(0x95c3),"Tunnel slowdown markers are separately gated by overall level (stock: first three levels); do not reset 4E13 to select a returning maze. Maze palettes at 9590 and fruit type at 875F also use overall level, independently of geometric layout. Geometry and its dependent pointer tables must share one selector.");
        if(tree.equals("mspac-is-back")) {
            setPlateComment(toAddr(0x94bd),"Variation retains the stock thirteen-board opening. Unsigned CP 0D / JR C selects that table only for levels 0..12. Otherwise maze=((level-13)&0F)>>2, yielding four boards each on layouts 1/2/3/4 from board 14. Rejoins the shared pointer lookup, preserving DE and never writing 4E13. All geometry-dependent consumers therefore agree. U6 is assembled in decoded CPU address order and scrambled for physical storage by the source build; package as mspacmnf/u6 without changing the parent's U6. Separate overall-level palette, difficulty, fruit, intermission and tunnel-marker policies are retained.");
        }
    }
}
