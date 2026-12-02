# Playfield rotation

The [18-board cycle](HYBRID_MAZES.md) presents Ms. layouts1-4, original Pac-Man,
and mixtures1-4 on boards1-9. Boards10-18 repeat that order rotated180 degrees;
board19 returns to the first upright layout. The overall
level still advances normally. Scores stay upright at the top; history,
lives and meters stay at the bottom. Actor positions rotate with the maze,
artwork stays upright and joystick directions remain screen-relative.
Attract and live intermissions remain unrotated. Completed intermissions
retire their flag BEFORE queued next-board drawing, keeping maze and actor
orientation aligned after every scene.

## Implementation

Only playfield tile/color addresses are reversed. Maze walls, dots, energizer
draw/save/flash, door colors, collision reads and sprite presentation share
one phase derived from the current player's level. Occupied rows 1-31 rotate
about the original maze center, preserving the blank margin at row 0. Actor
coordinates include the matching eight-pixel correction. READY uses the empty
corridor above the rotated house; showing/clearing it leaves walls intact.
Logical actor coordinates,
ghost AI, fruit paths, scoring and difficulty remain in use. U5 overlays must
be changed in decoded U5 source, rather than overwritten physical 6H bytes.
Six exact rotated wall glyphs are generated in unused 5e slots C2-C7. Ten
source-defined thin outline joins inC8-CD/F6-F9 complete the hybrids; all HUD
glyphs remain intact. CPU chips are always assembled from source. See the
[rule trace](../src/mspac-is-back/GAME_RULE_TRACES.md) and the reproducible
`AnnotateMsPacManMazeCycle.java` Ghidra script for addresses and evidence.

## Local verification

The older dated results below describe the earlier four-maze feature.
Current nine-maze/18-presentation coverage and storage are in
[Hybrid mazes](HYBRID_MAZES.md).


After `./build.ps1`:

```powershell
python -m unittest discover -s tests -p 'test_*.py' -v
python tools/test_maze_cycle.py
python tools/test_playfield_rotation.py
python tools/test_board_start_colors.py
python tools/test_ghost_speed.py
python tools/test_ghost_speed.py --inverted
python tools/test_maze_cycle.py --installed
python tools/test_playfield_rotation.py --installed
python tools/test_board_start_colors.py --installed
```

November 30, 2026 (America/New_York): source assembly/structure, actual-package
startup smoke, 22 ROM-free tests, and all scenarios above passed locally.
The exact installed archive and nine clone companions were tested. Generated
reports record their source/archive/companion digests under the variation build.

- Maze tests check all 256 level bytes against eight geometry tables, render
  boards 1-93, and check dot/energizer counts, partially eaten save/restore,
  completion, difficulty advance and player exchange. Rotated screens are
  compared with their normal layout using exact wall-glyph rotation.
- The 6,016 rotation cases check all 256 phase values, mode/intermission gates,
  all 2,048 video/color addresses in both orientations with register preservation,
  896 actual collision-converter tile positions, both joystick ports over all
  sixteen input nibbles, energizer flashing, incoming-player phase, all six
  actor coordinate shadows and both cabinet/player orientation combinations. Complete sprite frame and
  flip bytes match the original upright rendering at the matching mirrored
  subpixel phase for every facing, blue state,
  fruit and cabinet presentation.
- Raster tests independently measure all nine rendered mazes: occupied pixels
  retain upright X=0-223, Y=24-271 in either orientation. READY show/clear tests
  use real text tasks in both orientations and assert an initially empty
  corridor and unchanged maze cells outside its six text/color cells. Generated
  snapshots show the normal/rotated maze and READY placement for each layout.
  READY tests now initialize the real actor positions, publish visible sprites,
  and require the text to stay clear of every initial actor rectangle. The
  flipped message is above the house at Y=128, clear of Blinky below it.
- Original score/lives/fruit tasks draw real HUD tiles and colors identically
  in normal and inverted gameplay. Tests assert the icons remain in the bottom
  HUD rows and no HUD task writes into the maze.
- All 64 X/Y subpixel combinations across four directions preserve the original
  mouth opening (half/closed/wide) while facing the rotated direction. Actor
  color reset and mode/state gating have independent initialization checks.
- The real transition test covers 93 board starts, all opening intermissions,
  and 92 next-board handoffs. Sprite shadow, double buffer and hardware colors
  stay at the normal 01/03/05/07/09 when active play starts. It seeds only dots
  eaten after five active frames to advance; it does not play whole boards.
- Current ghost movement/contact measurements pass in normal and inverted play:
  normal ghosts use +33/+50/+70% board tiers relative to stock board 1;
  Blinky keeps his low-dot boosts and blue/eyes/house retain original speeds.
  See [current speed validation](GHOST_SPEED_VALIDATION.md).
- Packaging validates all 64 rotated wall glyphs at pixel level, retains all
  76 unrelated archive members, and verifies the CPU/graphics MAME actually loads.

Tests seed RAM and invoke real Z80 routines; they do not patch CPU ROMs. The
full maze-render test and installed-file checks use the packaged game. These
checks do not replace interactive gameplay, sound playback, service diagnostics
or physical timing validation. In particular, sprite shadows and input values
are checked; these cases do not play every maze interactively.

December 1, 2026: [color handoff and mouth-phase fixes](SPRITE_RENDERING_FIXES.md)
add real transition coverage to the earlier isolated-routine checks.
