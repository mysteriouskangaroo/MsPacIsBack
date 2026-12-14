# Canonical rule analysis status

## Centered attract challenge

Mode1/stage0F table3E86 enters U7 wrapper3B1A. Native3497 still advances
the six-channel Ms.Pac-Man script once per frame. When previous logical X
at4D09 is113, call3497 (reaching114), then native2C62 draws CAN YOU BEAT
and ALL 54 STAGES? from3B08/3CE0. Lines center at x128,y184/200 beneath
her stop. All other frames tail-jump3497. The native next-page/start screen
clear removes the text, with no added persistent RAM or timer.

The allocation reuses bypassed low-U7 history3B08-29 and post-sound
padding3CE0-FF; preserve live empty streams3CDE/DF and independent physical
6J code at HIGH BCE0. Only physicalU7 and5E change. Glyph26 was a retired
opening quote; source assembly and packaging guard its original16 bytes.
Source-built baseline read audits and exact-package natural attract/input,
pixel and animation checks are described in docs/ATTRACT_TITLE.md.

## Current variation board configuration

The board table in `gamerules.md` supersedes the earlier progression recorded
below. Canonical sources remain unchanged. Normal ghosts target stock-board1
speed times1.33 on boards1-5,1.50 on6-18,1.70 on19-36 and1.80 on37-54.
1017 runs the1F9A wrapper twice per frame; native97C4 always runs first,
retaining individual blue, tunnel, house and living-state gates.97D0 resets
the16-bit phase4FC0/1 when overall4E13 differs from remembered4FC2, then calls
the HIGH6J selectorBDC0. Its exact extra fractions33/100,59/340,19/380 cancel
native15/17/19 populations on boards1,2-4,5; later tiers use7/38,10/38,13/38.
No player movement code changes. Blinky keeps the ORIGINAL per-board Elroy
masks and both low-dot thresholds on EVERY board; the same pass fraction
preserves each mask's proportional speed advantage. Contact is checked before
and after each extra pass, with native death/ghost-eaten handoff retained.

070E still loads all native difficulty fields.0779 now calls BDF0 to store
only full4DBD using overall board:720,600,600,480,480,360 on6-9,240 on10-18,
120 on19-27 and native no-blue sentinel1 from28. The same46-byte island
adds120 units per tier and saves/restores DE. AF/IX/IY/BC/DE remain intact. Native
energizer handling copies this duration into the active countdown, keeps its
sound/scoring/reversal paths, and treats1 as reverse-only. No zero underflow.
The board28 cutoff changes only physical6J0DF9 from36 to27 (CP's zero-based
board threshold). Speed tiers stay60% through36 and70% from37; the existing
HUD shows4 energy pixels on27 and zero on28. Boundary/lifecycle evidence is
recorded in build/energizer-28-verification.json.
Every life/board starts with420-tick deadlines through HIGH BC05. At240
unpaused active ticks,0E46->BC50 starts pursuit. The first warning begins at324 ticks.
After the first reversal at420, HIGH BC00 selects27..34 seconds on1-5,
19..26 on6-9,12..19 on10-18,5..12 on19+.0E62->2130 selects again at
matched events. Energizer pauses remain native; the renderer warns during the final96 ticks.

875F selects nine fixed bonus stages, decrementing stage7/8 to repeat banana
then select Galaxian. From board10,8128 refreshes live4E34..37 via9504 and
8150 computes `(overall4E13-1)&3 + remaining`, retaining independent release
sampling. Nine fixed history pairs now occupy8060..8071, followed by four
risk pairs8072..8079.80B0 wraps to8072;81B0 maps the oldest of five stages to
the new cycle.0FF1 colors only the risk-Galaxian corner (pointer8079).
BE40 reuses the original80BB native-icon continuation; no graphics change.
BE24 selects cached approximate5/8/11/13 HUD pixels for33/50/60/70% boosts;
70% is full. The user approved approximation so existing art/layout stays exact. Initial READY, cutscene hiding and game-over
cleanup retain their existing ownership; energy reads the full loaded value,
with6 seconds/720 units equal100% (16 pixels). B641 preserves partial3px
speed caps instead of overwriting them full; centered2C/AD uses a five-column
track, keeping the6px gap. Original instruction77 remains unchanged.

The maze generator now ends its last pool atBDC0; its last live object still
endsBDBC, and all maze objects retain their addresses. BDC0-BE4E contains
source-built helpers executed only through the unpatched HIGH6J mirror.
Enabled low3DC0 belongs to U7 and is never used for these helpers. No decode
trap or hardware register is added. One additional already-unused work-RAM
byte4FC2 extends the former two-byte cadence allocation to three bytes above
the downward-growing4FC0 stack. Physical outputs changed:6E,6F,6H,6J,U5,U6;
5E also changes for the proportional partial cap; U7,5F and PROMs are unchanged
by this board-configuration update.
Structural checks and exact-package emulator evidence are recorded under
`build/`; interactive gameplay and physical-board timing remain unverified.

## Earlier analysis and implementation history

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

The variation now closes the stock tile-swap window after player movement:
1047 CALLs existing1FE8 (171D tile contact +1789 frightened pixel contact),
then LD A,(4DA4)/OR A/RET NZ stops this slice on contact. The scheduler CALL
moves to104F with one NOP1052; continuation1053 and the earlier native checks
stay fixed. These8 bytes reuse8 of9 former NOPs, with no new RAM or chip
capacity. On a same-slice crossing, the intermediate shared tile now reaches
the native death or edible200/400/800/1600 handoff before the ghost moves.
Extra-pass checks remain. See docs/GHOST_COLLISION_FIX.md for reproduction,
real IRQ death/respawn/blue-pause results, timing and physical-board limits.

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
player behavior is preserved. Normal roaming ghosts target +33% on boards1-5,
+50% on6-18, +60% on19-36 and +70% on37-54, relative to STOCK BOARD-1 normal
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
| 2-4 | 59/340 | 399/340 | 399/320 | 1.33 |
| 5 | 19/380 | 399/380 | 399/320 | 1.33 |
| 6-18 | 7/38 | 45/38 | 45/32 | 1.50 |
| 19-36 | 10/38 | 48/38 | 48/32 | 1.60 |
| 37-54 | 13/38 | 51/38 | 51/32 | 1.70 |

The hook remains `1047 -> 1F9A`, with nine NOPs preserving continuation
`1053`. Every original four-ghost pass still executes. During active play
(`4E00=3`, `4E04=3`), selector `97D0` reads overall zero-based board `4E13`.
`4FC0/1` is a16-bit fractional accumulator: add the numerator once per original
slice, consume the denominator when reached, and schedule one extra pass.
`4FC2` records the prior board; changing boards resets fractional phase
before using the new denominator. All three bytes are above the initial downward
growing stack at `4FC0`; startup clears this RAM and stock code leaves it unused.
The scheduler keeps its public entry at `1F9A` and sprite helper at `1FEE`.

The original four-ghost pass now lives at `97C4`; `97D0` selects the tier.
`97C4-97EF` was unreachable FF padding and unused credit text, after the
terminal jump at `97C1`. The canonical tree retains that trailer. The selector
jumps from `97E0` to HIGH6J `BDC0` for the overall-board fractions. It returns
before the decode trap: `97F0-97F7` are decoder-disable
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


## Shared selection: nine geometries and eighteen presentations

Selector94BD accepts the original table identifier inHL, matches its unique
low byte against an eight-record directory, indexes a nine-word table with
B7CE, returnsBC plusHL at the selected high byte, and preservesDE. B7CB
computes4E13 modulo18 with at most four subtractions. Geometry order is
0,1,2,3,8,4,5,6,7,0,1,2,3,8,4,5,6,7. Presentation stages9-17 rotate.
The fifth stage in each half uses classic geometry8; stages5-8 use mixtures4-7.
Overall level/difficulty/bonus/intermission/palette progression is untouched.

Wall task2419->946A->BE8F expands a depth-three63-pair dictionary through
B7D1 and writes logical tiles through0F48. B7D7 supplies mirror glyphs;
2FBA supplies their exact180-degree counterparts. Dot draw2448->BEBE and
save2487->BEF1 callB7D4: IY is a bit cursor into source-packed delta offsets,
not a byte pointer. Exactly240 offsets preserve the native30-byte player
bitmap. Energizer draw/save/flash94EC/9504/9524 and completion08E1->94A1 use
the same geometry. Two-player exchange0AA6 carries4E13 with player state.

Eight keys identify walls9474,dots9499,totals94B5,powers951C,scatter9578,
fruit entrances87F8,exits8800 and early tunnel masks95DF. Each has nine
entries. Native fruit route selection87CD and common29-step8808 circuit
remain unchanged. Original four scripts are retained; hybrids/classic scripts
follow their exact grids. Bonus type/score selection875F/879D remains separate.
The continuous-route correction retains the native three-phase handoff:
87CD chooses an entrance descriptor; its count/script at4C40/4C42 runs through
86EE; 87ED installs the fixed29-step script8808; completion then independently
chooses an exit through keyed table8800. Source route search now includes the
incoming direction, preventing immediate retracing both within scripts and
at their joins to8808. The four native maze scripts and runtime instructions
remain unchanged. All16 entrance/exit pairs are validated per geometry, with
actual fruit motion checked against source corridors and rendered wall tiles
in both orientations. The generator reserves directory88C1 and selector94BD
loads generated HYBRID_DIRECTORY; longer scripts share exact byte fragments
inside the existing pools, which stop before live93DC and BDC0 helpers.
The scenic follow-up authors four outer-lane entrance tours per mashup in
asm/fruit-routes.json. Choices0/1 visit the lower right/left;2/3 visit the upper
left/right, then join the same house circuit. Entrances30-78 steps are each
at least eight steps longer than the direct heading-valid route. Exits still
choose independently. The entire route is no longer optimized for distance;
only connecting legs use BFS. Both orientations share the same logical scripts.
That initial scenic set used403 bytes of byte-aligned shared scripts.
94BD never reads its old identifier-table contents: U6 8800-07,9474-7B,
9499-A0,94B5-BC,951C-23,9578-7F,95DF-E2 provide52 additional bytes.
Preserve8808 and LIVE95E3 cutscene code. Pre-change read audits cover boot,
attract,54 starts/all scenes,288 fruit paths and service entry/exit. No native
fruit-movement instructions, new RAM or hardware writes are added.
Unsigned95C8 gate preserves early-board tunnel policy without indexing beyond
a two-entry native mask table. No selector writes score, sound or new RAM.

Source-only generator inputs and allocation ownership are documented in
../../docs/HYBRID_MAZES.md and asm/hybrid-generated.json. Preserve93DC-93F8
sprite/Chase code between U6 data pools. HIGH6J helpers must not be confused
with enabled lowU7; all trap addresses/startup/diagnostics/music remain intact.
Normal physical U5/U6 encoding and startup compensation still apply.

The revised hybrid set uses Ms.1 top/Ms.4 bottom(split16), Ms.4 top/Ms.2
bottom(split16), Ms.2 top/Ms.3 bottom(split16), and Ms.3 top/Pac-Man bottom
(split15). The difficult mixture3 and approved mixture4 retain their grids,
wall glyphs, pellets, energizers and full fruit tours. Mixture1 is the former
mixture2. New mixture2 combines the native upper/lower tunnels at rows13/23.
Opening four cells at x1/26, y14/15 connects the Ms.2 outer loops to the upper
tunnel without dead ends; six house-approach dots become empty corridors to
fit the native240-dot bitmap. The existing caller chain and runtime
instructions stay intact. Its seam uses native wall glyphs; graphics bytes
and the approved mixture3/4 artwork remain unchanged.

Fruit tours are NOT shortened. Source waypoints and the original leg search
remain authoritative; the four entrance counts for mixtures1..4 are
42/51/39/30,35/40/54/51,63/78/54/39,67/70/52/47. Script packing now shares
unexecuted upper bits of partial final bytes. Native8720 decrements the count,
shifts it twice to select a byte through4C42, and masks its selected two-bit
command; bits above count are never executed. Independent source tests decode
every actual direction, including native counts/positions. Packed scripts
occupy441 bytes, with no mover/house-circuit change or added runtime work.

Reserve all native-word tables and four-choice descriptors before allocating
smaller objects. Exact spans in existing data can supply one-byte totals or
the empty tunnel mask. Three extra pools hold29 bytes: entrance-table contents
87F8-87FF (the key address still goes to94BD), unused greeting tail97F8-97FF
(AFTER the97F0-97F7 decode trap), and HIGH BE4F-BE5B obsolete physical6J text
(after the BE4C JP and before ABI BE5C). U7's independent LOW3E4F text/diagnostics
stay exact. BDC0-BE4E remains exclusively board helpers. The pre-change
source-built read audit and bounded evidence are in
build/distinctive-maze-allocation-report.json; no original CPU images are used.

The real transition regression found upright mazes paired with rotated actors
on6/14/18 after intermissions. First queued wall drawing occurred before253D
cleared4F00. 0988 now CALLsB7DA to clear that completed flag for mode3/state23
BEFORE enqueuing the original task00/param01. Live scenes/attract retain it.
Tests reproduce both dot-completion and actual rack-test paths, compare real
wall orientation, and retain the later93DC color-publication guard.

## Playfield-only rotation with a fixed HUD

Entry0F3C uses the18-stage phase described above, requiring mode4E00=3
and intermission4F00=0. The completed flag is retired before drawing, so
walls, dots, collision reads, READY and actors agree after every cutscene.
No new RAM is allocated; current-player exchange selects incoming orientation.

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

The229A->21D0 wrapper first calls3469. The variation dispatches ActsI/II/III/IV/V after2/5/9/14/18 using the native
21-word table0A45-0A6E. The original clamp and no-scene continuation remain.
Only custom boards0D/11 change the
original numeral03 at42AC to04/05; an F8 clear is never redrawn. The original
title15 queue still runs. Text hookBFB1->21A8 selects MISSY@@@@@ for board0D,
SURPRISE@@ for11, at original026B with ten cells and the original text palette.
Other strings/READY resumeBFB4 after reproducing LD A,B / AND7F.
Shared scene gate22C9 requires mode/state/flag plus board0D or11.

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


## Six-scheme palette cycle: one color per board

Task01 enters24D7, saves the task parameter inE and follows the enabled U5
overlay to9580. Parameter2 retains native white flashing;4E02 retains the
logo/demo color gates. Ordinary maze colors then enter9590.

The selector now uses overall4E13 modulo6, choosing1D,16,14,07,10,18 on
successive boards from a new game. There is no special opening or four-board
color band. Palette10 is the original Pac-Man initializer's color (disabled
24DE LD A,10). Palette18 is the original second visit to maze3, on stock
boards14-17, specifically the sixth scheme requested by the user.

Modulo48 followed by modulo6 bounds setup work to13 subtract iterations over
all256 level bytes. E is retained for24E1's original fill/HUD/door/tunnel path;
no extra RAM, graphics or lookup PROM changes are needed. Actor attributes,
score/lives/fruit/meters, intermissions and white flashes keep their own colors.
Only physical U6 changes. The palette changes every level even when adjacent
levels share a maze; the18-board maze cycle contains three full color cycles.

Palette tests check all256 board values, both player selections, full color
RAM including fixed HUD and rotated door, all18 actual maze/color/orientation
presentations and12 flash/logo/demo cases. Exact six lookup records remain
native, and light-blue/yellow raster RGB sets match across later uses. The
93-start main-loop tests independently verify the per-board selection through
normal completion and real rack skipping. These are bounded emulator checks,
not physical-board timing or complete interactive gameplay validation.


## Timed reversal eye telegraph

`08FA ->0E36` remains the original paused reversal scheduler; the renderer
reads4DC1/4D86/4DC2 and changes only ghost sprite shadows for the last96 ticks.
`15B4 ->15E6` replaces three inactive Pac-Man cutscene overrides and retains
original cabinet flipping15BD. The helper skips decoder1600-1607, preserves
registers/stack and uses no new RAM. All per-ghost blue/dead/house flags remain
authoritative. Two16-closed/16-open cycles followed by two8-closed/8-open
cycles produce four warning pulses in the time of three normal cycles;
two3x2 pen1 bars use cyan/red/blue/violet on red/pink/cyan/orange ghosts.
Closed-frame bodies deepen to red184/0/0,pink184/71/174,teal71/184/174 and
amber222/151/81; interiors are hollow during the pulse, leaving64/66 colored
body pixels,12 eye-bar pixels and exact native bottom three foot rows.
Open frames keep native colors. Normal20/21 silhouettes/feet
are preserved in source-built5F39/3A.00E0->2145
filters only freshly copied sprite-buffer colors4C23/25/27/29, mapping ghost
slots to private4/6/8/0A for closed frames. Persistent color shadows stay
native;0AC3 updates them periodically and skips eaten-ghost pauses. Helper2145
reuses padding after reversal loader2140, before HUD216B; AF/BC/DE/HL and
IX=4C20 contract retained. Four blank lookup palettes plus originally unused
RGB04=C2(violet),08=05(deep red),0A=95(deep pink) provide the pulse colors;
existing RGB0D/02 supply teal/amber. All three changed RGB entries must be
black and unreferenced by the entire original lookup. Other game colors stay exact; full RGB/lookup PROMs
are tested as loaded and deployed with all ten clone overrides. Inverted maze art stays
upright through the existing renderer.

Death animation actively selects duplicate38/39/3A/3E aliases. Selectors1317,
131F,1327,134C now use identical native34/35/36/36, including U5 overlay804C for
134C. This frees bonus and warning art without changing native death pixels.
The earlier alias change used6F/U5/5F; contrast adds6E/6H/5F/lookup4A/RGB7F. See
`../../docs/GHOST_REVERSAL_WARNING.md` for code/graphics ownership and test limits;
`build/ghost-blink[-installed]-report.json` records current cadence evidence.
The earlier body-pulse follow-up changed CPU6F163D's period mask3F->1F (plus
startup checksum compensation), hollow5F39/3A interiors and four private
lookup-body entries/two spare RGB entries. Instruction layout/cost, native
scheduler and all other chips stay exact.

The mixed-speed warning changes only CPU6F1633..1641 plus generated startup
compensation. Remaining1..96 ticks map to elapsed0..95 using DEC L / LD A,5F /
SUB L; carry rejects remaining0 or>96. CP40 skips ADD A,A during the first64
ticks, retaining two16/16 cycles; final32 ticks double the phase for two8/8
cycles. AND10 selects closed frames at remaining96..81,64..49,32..25,16..9.
The helper uses exactly the existing bytes: fixed entry/exit and166D boundary,
no new RAM. Normal closed paths add at most one nominal T-state; measured
reversal IRQs remain covered by the focused tests. Pursuit onset, reversal
deadlines, exclusions, graphics/PROMs and other chips are unchanged from the
source-built blink-uniform-baseline. --reproduce-only verifies its four uniform
pulses fail the mixed-speed expectations; normal/installed require16/16/8/8
closed durations.


## Randomized reversals on every board

Every life/board setup enters HIGH BC05 for a fixed420-tick opening deadline.
Pursuit begins at240 ticks (4 seconds);0E46->HIGH BC50 preserves
the native counter store and changes4DC1 from0 to1 at that boundary.
Native AI gates2730/276C/27A9/27F1 test bit0 of4DC1. The first warning
begins at324 ticks (5.4 seconds),1.6 seconds before the first reversal. Both4D86 and
4D88 remain420, so changing phase does not change the first reversal time.
The helper preserves all registers/flags, writes no reversal requests and
draws no random value. Paused energizers return at0E3A before this hook.
Every timed event then uses the recurring picker at HIGH BC00.
Overall4E13 selects bases1620/1140/720/300 ticks on boards1-5/6-9/10-18/19+;
add60*(R&7) for27..34/19..26/12..19/5..12 whole game seconds. Both endpoints
are included.0837->2140 completes the original fourteen-byte difficulty LDIR,
then installs the opening deadline, retaining native copy registers/flags.0E62->2130 gates
active state3, calls the same picker and publishes native flags0E65 with
HL0101. The picker gates mode3, preserves all registers and changes only
4D86/88 deadlines and private counter4DC2=0. Phase0 before pursuit at240 and
phase1 afterward preserve chase AI. No new RAM, per-frame random
sampling, movement changes or wrap risk. Energizers pause the countdown;
their immediate reversals do not select another interval. Eye lead is96 ticks; pursuit timing is unchanged.

2130/2140 wrappers remain inside bypassed legacy ActI;2120 trap, HUD216B and
shared2195 remain intact. HIGH physical6J BC00..BC7F replaces unselected raw
Pac-Man music, independent of enabled low U7 streams.2CC1/2D44 uses LOW song
tables3BC8/CC/D0; the clearing cue selects only HIGH BB80 effects. Four
predecessor runtime audits observed zero raw physical reads inBC00..4F;
BC50..7F is covered by the same LOW song-pointer trace, not that old audit. Native
stream terminators3CDE/DF and all low U7 data remain exact. See
../../docs/GHOST_REVERSAL_WARNING.md for allocation proof,2589 test cases,
real events on nine boards/two lives, IRQ measurements and hardware limits.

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
U7 table3E88 now selects0471; the gate reveals nine lines at45-frame
intervals and holds the finished page900 frames, then tail-jumps unchanged
3EC9 to resume demo play. Fruit values sit at the top, using exact native
score-popup quarters in18 audited legacy character slots; lower illustrations
share a left column. TIME BONUS FOR / COMPLETING LEVELS FAST! occupies
y248/256 below the marked-fruit explanation (text y208/224, icons y200/224);
this adds16px after the eye warning. The speed/energy/eye group moves
up8px, retaining its wording and artwork. Draw-only native records at B55E
omit unused erase tails; uniform
color rendering leaves HL at the color byte, so the next tag follows it.
The unchanged subtraction formatter moves behind B54E to audited physical6J
HIGH BB08–BB2F, preserving native Easter-egg/sound boundaries and Act6 tables.
The marked fruit are
in a2×2 grid with8px gaps. Reclaimed6E0471–057B and mirrored6JB400–B6A4
are outside live Ms. Pac-Man intro/game/service code and decoder traps.
Retired intro RAM4F01–07 holds the sheet state; native bulb refresh resets
ownership next cycle. Coin/service remain upstream. See
../../docs/ATTRACT_INSTRUCTIONS.md for the canonical trace, graphics guards,
source-built allocation audits and exact-package emulator evidence.

The illustrated sheet occupies y32..263, with16px above and8px below inside
the score/credit margins. The Galaxian white corner follows the moved icon
at473A; no stale palette override remains on the neighboring pear.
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

The later pickup-boundary repair is separate from popup ownership:
198E now checks nonzero4DD2 and active4DD4 before calling8818. The original
edge test1852-1866 still sets4DBF for X-tile<21 or>=3B; relocated19A0 reads
and clears it on every no-fruit/miss/post-award path.19CD jumps19A0, so edge
fruit can be awarded while dots/energizers still return before item lookup.
The old13-byte gate and original fruit setup fit the rewrite at198E-19AF;
U5 overlay80A8-80AF mirrors its final8 bytes. U6 comparisons change only
four constants: add5/compare10 accepts signed -5..+4 on EACH axis. Native
19B2 award,19C4 timer,19CB pickup tone and19D2 item path stay intact.
No new padding, RAM, graphics or decoder-trap reads. Focused7272-case tests
include real1806 player steps, not only a pre-seeded tunnel flag; broader
IRQ lifecycle/sound/score tests remain separate. See docs/FRUIT_COLLISION_FIX.md.

Pickup sound follows the same ownership boundary:19CB sets bit2 at4EBC.
If fruit2 starts bouncing before the first pickup tone ends,8729's bit5
repeatedly preempts it; native2DEE reinitializes the pending bit2 descriptor
after each bounce. The score award is not repeated. Release8784 now calls
04EA, which clears only bit2 at4EBC before tail-jumping unchanged BCE0.
This8-byte thunk uses existing6E padding, preserves flags/registers and
adds35 T-states once per release. The next pickup requests the unchanged
two12-tick sweeps normally. No new RAM, recurring work or sound data.
test_fruit_sound.py retains source-built reproduction and corrected traces;
all256 request masks are covered by the existing642 helper cases.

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

## Timed clearing award

Native IRQ018C updates the global clock;0192/03C8 dispatches06BE once/frame.
1017 runs twice during play and is unsuitable as an elapsed-frame clock.
06BE CALLB713 preserves the original A=4E04/flags and counts only mode3/
state03 with4DA4=0 and4DA5=0.4DA4 covers the1235 ghost-eaten popup pause;
4DA5 covers death.4DA6 frightened play counts. Independent16-bit player
clocks saturate at65535.0674 clears both clocks at a new game;0A90 resets
only the completing player. Native0961 player exchange and READY retain them.

08E5 callsB719 in BOTH base6E and enabled U5 overlay81DD, latching natural
completion before state0C. Rack-test08D5 goes directly to0E without latching.
09EC wraps the native color-task enqueue, consuming the latch BEFORE scoring;
later flashes cannot award again.09EA remains a direct black-flash entry and
the wrapper preserves BC0102/BC0100, preventing unintended display tasks.
B8BB computes `100*max(75-floor(frames/60),0)` with a bounded16-step
divide, giving7500 at zero frames,3000 at45 seconds and zero at75 seconds.
This subtracts100 points per completed game second. Every time displayed as
17 sec awards5800, and18 sec awards5700. Rounding remaining frames upward by60
and multiplying by100 fits the fixedB8BB-B8DB island, preserving sharedB8DC
and the exact locations of all sound/formatting continuations.
Native2A65 preserves BCD carry, extra life and high score in one award.
Displayed seconds and awarded bonus use the same completed-second count;
partial seconds never produce tens or fractional100-point deductions.

051F draws elapsed `sec` and award `pts!` rows with an empty row between.
Only anchors change on rotated stages; text stays upright. Seven5E glyphs
0A-0E/12/13 provide compact lowercase units and retained legacy10000 art;
native digits show the7500 maximum.
09F0 timer42->45 extends eight half-flashes from12 to30 frames, about four
game seconds total.09D9 shortens the initial delay from120 to12 ticks.
Native24D7 overwrites all playfield colors, so24F3 calls0420 after its fill
to restore the twelve readout cells to white on both flash phases. HIGH SCORE
and the readout characters stay intact throughout the sequence.

The physical6J tableBB80 contains ORIGINAL Pac-Man effects, differing from
Ms. Pac-Man's enabled U7 table3B80.2D2E->B8E9 selects BB80 only while4FCD
owns a clearing cue. Positive awards request channel3 bit1; high BB8D changes
only the original dot effect's repeat count1->3. Native2E79 decrements IX+8
and2EAD restarts the six-tick sweep twice, giving three complete chomps.
Zero requests bit4 with all eight original Pac-Man death bytes intact.
The engine drains the request,
then the selector retires ownership. Ordinary Ms. Pac-Man selection, both
original low U7 tables and sound PROMs remain intact. Native2A65 scoring still
queues channel1 request bit0 through2B3F when a bonus crosses the life threshold.
B8FF gives that extra-life jingle priority, returning0 instead of a competing
clearing request. Otherwise it returns the selected Pac-Man cue. The life,
earned-life flag, jingle and ordinary gameplay remain native. Unused compact10000
text remains in audited BCF9-BCFD padding.
These effects are synthesized,
not sampled recordings. `AnnotateMsPacManClearingBonus.java` reproduces the
native/variation instruction comments. See `../../docs/CLEARING_BONUS.md`.


## Act6 YOU WIN after board54

Final-game cleanup: state34 gate04F2 calls B418->U7 38BC. Clear4FCE and4F00
before2675 zeros all native actor positions.2400 removes all middle-screen
tiles, including child artwork and the congratulations/bonus/closing text.
Draw only384C's FINAL SCORE record through2C62, then copy the winner's six
native score glyphs throughB3DA. ReturnA=0 to existing BE1E/BE49 retirement
and0940. The last player gets native GAME OVER and credits; an opponent can
continue through0961 as before. Ordinary game overs do not call this helper.
The new32-byte overlay tail38BC-38DB has separate source-built read-audit
evidence. Hardware sprite publication sees4F00=0 and hidden positions in the
same normal IRQ. Exact final rasters and repeated hold frames reject leftover
actors, tile children, HUD icons or other messages; no new I/O/timer/RAM.

The natural-clear path08E5->B719 still owns4FC7 only for the timed clearing
award. Act6 instead uses the same shared completed-board scene dispatch as
all earlier acts, so both a natural clear and rack skip of54 play YOU WIN.
Ordinary natural clearing points/sounds remain first; the requested100000 is
an additional win award. Rack skip receives the win award without a timed
clearing award.

Native scene dispatch0A2C clamps to21 entries. Only its final table word0A6D
changes, to0558. With4FCE=0, B78B reloads the completed overall board:53 enters
B30F; every other later board retains0A6F. This replaces the former natural-
only trigger, so rack skips reach the sixth act like the first five. The new
scene first owns4FCE=80 for the native clapper. B30F calls361F with C0C, initializing the six original Chase scripts without requesting music. B32A runs34A3 once/frame; the common lower-right script at4F0C skips only858B/F7 (title erase). ACT6 is drawn at the native42AC numeral and THE END at the native title position. Common8593 clears the middle playfield; private8594 marker defers the tableau to the following frame to avoid combining the clear/text costs in one IRQ.

Tableau B343 requests Chase, publishes six frame/color pairs, and draws compact text from U7 decoded3818. Four ghosts and both parents use hardware sprites; Junior/Missy retain tile pairs1B/1C and1D/1E. AtB374, countdown modulo64 creates a symmetric0..31..0 arc. Both parents use Y176-height; Junior/Missy quantize height/8 into five-row private columns y160..199. Baby uses four rotated8x8 glyphs27/11/1F/2F in an independent128-frame sequence. (countdown+20) modulo128 aligns the first animation frame with ground level. Phases127..96 rise upright using complemented low5 bits/8;95..32 hold at24px while eight8-frame quarter-turns complete two full spins;31..0 descend upright. Only the hold selects rotated artwork. Comma77 and colon8F complete the requested native-font message. All six replacements have zero rendering writes from frame1 in the three source-built baseline flows; only RAM-test pattern writes at304F/PC3050 are excluded. Diagnostic digits and live border glyphs stay intact; earlier scenes keep baby19/1A and their original positions/palettes.

4FCE=54..41 decrements before twenty BCF9->2A65 packed-BCD5000 awards, preserving
native extra-life/high-score/carry/rollover behavior. At40, B3DA selects the
winning player's native score-header glyphs43FC(P1) or43E9(P2) using4E09, copies
eight digits/spaces toward decreasing32-byte playfield columns at427A, and uses
B7BD for white colors. FINAL SCORE therefore includes the actual clearing and
final awards, rather than an independently computed total. Native scores retain
eight-digit rollover at100,000,000. Every message line fits the224-pixel visible playfield.

The enabled Ms.Pac-Man overlay0A34 jumps over the Pac-Man music stores. Unlike
a stock script scene, this intro enters361F after the native song stores; tableau21FA/2FFA explicitly request
music2 on4ECC/4EDC. Music pointer selection2D62->1670 chooses Chase index2 on
both caller-provided voice tables.95B0, hooked at2DC6, restores the original
note/rest lengths only while4FCE owns the finale. Source-built canonical notes,
control values, frequency shadows and relative onset times match at1280 ticks
per voice. ActII remains640 ticks. There is no change to the sound clock/PROM.

Countdown zero invokes2195 once and waits in original closing state33. New
state34 gate04F2 retires4FCE and4F00, clears current logical/displayed lives
through BE1E/BE49, setsstate06 and reuses0940. The winner cannot gain a resumed
run from an extra life. If the opponent has lives,0961/0AA6 swaps its saved
board/lives/state and toggles4E09; otherwise native game over follows. Scores
remain in their original per-player slots. A new game clears4FC3-4FCE. Rack skips also stop after54.

Physical allocation is241 bytes of the audited duplicated6J330F-33FF table,
accessed through B30F, plus recorded prior padding/obsolete10000 readout
space and audited unused U7 text3818-38BB. Readable act6-overlay.asm must
assemble identically to the scrambled physical U7 declarations. New graphics
are bounded to the six zero-write glyphs27/11/1F/2F/77/8F. Native active low330F is a separate U7 table. The extended audit found
adjacent32FF-330E direction-table reads during service/attract; those bytes are
preserved. See docs/ACT6_YOU_WIN.md for runtime reports and hardware limits.


## Startup alignment-grid graphics regression

The native boot/service path3246 disables interrupts and draws the alignment
grid at3253-327C. SP3AE2 supplies three region records;3261 writes3C,
3263 writes D=3E,326A writes C=3D and326E writes3F. Restoring SP4FC0 at327C
starts the normal eight-delay hold and service switch wait. These four
character tiles are live; the grid routine and native delays remain exact.

Act6 initially assigned three rotations to3C-3E after a frame800-onward audit
incorrectly classified them as unused. Cold-boot grid drawing occurs around
frame251, outside that audit. A release of MAME's toggled service input also
does not switch service off, so the previous service scenario missed the exit
grid. The repair retains all3C-3F pixel bytes and places rotations in obsolete
HUD source glyphs11/1F/2F, which the existing B650 mapper already translates
into active centered artwork. Upright baby27, comma77 and colon8F remain.
The new audit starts at frame1 with a positive native-grid write control;
exclude only the304F RAM pattern store, not startup rendering.

Normal builds reject any final5E grid bytes differing from their source-built
pre-finale64-byte guard. tools/test_startup_grid.py checks native cold and
service-exit drawing, video/color RAM and every224x288 raster pixel. The saved
broken source-built image differs by34,272 pixels on each grid; repaired
packaged/installed output differs by zero. No runtime CPU/RAM patch is used.


## Single stage bonus and overall stage HUD

Native task1B/difficulty070E ->22FD ->2BEA ->enabled2BF4/8793 ->8150
selects fixed pairs8060 on1-9 or marked maxima38ED on10+ through38DE.
The marked cycle is apple/pear/banana/Galaxian, regardless of energizers.
80F0 replaces the native quartet corner;0FF1 recognizes palette38F4 and
817A makes the Galaxian question mark white. HUD drawing changes no RAM.2BFD draws only one quartet at4008,
and2C13 JP38F5 draws STAGE from existing3CE9 plus4E13+1 through native
BCD2C44. Direct cell B668 avoids the meter lookup on the font path.

Native energizer setup1A6A retains its CP06/RET NZ;1A70 CALL38D6 preserves
BC, queues existing1B/00, then81E8 performs displaced LD HL,(4DBD) before
1A73 stores the original full blue counter. Release875F refreshes the current
snapshot and uses8033/8128 for the actual released bonus, without changing active fruit values,
route choice, awards, sound or expiry. The new code38D6..3909 follows the
unchanged Act6 RET38D5 and stops before live390A diagnostics.

Meter group is64px atx88..151 with8px outer gaps and6px visible internal
separation. Speed uses8/13/18/21 of21px; energy24px uses4DBD/30. Original
instruction art stays intact; only already-owned centered2B/AC and2C/AD
change.2C2E still hides the entire HUD through each cutscene;0500 clears
all17 columns of bonus/stage/meters on final game over, leaving life cells.
See ../../docs/STAGE_HUD.md for source ownership, audit and verification.

## Per-player continues

Death090D/0912 saves dots/energizers before0919 gates real last-life deaths.
0934 hides actors and sets divider4FD0=0; state5 word06CC points HIGH B957.
The following IRQ initializes the prompt at B92A, keeping screen drawing
separate from existing dot-save2487/BEF1. Count4FCF=10 and divider4FD0=60;
4FD1 snapshots Start bits. Native02DF calls guarded BA80 before its displaced
LD A,(4E6B): each debounced accepted coin, including a partial coin, resets
count/divider. A held coin has no repeated conversions.

B957 detects active-low Start press edges, selects bit5/6 from current4E09,
and spends exactly one BCD credit with ADD99/DAA unless free-play4E6B=0.
On accepted Start, B992 calls HIGH B9B7: clear4FCF, use native2B0B to select
4E80/P1 or4E84/P2, zero exactly three BCD bytes and redraw via native2AAF.
The fourth-byte extra-life flag, opponent and high-score bytes4E88-4E8A stay
untouched. Restore4E6F lives into4E14 and count-1 into4E15, then set state9.
Native0988 redraws this same player's saved maze; board, extra-life earned
flag and stage timer remain. Timeout never resets scores; it clears middle/state6
and retains0940's original player swap/final game-over. Stage54 finale
0456 enters0940 directly and never offers a continue. New-game BE9B clears
15 bytes through4FD1. All new RAM is above the downward-growing4FC0 stack.

HIGH6J B92A-B9D1/BA4F-BAE1 replaces audited inactive physical data copies,
with independent LOW U7 diagnostics/Easter-egg data unchanged. Failure text
390A-3929, stack table3AE2-3AF3 and renderer3AF4-3B07 remain. Only CPU6E/6J
change; artwork/maze/fruit data stay exact. See ../../docs/CONTINUES.md and
AnnotateMsPacManContinue.java for allocation, source and validation limits.

Native2BC9 writes the credit ones digit at4033, in the gap left of lives.
The saved-maze/task00/01 clear excludes the bottom HUD, and gameplay meter
and life draws leave4033 untouched, explaining the lingering number. Before
queuing that original task, B8B6 now tail-jumps B9C7: write blank40 at4033,
POP AF saved by the begin-board helper, then native RST28/task00/01 and RET.
This covers accepted continues and timeout/opponent handoffs. Life drawing
overwrites the credit tens at4034; scores and credit RAM are never changed.

## Energizers while eyes are already returning

1A6A sets frightened flags and originally overwrote all four ghost sprites
with1C at1AA1, including nonzero4DAC..4DAF returning states. Post-player
contact1047 can eat another ghost immediately after that pickup.4DA4 then
makes1509 skip154B throughout the native score popup, although1094..10B4
still advance returning eyes toward/into the house.0BD6 correctly restores
palette19, exposing a hollow frightened body instead of directional eyes.
The reported post-continue artifact is reproducible through this path.

It also reproduces without1047 in the retained pre-contact-fix variation
and in source-built speedup-originals, each with27 body frames in the
controlled case. Native08EB/08EE calls1017 twice before sprite refresh;
second-slice1039/103C contact can pause after a first-slice energizer.
Thus the visual edge case predates the continue and collision changes.

The same16-byte reset1AA1..1AB0 now saves BC/DE, obtains native cabinet
art orientation through BE7D intoB, calls154B directly and restores BC/DE.
154B honors returning states, blue flags, direction and native foot phase;
4DA6 already suppresses the reversal-warning artwork. Native1AB1 palette
stores and0900->0BD6 still run. No movement/house state, scores, timers,
additional RAM, graphics or maze data change. Only physical6F/checksum
lanes differ from the retained source-built pre-fix package. See
test_returning_eyes.py and ../../docs/CONTINUES.md for regression limits.

## Stock color PROM conversion

The current stock_color_proms build supersedes the earlier custom-palette
traces: both physical4A and7F remain identical to supplied originals.
At2160 change ADD A,4 to ADD A,1, selecting native ghost01/03/05/07 for
closed39/3A frames: white pen1 bars and native pen3 bodies. Preserve fresh
buffer-only writes, gates, hollow art, foot phases, cadence and native deaths.
227F and B3D6 select stock18 for baby Galaga in ActV/Act6; only orange accents
become pink, with exact geometry, animation and lifetime.817C selects native09
for the Galaxian risk corner; B438 also selects09 for the instruction-sheet
corner at473A. Remap7F pens1->2,2->3,3->3: native fruit red/yellow
stay exact; the six formerly white question pixels become yellow. Other three
question marks remain white. No runtime rule changes or new allocation.

## Free-play attract and direct starts

Native mode1 entry03FE draws CREDIT/FREE PLAY through2BA1, then0401 reads
credits4E6E. Native DIP task26D0 sets creditsFF and coins-per-credit4E6B=0
for Coinage00. Thus the original nonzero-credit branch0407 immediately
enters mode2;05F3 draws PUSH START/ADDITIONAL MS.PAC-MAN and061B waits.
The enabled0413 JP3E5C is the actual Ms.Pac-Man attract dispatch.

Variation0401 calls HIGH physical6J BACD. Paid mode returns the unchanged
credit count. Free play samples active-low5040 bits5/6 and returns zero
while neither Start is pressed, retaining the full native intro, instruction
gate and demo loop. A pressed Start tail-jumps HIGH BC70. It discards only
0401's return address, sets native credit-state4E03=1, hides old demo actors
through2675, and calls062C. Original0636/0642 selects two/one players (P2
has native priority),0649 recognizes free play,0664 advances to state2 and
requests the usual start music.0407 clears4E04/4E02, enters mode2 and returns
to the original IRQ caller. No waiting-credit page05F3 runs. Next-frame0674
performs the unchanged full new-game setup: clear screen, maze/dots, reset
both scores, lives, board1 and READY. High-score and continue paths are intact.

Only6E hook/checksum bytes and6J BACD-BAE1/BC70-BC7E change. These are remaining
padding in already reviewed HIGH-only areas, with a fresh read audit against
the retained source-built freeplay-baseline. Independent LOW U7 Easter-egg
and music bytes remain untouched. No new RAM, timers, sprites, PROMs, output
writes or interrupt masking. The extra idle free-play poll costs66 T-states
per attract IRQ; paid mode adds56. Both are well below one50688-cycle frame.

test_freeplay_allocation.py records cold-boot/attract/all54-start/all-scene,
fruit and service read evidence. test_freeplay_attract.py checks the real
Coinage DIP from cold boot: two complete idle loops including a coin input,
P1/P2 starts from introduction/help/demo, and paid coin/start controls. It
requires native READY/gameplay, correct player count/lives/board, zero scores,
unchanged high score/credits/assets and no credit page or invalid bank reads.
Separate continue and attract regressions cover the unchanged neighboring
flows. These scripted checks do not establish every gameplay or hardware path.

### Optional BitKit2 automatic free play

Only the companion mspacman-bitkit2.zip defines BITKIT_FREEPLAY.26D0 still
reads5080 intoA and26D3 copies the full hardware DIP byte intoB. At26D4,
XOR A/NOP replaces AND03 in the same two bytes. Both leave carry clear;
the forced zero takes the native26D9 creditFF path and26DE conversion sets
coins-per-credit4E6B=0. Later26EB/26F9/2707/270F still read originalB for
lives, bonus life, names and difficulty. No paid/free-play input test in the
attract/continue code changes. The option costs one extra T-state only when
the native DIP setup task runs; no added IRQ polling, RAM or address changes.

tools/bitkit_freeplay.py reassembles6H twice with the option, then requires
exactly four changed physical offsets6D4/6D5/FFE/FFF against the normal source
build. The last two are native even/odd startup checksum compensation; both
sums remain zero. Structural checks retain all seven chip sizes, entry points,
decoder patches and the checksum-failure branch. The ZIP retains all thirteen
root names, twelve unchanged members and original4A/7F/1M/3M. Standard source
builds omit the define and remain byte-identical to the physical v2.0.3 release.

The exact companion ZIP is loaded alone as mspacman in thirteen real-DIP MAME
cases: eight starts covering both players and all four coinage settings with
different lives/bonus-life/difficulty; both starts from help and demo; and two
idle attract loops. Every case verifies the loaded CPU, graphics and PROM bytes.
No Lua RAM writes make the ROM work. Normal paid/free-play starts are checked
separately. These tests do not establish BitKit2 hardware compatibility.

## Top-five initials and optional Dallas SRAM

The readable variation module is `asm/high-scores.asm`; `tools/high_scores.py`
checks its generated physical declarations and actual enabled-bank addresses.
The native main loop still reaches03C8/06BE normally. Only state6's word06CE
now selects HSS FINISH. Mode1/demo and nonfinal deaths with4E14 nonzero retain
0940. Final ordinary deaths still offer B957/state5 first. Acceptance retains
B992/B9B7's one-credit, same-player zero-score restart. Expiration092B selects
state6; only then does a qualifying run enter initials before0940 can swap
players or queue GAME OVER. Consequently P1 retirement, P2 continuing alone
on one credit, and the prohibition on new players joining remain native.

Act6's original04F2 cleanup retires the winner and sets state6 through0456.
Its new RET returns to the IRQ; qualification happens the following IRQ.
This avoids combining scene cleanup and initials setup in one video frame.
On save, the existing B418/38BC cleanup restores FINAL SCORE and the correct
player's header digits before0940. The winner never receives a continue or
advances to board55. The natural final score includes the existing timed
clearing award as well as the100000 victory award.

Working entries at4C44 are five seven-byte records: four-byte packed BCD
score, three font letters. Compare most-significant BCD byte first and insert
before the first strictly lower score. LDDR moves the remaining entries down;
the fifth is discarded. An equal fifth score does not qualify.4FD2 owns entry,
4FD3 counts remaining positions3/2/1,4FD4/5 temporarily holds the score pointer and then the
current letter pointer.4FD6/7 is the3600-tick entry timer,4FD8 previous joystick,
4FD9 hold-repeat counter,4FDC previous Start. Either Start edge advances the letter;
it never invokes credit arithmetic. Upright uses IN0; cocktail P2 uses IN1.
Up/down wraps blank/A-Z; positions two/three add back sentinel5B. CHECK_BACK
clears that sentinel to native space40 and returns Z, selecting the backward
path or normalizing timeout. Rendering substitutes a single5E85 arrow glyph for the active back selector. No back value is saved. The absolute timer never resets; the native-font row blinks the selected letter. Timer expiry
saves current letters. Setup clears/draws text first, with row drawing on the
next IRQ through the idle-joystick path. The native score header is refreshed
through2AE2's wrapper and2AA7 using the four-byte score extension.

The stage10 help gate0471 retains its original0479 controller.4F01=80 still
means the paced instruction sheet. Completion now publishes FE and displays
the high-score table for600 frames; FF then enters the original3EC9 demo.
Coins/free-play Start/service still run through their upstream native paths.
Entry and attract share the table renderer and existing glyphs/palettes.

The optional adapter adds SRAM outside the native RAM-test bank.2376 calls
HSS BOOT after native RAM diagnostics/clears; its displaced watchdog write is
retained. It reads4B25/26 `HQ`, checks the sum of4B00-4B22 against4B23, and
copies valid records into working RAM and native4E88. It never writes SRAM on
boot, including invalid data. Saves invalidate the signature, copy35 bytes,
write checksum, publish signature last.4B24 is unused/retained. Unmapped stock
hardware/MAME gets a session table because writes to that window are ignored.
See `docs/HIGH_SCORES.md` for adapter evidence and the interrupted-save limit.

The954-byte module reserves963 bytes, including the in-place16-byte continue reset, plus exact hooks/operands. It reuses obsolete Pac-Man
helpers, unused Japanese/alternate names, and independent HIGH6J duplicate
sound data. Live LOW U7 sound, HIGH clearing effects BB80-BB8F/BBA0-BBAF,
15B4-15E5 cabinet artwork, native diagnostics/traps/hidden-message data stay
exact. Only program6E/6F/6H/6J/U5/U7 change; U6 and all graphics/PROMs do not.
The source-built predecessor audit covers cold boot/attract, all54 starts and
six scenes,288 fruit tours, and service. The final report classifies startup
checksum/RAM-test reads and the retired039D guard separately; bounds and ROM
data PRNG reads are not claims of exhaustive execution or physical safety.


The score extension retains native item/clearing/win award values.2A78 calls
SCORE_CARRY with carry from the third-byte DAA. It propagates into the fourth
BCD byte, restores the displaced high-byte/life-threshold/shift inputs, and
returns to2A7B. Native extra-life once-only bits move to4FDA/DB;2B33's first
five enabled bytes also reside in U5's8113-17 overlay and must match.2A89
compares four bytes, preserving earlier high scores across million-point carries.
2AA7/2AAF/2ABE and new-game initialization draw eight-digit fields; B3DA copies
eight glyphs to427A for the centered finale.4E83/87 are now score bytes.

B980 checks cancellation only after the native matching Start edge. The shared
cabinet/player port selector picks IN0 or cocktail P2 IN1. Up active-low discards
only the new helper's return address and tail-jumps092B; no coinage/credit path
runs. Released Up returns through BA9E's displaced coinage load. B9C2's new tail
clears score byte4 as well as the original three, without clearing extra-life flags.

The table renderer uses native2ABE with BC0407 in scratch4C67-6E, then transposes
the eight zero-suppressed glyphs to fixed columns. This displays a single zero
for empty scores. Row14-cell block starts42CA/x56; title0305/x40 and prompt031E/x40
share x112 center. Each entry tick computes ceil(remaining/60) through existing
B8DC and draws the two white countdown digits at4207/41E7 (x104/112,y72), centered below the heading. Controls occupy two lines: UP/DOWN: CHANGE LETTER and1P/2P: ENTER LETTER. Expiry saves current letters
at exactly3600 video ticks. Attract clear/title returns before row drawing on
subsequent ticks, keeping the expanded renderer within one-frame IRQ bounds.

The extended allocation audit preserves all live native bonus/copyright/ghost
name records. Only orphan3D34-3B, redundant3D55-56, replaced starring3D95-A4
and retired0474-78 are added to the HSS pools.2C62 draw/erase paths finish
before the orphan tails; pointer33 now selects B630. Attract sets INITIAL low
to0, outside every working-record initial pointer, so it never blinks a stale
selection. The native font and palettes stay exact; the later single-arrow
exception changes only5E glyph85, leaving5F and original4A/7F unchanged.


The current continue UI uses UP AND matching1P/2P START above NO on the left,
and ADD COIN at zero credits or a blinking matching1P/2P START above YES on
the right. Native PLAYER ONE/TWO, GAME OVER and the ten-second countdown remain.
The duplicate CONTINUE? line and PRESS wording were omitted under the user's
choice to keep the attract challenge and simplify prompts. These labels use
text digits31/32 to align with P; graphics and both color PROMs are unchanged.
The title now has one exclamation mark and the help sheet has none.

The shared high-scores.asm module owns these caption routines and the common
two-digit BCD tail, with fixed screen entry BA4F and count entry BA6A. Tick edge
compaction retires four instructions before the clock tail, moving acceptance
B996 to B992 and the matching-Start cancellation call B984 to B980. The coin
hook BA80 preserves HL around a word-store of10/60; its displaced coinage return
moves BA9E to BA9C. No new input/state/RAM semantics are introduced.

Allocation-v9 extends the source-built predecessor audit to orphan LOW
PUCKMAN39A3-39AF and OTTOMEN3E4F-3E5B. Neither record is targeted by the active
native text pointers, and there were no recorded reads across boot/attract,
all54 boards/all scenes,288 full fruit lifecycles and service. Diagnostic
instructions3E5C onward, live music/clearing cues, Blinky/Pinky/copyright/bonus
records and the independent HIGH helper tables remain intact. Module setup,
row rendering and decline/accept paths retain their separate bounded IRQs.


Initials Up/Down hold repeat uses4FD8 for the current direction and adjacent
4FD9 for its countdown. A direction change edits immediately and sets24; an
unchanged direction decrements the counter, reloads6 and edits when it reaches
zero. Idle input may wrap the counter, but its zero direction routes only to
DRAW. A later press always resets the delay before editing. Matching Start
still uses fresh edges; its prior-byte storage moves to4FDC and COPY captures
it on entry. The existing3600-tick absolute deadline remains authoritative.
The v9 predecessor write audit includes4FDC and observes only startup RAM-test
and clear writes at3050/30CB. Extra-life flags4FDA/DB and all SRAM bytes retain
their roles. Real held-input tests cover both players, cocktail selection,
reversal, release, blank/back/alphabet wrapping, Start holds and timeout.


Initials coin display and either-button confirmation
---------------------------------------------------

The main IRQ dispatches UI at0192 before its sole0267/02AD coin processing
calls at01A4/01A7. Credits4E6E were incrementing during initials, but4033/4034
were stale. TIMER_DRAW now finishes through CREDIT_DRAW: CALL2BA1 refreshes
the native counter/free-play label without converting or spending credits.
The previous BACK_DRAW/caption implementation is retired. LETTER_VALUE
substitutes5E glyph85 for5B; zero records still show hyphen3B. The single
16-byte arrow uses native font pen3 and the existing row palette. Only4A/7F
are immutable under the user's clarified hardware instruction.

INPUT_SELECT masks fresh edges with60, so either start confirms exactly once.
It no longer selects a Start based on current player; JOY_ADDRESS still
selects upright/cocktail joystick correctly. Continue code is unchanged.
The full controls remain, with a centered5BESTPLAYERS heading. The954-byte module remains in
its963-byte allocation; only5E85 changes in graphics, with4A/7F untouched.


Initials order places5B immediately after blank40, before A41. PICK_LETTER
shares CHECK_BACK before selecting the first/later lower boundary40/41 with
CP3 carry and RL B. From5B, (joystick&1)+40 selects blank or A. Up from40
on later initials selects5B; Down from41 adds1B to select5B, and Down from
blank adds1B to wrap3F to Z5A. First-initial A-to-blank remains direct.
COPY shares ATTRACT_SHOW's clear/title, and the seven-byte TIMER_DIVIDE
helper occupies an existing small island. The954-byte module keeps the same
963-byte reservation; the shorter heading remains centered.

## Preserve a completed run when continuing

B992 still spends only the native continue credit and calls B9B7 before
restoring configured lives/state9. B9B7 retires the offer, calls CONTINUE_SAVE,
then selects only the accepting score via2B0B and clears its four BCD bytes.
The shared FIND_SETUP/INSERT/COPY returns carry for no qualifier; otherwise
HL points to the three initials and B=3. COPY calls native2B0B (AND A clears
carry for either player), and LDIR/loads preserve that success flag. Normal
final entry initializes AAA and opens the UI; accepted continues fill three
spaces40/40/40 and fall through PERSIST without changing entry state.

PERSIST invalidates the HQ signature, writes35 payload bytes and checksum,
then publishes HQ last. It returns to the reset hook for accepted continues,
or SAVE's existing cleanup/native0940 for final initials. The accepted hook
then tail-jumps2AEC to redraw existing headers, skipping2AE5's two-player RAM
clear. The native high score and opponent remain unchanged. Later lower runs
can add their own named entries but cannot overwrite an earlier higher blank
entry. Ranking/ties and qualification thresholds are identical on both paths.
The timer countdown and continue caption tails are shared to fit954 bytes
inside the existing963-byte allocation; no new RAM or graphics/PROM changes.
