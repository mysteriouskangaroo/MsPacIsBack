# Maze cycle validation

The stock opening remains: boards 1-2 layout 1, 3-5 layout 2, 6-9 layout 3,
10-13 layout 4. From board 14, repeat four boards each on layouts 1/2/3/4.
Overall difficulty, fruit, palettes/intermissions and the original level-gated
tunnel-marker policy continue independently of geometric layout. Boards 30-45
rotate the playfield 180 degrees, 46-61 are normal, and orientation alternates
by sixteen-board cycle thereafter. The score and bottom fruit/lives HUD stay fixed.

`python tools/test_maze_cycle.py` executes real source-built routines in the
exact built archive plus all six recorded clone companions. RAM stubs disable
interrupts and HALT after posting a completion marker; the host services the
watchdog. No CPU-ROM bytes are patched.

The checks cover all 256 level indices against seven geometry tables, the
selector register/stack contract, and preservation of overall level. Boards
1-93 are rendered and compared with their layout's first screen, rotated when
required, with totals 224/244/242/238 and four energizers. Every rendered board
also checks partial dot/energizer save/restore, completion, and level/difficulty
advance. A stock two-player exchange checks the incoming player's layout.

`maze-cycle-report.json` records results and current source/archive/companion
digests. `python tools/test_maze_cycle.py --installed` repeats against the
actual deployed files and writes `maze-cycle-installed-report.json`.
See [rotation tests](PLAYFIELD_ROTATION.md) for controls, collision-coordinate
mapping, sprites, fixed HUD and inverted ghost scenarios, and
[packaging](MERGED_BUILD.md) for the required loose clone companions.

These are seeded routine checks, not 256 complete boards played. Interactive
gameplay, audio, service diagnostics and physical timing remain separate checks;
other original late-game bugs and level-counter wrap are outside this change.
