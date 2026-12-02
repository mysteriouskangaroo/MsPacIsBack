# Galaxian bonus and energizer risk/reward

Boards1-9 are cherry100, strawberry200, orange500, pretzel700, apple1000,
pear2000, banana5000, banana5000, Galaxian7650. Starting on board10, stage maxima repeat
apple, pear, banana, Galaxian. Each eaten energizer lowers the next bonus by
one rank. Each of the two releases samples remaining pellets when it appears;
its value then stays fixed until collected or expired.

| Stage maximum | 4 left | 3 left | 2 left | 1 left | 0 left |
| --- | --- | --- | --- | --- | --- |
| Apple | Apple | Pretzel | Orange | Strawberry | Cherry |
| Pear | Pear | Apple | Pretzel | Orange | Strawberry |
| Banana | Banana | Pear | Apple | Pretzel | Orange |
| Galaxian | Galaxian | Banana | Pear | Apple | Pretzel |

The first question-mark board is board10 (apple), then board11 pear, board12
banana, board13 Galaxian, board14 apple, and so on. The HUD scrolls the last
five board stages. Four distinct question-mark/fruit icons show the stage's
maximum, regardless of which fruit was earned. Lives remain at the bottom,
and the HUD stays upright when the maze rotates.

## Implementation

Canonical Ghidra9504 and U6 comments establish the live/saved distinction:
the stock maze-specific four-address list at951C is selected through94BD;
9504 copies live tile values into current-player4E34..37. Saved values normally
refresh on life/player handoff, not continuously. Glyph14 is present,40 eaten.
Flashing9530 changes color RAM only. VariationBE68 maps these reads through
rotation-aware0F42. Calling9504 before counting avoids stale saves and dark
flash phases, without a new RAM counter or touching inactive-player4E38..65.

875F maps nine fixed stages to indices0..7 (repeating banana on7/8), then
jumps8128 to refresh/count four tiles.8150 computes
`((4E13-1) & 3) + remaining`, giving indices0..7. Both
40/B0 dot thresholds, release flags, collision radius, and87CD routes remain.
Bonus type is deterministic; route selection still uses the original R source.

Eighth triple87B2 is38/09/0D. PackedBCD50/76 at2B31/32 AND U5overlay8111/12
awards7650.8833 CALL8030->8170 returns popup3E for0D, original index+2 otherwise,
and restores C's score index before original task19. Carry/high score/extra
life/popup expiry remain original. Galaxian's moving and fixed HUD artwork is
12x12, matching usual fruit. White7650 uses3x5 digits at(1,1),(5,4),(9,7),(13,10),
matching banana5000's15x14 diagonal.5F38/3E replace verified duplicate aliases
34/36, preserving original sack07,baby0F,blank1F and every other sprite.

8793 jumps8033, using zero-based4E13 directly, including board256. Boards1-5
draw a prefix;81B0 starts a five-icon window at level-4. Table8060 has nine
fixed pairs and four periodic pairs8072..79.2C13 CALL80B0 wraps DE807A->8072
and advances HUD HL by2.2C03 CALL80F0 maps risk codes7C..7F to the native quartet basesA0/A4/A8/78
through table81EC. It draws the original quartet, then replaces only top-left
with a custom7C..7F corner. Every native fruit pixel, size and RGB color stays
exact. Six new white pixels in empty upper-left space form a3x5? atx0..2,y0..4.
The separate normal apple/pear/banana/Galaxian renders are the visual reference.

Risk stage colors are native14/17/16/09.2C0C CALL8108 applies these unchanged;
only the risk Galaxian color pointer8079 changes its top-left to13 through0FF1. Original
Galaxian09 has no white. Palette13 at physical4A004C-004F becomes00/01/09/0F
(transparent/red/yellow/white); the corner reencodes native red/yellow exactly.
Other three quadrants and fixed board9 Galaxian keep09. No normal fruit palette
is changed. The recorded pre-change93-board/five-intermission audit observed
zero writes of palette13; palettes that were blank but actually used were not
selected. Existing Surprise02 remains exact. Primary7F/sound PROMs stay exact.

Fixed Galaxian uses78-7B; question corners7C-7F were blank and absent from real
maze output.6E/6F return to original blanks. Never reuse blank wallFD. All wall/
filler bitmapsC0-FF stay original except approved rotated copiesC2-C7.

Helpers use reviewed U5 padding8030-8047,8060-807F,80B0-80BF,80F0-80FF,
8108-810F,8128-813F,8150-815F,8170-817F,81B0-81BF,81E8-81EF, outside all40 overlay source windows
and decoder traps.8769-876F reuses the skipped old random-selector body. Keep
adjacent live bytes and physical chip sizes/scrambling.
These helpers run at fruit releases or HUD draws, not in the interrupt paths;
full physical-board timing remains unverified.

## Verification and limits

`python tools/test_galaxian_bonus.py` and `--installed` test the exact built
and installed archives plus all eight clone overrides. Each run covers:

- 3588 isolated source-code scenarios: all248 later board values and all five
  remaining counts; all16 spatial masks/both releases/both players across all
  maze/orientation/phase combinations; within-board4->0 changes; all eight
  awards for both players; all256 rolling-history windows.
- Stale saved pellet values, dark/visible flash colors, unchanged inactive
  player saves, no decoder-disable trap reads, and protected lives cells.
- Ten bitmap checks: moving Galaxian,7650,fixed Galaxian, three original native
  fruit icons, and four question variants. Compare actual rendered native and
  risk fruit pixels/colors directly after removing just the six white mark pixels.
- 62 real coin/start/main-loop scenarios covering all four maximum tiers,
  all remaining counts, both players, and normal/rotated stages. Correct
  awards carry to10000, update high score, grant one extra life, and clear
  each original popup on its original timer.

Test-only RAM seeding sets board/pellet/collision/score state and removes
incidental dots; no ROM is patched and no runtime script ships. These checks
do not simulate full maze play or validate physical-board timing/audio playback.
Existing intermission, rotation/READY, maze, inverted ghost-speed and
board-start color tests cover related regressions. Maze tests check emitted
glyphs against HUD allocations and compare all wall/filler graphics, including
blankFD. All93 real board starts check HUD glyphs stay in the five history
slots. This catches visible corruption even when tile RAM itself is correct. ROM-free tests validate
blank/duplicate guards, source paths and real -SkipPackaging builds.

## Physical outputs

This rule update changes CPU6H,U5 and graphics5E. Existing Galaxian7650 also
needs U6/5F; the complete variation additionally uses earlier6E/6F/6J and
lookup4A changes. Full programmer images are under build/chips and assets/5e,
assets/5f (4096 bytes each), assets/82s126.4a (256 bytes). Four64-byte bonus strips and a
four-byte palette13 strip are intermediate assets, not complete programmer images.
U7,primary7F and sound PROMs remain unchanged. Board revision/chip type/pinout,
programmer configuration, interactive gameplay and board timing still require
verification before physical installation.

Normal build deploys mspacman.7z (85 members,76 unrelated entries preserved)
plus eight identical clone-local overrides in installed mspacmnf/. Results:
build/galaxian[-installed]-report.json; screenshots in galaxian*/snap and
main-loop screenshots in galaxian*/gameplay/snap.

This visual update changes6H,U5,5E and4A relative to the shared-glyph version.
The full programmer image assets/82s126.4a (256 bytes) must include BOTH02 and13
changes; the four-byte risk-palette.bin is only an intermediate strip. Existing
chip/programmer/board and timing limitations still apply.

The board-stat HUD update uses the user-approved five-icon history and moves
all five life slots left. See [HUD_METERS.md](HUD_METERS.md) for layout and
verification; fruit art, colors, risk rules and awards are unchanged.

Fruit history is hidden along with both stat meters during every intermission
and closing pause. Native next-board difficulty/history setup restores the
latest five stage icons. This does not change bonus selection, awards or stored
board progression. See HUD_METERS.md for the state1F..23 gate and validation.
