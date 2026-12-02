# Illustrated attract instructions

One sheet follows all four ghost introductions and Ms. Pac-Man's original
marquee animation. Fruit points come first: eight full-size native fruit
icons, with their actual in-game score-popup images directly underneath.
The lower rows share a left illustration column and a right text column:
ghost speed, energizer strength, an animated blinking ghost, and four marked
fruit icons in a spaced2×2 grid beside GETTING ENERGIZERS / DECREASES BONUS!.
Text uses the original uppercase font.
All eight fruit/score pairs use equal24px horizontal spacing, atx16,40,64,
88,112,136,160,184; each native16px score frame sits directly below its fruit.

The two meter samples retain the exact gameplay artwork and colors. Energy
is8/16 full; speed is8/13, the native middle tier closest to half. Empty
sections retain white rails and black interiors. Instruction-only glyphs74–76
shift the speed example three pixels right, aligning its visible edges with
the energizer example atx19–39. Gameplay HUD glyphs and placement stay unchanged.
The ghost switches between the existing native open and closed eye sprites;
this changes only its presentation on the instruction sheet.

Each line appears45 frames after the previous line. The first fruit line
includes the full fruit/score strip. The complete sheet remains for900
frames, then continues into the original demo. Coin/start and service inputs
remain active throughout. The next attract cycle repeats the sheet.

The sheet is centered vertically between the scores and credit line: its
bounds arey32–255, with16px above and below insidey16–271.

## Native trace and allocation

Canonical analysis is in `src/originals/ghidra/MsPacMan.gpr`, maintained by
`tools/ghidra_scripts/AnnotateMsPacManAttractInstructions.java` and mirrored
in canonical assembly comments. Native3E5C uses4E02 as the attract stage.
3497 moves Ms. Pac-Man;35CB clears retired animation state and advances to
stage10. Only its table pointer at3E88 changes, from3EC9 to0471. The original
3EC9 demo entry remains intact. Canonical assembly changes are comments only;
its rebuilt CPU image was confirmed unchanged against its preceding source build.

The variation owns these previously bypassed legacy Pac-Man areas:

| Region | Use |
| --- | --- |
| 0471–057B, physical6E | Sheet controller; preserve045F/057C/0585 |
| B400–B6A4, physical6J high mirror | Illustrations and text; enabled low3400 remains native U7 |
| B580–B625 | Seven native text records and sheet terminator |
| 4F01–4F07 | Retired intro state: ownership, countdown, record pointer, blink phase/enable |
| 5E60–6D and70–73 | Eighteen deduplicated quarters of the existing eight score-popup sprites |
| 5E74–76 | Exact RGB translation of the native speed example, three pixels right |

No extra RAM, sprite slots, decoder changes, interrupt hooks, or hardware
writes are introduced. Native bulb refresh resets the ownership marker on
the next intro. Sprite positions are retired before returning to the demo.
Preserve raw6J36A5 onward: text pointers, startup/service strings and sound
data are live. Regular playfield fruit drawing swaps the middle quadrants
of the wrapped HUD compositor; the marked Galaxian corner alone uses
palette13 to keep the white question mark and original fruit colors.

The source-built pre-change package is preserved under
`src/mspac-is-back/build/attract-instructions-baseline/`.
`tests/attract-region-audit.lua` recorded no legacy-controller execution
outside startup checksum reads and no accesses to the reclaimed6J data in
12300 boot/attract/game/service frames. `tests/help-score-allocation.lua`
audited10000 attract frames plus93 real board starts/all five intermissions:
all21 instruction glyphs had zero writes. See
`build/attract-region-audit/attract-region-audit.json` and
`build/help-score-allocation-audit.json` within the variation tree.
Never infer spare tiles from blank artwork. C0–FF walls/filler, blank6E/6F,
native fruit, HUD art, sprites and PROMs remain unchanged by this feature.

## Build and validation

Run `src/mspac-is-back/asm/build.ps1`, then
`python tools/test_attract_instructions.py` and `--installed`.
The build assembles336 instruction-art bytes from source even with
`-SkipPackaging`; local packaging checks the21 original character-byte
guards before merging into a full4096-byte5E. CPU startup checks, physical
chip sizes, daughterboard scrambling, complete merged archive testing and
the nine installed overrides remain required.

Focused tests compare every fruit/score/meter pixel with packaged graphics
and PROM colors, compare native score images pixel-for-pixel, check open and
closed ghost rasters, two unseeded cycles, all reveal delays,900-frame holds,
unchanged introductory rasters, native demo handoff, and coin/start/service
during both reveal and hold. Measured emulator interrupt work remains below
one50688-cycle video period (maximum32601 in the recorded run). Existing
title, HUD, five-intermission, rotation/READY,93-board transition, Galaxian
and blinking-ghost checks also pass. Reports are under the variation's
`build/` directory; installed tests check the exact deployed archive and overrides.

These are emulator checks with audio disabled. They do not establish real
board timing, sound playback or hardware readiness. Relative to the prior
variation this feature changes physical6E,6J,U7 and5E. Board revision,
EPROM types/pinout, programmer settings and physical timing still require
review before burning/installing chips.
