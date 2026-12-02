# Act6 YOU WIN

Completion of board54, including rack-test skips, awards an additional100,000 points and ends that player's run. The native six-channel clapperboard opens with ACT6 and THE END. After97 frames it clears, then the celebration begins:

- CONGRATS MS. PAC MASTER!
- 100,000 POINT BONUS!
- All four ghosts, Pac-Man, Ms.Pac-Man, Junior, Missy and baby Galaga.
- FINAL SCORE: with the winning player's actual score below the characters.
- TRY FOR HIGHER SCORE!
- THANK YOU FOR PLAYING!

All four family members repeatedly jump. Both parents follow a smooth31-pixel arc over64 frames; Junior and Missy follow it in8-pixel tile steps. Baby Galaga jumps with them and completes two full rotations on each jump. Chase starts after the clapperboard and plays at its original normal pace for1280 native ticks (about21.3s). ActII retains its2x animation/music. The opponent continues in two-player mode; both players can independently finish. A fresh game starts normally.

Ghost tiers now follow gamerules.md: +33% on1-5, +50% on6-18, +70% on19-36,
+80% on37-54. The same selector drives the upright HUD speed meter. Stock
normal acceleration stays canceled; Elroy ratios, tunnel slowdown, blue,
returning eyes and house exceptions remain. Rack skip plays Act6 after54 just as it plays the earlier acts, then ends
that player's run. Seeded routine tests can still inspect later board values.

## Source and physical allocation

Baseline: build/act6-baseline/ contains the previous SOURCE-BUILT chips,
assets, complete merged package, assembly and verification.json, source digest
9a4d4115589c80b625fdd41fde27b56f7a6001296a0a0b96df472d78bab9e4c4.
No original CPU ROM was read for implementation, assembly or testing.

The first finale used physical6J330F-33FF (241 bytes), executing through highB30F. This update preserves a complete source-built predecessor at build/act6-celebration-baseline/, source digest7c7d5186c233902dfa86b0582be1c8ce38b3cee7f87617bfc63d0377b854f59e. The block now holds clapper initialization, the tableau, four family jumps and the score copy. Enabled low330F still comes independently from U7; live32FF-330E direction tables and all startup/service tables remain intact.

The additional readable decoded source is asm/act6-overlay.asm at unused U7 legacy Pac-Man text3818-38BB. tools/generate_act6_overlay.py --write assembles it and emits equivalent scrambled physical declarations in chips/u7.asm. Every normal build independently assembles the readable module and rejects any mismatch with the physical U7 output. This164-byte block holds the messages, THE END title, a five-row tile-column renderer and four-frame rotation table. Source-built predecessor audits observed zero reads across36283 board/attract/all-scene frames,66919 fruit-lifecycle frames and3271 real service frames. Live37FD title reads provide the positive control. Evidence is under build/act6-celebration-audit-final-glyphs/.

Only six graphics glyphs change:27 (retired quote),3C-3E (retired corners),77/8F (HUD art already relocated into centered glyphs). The same three baseline audits observed zero writes of these six glyphs. Native diagnostic digits30-39 and live border3F are preserved. graphics/act6.asm defines four complete quarter-turns of the existing baby and native-style comma/colon. Packaging guards each replaced glyph against the recorded source-built preimage. Earlier scenes keep their existing baby graphics19/1A. No sprite/PROM changes are needed: six native hardware slots still hold the four ghosts and both parents; the three children use background tiles.

4FCE owns the intro at80, twenty native awards at54..41, and final celebration at40. Intro script pointers/counters use native4Fxx RAM. After the clapper,4F02/03 becomes the1280-frame countdown and4F04 the transient tile jump height. The existing five-row child columns stay within y160..199. Parents use only their original position fields. No additional hardware memory, sprite slots, decoder changes or I/O accesses are introduced.

The clapper reuses native initializer361F with table offset0C, skipping its song request. Six original scripts run once per frame through34A3. Only common-script F7 at858B is skipped because it erases the title; THE END remains visible. Script completion8593 first clears the middle playfield, then8594 marks the following frame's tableau setup. Splitting clear/setup keeps each measured Act6 IRQ below the50,688-cycle frame budget. The native final closing timer/handoff remains unchanged.

Relative to the preceding deployed finale, changed physical chips are6E,6J,U7 and5E. The complete variation also includes its previously changed CPU/graphics/PROM chips; use verification.json's exact package and nine overrides. Chip capacities, native even/odd startup checks and daughterboard scrambling remain required.

## Flow and validation

GAME_RULE_TRACES.md and AnnotateMsPacManAct6.java record the native caller,
RAM, score/video/music and player-handoff evidence. The implementation uses
native2A65 scoring twenty times at5000, not a replacement score accumulator.
Final digits copy the winning player's native score header after all awards.
Scores preserve the native six-digit rollover. Native2195 closes once;
0940 handles current-player retirement/opponent continuation. No winner initializes board55. New games clear the finale owner.

Run the normal assembly build to retain exact chip sizes, complete layouts,
startup even/odd checks, physical encoding verification, complete-archive MAME
smoke test and deployment. verification.json records the exact source/archive
and all nine clone overrides. Act6 structural guards also check live adjacent
tables, message bounds, both speed thresholds and all scene/music handoffs.

Local commands:

- python tools/test_act6_allocation.py: read-only replay against the retained
  complete source-built predecessor; three fixture flows and positive control,
  zero U7 text reads and zero candidate glyph writes.

- python tools/test_act6.py (also --installed): real coin/start, natural54
  completion, exact awards/final digits/messages,32 parent poses, four child jump heights,
  all four baby orientations, two spins per jump, native clapper pixels, all nine character selectors, full207-note/pitch/control/onset comparison against source-built
  canonical Chase,1280 ticks per voice, closing/handoff/new-game checks.
  Cases: one player, real rack skip, player1 winner, player2 winner after native handoff, both
  winners. Includes zero clearing bonus with a win-award extra life and BCD
  rollover. Reports: build/act6-report.json and act6-installed-report.json.
- python tools/test_board_parameters.py (also --installed):1024 all-board,
  player/difficulty cases, exact new speed fractions and retained Elroy masks.
- Existing HUD, clearing-bonus, five-intermission/music, rotation, normal and
  inverted speed, natural54-board and rack54-board start tests cover the
  shared paths. CI's ROM-free source/build-failure tests remain separate.

The generated Act6 report records the maximum observed IRQ cycles,
including the initial page draw and native handoff; the test requires it
to remain below the50,688-cycle frame budget. Maximum observed Act6 IRQ is31,456 cycles; minimum SP is4F84, above4F60. The test retains raw
whole-scenario timing too; the unrelated seeded ordinary game-over path can
span multiple frames, so that elapsed disable/enable interval is not claimed
as Act6 execution time. These are bounded emulator measurements, not proof of
physical timing or safety. Interactive play/listening and board revision,
chip/pinout/programmer and hardware I/O review remain required before a
physical installation.
