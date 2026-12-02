# Maze colors: change every level

Starting with a new game, repeat this six-board sequence:

| Position | Scheme | Native palette |
| --- | --- | --- |
| 1 | First-board orange/peach | 1D |
| 2 | Light blue with yellow dots | 16 |
| 3 | Tan with red dots | 14 |
| 4 | Darker blue | 07 |
| 5 | Original Pac-Man | 10 |
| 6 | Original second visit to maze3, stock boards14-17 | 18 |

The sixth entry is the user's clarified reference for the grey scheme; it
uses the original returning-maze palette, rather than white board-clear flashing.
Board7 returns to the first color, board8 uses the second, and so on. Colors
use the overall level; the maze order and all gameplay difficulty remain as
configured. Because the maze cycle has18 boards, it contains three full color
cycles and repeats the same palette when each presentation returns.

The source change is confined to U6 selector9590-95C2. Modulo48 followed by
modulo6 preserves the existing layout and bounds setup work to13 subtract
iterations. Task parameterE and the existing white-flash/logo/demo gates are
preserved. All six lookup records already exist in4A; graphics, lookup/primary
PROMs, actor colors and fixed HUD artwork are unchanged.

`python tools/test_maze_palette.py` and `--installed` verify256 levels, all18
presentation combinations,12 flash/logo/demo cases, full color RAM including
the door/HUD, native lookup values and light-blue raster RGBs. Real board-start
tests cover93 starts through completion and rack skipping. MAME evidence does
not replace interactive play or physical-board timing/chip checks.
