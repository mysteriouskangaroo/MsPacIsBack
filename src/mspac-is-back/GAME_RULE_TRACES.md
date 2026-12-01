# Canonical rule analysis status

The source build and a narrow MAME startup/input smoke test are established.
A focused roaming-ghost trace is recorded below; other rules remain untraced. Source reference hints describe
matching bytes from the flat disassembly; they are not proof of the stock
bank state or the correctness of every inherited comment.

## Startup integrity

Reset at `0000` disables interrupts, loads `A=3F`, sets `I`, and jumps to
`230B`. Accesses in `0038-003F` disable daughterboard decoding. The checksum
routine at `3000` reads alternating bytes in each of the three base blocks
`0000-0FFF`, `1000-1FFF`, `2000-2FFF`; each byte lane must sum to `00` modulo
256. The conditional failure branch at `301A` is retained in both views.
The stock fourth base ROM is not checked by applying this same three-block
sum rule to its entirety; the daughterboard supplies the enabled `3000` bank.

The build verifies these sums rather than applying Eight Ball Champ's `FF`
whole-image compensation. It currently rejects an edit that breaks a checksum;
future scoring/rule work must add reviewed compensation while preserving the
startup branch. It must not disable the check to make a modification boot.

## Next rule traces

For each requested change, record the active bank, interrupt/main-loop caller,
RAM state, score representation, video updates, and sound commands. Start with
the corresponding annotated-disassembly topic, then verify against the stock
Ghidra views and MAME execution. Trace dot/power-pellet awards, ghost-eating
chains, fruit awards/paths, ghost movement, level progression and extra lives
as requested; none has been declared fully understood by this setup.

The smoke test uses the reference RAM locations `4E00` (main mode) and `4E6E`
(BCD credits). It confirms a coin increases credits and a start enters main
mode 3 in the source-built stock program. These observations are narrow
evidence, not a complete analysis of all modes or credit handling.


## Roaming ghost movement trace

The stock vblank body at `008D` masks interrupts, updates sound and sprite
hardware, then calls timers (`018C`) and the game-mode dispatcher
(`0192 -> 03C8`). The active-level path calls `1017` twice at `08EB/08EE`.
Within `1017`, death/eaten-ghost handling at `1017-1038` and collision checks
at `1039/103C` precede Ms. Pac-Man's movement at `1044 -> 1806` and the four
living-ghost gates at `1047/104A/104D/1050`.

Ghost gates are Blinky `1B36`, Pinky `1C4B`, Inky `1D22`, Sue `1DF9`.
They reject ghosts inside the house or in returning/dead states, select a
32-bit RAM movement pattern, rotate it by one bit, and move one pixel when
carry is set. Blinky selects tunnel `4D5E`, frightened `4D5A`, Elroy-2
`4D4E`, Elroy-1 `4D52`, or normal `4D56`; the other ghosts have equivalent
normal/frightened/tunnel patterns. `205A` calls the patched color-bit-6 test
at `366F` to recognize slowdown zones. Each pixel helper preserves tile-center
checks, direction reversals, and queued AI; it updates pixel and tile RAM.
`1490`/`141F` form sprite shadows and the next vblank writes attributes to
`4FF2+` and coordinates to `5062+`.

Returning-eye handlers run separately at `1022-102B`; house movement is
`08F4 -> 0C42`. A roaming-speed multiplier must not repeat either path.
Tile contact `171D` sets `4DA4/4DA5`; edible contact clears death, increments
chain `4DD0`, calls the existing score handler `2A5A`, and sets sound bit 3
at `4EBC`. `1789` adds frightened pixel-distance contact. These handoffs
must be respected before another movement step or an award can be duplicated.

These instruction-level findings are reproduced in Ghidra by
`tools/ghidra_scripts/AnnotateMsPacManGhostMovement.java`. Timing and full
gameplay correctness are not established by this trace.

## Three-for-two speed with stock blue movement

Baseline: `../speedup-originals/`, recorded in `BASELINE.json`. The player fast
chip is preserved. The current request adds another 25 percentage points to
the previous 125% rule: non-blue roaming ghosts now run at 150% of original.

The hook remains `1047 -> 1F9A` with nine NOPs preserving continuation 1053.
Every original four-ghost pass still executes. During active play (`4E00=3`,
`4E04=3`), the low phase bit at `4FC0` adds a bonus pass every second slice.
Because the original main loop calls the slice twice per frame, non-blue
ghosts consume three pattern bits per frame instead of two.

The bonus pass checks the individual blue flags `4DA7/4DA8/4DA9/4DAA` before
calling `1B36/1C4B/1D22/1DF9`. A nonzero flag skips that ghost's bonus.
This uses authoritative per-ghost state, not a sprite color/animation byte
or the global energizer flag `4DA6`. Mixed groups therefore work correctly.
Blue ghosts keep their normal pattern rotations, including when the tunnel
gate takes priority; flashing also retains the blue-state exemption.

Original tile-center, reversal, AI and one-pixel handlers remain in use.
Contact handlers `171D/1789` still bracket a bonus pass and stop on pending
contact `4DA4`. Returning-eye and house handlers are not repeated. Ms. Pac-Man,
timers, fruit, animations, attract and intermissions retain their cadence.
The helper fits below the generated checksum slots at `1FFE/1FFF`; the
two-pass build retains zero even/odd sums and the startup failure branch.

Local controlled MAME results over 64 frames per scenario:

| Movement bits in 32-bit pattern | Original | Non-blue modified | Blue modified |
| ---: | ---: | ---: | ---: |
| 32 | 128 | 192 | 128 |
| 16 | 64 | 96 | 64 |
| 24 | 96 | 144 | 96 |

The 26 cases include normal/tunnel/Elroy, blue and blue-in-tunnel modes,
mixed flags, blue-state transitions, unchanged returning eyes/house movement,
and two contact/award handoffs. They seed RAM to isolate movement; interactive
gameplay and physical timing remain separate checks.


## Shared maze selection and the repeating variation cycle

The enabled daughterboard's `94BD` reads the current player's zero-based
level at `4E13`. Its caller supplies HL pointing to a four-word table; BC
returns the selected pointer, HL advances to its high byte and DE is retained.
The stock first-thirteen table at `94DF` is `0,0,1,1,1,2,2,2,2,3,3,3,3`.
After that the stock routine alternates layouts 3/4 every four boards.
Signed branches at `94C3/94D8` can mis-index the stock table at high levels.

The task dispatcher reaches the wall renderer at `2419 -> 946A`; maze walls
are written to `4000-43FF`. Dot rendering and saving use `2448/2487 -> 9484`,
with the current player's coded dot map at `4E16-4E33`. Energizer state is at
`4E34-4E37`; `94EC`, `9504`, and `9524` draw, save and flash the four
maze-specific screen locations. The active-level loop's `08E1 -> 94A1`
compares dots eaten at `4E0E` with the selected completion total, then reaches
`08E5` to write `4E04=0C`. All of these consumers call the same `94BD` lookup.

The seven tables used by geometry consumers are walls `9474`, dots `9499`,
completion `94B5`, energizers `951C`, random scatter destinations `9578`,
fruit entrances `87F8` and exits `8800`. `87CD` chooses fruit movement paths
from those per-maze tables; fruit *type/score* at `875F/879D` is independent.
There are no new score or sound writes in the selector. Existing completion,
level-transition and sound-clear paths remain in use (`0A7C`). The original
current-player block exchange at `0AA6` carries `4E13` with the player's
other state, so the geometry follows the incoming player.

The maze-selector change replaces decoded `94BD-94DE`, retaining the opening table
and all callers. Unsigned `CP 0D / JR C` selects the opening for levels 0-12;
otherwise `((level-13) & 0F) >> 2` selects layout index 0-3. Thus boards 14-17
use layout 1, 18-21 layout 2, 22-25 layout 3, 26-29 layout 4, 30-33 layout 1,
and so on. The lookup never writes `4E13` or introduces new RAM. Separate
palette `9590`, fruit `875F`, intermission, difficulty and early-level
slowdown-marker `95C3` policies retain their overall-level behavior. This is
not a general fix for the game's other high-level bugs or level-counter wrap.

Variation U6 is commented assembly at decoded `8800-97FF`; the source build
scrambles its address/data lines back to physical U6 and requires a complete
decode round-trip. Before the later rotation changes, other bytes matched the unchanged **source-built** fast
reference; no original CPU files/hashes are used for that comparison. The
reproducible Ghidra annotations are in `AnnotateMsPacManMazeCycle.java`.

The merged archive retains all 76 unrelated members. Because MAME searches
CRC matches before nested names, adding a changed `mspacmnf/u6` inside the
archive alone does not override the parent's original `u6`. The approved
build/deployment additionally supplies the identical chip as loose
`mspacmnf/u6` next to the archive. The smoke test checks the *loaded decoded
U6*, against the source-built view, as well as startup/coin/start.


## Playfield-only rotation with a fixed HUD

The requested first inverted cycle starts on board 30 (level 29), followed
by sixteen normal boards, then alternating sixteen-board cycles. Entry 0F3C
returns 0 before level 29; otherwise `1 XOR (((level-29)>>4)&1)`. It also
requires mode `4E00=3` and original intermission indicator `4F00=0`. No new RAM
is allocated. The current-player level exchange automatically selects the
incoming player's orientation. Overall level and geometry selector are separate.

Hardware flip latch 5003 would rotate the score and bottom icons. Instead,
0F3F transforms the main tile addresses 4040-43BF and color addresses
4440-47BF. The low five address bits represent 32 raster columns (upright rows).
Row 0 is the blank margin: leave it fixed, reverse the 28 maze columns, and map
occupied row r to 32-r for r=1..31. This preserves the original upright occupied
bounds Y=24..271; a 32-row reversal had shifted them upward by eight pixels. HUD rows 4000-403F/43C0-43FF and their color ranges
remain unchanged. Original score task 2AE0, lives 2B6A and fruit history 2BEA
retain their addresses and unmodified glyphs. The six missing rotated wall
glyphs are generated as exact 180-degree copies in unused 5e slots C2-C7;
2FBA holds the full 64-entry wall lookup. Packaging verifies every glyph.

The enabled bank overlays 2419/2448/248A from U5. Those U5 instructions now
jump to renderer/save helpers at BE5C/BE5F/BE62 in the unoverlaid 6J mirror.
Changing low physical 6H entry bytes alone would be masked by the daughterboard.
The wall decoder retains its horizontal half-mirroring; each resulting write
maps address and glyph. Dot helpers retain fixed 30*8 stream consumption and
save logical dot bits, allowing death/2P redraws. U6 energizer draw/save/flash
and the 2534 door-color path use the same address mapping. This includes the
447E reference color used to choose energizer blink phase.

The shared 0065 trampoline runs original logical tile conversion 202D and then
maps the address. Player wall/dot reads and ghost wall/tunnel/AI reads therefore
see the same geometry as the screen while retaining logical positions/routes.
Sprite helper 1FEE combines `(4E72 AND 4E09) XOR rotation_phase`. Only the stock
coordinate paths 141F/1490 consult that combined orientation. Finalizer BE7A
adjusts all six actor coordinates by eight pixels to match the 31-row center,
then resets B to cabinet-only orientation before original sprite artwork runs
at 1501. Death/ghost-award art instead calls cabinet-only helper BE7D. Player
facing calls at 1510/152E use BE80; four ghost frame encodings use BE83. During
rotation, each logical direction XORs 2 before choosing its upright artwork,
so bodies remain upright and face travel. Moving fruit retains its frame. Input port choice 1849
stays original. Actual IN0/IN1 reads at 187D/1883/18BF/18C5 reverse only the
low U/L/R/D nibble during inverted phases, preserving coin/start/service bits.

U5 and U6 are assembled in decoded order and scrambled with validated inverse
address/data permutations. Source-built 6E/6F/6H each retain zero even/odd
startup sums through two-pass assembly. 6J helpers execute through BExx;
low 3xxx remains decoded U7. Normal builds verify that actual loaded low CPU,
U6, high 6J mirror and character graphics match the rebuilt sources/assets.
See ../../docs/PLAYFIELD_ROTATION.md for focused tests and their limits.


READY placement intercepts original text entry 2C5E with BE86. In rotated play,
B low seven bits=06 selects a private string at offset 0254 instead of 0252,
putting upright READY in the empty corridor immediately below the rotated
house (Y=176). Both show 06 and timed clear 86 use that same address and the
original text renderer at 2C62; other messages rejoin 2C61 with table 36A5.
No new runtime RAM is allocated. Seeded tests confirm the six target cells are
empty in every layout and that showing/clearing does not alter maze walls.


## Actor colors after intermissions and rotated mouth phase

Observed December 1, 2026: isolated palette/actor tasks passed, but live
transitions could start with script colors such as 09/03/09/16/16. The write
trace identified vblank's 9796 intermission path: while 4F00 remained nonzero,
LDIR copied 4F50-4F5B into actor image/color shadows 4C02-4C0D (writer PC 97A9).
The enlarged maze renderer moved task 04 (253D) and READY (95E3 -> 963C) into
separate frames. A vblank between them overwrote the newly initialized colors.
The unchanged source-built fast reference completed that handoff in one frame.

The variation's 253D entry calls BEGIN_BOARD_SPRITES in the verified 93DC-93F8
padding after the fixed 240-byte final dot stream. It recreates LD IX,4C00 and
clears 4F00 only for mode 3 / state 24 next-board setup, before any actor-color
store. A/flags at entry are disposable until 2571/2572; BC/DE/HL remain intact.
A vblank before this helper still precedes all initialization stores; a later
one no longer performs the script copy. Attract and actual intermission state
20 retain their flag. No new RAM is allocated and the script colors themselves
are left unchanged. Real-transition tests verify all 93 starts, 92 next-board
handoffs and all three shadow/buffer/hardware color sets.

Selecting the opposite-facing animation routine alone had changed mouth
opening at the same logical coordinate. The paired stock algorithms differ:
869C east complements the two-bit X index, while 86C5 west does not; 86B1
south uses Y directly, while 86D9 north complements it. New U5 calls to BE89
(X) and BE8C (Y) return the original coordinate XOR 06 only during rotation,
then the stock AND 07/SRL arithmetic continues. This reflects the animation
index while leaving position RAM untouched. Equal-opening direction pairs are
37/35 (horizontal half), 2D/AD (closed), 2F/AF (wide), 34/36 (vertical half),
31/F1 (closed) and 33/F3 (wide). Tests exhaust every direction and all 64 X/Y
subpixel combinations; the starting half-open mouth stays half-open.
