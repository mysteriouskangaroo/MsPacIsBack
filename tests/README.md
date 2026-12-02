tools/project.py smoke runs tests/mame-smoke.lua against the exact ZIP built
from source. It checks startup reaches attract, exercises coin/start, observes
work/video RAM changes, and captures screenshots. It does not prove complete
game rules, audio playback, service diagnostics or board timing.

Extend this directory with rule-specific scenarios before changing gameplay.

`python tools/test_clearing_bonus.py` and `--installed` check6041 isolated
timer/award/display/sound cases and18 real clears after native two-player
pause/death/READY handoffs. They verify lowercase result rows, about four
seconds of flashing, exactly three Pac-Man dot sweeps or one original death
cue, a bonus-earned life whose jingle takes priority, ordinary extra-life
jingles, single awards,
score carries and player timers. See `docs/CLEARING_BONUS.md` for limits.

`ghost-speed.lua` and `tools/Test-GhostSpeed.ps1` compare the exact built
speedup-originals and mspac-is-back archives. Twenty-six seeded scenarios cover
21 mask/mode combinations, a blue-state transition, unchanged returning-eye/
house movement, and two collision handoffs. Write taps count the Z80's actual gate and pixel writes.
The runner checks selected masks and exact board-table non-blue/unchanged blue pixel counts, and
compares source-built chip differences to catch accidental player/other-chip
changes. These emulator tests are local only; CI does not run them.

`python tools/test_maze_cycle.py` runs the built variation and clone-local U6
with RAM call stubs: all 256 level indices across seven geometry tables,
boards 1-61 rendering/dot-save/completion/difficulty, and a two-player exchange.
See `docs/MAZE_CYCLE_VALIDATION.md` for the scope and limitations.

`python tools/test_board_parameters.py` and `--installed` execute1024 actual
difficulty/energizer lifecycle cases across all256 boards, both players and
both difficulty settings. They check full durations, native activation,
sound/immediate reversal, every countdown tick through expiry, reverse-only
sentinel1, preserved Elroy masks/dot thresholds and16-bit cadence reset.
`test_ghost_speed.py` measures434 movement/collision scenarios across every
new speed boundary, including both Elroy masks, and41 more with `--inverted`.
