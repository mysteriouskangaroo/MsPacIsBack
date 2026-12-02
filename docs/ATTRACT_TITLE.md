# Attract title

The requested name, “Ms. Pac Is Back!!!”, appears as **MS. PAC IS BACK!!!**
using the original uppercase font, orange palette and attract-screen title
row. The original quotes and hyphen are removed; the period and three
exclamation marks use native glyphs25 and5B. The manufacturer line reads
**MIDWAY MFG COW**, adding a native W in its first trailing blank. Graphics
and PROMs are unchanged.
The separate yellow “starring” label reads **MS. PAC-MAN**, including the
period and space. Its11-cell record at physical6J high mirrorB630 retains
native header026E (x80/y128), yellow89 and draw/clear terminators. Enabled
U7 text pointer33 at370B/C changes3D95->B630; the original ten-cell record
at3D95 remains intact. The added record uses existing audited instruction
storageB630–B640, with no extra RAM, graphics, execution hooks or decoder changes.

This punctuation follow-up changes only two encoded U7 pointer bytes and
17 previously reserved6J bytes. Its source-built predecessor is saved under
`build/starring-period-baseline/` within the variation tree. Initial checks
confirmed every other CPU/asset byte stayed exact. Later title regressions
isolate the exact name record and U7 text pointers from unrelated instruction
layout changes. It requires updated physicalU7
and6J chips relative to the preceding variation. Earlier title changes below
describe their own preceding builds.

Only U7 changes relative to the preceding source-built variation. Its21-cell
text payload at decoded37FF-3813 now contains three blanks followed by the
18-character title. Header0325 moves the title16px right from its first
revision: its cells now span x56-199, centered at x128 over the marquee box
(x60-195), rather than at the screen center x112. Manufacturer glyph3D4D
changes40->57 (blank to W). Relative to the preceding title build, only
header byte37FD and manufacturer glyph3D4D change. Palettes87/81, record
lengths, terminators, executable bytes and instruction timing remain
unchanged. The native task/pointer trace and physical U7 encoding are
commented in `src/mspac-is-back/asm/chips/u7.asm`. Canonical source is unchanged.

Normal builds emit the complete4096-byte physical U7 chip, add `mspacmnf/u7`
to the merged archive and deploy an identical loose override. This prevents
MAME from preferring the unchanged parent chip. There are now nine clone-local
overrides,86 archive entries and76 preserved unrelated entries. The original
installed archive backup remains recoverable. U7 is the only additional
physical chip replacement required by this title change.

Run `python tools/test_attract_title.py` and `--installed`. They require the
locally preserved pre-change **source-built** baseline at
`src/mspac-is-back/build/attract-title-baseline/`; they never read original
CPU inputs. They decode U7 in isolation and require every byte outside its
title payload, position byte, manufacturer W and exact starring pointer to stay exact. For the raster
baseline, they hold current source-built chips/assets and U7 music/code
fixed, restoring only the saved pre-title text data and position. Independent
HUD/music changes remain valid. They check10000 unseeded attract frames and4
raster samples. Every changed pixel must match the exact native old/new
title, manufacturer-W and yellow-name bitmaps; every other pixel remains equal
in the first introduction/sheet. The extra glyph changes renderer work and
Z80 R, so later randomized demo routes can diverge. The HUD
regression uses that same exact-text comparison. Build startup/coin/start
checks also verify the loaded decoded CPU region containing U7.

Build/structural and emulator results are recorded under the variation build
directory in `verification.json`, `mame-smoke.json`, `attract-title-report.json`
and `attract-title-installed-report.json`. Intermission, rotation/READY,
board-start colors and HUD regressions also run against built and installed
sets. Audio is disabled in these checks; interactive gameplay and physical
board/chip/timing review remain necessary before declaring the game ready
to play or burn/install.
