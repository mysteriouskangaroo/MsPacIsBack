# Ghost-speed validation: 150% non-blue, stock blue

Recorded November 30, 2026 (America/New_York).

The named fast-chip variation now runs roaming ghosts at 150% of original
speed while not blue. This adds 25 percentage points to the previous 125%
rule. Blue ghosts use their original, unmodified frightened speed. The
per-ghost blue flags control the exception independently, including tunnels.

## Checks passed

- Source assembly, chip sizes/layout, retained player speedup and startup checks.
- Two-pass checksum finalization: even/odd sums remain zero.
- 22 ROM-free source/deployment regression tests.
- Exact merged archive startup/attract/coin/start/RAM/video smoke in WolfMAME 0.256.
- 26 local seeded ghost movement/collision scenarios.
- Preservation of all 76 unrelated merged-set files. The clone 6F is replaced;
  six clone companions support the maze-cycle and rotation modifications.

| Pattern movement bits | Original pixels / 64 frames | Non-blue modified | Blue modified |
| ---: | ---: | ---: | ---: |
| 32 | 128 | 192 | 128 |
| 16 | 64 | 96 | 64 |
| 24 | 96 | 144 | 96 |

Actual Z80 write taps also verify the selected normal/frightened/tunnel/
Elroy masks. Mixed groups keep blue ghosts at stock speed and boost only
their non-blue peers. A transition case toggles blue every 16 frames and
measures 160 total pixels versus 128 original, reflecting half a scenario
at 3/2 and half at stock speed. Returning eyes remain 128 -> 128; house
movement remains 32 -> 32. Contact tests preserve death and a single ghost
award. Source-built chip comparison confirms the player fast gate remains intact;
only the documented scheduler, maze and playfield-rotation regions differ.
All 26 scenarios also pass with the variation on inverted board 30 using
`python tools/test_ghost_speed.py --inverted`.

## Delivered artifact

Installed: `C:/games/mame/MAME 0.158 ROMs/mspacman.7z`.
Local: `src/mspac-is-back/build/merged-roms/mspacman.7z`.
Current source/archive/companion digests and checksum compensation are recorded
in generated verification and checksum reports. The current package includes
the later maze-cycle and fixed-HUD rotation changes; see PLAYFIELD_ROTATION.md
and MERGED_BUILD.md. All six clone companions must accompany mspacman.7z.

The first installed original remains in
`build/deployment-backup/mspacman.pre-build.7z`.
Rerun with `./tools/Test-GhostSpeed.ps1`; generated evidence is in the
variation build directory. These are controlled RAM-seeded scenarios;
complete interactive gameplay, audio and physical timing are not established.
