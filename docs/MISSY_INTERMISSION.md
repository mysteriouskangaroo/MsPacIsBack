# Acts IV: Missy and V: Surprise

After completing board14, the second ActIII becomes **ACT4 MISSY**. The
boy faces the other way, close to his parents; the stork reveals a girl with
a tiny red bow. After board18, the third ActIII becomes **ACT5 SURPRISE**,
and the stork reveals a baby-sized Galaga based on the supplied image.
Both older children stand just right of Ms. Pac-Man and face the delivery,
using the horizontally mirrored stock baby body.
Junior after board9 and the earlier ActsI/II stay original.

The five scenes follow completed stages **2, 5, 9, 14, 18**. Stages13 and17
continue directly to the next board; stage19 starts the second maze loop.
The original first three scene breaks remain2/3,5/6,9/10.

## Implementation

All six scripts, stork flight, sack drop/bounces, actor positions, music commands
and scene durations remain original. Missy uses background glyphs16/17 for the
boy and18 for the bow, retaining the native baby sprite. Surprise hides only
the published baby sprite color when the sack actually reveals it, then draws
two background glyphs19/1A. Glyphs1B/1C draw the outward-facing boy at
x56..62;1D/1E draw his sister and red bow atx64..70. Logical sprite/script
RAM is unchanged. The previously approved Act IV artwork stays intact.

The7x8 alien is reduced to about the native baby's7x7 size and adapted to the
board's available
cyan, orange and yellow primary colors. The supplied image's dark orange/teal
are represented by the board's brighter orange/cyan. Its origin is96,206.
Character art is reassemblable in `asm/graphics/missy.asm`. The pixel reference
is `asm/graphics/surprise-pixels.json`; no Galaga ROM is needed.

Palette02 needs cyan/orange/yellow together. `graphics/surprise-palette.asm`
assembles four entries00/05/07/09 at physical lookup PROM4A offsets0008-000B.
Packaging requires that original region to be blank and preserves every other
entry. The primary palette PROM7F is unchanged. This requires a **replacement
82S126 color lookup PROM at4A** for physical hardware.

CPU helpers reuse canonical-analysis-confirmed inactive Pac-Man cutscene
bodies21A8-2296 and22A7-230A. Shared completion2195, entry2297/U5 overlay,
startup230B, daughterboard decoding and startup checks are retained.
Post-copy hook97A9->2200 preserves registers and the original cabinet-art
helper's flags. Surprise requires the sack pointer past84C2 and frame0F;
a stale baby frame during initial setup cannot trigger the reveal.
Once revealed, reserved tile4238=1A keeps the native baby hidden through
the closing pause and board-number increment, until the scene clears.
The prior state20-only gate stopped too early while the publisher kept
copying baby color16; the corrected gate follows the visible artwork lifetime.
See `src/mspac-is-back/GAME_RULE_TRACES.md` and the reproducible Ghidra comments.

## Verification

- Successful assembly, exact CPU capacities/address coverage, two-pass startup
  checksums, U5/U6 encoding round trips and exact-package startup/coin/start.
- 39 ROM-free build/deployment checks, including reserved PROM bounds/blank
  protection and real source-only CPU/144-byte graphics/four-byte palette builds
  with no ROM inputs, packaging, MAME or deployment.
- Five real intermissions, seeded only with board/dots counters, compared with
  the source-built fast reference:3,140 identical animation/script/position and
  music-command frames; durations590,1275,425,425,425 for boards2,5,9,14,18.
- 29 sampled central rasters restrict changes to the requested titles/numerals,
  boy/bow, both outward-facing siblings and alien. Every pixel/color is checked;
  31 closing-pause frames verify shadow, buffer and hardware colors, with
  four extra raster samples. The native baby remains hidden
  only in ActV's renderer copy after actual reveal. Missy's36 boy pixels and
  seven red bow pixels remain exact.
- Five clean gameplay handoffs,93-board color/transition checks, rotation/READY,
  installed maze progression and inverted-board ghost scenarios pass.
- The exact installed archive and all eight companions match the tested files.
  Startup smoke verifies actual loaded CPU regions,5E graphics and lookup4A.

Run `python tools/test_missy_intermission.py` and `--installed` after the normal
build. Reports/snapshots are under `src/mspac-is-back/build/missy*/`.
Title preview: `missy-installed/snap/case-5-frame-40.png`; alien reveal:
`missy-installed/snap/case-5-frame-400.png`.
Tests exclude the fixed HUD because random fruit history may differ; they do
not patch program ROMs, scripts, sprites or palettes. These checks do not prove
audio playback, complete interactive gameplay or physical-board timing.

## Physical chip outputs

The build deploys complete `mspacman.7z` and eight clone companions. Relative
to the previous Missy version, Surprise changes CPU6H/U6, graphics5E and lookup
PROM4A. The complete variation also needs earlier changes in6E/6F/6J/U5.
All intermission5F frames remain intact. The later Galaxian bonus addition
reuses only duplicate5F slots38/3E; see GALAXIAN_BONUS.md. U7, primary
palette7F and sound PROMs remain unchanged.

Full physical programming images are `src/mspac-is-back/build/chips/*`, plus
`src/mspac-is-back/build/assets/5e` (4096 bytes) and
`src/mspac-is-back/build/assets/82s126.4a` (256 bytes,256x4 lookup PROM).
`missy-glyphs.bin` (144 bytes) and `surprise-palette.bin` (four bytes) are
intermediate strips, not chip-programming images. Decoded CPU/Ghidra views
and MAME archives are also not programmer images.

Board revision, compatible replacement chip types/pinouts, programmer settings
and interrupt/hardware timing must still be confirmed before physical installation.
