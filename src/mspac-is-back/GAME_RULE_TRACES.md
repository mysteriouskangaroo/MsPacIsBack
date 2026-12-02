# Canonical rule analysis status

The source build and a narrow MAME startup/input smoke test are established.
A focused roaming-ghost trace is recorded below; other rules remain untraced. Source reference hints describe
matching bytes from the flat disassembly; they are not proof of the stock
bank state or the correctness of every inherited comment.

## Attract title

The variation title is **MS. PAC IS BACK!!!**, using native uppercase glyphs.
Attract tasks use text0C; its21-cell U7 record now contains three blanks and
the18-character replacement. Offset0325 places its cells at x56-199,
centered at x128 over the marquee box. Manufacturer text13 retains its
nineteen-cell record but replaces blank3D4D with W57 for MIDWAY MFG COW.
Character-introduction text33 is separate.
Executable bytes, text-copy length, timing, colors and graphics remain native.
See the local pointer/encoding comments in `asm/chips/u7.asm` and
[exact-package validation](../../docs/ATTRACT_TITLE.md).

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

## Board-based speed tiers with stock blue movement

Baseline: `../speedup-originals/`, recorded in `BASELINE.json`. The fast-chip
player behavior is preserved. Normal roaming ghosts target +33% on board 1,
+50% on boards 2-13, and +70% from board 14, relative to STOCK BOARD-1 normal
ghosts. This replaces the former 3/2 multiplier; original difficulty speed
increases must not compound these targets.

The stock difficulty loader `070E -> 0733/0814` copies movement masks from
`330F + 42*group`. Normal ghost populations are 15/32 (`339D`, board 1),
17/32 (`33C7`, boards 2-4), 19/32 (`33F1`, boards 5-20), and 19/32
(`341B`, board 21 onward). These are two opportunities per frame, making
the fixed board-1 reference 15/16 pixels/frame. The ordinary difficulty
setting uses sequential indices at `0068`; the source-built view and local
MAME tests verify this schedule. Other difficulty settings are not measured.

| Boards | Extra passes / original passes | Total multiplier of that board's stock masks | Normal pixels/frame | Relative to stock board 1 |
| --- | --- | --- | --- | --- |
| 1 | 33/100 | 133/100 | 399/320 | 1.33 |
| 2-4 | 11/34 | 45/34 | 45/32 | 1.50 |
| 5-13 | 7/38 | 45/38 | 45/32 | 1.50 |
| 14+ | 13/38 | 51/38 | 51/32 | 1.70 |

The hook remains `1047 -> 1F9A`, with nine NOPs preserving continuation
`1053`. Every original four-ghost pass still executes. During active play
(`4E00=3`, `4E04=3`), selector `97D0` reads overall zero-based board `4E13`.
`4FC0` is a fractional accumulator: add the numerator once per original
slice, consume the denominator when reached, and schedule one extra pass.
`4FC1` records the prior board; changing boards resets fractional phase
before using the new denominator. Both bytes are above the initial downward
growing stack at `4FC0`; startup clears this RAM and stock code leaves it unused.
The scheduler keeps its public entry at `1F9A` and sprite helper at `1FEE`.

The original four-ghost pass now lives at `97C4`; `97D0` selects the tier.
`97C4-97EF` was unreachable FF padding and unused credit text, after the
terminal jump at `97C1`. The canonical tree retains that trailer. The selector
jumps from `97ED` to fixed-ROM tail `1FE6`, which distinguishes boards 5-13
from 14+. Its last fetched U6 byte is `97EF`: `97F0-97F7` are decoder-disable
traps, including instruction/operand reads, and must not be crossed. The
original unused greeting at `97F0` is retained but never executed. No live
intermission code or script data is reused. Only the active game
calls the new selector; the original ghost pass is used during attract too.

The extra pass still checks individual authoritative blue flags
`4DA7/4DA8/4DA9/4DAA`. Blue, flashing and blue-in-tunnel ghosts consume only
stock movement opportunities. Mixed groups and independently expiring blue
flags remain supported. Blinky still selects original `4DB6/4DB7` Elroy masks,
so each board's low-dot boost relative to its other ghosts is preserved.
Tunnel masks receive the same fractional multiplier as normal masks.

Original one-pixel, tile-center, reversal and AI handlers remain in use.
Contact handlers `171D/1789` bracket the extra pass and stop on pending
contact `4DA4`. Returning eyes and house movement are not repeated. Player,
frame timers, score/sound awards, fruit, attract and intermissions retain
their original cadence. Two-pass checksum compensation keeps the startup
failure branch enabled and both byte-lane sums zero.

Focused local tests measure normal/tunnel/Elroy, blue/mixed transitions,
unchanged eyes/house, and lethal/edible contacts using real Z80 write taps.
Actual stock masks are measured over complete fractional and mask periods
at all tier/stock-speed boundaries and later maze-orientation changes.
See `../../docs/GHOST_SPEED_VALIDATION.md` for current evidence and limits.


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
B low seven bits=06 selects a private string at offset 024E instead of 0252,
putting upright READY in the empty corridor immediately above the rotated
house (Y=128). Both show 06 and timed clear 86 use that same address and the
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

## Acts IV MISSY and V SURPRISE

Canonical analysis is recorded in `src/originals/ghidra/` by
`AnnotateMsPacManIntermissions.java`. The board dispatch0A2C/0A44 calls ActsI/II
after boards2/5 and ActIII after9/13/17. Overall4E13 is zero-based, advancing
after each scene; live mode/state/flag are4E00=3,4E04=20,4F00=1.
Canonical enabled U5 jumps21A1->344F and229A->3469 bypass legacy Pac-Man cutscene
bodies21A8-2296 and22A7-230A. The variation reuses those regions, preserving
shared completion2195, both overlays/entries, startup230B and all decode traps.
The variation now redirects Act II alone through8796; see `docs/CHASE_SPEED.md`.

The229A->21D0 wrapper first calls3469. Only custom boards0C/10 change the
original numeral03 at42AC to04/05; an F8 clear is never redrawn. The original
title15 queue still runs. Text hookBFB1->21A8 selects MISSY@@@@@ for board0C,
SURPRISE@@ for10, at original026B with ten cells and the original text palette.
Other strings/READY resumeBFB4 after reproducing LD A,B / AND7F.
Shared scene gate22C9 requires mode/state/flag plus board0C or10.

The publisher retains original9797 LD A,(4F00), CP00 and LDIR4F50..4F5B to
4C02..4C0D. Hook97A9->2200 runs AFTER that copy. It preserves BC/DE/HL and
tail-jumps original cabinet-art helperBE7D, retaining its A/flags and the
subsequent death-sprite path. No script bytes or logical animation state change.

Missy still waits for parent frame37 at logical(C0,C0), then draws mirrored
boy glyphs16/17 at42D7/42D8, palette16: x56..62,y207..213, close to parents.
Baby frame0F triggers bow18 at4237,palette09: seven red pixels at98..100,
204..206. The native baby body and every frame of the prior Missy scene remain.

Surprise waits until sack-script pointer4F0A has advanced past reveal84C2
(low byte>=C5), and4F58&3F=0F. Frame0F alone is insufficient: the interpreter
can retain the previous baby during scene initialization. The renderer hides
only copied baby color4C0B=0, leaving its original frame/color4F58/4F59 intact.
It draws Galaga characters19/1A at4237/4238, palette02. The alien is now
7x8 pixels at96..102,206..213, close to the stock baby's7x7 size. Two older
children wait just right of Ms. Pac-Man, both facing the delivery: boy1B/1C
at42D7/42D8, palette16, x56..62; girl1D/1E at42B7/42B8, palette09,
x64..70. Their bodies share y207..213; the girl's bow is at66..68,204..206.
Act IV's previously approved mirrored boy and revealed girl remain unchanged.

The native baby previously reappeared after the animation ended: state20
advanced to21, but4F00 remained1 and9797 continued copying its original color.
At the end of the pause the overall board increments before the scene clears.
Therefore an active-state/board gate cannot own the full visible replacement.
The reserved lower alien tile at4238=1A now owns suppression. While gameplay
mode3 and that tile remains, the post-copy hook writes4C0B=0 even in states21/23
and after the board increment. The ordinary background clear removes the
sentinel, ending suppression before next-board actors initialize. No extra
RAM flag, logical sprite/frame change or modification of5F is required.
Delivery/bounces/reveal cadence and original actor positions remain unchanged.

`asm/graphics/missy.asm` assembles144 bytes, physical5E offsets0160-01EF.
`graphics/surprise-palette.asm` assembles four PROM4A entries at0008-000B:
00/05/07/09, transparent/cyan/orange/yellow in palette02. The supplied palette02
is blank. Normal packaging verifies blank destinations and emits complete
4096-byte5E and256-byte82s126.4a chips; every other lookup entry is preserved.
Primary7F PROM is unchanged. CI assembles both patch strips without ROM inputs;
the strips themselves are not chip-programming images. Real hardware needs
the new lookup PROM4A as well as the graphics/CPU chips.

Five real seeded intermissions match the source-built fast reference across
3,140 script/sprite/position/music-command frames. Durations590,1275,425,425,425
remain identical. All29 sampled central rasters differ only in the requested
ActIV/V titles/numerals and family/alien rectangles. Missy still adds36 boy
pixels and7 bow pixels. Every Galaga and outward-facing child pixel/color is checked. Thirty-one
closing-pause frames also verify shadow/buffer/hardware colors and four
pause raster samples, including after the board increment. The published
sprite copy changes only the revealed baby color in ActV; original script RAM
is unchanged. All five handoffs clear custom art and retain sprite colors1/3/5/7/9.
These checks do not validate full interactive gameplay, audio playback or
physical-board timing. Board revision, chip/pinout/programmer settings and
hardware timing remain unresolved for physical installation.

## Galaxian and energizer risk/reward bonuses

Boards1-8 retain cherry through Galaxian7650. At875F,4E13<8 indexes879D;
otherwise JP8128 calls original9504 to refresh live energizer tiles into
current-player4E34..37.9504 uses the shared maze selector94BD/address list951C
and rotation-aware readerBE68. Count glyph14, ignoring flash colors and stale
saved values.8150 computes index=(zero-based overall level&3)+remaining0..4:
question stages cycle max apple,pear,banana,Galaxian; each eaten pellet lowers
one rank. Both40/B0 releases independently sample; active fruit is unchanged.
Routes87CD still use R; bonus type no longer does. No new RAM counter is added.

Triple87B2 remains38/09/0D. PackedBCD50/76 at base6H2B31/32 AND U5overlay8111/12
awards7650.8833 CALL8030->8170 returns3E for0D, otherwise original index+2,
restores score index from C, then enqueues original task19. BCD carry/high
score/extra life and54/task05 popup expiry remain original.5F38/3E replace
reviewed duplicate aliases34/36; original sack07,baby0F,blank1F remain intact.

8793 JP8033 uses raw zero-based4E13, avoiding the one-based board256 wrap.
Boards1-5 draw a prefix;81B0 starts a five-icon window at level-4.8060 has
eight fixed pairs then four periodic pairs8070..77:7C/14,7D/17,7E/16,7F/09.
2C13 CALL80B0 advances DE, wraps8078->8070 and advances HUDHL2.2C03 CALL80F0
uses native quartet bases81EC=A0/A4/A8/78 and changes only top-left to7C..7F.
Each custom corner retains every original fruit pixel plus a3x5 white? in six
previously empty pixels(x0..2,y0..4). Normal fruit size/shape/RGB remain exact.
2C0C CALL8108 paints native14/17/16/09, then8769/817A changes only risk Galaxian
color pair8077's top-left to13. Physical4A004C-004F=00/01/09/0F supplies its
native red/yellow plus white; other quadrants/fixed Galaxian remain09. Palette13
was black and had zero writes in the93-board/five-intermission baseline audit.
No normal palette is changed.6E/6F stay original blanks; FD remains invisible.
Helpers8078/80BB/8159/81E8 draw the native icon and substitute its corner,
preserving HL/BC/DE. Additional reviewed padding8108..810F and81E8..81EF lies
outside all overlay windows;8769..876F reuses skipped bonus-random code.

HUD quadrant order is top-right,top-left,bottom-right,bottom-left; icons show
stage maximum, remain fixed/upright, and never enter the lives area.

Helpers/data use reviewed U5 padding8030-8047,8060-807F,80B0-80BF,80F0-80FF,
8128-813F,8150-815F,8170-817F,81B0-81BF, outside all40 source overlay windows
and all decoder traps. Adjacent live overlay bytes remain intact. Graphics
and CPU chips keep exact physical capacities/scrambling/startup checks.

Focused MAME tests cover3588 isolated cases: every later8-bit board/all five
remaining counts, all16 spatial masks/both players/both releases across all
maze/orientation/phase combinations, within-board4->0 transitions, all256
history windows, ten exact bitmaps and all awards.62 real main-loop cases
verify deterministic selection, score carry/high score/extra life/popup expiry.
These are seeded emulator checks, not full gameplay or physical-board timing.

The original risk artwork incorrectly reused blankFD, which the maze stream
emits as invisible filler (43 cells on layout1). RAM tile values were correct;
the new bitmap made those cells visible question marks. The regression now
checks emitted glyph usage and every wall bitmap, and93 real gameplay starts
reject any HUD glyph outside the fixed five-slot history rectangle. Current7C-7F corner substitutions preserve native fruit artwork without any
wall glyph reuse.

The risk-icon bitmap tests render original apple/pear/banana icons and compare
question variants against those actual pixels and fixed Galaxian. Removing only
six white mark pixels must leave identical native fruit RGB/shape/size. Four64-
byte graphics strips and a four-byte palette13 strip assemble in ROM-free CI;
normal packaging emits complete5E/5F/4A physical images.


## Fourth-maze perimeter correction

The source-built stock wall stream at decoded U6 `92E7` emits `F4`; the
original `242D`/`2440` writer places it and its `XOR 01` mirror `F5` at the
bottom-center junction. Those glyphs lack the outermost sixteen border pixels
(upright X104..119, Y271), leaving a gap in the orange outline. The variation
uses existing `C7` instead, mirrored as `C6`. These are exact `F4`/`F5`
bitmaps with only the missing eight outline pixels added to each; they already
exist as the rotated copies of `FB`/`FA`. The rotation table therefore closes
the corresponding top border on inverted boards automatically. No graphics,
palettes, stream lengths, collision geometry, dots or timing paths change.
The physical chip affected by this correction is U6 only, in scrambled order.

`tools/test_hud_border.py` (also `--installed`) runs all four wall streams,
both orientations and five stock palettes, compares completed PNG snapshots
before/after the real HUD routine, and requires a continuous sixteen-pixel
outline on layout4. The before/after source-build investigation report at
`build/maze4-border-correction-verification.json` records exactly sixteen
changed pixels on layout4, zero on the other layouts, and only one changed
physical U6 byte. Maze-cycle, rotation, board-start colors and inverted-speed
regressions also pass; these seeded emulator checks do not prove hardware timing.


## Five-scheme maze palette cycle

Canonical task01 enters24D7, saves its parameter in E, and follows the U5
overlay to9580. Parameter2 retains the white end-board flash;4E02 selects
original logo/attract handling before ordinary colors reach9590. The native
9590 selector reads overall zero-based4E13;95AE stores21 palette entries.
Boards1-2 use1D,3-5 use16 (light-blue walls/yellow dots),6-9 use14,10-13 use07,
14-17 use18,18-21 use1D. Its later16-board loop uses14,07,18,1D and omits16;
the signed JP P wrap also misclassifies some high byte-valued levels.

The variation replaces only9590-95C2 with a bounded unsigned selector and an
18-byte table. Entries0..12 preserve the first13 boards; later table entries
18,1D,16,14,07 each last four boards, selected by((4E13-13)%20)/4.
Consequently the first21 boards keep their existing colors,22-25 restore16,
26-29 use14,30-33 use07,34-37 use18,38-41 use1D,42-45 restore16, and repeat.
Five schemes across four layouts prevent a layout from being tied to one
color. The selector never changes4E13, uses no extra RAM, preserves E, and
returns to24E1 for original color fills, score HUD, house-door pink and tunnel
markers. Rotation changes addresses independently; the same overall board
keeps its palette in either orientation. All code/data remain in decoded U6,
outside daughterboard bank-disable traps; maximum13 subtract iterations add
less than400 Z80 T-states to board setup. No interrupt or per-frame path changes.
Only physical U6 changes; 5E/5F and all PROMs remain identical to the prior build.
Physical chip selection/pinout and hardware timing still require board review.

`tools/test_maze_palette.py` and `--installed` exercise all256 board values,
all40 layout/palette/orientation combinations across160 later boards, both
player selections, the complete color grid including fixed HUD and rotated
pink door, and12 white-flash/logo/demo cases. Completed PNGs compare native
light-blue/yellow RGB sets with board3. Board-start-color tests independently
check palette selection over93 actual main-loop transitions; only completion
counts are seeded. These are emulator checks, not physical timing validation.


## Timed reversal eye telegraph

`08FA ->0E36` remains the original paused reversal scheduler; the renderer
reads4DC1/4D86/4DC2 and changes only ghost sprite shadows for the last180 ticks.
`15B4 ->15E6` replaces three inactive Pac-Man cutscene overrides and retains
original cabinet flipping15BD. The helper skips decoder1600-1607, preserves
registers/stack and uses no new RAM. All per-ghost blue/dead/house flags remain
authoritative. Eight closed ticks per32 produce six short white-line blinks;
normal20/21 feet are preserved in source-built5F39/3A. Inverted maze art stays
upright through the existing renderer.

Death animation actively selects duplicate38/39/3A/3E aliases. Selectors1317,
131F,1327,134C now use identical native34/35/36/36, including U5 overlay804C for
134C. This frees bonus and warning art without changing native death pixels.
Only6F/U5/5F change relative to the previous build. See
`../../docs/GHOST_REVERSAL_WARNING.md` for code/graphics ownership and test limits;
`build/ghost-blink-final-verification.json` records current build evidence.


## Recurring randomized reversals from board14

Native difficulty task070E/0814 now retains its entire native table, including
initial300-tick deadline on boards14+. At a timed match,0E5F stores phase1,
then0E62->2130 gates gameplay mode3/state3/overall4E13>=0D. Each match draws a
new4D88=300+60*(R&7) interval (5..12 seconds), rebases private timer4DC2
to zero, and resumes original flag publication0E65 with HL0101. This repeats
until the board finishes; a new board/life restores the initial five-second
schedule. Never reset phase1:2730/276C/27A9/27F1 use it for native chasing AI.
The counter has only scheduler and eye-warning readers; rebasing it prevents
16-bit overflow without affecting movement, score or elapsed board rules.
Native4DA6 pauses, immediate energizer reversals and warning lead180 remain.

The helper preserves AF/BC/DE and all other table/player state, with no new
RAM or ordinary-frame cost. Enabled2108->3435 bypasses legacy ActI2130..2194;
decoder2120..27 and shared2195 remain intact. Below450 nominal extra T-states
per event; hardware timing remains unverified. Only physical6H changes in
this interval adjustment; the earlier6E event hook stays in use. See ../../docs/GHOST_REVERSAL_WARNING.md and
build/ghost-reversal-random-final-verification.json for tests and limits.


## Fixed normal-speed and energizer-duration HUD meters

0792's final difficulty/history call enters22FD, preserving native2BEA history.
Mode>=2 then draws two horizontal24x8 stats at4012..4010 and400F..400D,
x88..135,y272..279. User approved a narrower13px speed track: boosts33/50/70 use3/8/13 pixels,
rounding quarter/~63%/full visual targets. Actual movement rules stay unchanged.
211A INC L / LD(HL),11 overwrites only final speed glyph4010 with a five-pixel
end cap, retaining the shared renderer color. Its trailing3px plus energizer
leading3px create a SIX-pixel gap at x109..114. Energy retains16px.
Actual movement rules stay unchanged. Full loaded4DBD divided by45, clamped16,
shows native6/5/4/3/2/1/0sec as16/13/10/8/5/2/0 pixels. Native no-blue1 is
empty. No live countdown, Blinky or fear flags affect these stats. Ghost1F
has three-pixel trails curling upward at their left tips.24 keeps three blank
leading columns. Tile addresses and all five life/five fruit slots stay fixed. No new RAM or
per-frame work. Native23A3 pushes238D, which ignores AF/BC/DE/HL task returns;
IX/IY remain untouched.

The opening READY pause is mode2, before0879/070E initializes difficulty.
Native0674's old maze-only clear leaves credit units4033 visible from2BC9.
0676 now selects full-screen clear23F3; native score18/history1B/lives1A tasks
redraw all fixed HUD. Task1B vector23DE->22FD draws board1 speed3/13 and full
energy16/16 during mode2, without stale4DBD or gameplay writes. Real one/two-
player coin/start checks require both meters from first READY through active
play, with lower stats row402C..4033 blank. Mode3 reads actual loaded4DBD.

All five full-sized life icons/counts remain401C/colors4414 at x0..79. Five
history slots move4004->4002 to x144..223; oldest stage n-4. The48px meter
group is centered in x80..143 with8px padding to both fifth life and leftmost
fruit slots; B5/C5 bounds the native history draw/clear. The original risk
art/colors and wrap stay unchanged. Helpers use only audited padding/legacy
bodies, including1680 energy parameters and BFE9 high mirror, avoiding low
3FF0 trap. Glyph15 is an unused alias of14; new endcap11 is an unused alias of native dot10.
Native2463 writes10; before allocating11,10000 attract frames and93 real board
transitions/all intermissions wrote it zero times (hud-endcap-allocation-audit.json).
1F/24/2F/77/8F were audited blanks. Graphics source now emits112 bytes in CI
with blank/alias guards, retaining live10/14 exactly.
LiveB3/14, all wall/filler glyphs, sprites and PROMs remain unchanged. Full5E
is assembled/merged with blank/alias guards. See ../../docs/HUD_METERS.md and
build/hud-meters-final-verification.json for current tests, physical6E/6F/6H/
6J/U5/5E outputs and outstanding physical hardware/timing review.

## Cutscene HUD suppression

0A0E queues original full color clear240D and difficulty070E/13, then wait1F;
20 animates and21..23 closes/advances. Previously0792->22FD restored fruit
and meters after the native clear. Keep22FD's original CALL2BEA/mode compare/
RET C path exact for attract/service timing, then mode>=2 JP2C2E. The18-byte
gate selects native2C19 with C9/HL4002 for unsigned(4E04-1F)<5: clear36 video
and36 color cells at4002..4013/4022..4033, leaving life slots untouched.
Other states JP166D for stats.24 restores the next board even with stale4F00.
No difficulty, scene, music or game RAM changes; no new per-frame work/I/O.

The gate reuses old seven-fruit selection2C2E..2C43: enabled2BF4->8793->8033
selects five-icon history and enters2BFD directly.2C19's bounded clear loop
only jumps back to2C19. Preserve scoring2C44 and decoder boundaries. An early
state check before22FD's mode return changed attract raster timing, so the
final design preserves that old path and clears only after mode>=2.
Only physical6H changes, with native startup compensation retained. Tests
compare3140 script/pose/music frames, hide all36 HUD color cells during3293
active/closing frames, check29 bottom-HUD rasters and restore all five next
boards.540 focused cases include both players at1E..24. Canonical source
stays native; interactive play and real board timing remain unverified.

## Illustrated attract sheet

Native3497/35CB finishes the Ms. Pac-Man introduction before stage10.
U7 table3E88 now selects0471; the gate reveals seven lines at45-frame
intervals and holds the finished page900 frames, then tail-jumps unchanged
3EC9 to resume demo play. Fruit values sit at the top, using exact native
score-popup quarters in18 audited legacy character slots; lower illustrations
share a left column and all explanations begin atx56. The marked fruit are
in a2×2 grid with8px gaps. Reclaimed6E0471–057B and mirrored6JB400–B6A4
are outside live Ms. Pac-Man intro/game/service code and decoder traps.
Retired intro RAM4F01–07 holds the sheet state; native bulb refresh resets
ownership next cycle. Coin/service remain upstream. See
../../docs/ATTRACT_INSTRUCTIONS.md for the canonical trace, graphics guards,
source-built allocation audits and exact-package emulator evidence.

The illustrated sheet is centered at y32..255 inside the score/credit margins.
Instruction-only5E74..76 translate the native red speed example3px right,
retaining every RGB pixel while aligning visible bounds x19..39 with energy.
The same baseline histogram shows zero writes for these three slots; normal
gameplay meter art remains unchanged. The guarded instruction strip is336 bytes.

## Centered gameplay meters and credit cleanup

Gameplay21F7 now tail-jumps mirroredB650. Its bounded seven-entry map emits
upper/lower halves of each existing8px glyph into400D..4012/402D..4032,
with identical palettes and original horizontal advancement. The resulting
art isy276..283 with4px top/bottom padding.211A->B641 draws both speed-cap
halves, then continues228A. No stat calculations or per-frame updates change.
Original instruction glyphs remain intact; fourteen audited legacy-logo/
point/key slots carry the split copies. Preserve raw36A5 and decoder traps.

Native main-loop death0912/0919 flows to0940. If another player can continue,
0961 swaps player state; if lives remain,096C starts another life. Only final
game over reaches0952. That CALL now selects0500: clear exactly both meter
rows plus colors, then tail-jump native2BA1 for CREDIT/FREE PLAY. Original
timed GAME OVER and0972's mode1 return stay intact; no per-frame attract hook
is added. Real seeded final-life tests cover both player modes, remaining
credits and free play, then real input restarts through the first READY.


## Retire old fruit-score timers before a replacement fruit

Native collection19B8->1000 clears active index4DD4 but preserves4DD2/3
for the score sprite;19C4 schedules54/05. IRQ0221 dispatches0251->100B->3678,
which unconditionally zeros that shared position. A replacement fruit atB0
can appear before expiry, so old05 erases its position with4DD4 still active.
This was reproduced in the unchanged fast canonical game and this variation.

8784 now CALLs BCE0 before original87CD route selection and878E coordinate
publication. The25-byte helper in physical6J3CE0..3CF8 cancels only id05
timer bytes across16 triples4C90..4CBF. It preserves AF/BC/DE/IX/IY/stack,
returns HL87F8 and leaves all ids/params/other timers exact. Both paths run in the native video IRQ:018F dispatches timers before0192
game updates, which reach0909->0EAD->86EE->8784. Existing DI until01D9
serializes cancellation with expiry; no DI/EI is added. New pickups keep
one fresh native full-duration timer. No extra RAM or per-frame work.

Both silent-channel terminators3CDE/3CDF stay zero; the helper runs through
unpatched highBCE0, leaving enabled low U7 music and all traps intact. Only
physical6J and scrambled U5 change for this repair. The helper adds at most
977 T-states once per release IRQ;139 real releases observed IFF1=0 and
max912 release cycles/max34786 sampled IRQ cycles (<50688), not a complete
physical timing proof. Native popup duration,
award paths, thresholds, route algorithm and normal exit stay unchanged.
See ../../docs/FRUIT_POPUP_FIX.md and build/fruit-popup-final-verification.json
for before/after, timer-slot, exact-package and hardware-review evidence.
