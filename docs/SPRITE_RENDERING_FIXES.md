# Sprite color and mouth animation fixes

December 1, 2026 (America/New_York).

The intermittent wrong character colors came from the intermission sprite
copy. The longer maze renderer could leave a frame between initializing the
next board's colors and clearing the intermission flag. In that frame, the
old script copied its colors over the new ones. The fix clears that flag at
the beginning of next-board actor initialization, while retaining actual
intermission and attract behavior.

The rotated mouth issue was a separate phase mismatch: choosing the opposite
facing changed the stock animation's half/closed/wide frame at a stationary
position. Reflecting two animation-coordinate bits before stock frame indexing
preserves the mouth opening. Logical movement coordinates remain unchanged.

Evidence and addresses are in the variation's GAME_RULE_TRACES.md, source
comments, and reproducible AnnotateMsPacManMazeCycle.java annotations. CPU
changes build from text source and retain startup integrity checks.

```powershell
./build.ps1
python tools/test_playfield_rotation.py
python tools/test_board_start_colors.py
python tools/test_board_start_colors.py --installed
```

The focused test covers all 64 X/Y subpixel combinations in four directions,
plus mode/state gating and isolated board initialization. The transition test
runs the real game from coin/start through 93 boards and its intermissions.
It advances each board by seeding the dots-eaten counter after five active
frames; it never corrects color RAM, sprite attributes or intermission flags.
All 93 starts retain normal colors in actor shadows, the double buffer, and
the actual hardware sprite attributes. A write trace records the writer PC,
state, frame and value for changed color bytes. All 92 next-board handoffs
execute the early retirement of script copying.

Generated `board-start-colors-report.json` and
`board-start-colors-installed-report.json` record the exact source, archive,
and clone companions tested. Normal builds additionally check the decoded U5
actually loaded by MAME, including the animation hooks.

These are controlled tests with seeded completion, not full boards played.
Interactive gameplay, service/audio checks and hardware timing remain separate.
Restart MAME and start a new game after installing this build.
