# Ms. Pac Is Back rules

Based on the original `mspacmnf` speedup-chip version.

- Ms. Pac-Man retains the original fast-chip movement behavior.
- Normal roaming ghosts move +33% on board 1, +50% on boards 2-13, and +70%
  from board 14, relative to unmodified board-1 normal ghosts. These targets
  cancel the stock board-2/5 speed increases instead of compounding them.
- Blinky retains the original per-board low-dot speed boosts. Tunnels retain
  their proportional slowdown, with the same board-specific multiplier.
- Frightened blue ghosts retain their original, unmodified frightened speed,
  including in tunnels and while flashing. Each ghost's own blue flag controls
  the bonus, so non-blue ghosts can stay fast while others are blue.
- Returning eyes and movement inside the ghost house retain their speed.
- Roaming normal ghosts blink their eyes during the last180 game ticks
  (about3 seconds) before a scheduled reversal. Six short blinks replace the
  eyes with small lines in their original white outline color. Body colors and
  foot animation stay native. The warning pauses with the energizer/reversal
  timer and excludes blue ghosts, returning eyes, house movement and cutscenes.
- The first thirteen boards retain the stock layouts: 2 on layout 1, 3 on
  layout 2, 4 on layout 3, and 4 on layout 4.
- From board 14, repeat four boards each on layouts 1, 2, 3 and 4.
- Preserve the opening maze colors. Later colors repeat five four-board bands,
  adding the original light-blue/yellow-dot scheme after the first-board color.
  Its first return is boards22-25, then42-45,62-65, and so on. Palette progression
  uses the overall board independently of maze layout or upside-down orientation.
- Boards 30-45 rotate the playfield 180 degrees; 46-61 are normal; alternate
  each sixteen-board cycle thereafter. Scores stay at the top; fruit history
  and remaining-life icons stay at the bottom, all upright. Moving fruit and
  actor positions rotate; artwork stays upright and faces travel. Controls stay
  screen-relative. The maze keeps its original center and READY sits above the
  rotated ghost house. Attract/intermissions stay unrotated.
- After board 13, the second Act III becomes ACT 4 MISSY. Junior waits beside
  his parents; the stork reveals a baby girl with a tiny red bow. Original
  animation/timing remain.
- After board 17, the third Act III becomes ACT 5 SURPRISE. The same stork
  delivery reveals a baby-sized Galaga alien, with cyan/orange/yellow art.
  Both older children face outward beside Ms. Pac-Man. The delivered native
  baby stays hidden through the closing pause until the scene clears.
  Junior after board 9 stays original.
- Galaxian follows banana: board8 awards7650 points. From board9, maximum
  bonuses cycle apple, pear, banana, Galaxian. Each eaten energizer lowers the
  next release by one rank; remaining pellets are sampled separately at each
  appearance. Original fruit paths, awards and popup expiry remain.
- Bottom history scrolls the last seven stage icons. Each later stage has its
  own question-mark/maximum-fruit icon, independent of the bonus actually earned.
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
U5, 5e, 5f and lookup PROM82s126.4a, and deploys all eight added chips as identical loose overrides under
`mspacmnf/` beside the archive. Keep that folder when copying the game.
The speed tiers use the overall board number; maze loops never reset them.
Blue ghosts keep their stock speed.

Local maze tests: `python tools/test_maze_cycle.py` after a normal build.

Rotation checks: `python tools/test_playfield_rotation.py` and
`python tools/test_ghost_speed.py --inverted`. See `../../docs/PLAYFIELD_ROTATION.md`.

Intermission checks: `python tools/test_missy_intermission.py --installed`.
See `../../docs/MISSY_INTERMISSION.md` for the implementation, screenshots,
physical-chip outputs and test limits.
