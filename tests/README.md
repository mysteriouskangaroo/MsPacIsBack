tools/project.py smoke runs tests/mame-smoke.lua against the exact ZIP built
from source. It checks startup reaches attract, exercises coin/start, observes
work/video RAM changes, and captures screenshots. It does not prove complete
game rules, audio playback, service diagnostics or board timing.

Extend this directory with rule-specific scenarios before changing gameplay.

`ghost-speed.lua` and `tools/Test-GhostSpeed.ps1` compare the exact built
speedup-originals and mspac-is-back archives. Twenty-six seeded scenarios cover
21 mask/mode combinations, a blue-state transition, unchanged returning-eye/
house movement, and two collision handoffs. Write taps count the Z80's actual gate and pixel writes.
The runner checks the selected mask and the exact 3:2 non-blue and unchanged blue pixel counts, and
compares source-built chip differences to catch accidental player/other-chip
changes. These emulator tests are local only; CI does not run them.

`python tools/test_maze_cycle.py` runs the built variation and clone-local U6
with RAM call stubs: all 256 level indices across seven geometry tables,
boards 1-61 rendering/dot-save/completion/difficulty, and a two-player exchange.
See `docs/MAZE_CYCLE_VALIDATION.md` for the scope and limitations.
