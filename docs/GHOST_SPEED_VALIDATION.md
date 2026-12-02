# Ghost-speed validation: board tiers, stock blue

Recorded December 2, 2026 (America/New_York).

The board table in `src/mspac-is-back/gamerules.md` is authoritative. Its
33.33% entries preserve the existing exact+33% implementation.

The fast-chip variation uses normal roaming ghost speeds relative to
**unmodified board-1 normal ghosts**, whose average is 15/16 pixels/frame:

| Boards | Requested increase | Measured pixels / frames | Average pixels/frame |
| --- | ---: | ---: | ---: |
| 1 | 33% | 1995 / 1600 | 1.246875 |
| 2-4 | 33% | 6783 / 5440 | 1.246875 |
| 5 | 33% | 7581 / 6080 | 1.246875 |
| 6-18 | 50% | 855 / 608 | 1.40625 |
| 19-36 | 70% | 969 / 608 | 1.59375 |
| 37-54 | 80% | 513 / 304 | 1.6875 |

The different sampling windows cover complete fractional-scheduler and
movement-mask periods. Board 5's original speed increase is cancelled,
so boards1-5 all have the same speed. Later boards use the table's targets
rather than compounding another stock difficulty increase.
These measurements use the standard difficulty schedule; alternate DIP
settings are not measured.

Blinky still selects the original low-dot masks on every board. His Elroy
boost relative to the other ghosts is preserved: on late boards the first
boost is 20/19 and the second is 21/19. Over the same 608-frame window,
late-board Blinky moves 1020 or 1071 pixels versus 969 for ordinary ghosts.
Tunnel masks retain their proportional slowdown. Blue, flashing and blue
in tunnels retain original speed; each ghost's own blue flag controls the
exception. Eyes and house movement remain unchanged.

## Checks passed

- Source assembly: exact physical chip sizes, complete address coverage,
  original player speedup, startup entry points and bank mappings.
- Two-pass checksum compensation: original startup failure branch retained,
  even/odd byte-lane sums zero in all three checked base ROMs.
- 41 ROM-free source/deployment regression tests.
- Exact complete merged archive and all nine matching clone overrides pass
  MAME startup/attract/coin/start/RAM/video checks and are deployed normally.
- 434 RAM-seeded movement/collision scenarios across boards1,2,4,5,6,9,10,
  18,19,36,37,54,55,256, including actual stock movement masks and both Elroy stages.
- 41 additional scenarios exercising movement exceptions and collisions
  on inverted board36, with actual masks also checked on boards30,46 and62.
- Normal/frightened/tunnel/Elroy mask-selection write taps, mixed blue flags,
  blue transitions, unchanged eyes/house and lethal/edible contact handoffs.
- Read taps confirm no accesses to decoder-disable traps `97F0-97F7` during
  the movement scenarios. The selector jumps from97E0 to HIGH6J BDC0,
  before the97F0 trap.4FC0/1 holds a16-bit phase;4FC2 remembers the board.
  Exact fractions33/100,59/340,19/380 cancel native board1/2/5 acceleration;
  later tiers use7/38,13/38,8/19. One extra unused work-RAM byte is allocated.
- Installed-ROM rotation checks and maze progression across all 256 board
  values, plus54 natural board starts through Act6 and54 rack-skip starts
  with their sprite color attributes.
- 1024 all-board native difficulty/energizer activation/expiry cases, covering
  both players and normal/hard difficulty; both native Elroy masks and low-dot
  thresholds are preserved. Movement ratios above use standard difficulty.
- Proportional bottom bars: floor(boost*13/80)=5/8/11/13 speed pixels;
  energy uses floor(full4DBD/45), with6 seconds/720 units equal16/16 pixels.
  Centered3px speed cap2C/AD preserves a true11/13 fill and the6px gap.
- All 76 unrelated merged-set entries preserved; only clone-local chips
  and the already established character-graphics changes are supplied.

Tests use actual Z80 pixel/mask write taps. Expected speeds derive from the
requested target and source-built stock mask populations, rather than a
hardcoded assumption of 3/2 acceleration. No original CPU ROM binary is
read or compared by these tests.

Rerun `python tools/test_ghost_speed.py` and `--inverted`. Reports are
`src/mspac-is-back/build/ghost-speed[-inverted]-report.json`. These controlled
RAM-seeded scenarios do not establish full gameplay, audio or physical-board
timing. The natural54-start test advances using the dots counter;54 rack-test
starts use the real rack-test DIP. Neither plays complete mazes.

## Artifacts and physical installation

Installed archive: `C:/games/mame/MAME 0.158 ROMs/mspacman.7z`.
Local archive: `src/mspac-is-back/build/merged-roms/mspacman.7z`.
Keep its nine clone-local loose overrides beside it under `mspacmnf/`.
Current source/archive/companion digests are recorded in the generated
verification and deployment reports. The first installed archive remains
recoverable in `build/deployment-backup/mspacman.pre-build.7z`.

Physical CPU outputs are in `src/mspac-is-back/build/chips/`; U5/U6/U7
files use physical address/data encoding, not decoded CPU address order.
This board-table and bar-scale change updates6E,6F,6H,6J,U5,U6 and5E.
For the complete current variation,
the changed CPU chips relative to the fast reference are 6E, 6F, 6H, 6J,
U5,U6 and U7. This board-table change leaves the preceding U7,5F and PROMs
unchanged. The modified graphics chip5E is emitted at
`src/mspac-is-back/build/assets/5e`. Do not program `cpu-enabled.bin` or
`cpu-disabled.bin` into a chip: they are analysis views.

`AGENTS.md` requires physical-ROM compatibility for every variation. Before
calling this ready to burn/install, confirm the intended board revision,
chip types/pinouts/programmer settings and hardware/interrupt timing. The
board has not been inspected; an emulator pass does not close those items.
