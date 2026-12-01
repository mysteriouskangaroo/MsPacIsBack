# Act IV: Missy

The second Act III, after completing board 13, becomes **ACT 4 MISSY**. The
boy waits beside his parents while the original stork brings the baby girl.
The girl keeps the native baby's body and gains a tiny red bow. The Junior
scenes after boards 9 and 17, and the earlier Acts I/II, remain original.

## Implementation

All six original scripts, actor frames, positions, colors, stork flight,
sack fall/bounces, music commands and scene durations are preserved.
Only the targeted scene's title, act numeral and static family decorations
change. It uses three formerly blank character glyphs in 5E, source-assembled
from `src/mspac-is-back/asm/graphics/missy.asm`. Two reproduce the original
boy's 36 yellow pixels beside the parents; one draws a seven-pixel red bow
above the native baby when the sack script actually reveals frame 0F.
No sprite graphic in 5F, animation script in U5, extra RAM or hardware sprite
slot is required. The new U5 entry hook retains every original script byte.

The CPU helpers reuse inactive Pac-Man cutscene-II body 21A8-2296, verified
through the canonical U5 overlay and Ghidra trace. Live boundary code,
shared completion 2195, startup checks, daughterboard wiring and decoder
traps are preserved. The original READY show/clear handler remains the
fallback for every other text task. `GAME_RULE_TRACES.md` and reproducible
Ghidra comments carry the instruction-level evidence.

## Local verification

- Source assembly, exact chip capacities/address coverage, two-pass startup
  checksums, U5/U6 encoding round trips and exact-package startup smoke.
- 25 ROM-free regression checks, including rejection of nonblank glyph
  overwrites, out-of-chip patches and external/binary character sources.
- Isolated `-SkipPackaging` build with no ROM inputs or MAME available:
  identical seven physical CPU images and 48-byte source character strip.
- Five real intermissions using only overall-board/dots seeding, compared
  with the source-built fast reference: 3,140 unchanged animation frames.
- Script pointers/counters, all actor frame/color/position data and music
  commands match every frame. Measured durations are 590,1275,425,425,425
  frames for boards 2,5,9,13,17 in both builds.
- 25 sampled central rasters differ only in the second Act III title,
  numeral, boy and bow rectangles. The boy mirrors the native baby horizontally
  at x56..62,y207..213, eight pixels closer to his parents than the first version. The reveal changes exactly43 pixels:36 for the
  added boy and 7 red bow pixels; the original girl body is untouched.
- Five clean returns to gameplay: original sprite colors1/3/5/7/9 and no
  leftover custom glyphs. The separate93-board color test checks all later
  transition handoffs as well.

Run `python tools/test_missy_intermission.py` and `--installed` after the
normal build. Reports and snapshots are under
`src/mspac-is-back/build/missy*/`; source-only evidence is in
`missy-source-only-report.json`. Tests do not patch program ROMs, animation
scripts, sprites or palette RAM. Pixel comparisons exclude the fixed HUD
because later fruit-history selections may depend on the CPU refresh counter.
These checks do not validate audio playback, full interactive gameplay or
physical-board timing.

## Output chips

The normal build deploys the complete `mspacman.7z` and its six clone overrides.
This change updates physical CPU chips 6H,6J,U5,U6 and graphics5E. For the
complete current variation, earlier changes also require 6E and 6F. U7,5F
and all PROMs stay unchanged. Programmer images are the full-size files in
`src/mspac-is-back/build/chips/`, plus the complete 4096-byte
`src/mspac-is-back/build/assets/5e`. The48-byte `missy-glyphs.bin` is an
intermediate patch strip, not a chip programming image.

The physical-ROM invariant remains in force. Intended-board revision,
chip types/pinouts/programmer settings and hardware/interrupt timing still
need confirmation before these are called ready to burn/install.
