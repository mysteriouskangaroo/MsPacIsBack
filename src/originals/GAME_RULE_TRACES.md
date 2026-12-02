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

## Intermission script trace

Completed boards 2 and 5 call Acts I and II; boards 9, 13 and 17 call Act III.
The overall board at 4E13 is zero-based and advances after the scene. U5
patches route 2108 to 3435, 21A1 to 344F and 229A to 3469. Thus legacy Pac-Man
cutscene-II tables/body 21A8-2296 are unreachable in Ms. Pac-Man, while shared
completion helper 2195 remains live. The unconditional229A ->3469 overlay
also bypasses legacy Pac-Man ActIII table/body22A7-230A; startup230B is the
next live boundary. These are separate from six-channel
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

## Moving bonus selection and awards

The canonical Ghidra trace is reproduced by AnnotateMsPacManBonus.java.
Game loop0909 ->0EAD ->86EE handles moving bonuses. Release flags4E0C/4E0D
allow the two thresholds40/B0 dots. Selector875F takes overall4E13<7 as the
fruit index; later it computes (R&31)%7 using the Z80 refresh register. Each
release selects separately. Triples879D store sprite, palette and score index
into4C0C,4C0D,4DD4. Fruit paths87CD/87F8 are independent of type.

Collision19AD ->8818 tests logical player/fruit coordinates within three pixels.
Contact sets palette01, sprite score-index+2, enqueues original task19 at19B2,
clears active fruit1000 and schedules original points-clear task05 at19C4.
Task2A5A indexes packed-BCD awards2B17, adds with DAA to the current player's
score, then handles display, extra life and high score. Unused eighth index0D
at2B31/32 is00/50 (5000). Its popup0F is also the ActIII baby, while its
moving sprite07 is the sack: neither can be overwritten for a new fruit.

HUD2BEA ->8793 caps the one-based count at seven. The eight-pair table3B08
includes an unused eighth icon; the screen has seven slots. New types need
explicit seven-slot handling. U5 padding8030-8047,8060-807F,80B0-80BF is
outside all daughterboard patch windows, with live boundaries8048,8058,8082,
80A8,80C0 preserved. Physical graphics38 duplicates34;3E duplicates36. The
live normal Ms. Pac-Man selectors use34-37, and all stock intermission frame
lists avoid38/3E; blank1F and native baby0F are actively used by scenes.

## Live energizer state for later bonus rules

Canonical9504 selects the maze-specific four-word address list through951C/
94BD and copies live video tiles into current-player4E34..37. These saved bytes
normally refresh at dot-save/life/player handoff, so they can be stale during
play. Glyph14 means a remaining energizer; eaten cells are40. Flash9530 writes
color RAM, not these tile values. The corresponding four remaining tiles must
be sampled before choosing an energizer-dependent bonus. See the reproducible
Ghidra annotation at9504 and canonical U6 source comments. VariationBE68 maps
these logical reads to the rotated playfield; no additional counter is needed.

## Blank maze filler is live artwork

2419/241F decodes the wall stream, writes each tile at242D and its XOR01
mirror at2442. GlyphFD is invisible in5E, but is emitted43/31/23/35 times
in layouts1/2/3/4. A blank bitmap is therefore not evidence of an unused slot.
Keep wall/filler glyph identity and artwork; HUD allocations require checking
actual maze output, including blank tiles. See canonical Ghidra2419 and6H
comments. No stock maze or collision behavior changes are needed for the fix.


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
the unchanged SOURCE-BUILT speedup canonical package (the same stock enabled lifecycle code), with real main-loop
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
