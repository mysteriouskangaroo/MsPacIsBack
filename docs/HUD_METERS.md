# Current layout

The one-fruit/stage layout and wider meters supersede the historical dimensions
below. See [STAGE_HUD.md](STAGE_HUD.md) for the current source flow, layout,
21/24-pixel tracks and verification.

# Board-stat meters

Current board-table progression: speed fills5/8/11/13 of13 pixels for boosts
33/50/60/70%, selected by BE24 on boards1-5/6-18/19-36/37-54. These display
tiers use user-approved approximate cached constants, with70% equal100%
of the meter. Movement uses the exact cadence fractions described in
`GHOST_SPEED_VALIDATION.md`. Energy reads full4DBD:6/5/4/3/2 seconds display
16/13/10/8/5 of16 pixels, and native no-blue sentinel1 displays empty from
board19.0779 calls BDF0 to set the board duration before the existing HUD hook.
Energy is proportional to6 seconds (720 units), so the division by45 computes
floor(duration/720*16). Whole-pixel rounding explains the visible percentages.
The60% speed tier uses3 pixels of its five-column last cell. B641 detects2C
and preserves this partial cap; centered2C/AD trims its track to five columns,
while uncentered instruction77 keeps its original eight-column artwork.
These values supersede the earlier three-tier progression in the historical
implementation notes below. Pixel layout, art and cutscene ownership stay fixed.

The current gameplay meters are vertically centered in the16px bottom HUD.
Their original8px artwork now occupiesy276–283, leaving4px above and below.
Horizontal positions,13/16px tracks, fill values, colors, six-pixel gap,
life icons and fruit history remain unchanged. Both tile rows400D–4012 and
402D–4032 are used;402C/4033 remain padding during play. Older single-row
implementation notes below describe preceding revisions.

At final game over, native0940 confirms no player has remaining lives and
0952 calls0500. The helper clears exactly12 video cells and their12 color
cells, then tail-jumps unchanged2BA1 to draw CREDIT or FREE PLAY. It leaves
life/fruit/credit cells alone. This happens once before credits appear;
the ordinary per-frame attract writer and22FD's early mode return stay
unchanged. The next game's initial history task restores both meter rows
from its first READY frame.

21F7 now jumps to high-mirrorB650. A bounded seven-entry table maps each
original meter glyph to upper/lower halves with the same palette and native
horizontal advance. AF/BC/DE are preserved.211A jumpsB641 to replace both
halves of the speed end cap before continuing to energy. Helpers/map remain
belowB6A5 in the previously audited6J allocation; the native text-pointer,
service and sound data remain intact. No new RAM, interrupt hooks, hardware
writes or per-frame meter updates are introduced.

Fourteen instruction-independent glyphs28–2E,8C–8E,AC–AF hold the split
halves. They were legacy Pac-Man logo/point/key art, with zero writes in the
recorded10000 attract frames plus93 board starts/all intermissions. Their
original bytes are guarded before merging224 source-built bytes from
`graphics/hud-centered.asm` into full5E. Original meter glyphs15/1F/24/2F/
77/8F/11 remain unchanged so the instruction sheet retains its approved art.
Wall/fillerC0–FF, native life/fruit art, sprites and PROMs remain exact.

Focused checks compare every translated RGB pixel, require equal4px vertical
padding and the existing horizontal spacing, and check both halves/colors
across540 scenarios. Real coin/start checks cover one/two-player initial
READY. Final-life seeds then exercise native game-over/credit return and a
real restart for one/two players, remaining0/2 credits and free play; each
ending requires exactly24 cleanup writes and centered meters on restart
READY.93 board starts reject split glyphs outside their two-row rectangle.
Intermission tests require both rows hidden and restored at all five handoffs.

This follow-up changes physical6E,6H,6J and5E. Capacities, startup integrity
checks and daughterboard scrambling remain verified; board/chip configuration,
physical timing and interactive gameplay are still outside emulator evidence.

Two compact24x8 meters sit SIDE BY SIDE between the lives and five fruit
history icons in the fixed bottom HUD. A red ghost has three-pixel white speed
trails that curl upward at their left tips; a plain white energizer replaces the crowded clock artwork.
Speed has a13-pixel bar; energizer retains16 pixels. Speed fills red, duration
cyan, and empty
track has white rails with black fill. A slightly narrower energizer reserves
three blank columns at x112..114. The speed end cap leaves x109..111 blank,
giving the two meters a SIX-pixel horizontal gap.
Both stay upright on rotated mazes.

The speed meter shows the board's NORMAL roaming-ghost tier, excluding
Blinky’s low-dot boosts, blue ghosts, eyes and house movement. Its four cached
steps approximate the board tier, with maximum+70% full on the13px track.
The user approved this simpler display, retaining the existing art:

| Boards | Boost | Filled pixels of13 | Approximate fill |
|---|---|---|---|
| 1-5 | +33% | 5 | 38.46% |
| 6-18 | +50% | 8 | 61.54% |
| 19-36 | +60% | 11 | 84.62% |
| 37-54 | +70% | 13 | 100% |

Energizer duration reads loaded full4DBD, not a countdown. Native070E indexes
record0796, selecting a word at0861 and storing it at0779. Board1's720 units
are the reference, conventionally six seconds at two active timer updates per
frame. Divide duration by45 and clamp to16. Native durations6/5/4/3/2/1/0
seconds display16/13/10/8/5/2/0 pixels. Native no-blue value1 is empty.

No extra RAM, gameplay writes or per-frame work is introduced. Difficulty
setup0792 calls22FD, retaining the original history/mode gate. Mode>=2
then enters2C2E: intermission states1F..23 clear fruit and meters; other states
draw the meters normally. State24 restores the HUD on the next board. IX/IY survive; native history already clobbers AF/BC/DE/HL,
and task return238D ignores those values.

### Opening READY and the stale credit zero

The original credit writer2BC9 leaves its units digit at4033. Initial new-game
setup0674 formerly queued maze-only clear (task00 parameter1), leaving that
fixed-HUD digit intact. Native difficulty070E runs AFTER the opening READY
pause, so hooking only0792 cannot show stats at first READY.

The initial clear now uses parameter0 at0676, taking23F3's full video clear.
Native score18/history1B/lives1A tasks redraw their own regions. Task1B vector
23DE now targets22FD too. That call occurs in mode2 before0879/070E initializes
difficulty, so it draws board1's speed5/13 and full energy16/16 without reading
stale4DBD or modifying gameplay state. Mode3 uses actual loaded4DBD thereafter.
Real coin/start tests cover every frame from the first READY through active
play for both one- and two-player starts, including the blank lower meter row.

## Space and code ownership

All five spare-life slots keep their original16x16 artwork and life counts.
Their quartet origin/color rectangle move from401A/4412 to401C/4414, shifting
them sixteen pixels left. The user approved reducing history to the latest
FIVE stages; its origin4004 moves right16px to4002. The meter group moves
8px right and is centered in the64px between five life slots and five fruit
slots, with8px of blank padding on each side. The position stays fixed when
fewer lives or fruits are visible. There is no overlap even at five lives:

| Region | Upright pixels | Video addresses |
|---|---|---|
| Five spare lives | x0..79,y272..287 | 4014..401D,4034..403D |
| Left padding | x80..87,y272..287 | 4013,4033 |
| Ghost speed | x88..108,y272..279 | 4010..4012; last3px blank |
| Six-pixel gap | x109..114,y272..279 | padding inside11/24 |
| Energizer duration | x112..135,y272..279 | 400D..400F |
| Right padding | x136..143,y272..287 | 400C,402C |
| Five fruit icons | x144..223,y272..287 | 4002..400B,4022..402B |

Colors use the same offsets plus0400. The maze's bottom outline at y271 and
the score remain unchanged. U5 history selector8033 draws at most5, using
oldest overall stage n-4, and periodic pairs8070..77 still cycle correctly.
B=5/C=5 preserve all native bounded drawing and blank clears. Extra-life and
player-switch paths use the same shifted life writer; no life-rule changes.

Space is tight, so helpers use only padding inside already audited inactive
Pac-Man bodies and the existing unpatched6J mirror:

| Address | Purpose |
|---|---|
| 0676 / 23DE | Whole initial screen clear / initial history-task hook |
| 0792 | Difficulty-complete hook to22FD |
| 22FD..230A | Original history/mode gate, then JP2C2E; startup230B retained |
| 2C2E..2C43 | Intermission-state gate, original history and mode>=2 stats |
| 166D..1686 | Select tier fill3/8/13; energy target at1680 |
| 2110..211F | Ghost meter parameters |
| 2128..212F | Eight-entry glyph lookup |
| 216B..2194 | Shared bounded two-cell bar renderer |
| 21CA..21CF | Energizer icon/palette parameters |
| 21F7..21FE | Draw one video/color cell |
| 228A..2296 | Energizer meter setup |
| BFE9..BFF9 | Count45-unit chunks of full duration |

Enabled2108->3435 bypasses the first legacy cutscene body; the earlier
reversal helper2130..216A is retained. The216B meter body returns separately
and never falls into2195. Preserve the2120..2127 decoder trap, shared2195
finish,1687 player data,2297 overlay entry and startup230B. The duration helper
executes through HIGH BFE9..BFF9 (source6J3FE9..3FF9), avoiding the LOW
3FF0..3FF7 decoder trap. Tests tap all seven decoder-trap ranges.
The setup loops are bounded by native durations up to960 units (at most21
subtractions) and two bar cells per meter. There is no I/O or interrupt change.
Physical wait states and frame timing remain unverified.

## Graphics evidence

Assemble112 bytes from graphics/hud-meters.asm even in ROM-free CI, then emit a
full4096-byte physical5E after local merging. Existing palettes01(red),
05(cyan) and19(white/black) need no PROM changes. MAME's first bitplane is the
HIGH pen bit; source rows and test fixture document every pixel.

Slots1F/24/2F/77/8F were blank.15 was a pixel-identical alias of native
energizer14; native energizer writers/saves use14 and flashing changes colors,
not glyphs. A source trace found no immediate tile15 selector. An extended
10000-frame attract audit plus93 real board starts/all five intermissions
observed zero writes of the initial six allocated codes. B3 was considered and REJECTED:
its blank attract-corner write at966F is live. B3, live14, blank6E/6F, every
C0-FF maze/filler glyph, all sprites and all PROMs remain intact. Build guards
reject nonblank allocations and require15 still equal native14 before patching.

## Verification and physical outputs

Run tools/test_hud_meters.py and --installed against the exact complete built
and installed archives plus nine recorded overrides (including the later attract-title U7).540 cases cover all256
boards/both players,0-5 lives, actual difficulty loading, tiny/zero/over-max
durations, attract/service gates and initial mode2 handling, gameplay RAM/index registers/stack and decoder
traps.24 screenshots compare every meter pixel against source artwork and
actual native RGB colors.11 title/character-introduction rasters match the
previous SOURCE-BUILT variation except for the exact later replacement
attract-title pixels.10000 attract frames must never write
a newly allocated glyph; subsequent demo actor trajectories can differ with
the original refresh-register-based randomness.

Real one/two-player coin/start checks additionally require both meters on the
first READY frame and every frame until play, with no stale4033 credit digit.
The93 real board-start-color tests additionally require both icons at every
start and reject these glyphs outside the meter rectangle. Existing bonus
checks now validate all256 FIVE-icon history windows and exact native fruit
colors/artwork; border tests cover all four mazes/both orientations/five
palettes without changing a maze pixel. Intermission, rotation, native death,
reversal/warning and ghost-speed regressions remain required. Native death
raster comparisons exclude the intentionally changed bottom16px HUD, while
all220 death state/bitmap frames and224x272 playfield rasters remain exact.

This feature changes full physical CPU6E/6F/6H/6J, scrambled U5, and graphics5E.
U6/U7, graphics5F and every PROM stay identical to the previous build. Other
previously modified chips are still required for the complete variation.
Intermediate96-byte strips and flat decoded CPU views are NOT programmer
images. Reports live in build/hud-meters[-installed]-report.json and
build/hud-meters-final-verification.json. These are seeded MAME/source-build
checks; interactive play, board revision, chip types/pinouts, programmer
settings and real hardware timing remain unverified before installation.

### Curled trails and six-pixel separation

The user approved shortening the progress bar. Speed now uses13px instead of
16px, preserving its quarter/~63%/full target fills as3/8/13 pixels after
rounding. Energizer remains16px, including its full720-unit reference and
native duration lengths. All life/fruit slots keep their exact artwork,
colors, addresses and counts.

After the shared renderer returns HL400F, new211A INC L / LD(HL),11 writes
only final speed glyph4010. Its palette was already selected from remaining
speed fill: empty for boards1-13, red when full from board14. New glyph11 has
five columns of rails/fill and three black trailing columns. Combined with
energizer24's three black leading columns, x109..114 is a SIX-pixel gap.
This fills existing2110..211F padding exactly and never enters2120's decoder
trap. No additional RAM, per-frame code or hardware I/O is introduced.

11 is a pixel-identical duplicate of live dot10 in the supplied graphics.
Native2463 writes10, not11. Before allocation, the previous SOURCE-BUILT
variation ran10000 attract frames and93 real board transitions, including
all five intermissions, with zero video writes of11. Evidence is retained in
build/hud-endcap-allocation-audit.json and its audit.lua. The local merge now
requires11==10 as well as15==14 and five blank glyphs. CI assembles112 bytes
from source without reading ROM inputs. All native10/14 pixels remain exact.

Ghost1F's two white trails bend upward at their left tips.77 now fills three
columns for the quarter-speed stage; energy uses only2/5/full8 partials and
is unaffected. Seven total glyphs15/1F/24/2F/77/8F/11 are owned exclusively
by the fixed HUD. Real93-board tests and10000 attract frames guard ownership.
The focused raster test independently requires all six gap columns black
on every sampled board, alongside exact emitted art and both real opening
READY paths. Only physical6F,6H and5E change relative to the previous HUD.

## Hide fruit and meters during intermissions

Native0A0E queues task00 maze clear, task06 full color clear240D, RAM/sprite
setup and original difficulty070E with parameter13, then advances to waiting
state1F. State20 runs Acts I-V,21-23 cover completion/pause/board advance, and
24 loads the next board. Previously0792 redrew fruit and both meters after
the full color clear, leaving them visible during the scenes.

22FD retains the original CALL2BEA / mode compare / RET C instruction path,
keeping attract/service timing unchanged. For mode>=2 it jumps to an18-byte
gate at2C2E. Unsigned(4E04-1F)<5 selects C9/HL4002 and tail-jumps native2C19,
clearing nine2x2 quartets:4002..4013 and4022..4033 plus matching color cells.
This removes all fruit/meters and leaves life slots4014..401D/4034..403D alone.
Other states jump to the normal meter renderer166D. State24 must pass even
while4F00 contains a stale scene flag, restoring before play.

The native clear is bounded to36 video and36 color cells, once at setup;
there is no new RAM, per-frame work or hardware I/O. All original difficulty/
RAM initialization, scripts, sound commands and timings remain. An initial
attempt to test state before the attract return changed two introduction
rasters, so the final path preserves the original attract instructions exactly.

2C2E..2C43 formerly selected the native last-seven fruit window. Enabled
2BF4 jumps8793, which jumps8033; our last-five selector always enters2BFD
through HISTORY_POINTER and never uses that old tail. Native2C19 clear loop
always jumps back to2C19, not into2C2E. Scoring entry2C44 and all decoder traps
remain intact. Canonical source stays native; only physical6H changes for
this feature, with regenerated startup compensation. Graphics/PROMs stay exact.

Both players at every state1E..24 are covered in540 isolated HUD cases.
Intermission tests cover all five real scenes,3293 active/closing frames with
all36 HUD color cells black,29 black bottom-HUD raster samples and five normal
next-board restores.3140 script/position/music-command frames retain native
timing, including Missy/Surprise artwork and baby suppression. These seeded
MAME checks do not validate complete gameplay, audio playback or real hardware.

## Five-fruit centered layout

The latest user layout keeps only five stage icons. U5 selector8033 uses a
five-stage prefix,81B0 starts at n-4 with B5, and2BFD initializes C5. Origin
4002 and the periodic risk table stay unchanged, including board256. The
new fruit area is x144..223. Native five-life artwork stays at x0..79.

Only the two icon origins move one character right:2110 loads HL4012 and
1680 loads HL400F. The48px group is now x88..135, centered inside x80..143
with8px margins. The13px speed track,16px energy track and6px internal gap
remain unchanged. Cutscene clear C9/4002 still covers history, meters and both
padding columns without touching life slots. No new graphics, RAM or helpers.

Relative to the saved SOURCE-BUILT five-fruit-hud-baseline, only full physical
6F,6H and scrambled U5 change, including regenerated startup compensation.
All graphics/PROMs and the replacement attract-title U7 remain identical.
The focused test checks equal black margins in24 complete HUD rasters, all256
five-stage history windows and both real initial READY paths. The aggregate
report is build/five-fruit-hud-final-verification.json. Interactive gameplay
and physical board/chip/programmer/timing review remain unverified.

December3 update: movement targets now+60% on19-36 and+70% on37-54.
BE24 uses literal5/8/11/13 constants. Existing meter art, spacing, initial
READY behavior and cap helper remain exact. No extra art, ROM space, RAM or
frame calculation is needed. Only physical6J changes for this follow-up.
