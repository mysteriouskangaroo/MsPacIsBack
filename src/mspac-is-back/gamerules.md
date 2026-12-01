# Ms. Pac Is Back rules

Based on the original `mspacmnf` speedup-chip version.

- Ms. Pac-Man retains the original fast-chip movement behavior.
- All four living ghosts roaming the maze move 50% faster than the original on average
  while not blue, including tunnel and Blinky's Elroy speeds.
- Frightened blue ghosts retain their original, unmodified frightened speed,
  including in tunnels and while flashing. Each ghost's own blue flag controls
  the bonus, so non-blue ghosts can stay fast while others are blue.
- Returning eyes and movement inside the ghost house retain their speed.
- The first thirteen boards retain the stock layouts: 2 on layout 1, 3 on
  layout 2, 4 on layout 3, and 4 on layout 4.
- From board 14, repeat four boards each on layouts 1, 2, 3 and 4.
- Boards 30-45 rotate the playfield 180 degrees; 46-61 are normal; alternate
  each sixteen-board cycle thereafter. Scores stay at the top; fruit history
  and remaining-life icons stay at the bottom, all upright. Moving fruit and
  actor positions rotate; artwork stays upright and faces travel. Controls stay
  screen-relative. The maze keeps its original center and READY sits below the
  rotated ghost house. Attract/intermissions stay normal.
- Walls, dots, power pellets, completion totals, fruit routes and ghost scatter
  destinations follow that shared layout selection.
- Overall level, difficulty, fruit selection, palette/intermission progression
  and early-level tunnel slowdown policy are not reset by returning to layout 1.
- Attract, intermissions, frame timers, fruit and animations retain their cadence.
- Existing scoring and collision handlers remain in use. Extra ghost movement
  checks contact before and after its additional step.

Build: `./build.ps1`. Play: `./tools/Start-Mame.ps1` (selects `mspacmnf`).
Local movement/collision tests: `./tools/Test-GhostSpeed.ps1`.
See `GAME_RULE_TRACES.md` for addresses and the build directory's
`ghost-speed-report.json` for measured results.

The source build, smoke test and controlled scenarios pass locally. Interactive
gameplay, service diagnostics, audio playback and board timing remain unverified.

The normal build now deploys the merged `mspacman.7z` to
`C:/games/mame/MAME 0.158 ROMs/`. `mspacmnf/pacfast.6f` is replaced and `mspacmnf/u6` is added in
that parent archive. The build additionally supplies clone-local 6E/6H/6J,
U5 and 5e, and deploys all six added chips as identical loose overrides under
`mspacmnf/` beside the archive. Keep that folder when copying the game.
The current speed rule remains 150% while not blue and stock while blue.

Local maze tests: `python tools/test_maze_cycle.py` after a normal build.

Rotation checks: `python tools/test_playfield_rotation.py` and
`python tools/test_ghost_speed.py --inverted`. See `../../docs/PLAYFIELD_ROTATION.md`.
