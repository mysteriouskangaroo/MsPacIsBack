# Ms. Pac Is Back rules

Based on the original `mspacmnf` speedup-chip version.

- Ms. Pac-Man retains the original fast-chip movement behavior.
- All four living ghosts roaming the maze move 50% faster than the original on average
  while not blue, including tunnel and Blinky's Elroy speeds.
- Frightened blue ghosts retain their original, unmodified frightened speed,
  including in tunnels and while flashing. Each ghost's own blue flag controls
  the bonus, so non-blue ghosts can stay fast while others are blue.
- Returning eyes and movement inside the ghost house retain their speed.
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
`C:/games/mame/MAME 0.158 ROMs/`. Only `mspacmnf/pacfast.6f` is updated in
that parent archive. The current rule is 150% original speed while not blue and stock speed while blue.
