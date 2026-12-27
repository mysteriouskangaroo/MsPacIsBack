# Input latency and frame timing audit

The unchanged v2.0.4 high-scores release responds like the source-built original
speedup version in the measured cases. There is no added whole-frame input
delay. Retain the current input/turning behavior. A separate CPU-headroom issue
exists: the assisted gameplay run reproduced rare active-play frame overruns.
This is an analysis, not a ROM change or a physical timing clearance.

The bound sources, archive hashes and measurements are in
[INPUT_LATENCY_RESULTS.json](INPUT_LATENCY_RESULTS.json). The installed archive
and assembly-source digest were checked before/after measurement. No original
CPU ROM inputs, instruction patches, faster clocks or new runtime memory were
used. The reference is the retained source-built `speedup-originals` archive.

## Input response

Frame1 means the next completed emulated frame after requesting a joystick
change at the frame boundary. This convention matches the Gyruss Nova audit;
it does not mean two full refresh periods elapse before the sprite RAM write.

| Endpoint | Original speedup | Ms. Pac Is Back |
| --- | --- | --- |
| Native joystick read | Frame1 | Frame1 |
| Accepted logical turn/movement | Frame1 | Frame1 |
| Matching hardware sprite coordinates | Frame2 | Frame2 |
| First changed completed raster, paired samples | Frame2 | Frame2 |

The current matrix has1,008 cases across boards1,10,19,28,37,46,54, all four
directions, P1/P2 upright and P2 cocktail, and normal/blue/mixed ghost states.
It uses source-derived maze junctions, reversals, perpendicular turns, early
turns and blocked directions. The756 eligible turns all changed direction
and position in the first update. The252 blocked cases still read/requested
the direction immediately; they did not turn into a wall. The reference has
48 cases, including36 eligible turns, with the same frame results.

In this fixed-phase fixture, current-release joystick reads occur about
2.05-2.24ms after the request and matching sprite writes about17.31-17.32ms
after it. Those are emulated timestamps for this injection phase, not cabinet
input-to-photon bounds. Paired input/control screenshots gave12 checked
comparisons: frame1 was identical and frame2 first changed a sprite-sized
region. Both upright and rotated presentations were represented.

This follows the native pipeline: IRQ008D publishes the previous shadows via
0176-018A, then0192 dispatches gameplay. Movement1806 reads the selected port
through18xx and, in this variation,0F4B/0F4E. Calls1490/141F prepare shadows
later in the IRQ. Their new coordinates reach hardware at the next IRQ.
The write-only506x coordinate registers were measured through write taps,
not read back as RAM. Palette9 identifies Ms. Pac-Man even when energized
sprite priority changes the hardware slot.

The native staging differs from Gyruss's former multi-frame display pipeline.
An early-input/late-sprite rewrite would change the CRT-facing schedule; these
measurements do not justify doing that to a game that already feels responsive.

## Gameplay frame budget

A separate maze-following joystick bot traversed all54 native/rotated boards
with the real ghost AI, speed patterns, collisions, scoring, sound code and
state transitions. Host assistance supplied99 lives at each board start and
seeded completion after360 active updates. This is bounded assisted play, not
an exhaustive natural-play simulation. There were17,590 live frame-boundary
observations and17,510 completed live IRQ measurements, with35,060 native
P1 direction-reader calls.

The3.072MHz CPU has50,688 T-states per16.5ms refresh. Full IRQs were measured
from opcode008D through01DB's RET, including the prologue/epilogue omitted by
the older5000 interrupt-mask timing interval.

- 25 active updates exceeded that budget: about0.143% of measured live IRQs.
- The worst was52,862 T-states, or17.208ms: about0.708ms over budget.
- Consecutive live interrupt entries contained25 double-refresh gaps. Ordinary
  instruction-boundary jitter was excluded using a1.5-refresh threshold.
- These were continuous-play events, not merely the first update after READY.
  Every sampled active overrun was on a rotated board. This identifies an area
  for further profiling, not a proved single offending routine.
- Transition/death/pellet-save intervals were retained separately. Their worst
  full IRQ was259,689 T-states, about84.53ms; this is not normal steering latency.

The isolated input fixture additionally forces all native speed-mask bits to
one, making every movement opportunity eligible. It produced seven over-budget
live mask intervals, peaking51,257 T-states. Those deliberately forced-load
results are separate from the actual-speed assisted run above.

The evidence supports leaving the input path alone, while recording rare
frame-budget misses as a lower-priority performance investigation. It does not
support claiming every active frame fits, or promising a Gyruss-sized latency
reduction. Real-hardware play that feels good is useful complementary evidence;
host input polling, switches/controllers, monitor scanout and physical board
timing are outside this emulator measurement.

## Reproduce locally

Use the existing validated source-built archives; no rebuild or deployment is
performed by these analysis tools:

```powershell
python tools/analyze_input_latency.py
python tools/analyze_input_latency.py --control
python tools/analyze_input_latency.py --reference
python tools/analyze_input_latency.py --reference --control
python tools/analyze_input_latency.py --soak
python tools/analyze_input_latency.py --summarize
```

Raw reports/screenshots stay under `src/mspac-is-back/build/input-latency/`.
The final command checks the paired images, validates both input endpoints,
separates protocol success from timing misses and refreshes the public summary.
These are local MAME tests and are not part of source-only CI.
