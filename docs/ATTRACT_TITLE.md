# Attract title

The starring sequence also displays `CAN YOU BEAT` / `ALL 54 STAGES?` in two
white native-font lines beneath Ms. Pac-Man when she reaches her center stop.
Both lines center at x128, matching her position and the marquee. They start
at x80/y184 and x72/y200. Native uppercase keeps the existing visual style.

Stage0F dispatch pointer3E86 selects U7 wrapper3B1A. On the last incoming
step (logical X113), it calls unchanged3497 once, then draws records3B08 and
3CE0 through native2C62. Other frames jump directly to3497. There is no new
persistent RAM, extra animation tick, timer or hardware I/O. The normal
instruction/start screen clear removes the prompt. Low U7 history3B08-29 was
already bypassed by2BF4->8793; sound padding3CE0-FF follows preserved live
empty streams3CDE/DF. Physical6J high-mirror code remains independent.

Only physical U7 and graphics5E change for this addition. Guarded glyph26
replaces the retired opening quote with a question mark. Allocation audits in
`build/attract-challenge-baseline/` retain source-built predecessors and live
read controls across attract/service, gameplay and fruit scenarios. They
found no reads of the reclaimed low U7 bytes and no writes of glyph26.
The board audit covers70000 frames, rather than claiming completion of the
older93-board test after the new board54 finale.

Run `python tools/test_attract_challenge.py` and `--installed`. These check
three natural attract appearances, the exact text pixels, centering, unchanged
first-animation state/timing and surrounding rasters, page cleanup, coin/start
and service interruption. Comparison holds other workspace rule edits fixed
and restores only the saved source-built U7/5E pair. The normal intro measured
18112 T-states maximum IRQ work, below50688 T-states/frame; this bounded
emulator observation does not establish physical hardware timing or readiness.
Reports and snapshots are saved under the variation's build directory.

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

The later initials blank/back editor reclaims the replaced3D95-3DA4 record;
pointer33 still selects the exact live B630 MS. PAC-MAN record. Its isolated
title test retains the live starring record/helper code in both packages and
restores only the main historical title/manufacturer fields for comparison.


The current title reads MS. PAC IS BACK! and remains centered at x128. The user
approved removing the other two exclamation marks and all three on the help
sheet while retaining the challenge tagline. The existing21-cell title record
keeps its two retired punctuation cells as spaces; its origin moves8px right.
No graphics or PROM data changes.
