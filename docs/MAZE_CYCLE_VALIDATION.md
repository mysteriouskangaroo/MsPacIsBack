# Maze cycle validation

The opening is unchanged: boards 1-2 layout 1, 3-5 layout 2, 6-9 layout 3,
10-13 layout 4. Boards 14-17 use layout 1, 18-21 layout 2, 22-25 layout 3,
26-29 layout 4, then repeat those sixteen boards. Difficulty and fruit
continue with overall level. Palettes/intermissions and the original
level-gated tunnel-marker policy remain separate from geometric layout.

`python tools/test_maze_cycle.py` runs the exact built merged archive and its
required clone-local U6 through WolfMAME 0.256. RAM call stubs invoke real
Z80 routines; no CPU ROM is patched by the test. The stubs disable interrupts,
service the watchdog, and wait for a completion marker before checking output.

The local checks cover:

- Every level byte 0-255 against seven tables: walls, dots, completion counts,
  power pellets, scatter targets, fruit entrance paths and fruit exit paths.
- The selector's BC/HL/DE/stack contract and preservation of overall level.
- Boards 1-61 rendered by the original wall/dot routines. Each returning maze
  must reproduce its first screen, with totals 224/244/242/238 and four power
  pellets. This covers the original opening and three later complete cycles.
- Partial dot/energizer save and restore through 2487 and 2448.
- Completion through 08CD and next-board/difficulty advancement through 0A7C.
- The stock two-player state exchange at 0AA6 and incoming-player selection.

`maze-cycle-report.json` records these results and source/archive/override
digests. `python tools/test_maze_cycle.py --installed` repeats the scenarios
against the deployed files and writes `maze-cycle-installed-report.json`.
`ghost-speed-report.json` records the 26 existing movement/contact scenarios;
its source-build comparison permits changes only in the documented ghost
hook/helper/checksum and decoded U6 selector. The smoke check independently
requires the decoded U6 actually loaded by MAME to match the rebuilt source.

Normal build deploys the same archive and identical U6 to the configured ROM
directory. The extra loose file is necessary because MAME prefers the shared
original U6's CRC within a merged archive. See [packaging](MERGED_BUILD.md).

These are seeded automated execution checks, not interactive gameplay, sound
playback, service-mode testing, physical hardware timing, or proof that other
late-game bugs are fixed. Exhaustive selector inputs do not mean 256 full
boards were played. Interactive testing of returning layouts is still needed.
