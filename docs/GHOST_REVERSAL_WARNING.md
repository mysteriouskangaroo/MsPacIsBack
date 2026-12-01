# Timed reversal eye warning

Normal roaming ghosts blink during the last180 scheduler ticks (about three
seconds) before a timed reversal. Each blink uses two horizontal three-pixel
lines in the exact original eye-outline white, RGB `DEDEFF`. Six blinks run
for eight closed ticks followed by24 open ticks. Body colors and both native
foot phases stay intact. Blinking stops when the reversal is requested.

The real reversal timer pauses during an energizer, so the warning stops then
and resumes according to the remaining timer afterward. Blue ghosts, returning
eyes, house/exiting ghosts, death/eaten-ghost pauses, READY, attract and
intermissions keep their native appearance. An energizer causes an immediate
reversal and cannot receive an advance warning. Tile-center direction changes
still consume the original reversal requests; the warning predicts the
scheduled request rather than changing when an individual ghost turns.

## Code and physical sprite ownership

The active loop calls `0E36` at `08FA`. Global `4DA6` pauses the counter;
`4DC1` selects a16-bit threshold at `4D86`, and `4DC2` is the elapsed counter.
The enabled Ms.Pac-Man overlay at `0E5C` uses XOR A/NOP before storing index1,
unlike Pac-Man's SRL A. The helper reads those actual values and never writes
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
- A real main-loop run starts blinking at counter240 and requests reversals at
  the unchanged native420/1620 ticks. Only the player position is seeded offscreen
  to prevent an incidental death; the scheduler and ghosts run normally.
- The complete native death sequence is compared with the source-built fast
  reference, including all timer/state/position/color frames and displayed
  sprite bitmaps, proving the freed aliases cannot appear during death.

Existing intermission, Galaxian art/rules, rotation, maze, board-start colors
and inverted-speed checks remain required. Results and snapshots live under
`src/mspac-is-back/build/ghost-blink*`; the build report records chip capacities,
address layout, physical daughterboard encoding and startup checksums.

This update changes physical CPU6F, daughterboard U5 and sprite5F relative to
the previous variation. Program full chip images, never the intermediate
sprite strip or flat decoded CPU view. The complete variation still uses its
other previously modified chips. Board revision, chip types/pinouts, programmer
configuration and real interrupt/video/hardware timing remain unverified;
these seeded emulator tests do not declare an image ready to burn/install.
