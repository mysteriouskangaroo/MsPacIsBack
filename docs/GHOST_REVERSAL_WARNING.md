# Timed reversal eye warning

Normal roaming ghosts blink during the last180 scheduler ticks (about three
seconds) before a timed reversal. Each blink uses two horizontal three-pixel
lines in the exact original eye-outline white, RGB `DEDEFF`. Three blinks run
for sixteen closed ticks (about0.27 seconds) followed by48 open ticks. The
180-tick warning window ends during the final open interval. Body colors and both native
foot phases stay intact. Blinking stops when the reversal is requested.

The slower-blink follow-up changes only physical6F offsets063D/063F
(`AND3F`/`CP10`) and its generated startup compensation at0FFF. The original
warning used8 closed ticks per32; the new16/64 cadence doubles both the hold
and interval. Instruction locations, worst-case cost, RAM ownership and I/O
remain unchanged. See `../src/mspac-is-back/build/ghost-blink-slower-final-verification.json`
for current build/test evidence and recorded regression limits.

The real reversal timer pauses during an energizer, so the warning stops then
and resumes according to the remaining timer afterward. Blue ghosts, returning
eyes, house/exiting ghosts, death/eaten-ghost pauses, READY, attract and
intermissions keep their native appearance. An energizer causes an immediate
reversal and cannot receive an advance warning. Tile-center direction changes
still consume the original reversal requests; the warning predicts the
scheduled request rather than changing when an individual ghost turns.

## Randomized timing on every board

The first interval after a new board/life and every interval after a timed
reversal use the same random selection:

| Overall boards | Whole game seconds, inclusive |
| --- | --- |
| 1-5 | 27-34 |
| 6-9 | 19-26 |
| 10-18 | 12-19 |
| 19+ | 5-12 |

Every interval gets a fresh selection; repeated values are allowed.
The clock uses60 ticks per game second and pauses during energizer effects.
Energizer-triggered reversals remain immediate and do not reroll or restart
the timed interval. Normal roaming ghosts blink for the final180 ticks of
every chosen deadline. The shared events continue until the level ends.

`0837 ->2140` completes the original fourteen-byte LDIR, preserving its return
registers/flags, then calls the same HIGH6J `RANDOM_REVERSAL_PICK` atBC00 used
by `0E62 ->2130`. The timed-event wrapper requires active state3; the picker
requires gameplay mode3, so attract/service keep native tables and timing.
Setup selects during READY; the first interval starts with active play.
The picker samples physical Z80 `LD A,R` once and masks its low three bits.
It adds60*n to a board-dependent base1620/1140/720/300. The eight choices add
no modulo bias; actual randomness depends on refresh-register timing and is
not player-proof. It stores the result in4D86 and4D88 and resets only private
scheduler counter4DC2. Phase4DC1 stays0 before the first event and the native
scheduler stores1 thereafter, preserving chasing AI. Rebasing prevents16-bit
wrap; native movement, energizer and elapsed-level state are untouched.
AF/BC/DE/HL and IX/IY are retained; the event wrapper restores HL0101 before
native0E65 publishes all four reversal requests. No new RAM or ordinary-frame
random sampling is introduced.

The two wrappers fit the existing bypassed ActI2130..216A allocation; retain
2120..27 bank-disable traps, HUD216B and shared finish2195. The common picker
occupies HIGH BC00..BC4F, replacing raw physical6J Pac-Man music that is not
selected in Ms. Pac-Man. Enabled low3C00 comes independently from U7 and is
unchanged. Native2CC1/2D44 reads LOW song-pointer tables3BC8/CC/D0 and their
LOW streams; the clearing cue's only HIGH sound selector is BB80 for effects.
The disabled-bank startup code enables the daughterboard before gameplay or
music. Preserve original sound terminators3CDE/DF and all other sound data.
Four source-built predecessor read audits found zero raw physical reads of
3C00..3C4F in37070 board/intermission frames,66973 fruit frames,3271 service
frames and74359 attract/control frames. These are bounded observations,
supported by the sound-pointer trace, not proof of all hardware behavior.
Only physical CPU6E/6H/6J change for this update; daughterboard/music/graphics
outputs remain byte-identical to the source-built predecessor. Source-build
size/layout/checksum/encoding checks and exact-package tests remain required.
Extra selection work is bounded below700 nominal Z80 T-states per setup/event;
there is no new hardware I/O. Measured IRQ limits are recorded by the tests;
physical board timing/configuration still needs review.

`python tools/test_ghost_reversal_random.py` and `--installed` check2589 cases:
all256 board values,128 refresh seeds for both players on boards1/5/6/9/10/18/
19/54/256, all8 first and recurring choices in every range, four consecutive
matches, inactive gates, preserved movement tables/registers/stack/flags and
unrelated RAM, synthetic wrap, energizer pauses and warning boundaries.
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
sprite slot, palette, PROM or per-ghost movement pass is required.

Physical5F frames39/3A replace verified duplicate aliases35/36 with exact
20/21 ghost bodies/feet. The only art change is replacing eye/pupil pixels with
body color and adding six white pixels at `(4..6,6)` and `(9..11,6)`. The full
128-byte strip assembles from `asm/graphics/ghost-blink.asm` in ROM-free CI;
local packaging checks every pen against supplied native graphics and emits a
complete4096-byte5F. MAME lists the high pen bit first: outline white is pen1,
pupil blue pen2, native per-ghost body color pen3.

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
  access the1600..1607 decoder trap.
- 32 completed MAME ghost bitmaps match every expected pixel, including exactly
  six outline-white pixels and zero pupil-blue pixels while eyes are closed.
- Real main-loop runs begin blinking180 ticks before each selected deadline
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
sprite5F. The current interval update changes CPU6E/6H/6J only. Program full chip images, never the intermediate
sprite strip or flat decoded CPU view. The complete variation still uses its
other previously modified chips. Board revision, chip types/pinouts, programmer
configuration and real interrupt/video/hardware timing remain unverified;
these seeded emulator tests do not declare an image ready to burn/install.
