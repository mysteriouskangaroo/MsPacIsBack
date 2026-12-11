# Original color PROM compatibility

The development build preserves the original main-board color PROMs at **4A
(82S126 lookup)** and **7F (82S123 RGB)**. Leave both installed, along with the
existing sound PROMs at 1M/3M. Stock means the locally supplied original PROM
contents; replacement boards with different PROM contents need separate review.

The nine replacement images are 6E/6F/6H/6J, U5/U6/U7, and graphics 5E/5F.
Against v2.0.1, only **6H, 6J, U5 and 5E** change. Existing v2.0.1 release files
still require their modified PROMs and are preserved as published.

The build uses these existing palettes:

| Feature | Stock palette | Appearance |
| --- | --- | --- |
| Closed ghost warnings | 01/03/05/07 | White eyelids, original body colors and hollow silhouettes |
| Baby Galaga in Acts 5/6 | 18 | Cyan/pink/yellow; orange accents become pink |
| Galaga bonus question mark | 09 | Yellow mark in its original position; fruit red/yellow unchanged |
| Apple/pear/banana question marks | 14/17/16 | Original white marks |

Each 8×8 tile selects one fixed palette. Stock Galaga palette09 supplies red,
yellow and blue, so its question mark cannot also be white in that same tile.
The user selected yellow in the existing position. The six question pixels
change color; every original fruit pixel and silhouette remains exact.

The changes are constant substitutions and a pen remap in 5E glyph7F. ROM sizes,
RAM, sprite counts, warning cadence, gameplay rules and cutscene timing stay
unchanged. The existing buffer-only ghost color filter still restores native
ghost identity during a warning without writing persistent game color shadows.

The manifest rejects color PROM patches for this build. Packaging compares both
complete PROM outputs against the supplied originals. The audit also extracts
each PROM from the archive and directly compares every byte loaded by MAME,
using both the built and installed packages: all256 bytes of4A and all32 bytes
of7F must match. Source-only CI assembles the CPUs and character patches without
reading supplied ROMs or producing a package.

`tools/test_stock_color_proms.py` checks the exact changed physical offsets and
creates nine verified images in `build/stock-prom-chips/`. Future `release.ps1`
runs omit both color PROM images when preservation is verified. Reports remain
under `src/mspac-is-back/build/`, outside physical release directories.

The focused MAME checks cover full ghost warning bitmaps/timing and native
deaths, all four question icons against native fruit pixels, Baby Galaga in
both cutscenes, scores, music commands and player handoffs. Broader regressions
cover HUD, board starts, maze palettes, continues, returning eyes, bonuses,
attract/service and exact full merged packaging. Emulator evidence does not
establish real-board timing, programmer compatibility or complete interactive
gameplay/audio validation.
