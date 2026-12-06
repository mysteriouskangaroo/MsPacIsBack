# Regression coverage

There is automated coverage, but two different layers have different jobs.
No line/branch coverage percentage has been measured, and a passing suite
does not guarantee that every gameplay or hardware regression is excluded.

| Layer | Runs automatically | Checks |
| --- | --- | --- |
| GitHub Actions | Every push, pull request and manual workflow run | All three assembly source trees with `-SkipPackaging`; ROM-free Python build-safety tests |
| Normal local build | Every packaged variation build | Chip capacities, layout, checksums, daughterboard encoding, source guards; exact-package MAME startup/attract/coin/start smoke; validated deployment |
| Local gameplay regressions | Explicit commands below, and after relevant rule changes | Seeded MAME gameplay, scores, collisions, sound commands, transitions, input, timing and rendered pixels |
| Interactive/cabinet validation | Manual | Human play/audio, real controls, board revision, chip/pinout/programmer configuration and hardware timing |

## GitHub / source-only checks

```powershell
./src/originals/asm/build.ps1 -SkipPackaging
./src/speedup-originals/asm/build.ps1 -SkipPackaging
./build.ps1 -SkipPackaging
python -m unittest discover -s tests -p 'test_*.py' -v
```

The current suite has 54 tests covering chip sizes and encoding, checksum
failures/bypasses, source/layout restrictions, graphics allocation guards,
the ghost collision checkpoint, missing inputs, stale-output rejection,
backup preservation and rollback after a failed deployment. Real assembly
tests use isolated source copies without supplied CPU/graphics/sound ROMs.
Deployment tests use fake temporary files and never touch installed MAME.

The repeated Actions failure was
`test_failed_archive_deploy_restores_prior_clone_override`: production resolves
the destination path, while the mock compared an unresolved spelling. On a
runner with an equivalent but different path spelling, the mock never threw,
so the test failed with `OSError not raised`. The corrected test resolves both
paths, deliberately exercises an alias on every host, verifies that both
companion chips were replaced before failure, and checks that rollback restores
them and removes staged files. Production deployment and ROM rules did not
need to change. Local reproduction failed before the fix and passes after it.

## Local MAME coverage

Build normally again after `-SkipPackaging` before running these commands.
Gameplay runners require the configured local emulator, source-built packages
and locally supplied graphics/PROMs. Some comparison/reproduction tests also
require the historical source-built baselines under the ignored `build/` tree;
they cannot all run from a fresh checkout without preparing those baselines.
Never substitute original CPU ROMs for a missing source-built baseline.

| Area | Main commands under `tools/` |
| --- | --- |
| Ghost crossings, normal/blue outcomes, deaths/respawns, pause, IRQ timing | `test_ghost_collision.py --installed`, `test_ghost_collision.py --installed --gameplay` |
| Ghost speed tiers, frightened/tunnel/Elroy/eyes/house behavior | `test_ghost_speed.py`, `test_ghost_speed.py --inverted` |
| Fruit pickup bounds/tunnel gates, replacement/popup timers, repeated tone | `test_fruit_collision.py --installed`, `test_fruit_popup.py --installed`, `test_fruit_sound.py --installed` |
| Bonus awards, high score, extra lives, history, time bonus | `test_galaxian_bonus.py --installed`, `test_clearing_bonus.py --installed` |
| Maze geometry, routes, rotation, saved dots, board progression | `test_maze_cycle.py --installed`, `test_hybrid_mazes.py --installed`, `test_playfield_rotation.py --installed` |
| Palettes, board starts, rack skips, HUD, wall/artwork pixels | `test_board_start_colors.py --installed`, `test_board_start_colors.py --installed --rack-skip`, `test_maze_palette.py --installed`, `test_hud_meters.py --installed`, `test_hud_border.py --installed` |
| All intermissions, finale, player endings, music command timing | `test_missy_intermission.py --installed`, `test_act6.py --installed` |
| Per-player continues,10-second timer, coins, credits, preserved maze/opponent | `test_continue_screen.py`, `test_continue_screen.py --installed` |
| Returning eyes across energizer/ghost contact, score popup, home entry and regeneration | `test_returning_eyes.py`, `test_returning_eyes.py --installed`; `--quick --reproduce-only` checks the retained source-built pre-fix package; `--reference` proves the same bug in the unchanged source-built speedup game |
| Attract messages, timing, coin/start/service interruptions | `test_attract_instructions.py --installed`, `test_attract_challenge.py --installed` |

Prefix a command with `python tools/`, for example:

```powershell
python tools/test_ghost_collision.py --installed --gameplay
```

The collision repair was checked with 11,648 ghost movement scenarios, 64 real
IRQ gameplay cases and 7,272 fruit collision cases, alongside speed, score,
maze, HUD, attract and intermission regressions. These are scenario counts,
not percentages of all game behavior. Reports record the source digest and
exact archive/override identities so stale ROMs cannot silently count as a pass.

MAME tests use scenario RAM seeds and sometimes RAM CALL stubs; the shipped
game does not depend on them. Sound-command checks do not establish what a
person hears, and sampled timing does not prove every physical-board frame.
Keep CI source-only; do not upload supplied ROM assets or run the local
emulator suite on GitHub to make its check green.
