# Timed reversal eye warning

Normal roaming ghosts blink during the last96 scheduler ticks (about1.6
seconds) before a timed reversal. Each eye closes to a3x2-pixel bar, giving
both eyes twelve colored pixels in total:

| Ghost | Body during pulse | Closed-eye line color |
| --- | --- | --- |
| Red | Deep red `(184,0,0)` | Cyan `(0,255,255)` |
| Pink | Deep pink `(184,71,174)` | Red `(255,0,0)` |
| Cyan | Teal `(71,184,174)` | Blue `(33,33,255)` |
| Orange | Amber `(222,151,81)` | Violet `(71,0,255)` |

Four pulses run in the time of three normal cycles: the first two use16
closed/deeper-color ticks and16 open/normal-color ticks; the final two use8
closed and8 open ticks, exactly twice the speed. Closed spans are96..81,
64..49,32..25 and16..9 ticks remaining. The final8 ticks show normal eyes
before reversal. Total warning duration is96 game ticks (1.6 seconds),
including the minimum five-second reversal interval.
Normal open frames retain the original body colors, white eye outlines and
blue pupils. Both native foot phases and silhouettes stay intact. Blinking
stops when the reversal is requested.

During each pulse the body interior is removed, leaving a colored outline,
the bright eye bars and all three native foot rows. Closed frames have64/66
body-color pixels instead of146/148, removing82 interior pixels in either
foot phase. This makes a much stronger dark flash than changing the filled
body color alone, while retaining each ghost's outline and moving feet.

The mixed-speed warning changes only CPU6F1633..1641 and generated startup
checksum compensation. DEC L / LD A,5F / SUB L computes elapsed0..95 and
rejects remaining0 or>96 by carry. CP40 skips ADD A,A during the first64
ticks; the last32 ticks double the phase. AND10 selects the closed half.
The replacement fits exactly within the original block: all helper entry/exit
addresses, decoder traps and fixed166D HUD boundary remain intact. Normal
closed paths add at most one nominal T-state; fast paths retain the prior
cost. Scheduler, pursuit onset, artwork, palettes and reversal deadlines are
unchanged. The retained source-built `build/blink-uniform-baseline` reproduces
four uniform flashes; `python tools/test_ghost_blink.py --reproduce-only`
confirms it fails the new mixed-speed expectations. Current normal/installed
reports are `../src/mspac-is-back/build/ghost-blink[-installed]-report.json`.

The real reversal timer pauses during an energizer, so the warning stops then
and resumes according to the remaining timer afterward. Blue ghosts, returning
eyes, house/exiting ghosts, death/eaten-ghost pauses, READY, attract and
intermissions keep their native appearance. An energizer causes an immediate
reversal and cannot receive an advance warning. Tile-center direction changes
still consume the original reversal requests; the warning predicts the
scheduled request rather than changing when an individual ghost turns.

## Randomized timing on every board

On every new board/life, pursuit starts after240 unpaused active-play ticks
(4 seconds). Blinking begins at324 ticks (5.4 seconds). The full96-tick warning
precedes the first reversal at420 ticks (7 seconds). Each later reversal uses a fresh selection:

| Overall boards | Whole game seconds, inclusive |
| --- | --- |
| 1-5 | 27-34 |
| 6-9 | 19-26 |
| 10-18 | 12-19 |
| 19+ | 5-12 |

Every recurring interval gets a fresh selection; repeated values are allowed.
The clock uses60 ticks per game second and pauses during energizer effects.
Energizer-triggered reversals remain immediate and do not reroll or restart
the timed interval. Normal roaming ghosts blink for the final96 ticks of
every chosen deadline. The shared events continue until the level ends.

`0837 ->2140` completes the original fourteen-byte LDIR, preserving its return
registers/flags, then enters HIGH6J BC05 for fixed420-tick opening deadlines.
`0E62 ->2130` calls `RANDOM_REVERSAL_PICK` atBC00 for recurring intervals.
The timed-event wrapper requires active state3; the picker
requires gameplay mode3, so attract/service keep native tables and timing.
Setup runs during READY; the first interval starts with active play.
The picker samples physical Z80 `LD A,R` once and masks its low three bits.
It adds60*n to a board-dependent base1620/1140/720/300. The eight choices add
no modulo bias; actual randomness depends on refresh-register timing and is
not player-proof. It stores the result in4D86 and4D88 and resets only private
scheduler counter4DC2. At0E46, HIGH BC50 retains the counter store and changes
phase4DC1 from0 to1 exactly at240 ticks in gameplay mode3. Native AI's bit0
tests then select pursuit. The first warning starts later at324 ticks. Both opening deadlines
stay420, with no early reversal or random draw. Energizer pauses return before
this hook. A/flags and all other registers are retained. Rebasing prevents16-bit
wrap; native movement, energizer and elapsed-level state are untouched.
AF/BC/DE/HL and IX/IY are retained; the event wrapper restores HL0101 before
native0E65 publishes all four reversal requests. No new RAM or ordinary-frame
random sampling is introduced.

The two wrappers fit the existing bypassed ActI2130..216A allocation; retain
2120..27 bank-disable traps, HUD216B and shared finish2195. The common picker
and pursuit helper occupy HIGH BC00..BC7F, replacing raw physical6J Pac-Man music that is not
selected in Ms. Pac-Man. Enabled low3C00 comes independently from U7 and is
unchanged. Native2CC1/2D44 reads LOW song-pointer tables3BC8/CC/D0 and their
LOW streams; the clearing cue's only HIGH sound selector is BB80 for effects.
The disabled-bank startup code enables the daughterboard before gameplay or
music. Preserve original sound terminators3CDE/DF and all other sound data.
Four source-built predecessor read audits found zero raw physical reads of
3C00..3C4F in37070 board/intermission frames,66973 fruit frames,3271 service
frames and74359 attract/control frames. These are bounded observations,
supported by the sound-pointer trace, not proof of all hardware behavior.
The extension BC50..7F uses the same LOW U7 music-pointer evidence; those
additional bytes were not covered by the earlier BC00..4F read audits.
The opening-pursuit fix changes CPU6E (counter hook/checksums),6H (setup
entry) and6J (helpers); daughterboard, graphics and PROM outputs are unchanged.
The earlier interval update changed physical CPU6E/6H/6J; its daughterboard/music/graphics
outputs remained byte-identical to the source-built predecessor. Source-build
size/layout/checksum/encoding checks and exact-package tests remain required.
Extra selection work is bounded below700 nominal Z80 T-states per setup/event;
the counter hook adds fewer than200 nominal T-states per active unpaused tick,
including the single pursuit transition. There is no new hardware I/O.
Measured IRQ limits include pursuit onset and are recorded by the tests;
physical board timing/configuration still needs review.

`python tools/test_ghost_reversal_random.py` and `--installed` check2589 cases:
all256 board values,128 refresh seeds for both players on boards1/5/6/9/10/18/
19/54/256, fixed opening deadlines and all8 recurring choices, four consecutive
matches, inactive gates, preserved movement tables/registers/stack/flags and
unrelated RAM, synthetic wrap, energizer pauses and warning boundaries.
Opening cases check239/240/241-tick phase boundaries, pause/resume, unchanged
deadlines and absence of an early reversal. Real frame runs require the first
pursuit at240 and warning at324 on both lives, with first reversal420.
Real main-loop tests complete earlier boards with seeded dot counts, then
observe six events on each of two lives on boards1/5/6/9/10/18/19/30/53. Each
event must match its preceding chosen delay; every active frame checks eye
warnings. Native death/READY/next-life and subsequent board completion run
normally, including tier changes at5/9/18. IRQs containing timed reversals must remain below50688 cycles; native
foreground setup/clear work is recorded separately.
Tests use exact complete built/installed archives and their clone overrides.
Results live in build/ghost-reversal-random*-report.json and
build/ghost-reversal-tiers-final-verification.json. Interactive play and
physical-board timing/configuration remain unverified.

## Code and physical sprite ownership

The active loop calls `0E36` at `08FA`. Global `4DA6` pauses the counter;
`4DC1` selects a16-bit threshold at `4D86`, and `4DC2` is the elapsed counter.
The enabled Ms.Pac-Man overlay at `0E5C` uses XOR A/NOP before storing index1,
unlike Pac-Man's SRL A. The eye-rendering helper reads those actual values and never writes
the scheduler, reversal flags, positions, direction, speed or collision state.

`15B4` replaces three inactive Pac-Man cutscene sprite-override calls with one
call to `GHOST_BLINK_RENDER` at `15E6`. A canonical audit through attract and93
real board starts/all five intermissions confirms that the old `4E06..08`
counters stay zero after startup's RAM test. No other direct calls enter those
old bodies. The helper saves all used registers, jumps over bank-disable
`1600..1607`, and finishes before the live `1688` overlay/player entry `168C`.
It runs after ordinary ghost-frame selection and before original cabinet
flipping, so artwork stays upright on the rotated playfield. No extra RAM,
sprite slot or per-ghost movement pass is required.

Physical5F frames39/3A replace verified duplicate aliases35/36 with exact
20/21 ghost silhouettes/feet. Eye/pupil pixels are replaced with body color
before adding twelve pen1 pixels atx4..6/9..11,y6..7. Interior pen3 pixels above
row12 become transparent unless an eight-neighbor cell touches the silhouette's
outside. That leaves a one-pixel outline with reinforced diagonal corners;
bottom rows12..14 retain every native foot pixel. The full
128-byte strip assembles from `asm/graphics/ghost-blink.asm` in ROM-free CI;
local packaging checks every pen against supplied native graphics and emits a
complete4096-byte5F. MAME lists the high pen bit first: outline white is pen1,
pupil blue pen2, native per-ghost body color pen3.

`00E0` calls a38-byte filter at2145 after copying native4C02..1D to4C22..3D,
before native shape-bit rotation and priority swaps. The helper establishes
the displaced IX=4C20 and preserves AF/BC/DE/HL. For each copied39/3A frame
(masking cabinet flip bits), it maps ghost slot0/1/2/3 to private4/6/8/0A, independent of stale
frightened-color shadows. Other
shapes retain their exact copied colors. Persistent4C03/05/07/09 colors are
untouched; native0AC3 refreshes them only periodically and skips eaten-ghost
pauses, so temporarily recoloring those shadows would leak into open eyes.
Every IRQ starts with a fresh native copy. The38-byte helper occupies padding after
2140's tail jump and ends before fixed HUD216B. No new RAM or hardware port
writes are introduced; only the normal sprite publication uses new colors.

`graphics/ghost-blink-colors.asm` assembles19 bytes in ROM-free CI:four packed
4-entry lookup palettes and three RGB bytes. Allocation guards require palettes
04/06/08/0A blank, RGB entries04/08/0A black, and no reference to any of those
RGB indices anywhere in the original lookup. Pen3 uses deeper shades only on
closed frames; pen1 retains cyan/red/blue/violet. RGB04=C2 gives violet71/0/255;
RGB08=05 gives deep red184/0/0; RGB0A=95 gives deep pink184/71/174 through the
existing resistor ladder. Native RGB0D/02 provide teal/amber. All other
lookup and RGB entries stay exact, including normal eyes, frightened ghosts,
returning eyes, walls, fruit, HUD and service colors. Both full color PROMs
are packaged; RGB82s123.7f is now the tenth loose clone override. Startup
smoke checks hash what MAME actually loaded for both PROMs.

Source-built predecessor audits through36375 board/attract/intermission frames,
7903 natural attract frames and3361 service frames observed zero candidate
palette uses outside native RAM-test store304F (tap PC3050, decoding disabled).
Service's3868 deliberate pattern writes are recorded separately. These are
bounded observations, supported by blank-preimage guards; cold-boot/service
alignment grid tests compare exact video/color RAM and rendered pixels.

A duplicate is not automatically unused. Native death animation also selects
39/3A, so their selectors at131F/1327 now use35/36. Existing Galaxian/7650
aliases38/3E likewise map to34/36 at1317/134C, including enabled U5 overlay804C.
Every death frame retains its native bitmap and timing. All source changes
stay in the named variation; canonical CPU assembly remains unchanged.

## Verification and limits

`python tools/test_ghost_blink.py` and `--installed` check the exact packaged
and installed files, including all clone overrides:

- 2656 renderer/scheduler scenarios cover the complete warning window, all256
  board values, all seven schedule slots plus stopped state7, timer pauses,
  both foot phases, all directions, cabinet orientation and rotated playfields.
- Gameplay RAM and ghost colors remain unchanged by the renderer; no fetches
  access the1600..1607 decoder trap. Copied palettes change only on closed
  frames; the persistent game color shadows remain native.
- 32 completed MAME ghost bitmaps match every expected pixel, including exactly
  twelve pixels of each ghost's contrasting line color, two3x2 bars, native
  silhouette/feet, hollow deeper-colored outlines and no remaining pupil-shaped pixels
  while eyes are closed. The full fast-tier sweep must contain four
  pulses of16,16,8,8 closed ticks within96 ticks, no blinks before that window,
  and normal colors on open frames.
- Real main-loop runs begin blinking96 ticks before each selected deadline
  and match every reversal to its preceding chosen interval, including first
  intervals on both lives. Only the player position is seeded offscreen to
  prevent incidental deaths; the scheduler and ghosts run normally.
- The complete native death sequence is compared with the source-built fast
  reference, including all timer/state/position/color frames and displayed
  sprite bitmaps, proving the freed aliases cannot appear during death.

Existing intermission, Galaxian art/rules, rotation, maze, board-start colors
and inverted-speed checks remain required. Results and snapshots live under
`src/mspac-is-back/build/ghost-blink*`; the build report records chip capacities,
address layout, physical daughterboard encoding and startup checksums.

The earlier eye-artwork update changed physical CPU6F, daughterboard U5 and
sprite5F. The contrast update modified CPU6E/6H, sprite5F, lookup4A and RGB7F.
The body-pulse follow-up changes CPU6F, sprite5F and lookup4A/RGB7F, relative to
that source-built predecessor. Program full chip images, never the intermediate
sprite strip or flat decoded CPU view. The complete variation still uses its
other previously modified chips. Board revision, chip types/pinouts, programmer
configuration and real interrupt/video/hardware timing remain unverified;
these seeded emulator tests do not declare an image ready to burn/install.
