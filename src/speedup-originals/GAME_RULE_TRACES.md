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

## Original speedup-chip reference

`mspacmnf` replaces only `pacman.6f` with `pacfast.6f`. The one-time import
of the supplied fast chip differs from the reconstructed stock source at
`180B` (`BE -> 01`) and the odd checksum slot `1FFD` (`00 -> BD`). The former
consumes the following `CA 11` as `LD BC,11CA`; `18 35` at `180E` branches
directly to `1845`, bypassing the player's delay/pattern gate. Ghost gates
are unchanged. Normal builds use this assembly and do not read the supplied
CPU file. Both original startup byte-lane sums remain zero.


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

Instruction-level annotations are reproducible through
`tools/ghidra_scripts/AnnotateMsPacManMazeCycle.java`. Canonical bytes are
unchanged. The named variation documents its alternate cycle separately.

## Intermission script trace

Completed boards 2 and 5 call Acts I and II; boards 9, 13 and 17 call Act III.
The overall board at 4E13 is zero-based and advances after the scene. U5
patches route 2108 to 3435, 21A1 to 344F and 229A to 3469. Thus legacy Pac-Man
cutscene-II tables/body 21A8-2296 are unreachable in Ms. Pac-Man, while shared
completion helper 2195 remains live. These are separate from six-channel
scripts at 81F0+ and the interpreter349C. Live mode/state are4E00=3,4E04=20
hex,4F00=1; inherited state-16 comments are not the active patched dispatcher.

Act III uses pointer set8208:8451(stork head),846D(wing),84CF(parent),
84FD(parent),8489(sack/baby),857C(sign). Script84C2 selects869A=[0F,FF]
for Junior, then stationary color 16 and a32-frame pause. At reveal logical
position is4D08=BE,4D09=8C; upright sprite origin(91,199) and seven-pixel
baby occupies x96..102,y207..213. Animation colors/frames 4F50..4F5B copy to
sprite shadows4C02..4C0D through9797. All six animation channels have assigned scripts.
The original graphics have blank character glyphs 16-1F, which can host static
variation-only art without replacing gameplay sprites. Detailed instruction
comments are reproduced by AnnotateMsPacManIntermissions.java in Ghidra.


## Native maze palette selection

Task01 at24D7 saves its parameter in E, then the enabled U5 overlay enters9580.
Parameter2 keeps the white end-board flash, while4E02 gates logo/attract colors.
Ordinary selection at9590 reads current-player overall4E13. Table95AE contains
1D twice,16 three times,14/07/18/1D four times each: boards1-21. Native board22
onward repeats14,07,18,1D in four-board bands and never revisits16 (the original
light-blue walls/yellow dots on boards3-5). Signed JP P at9595/95A7 can produce
out-of-range indices for high byte-valued boards. Selection rejoins24E1's
color fill and white score HUD; original E then controls tunnel markers at95C3
and the house-door color. Palette progression uses overall level independently
of the geometric maze selector. The five-scheme alteration belongs only in the
named variation; this canonical program remains unchanged.


## Timed reversals and sprite override ownership

Active level08FA calls0E36 once per frame.4DA6 pauses the schedule while an
energizer is active. Index4DC1 chooses one of seven16-bit absolute thresholds
at4D86 (difficulty loader070E/0814);4DC2 increments and equality queues all
four4DB1..4 reversal flags. Enabled U5 overlay8168 changes0E5C from Pac-Man's
SRL A to XOR A/NOP, making the stored index1 after a match. Predict from the
enabled RAM state rather than assuming all seven Pac-Man scatter/chase phases.
The original schedule and tile-center consumers remain the gameplay authority.

Renderer15B4 calls legacy Pac-Man sprite overrides15E6,162D,1652. Their
4E06/07/08 gates stay zero in Ms.Pac-Man's scripted scenes; a pre-change audit
through attract and93 real board starts (all five intermissions included)
observed no nonzero writes after startup RAM testing. Each routine's only
direct caller is its corresponding15B4/15B7/15BA call. The region includes
bank-disable fetch traps1600-1607; code reuse must jump over those bytes and
preserve live overlay1688-168F and the168C player sprite entry. Cabinet-only
artwork flipping starts15BD after these overrides.


Native death dispatch uses frames34 through3F, including live aliases38/39/3A/
3E despite their absence from ordinary mouth and intermission selectors. Each
state calls12D6 with its image and absolute timer threshold;12E5 publishes the
image and advances4DC5, then increments4DA5 at the threshold. The final1353
state ends at4DC5=440, decrements a life and advances the main state. Reusing a
duplicate graphic requires remapping the corresponding death selector to its
pixel-identical original.134C is masked by U5 overlay804C and must be handled
in both physical banks. Canonical source/behavior remains unchanged.


Difficulty task070E indexes0796 and selects a42-byte group from330F. Its0814
copy expands the four movement-pattern groups into4D46..85 and then loads all
seven thresholds at4D86..93 via0837's final14-byte LDIR. Task11 at26A2 clears
4D00..FF during life initialization, including phase4DC1 and counter4DC2.
The ordinary board/life setup reloads difficulty before active play. Native
board14+ uses thresholds300/1500 (five seconds, then another20), but Ms.Pac-Man
sets phase1 after either request, rather than advancing through the later
unused Pac-Man thresholds. A variation can choose only the second loaded RAM
threshold without changing the scheduler or the initial random/chase AI phase.
Keep this canonical assembly and native tables unchanged.


## Difficulty and fixed-bottom HUD ownership

070E selects difficulty record0796+6*index. Byte4 selects word0861+2*n;
0779 stores the full frightened duration4DBD. Normal board1 is720 units,
conventionally6sec at two active timer updates per game frame. Late no-blue
boards store1, not literal0.0792 calls native history2BEA after all fields
load. Foreground23A3 pushes238D before RST20 task dispatch;238D loads the next
task without consuming final AF/BC/DE/HL. IX/IY survive the history writer.

Native life writer2B4A uses quartet origin401A and up to five original16x16
icons.2B6A colors two10-cell rows from4412 and reuses the writer;2B41 handles
extra-life counts4E14/4E15 before entering it. Native seven-fruit writer2BFD
usesC7 and starts4004, then advancesHL by2; its quartet order is top-right,
top-left,bottom-right,bottom-left. Native video layout maps lives to x16..95
and seven fruit icons to x96..207 at y272..287. Geometry and colors must move
together in a variation. Instruction evidence is reproduced by the existing
AnnotateMsPacManGhostMovement.java script; canonical assembly stays native.

Native new-game display setup0674 queues task00 parameter1, taking2400's
maze-only clear; it preserves fixed-bottom credit units4033 from2BC9. The
same setup queues walls/pellets/PLAYER1/READY, score task18, history1B and
lives1A, setting4E13=0 before foreground tasks execute. Task1B vector23DE
normally targets2BEA. The opening pause remains mode2;0879/070E initializes
real difficulty afterward in mode3. Therefore a stat drawn only from070E
cannot appear on first READY, and reading4DBD in initial mode2 can use stale
attract data. A variation can use full clear task00 parameter0 (23F3) plus
the initial history task to remove the digit and draw board1 defaults, while
native score/history/lives redraw themselves. Canonical assembly remains
unchanged; comments are reproducible through the Ghidra annotation script.

Native0A0E end-board setup queues maze clear00/01 and full color clear06/00
(240D), then RAM/sprite reset and difficulty10/13, before advancing to wait1F.
070E's final0792 CALL2BEA restores native history colors after that clear.
20 runs the real intermission,21..23 closes/advances, and24 initializes the
next board. Native history tail2C2E..2C43 selects the old last-seven window;
2BF4's enabled U5 overlay instead JP8793 for Ms.Pac-Man history selection.
2C19's unused-slot clear loop cannot fall through into2C2E (it RET M or JR2C19).
2C44 is a separate scoring helper. Preserve canonical source and its native
behavior; a variation may use its replaced selector tail for a setup-only
HUD gate. Never skip native difficulty initialization just to hide the HUD.


## Native second-fruit disappearance

Collection8818 enters19B2 to queue award19, then19B8 CALL1000 clears4DD4
through the enabled U5 RET at1004. Coordinates4DD2/3 remain for the points
sprite.19C4 RST30 queues timer54/task05/parameter00 in one of16 timer triples
4C90..4CBF. IRQ0221 eventually dispatches05 through pointer0251->100B->3678.
3678 unconditionally stores0000 to4DD2/3 after roughly120 video frames.

If the player is close to the second thresholdB0 when collecting fruit1,
8747 can spawn fruit2 before the old timer expires.878E overwrites the same
position word, but the old05 remains. Its expiry zeros fruit2's position while
leaving4DD4 nonzero;86FA stops moving it. If fruit2 was already collected,
the old timer instead shortens its new score popup. This is reproducible in
the unchanged SOURCE-BUILT speedup canonical package, with real main-loop
spawns/collisions and IRQ timer dispatch; it is independent of later fruit art.
Detailed labels/comments are reproduced by AnnotateMsPacManBonus.java.

Canonical behavior stays unchanged. A variation should retire obsolete05
timers at the next release, before878E publishes new coordinates. Preserve
RST30/task19 awards, native timer54 duration, route randomness and8810 exit.
Physical6J3CDE AND3CDF are live empty-sound stream terminators referenced
by3BD0/3BD2; do not allocate either zero. Only trailing3CE0..3CFF is unreferenced
padding; execute such a helper through highBCE0, since enabled low3CE0 is U7.

Fruit release and collection are IRQ work:008D/0095 disable interrupts;
018F calls timer dispatcher0221 before0192 mode/game dispatch. Active play
reaches0909 CALL0EAD, enabled JP86EE.19B8/19C4 pickup and8784 release are
serialized in that IRQ until native EI01D9. A repair needs no extra interrupt
masking; its bounded once-per-release work adds to IRQ duration.
