# Galaxian bonus and scrolling history

The first eight boards award cherry (100), strawberry (200), orange (500),
pretzel (700), apple (1,000), pear (2,000), banana (5,000), then
**Galaxian (7,650)**.
Starting on board 9, each of the two bonus releases independently chooses
from all eight types. The original refresh-counter selector is retained,
with modulo8 instead of7. Conditional on a uniform masked refresh value,
each type gets four of the32 possible values (12.5%). Real gameplay timing
affects that register; this is not a cryptographic randomness claim.

The bottom display keeps the last seven board-stage icons. Board 8 shows
strawberry through Galaxian; board 9 shows orange through Galaxian and a
question mark. Each random-fruit board adds a red/gold question mark,
regardless of which bonus appears. From board 15, all seven icons are question
marks. The lives area stays protected, and the HUD remains upright during
playfield rotation.

## Implementation

Canonical analysis is reproduced in src/originals/ghidra by
AnnotateMsPacManBonus.java and carried into canonical assembly comments.
Selector875F uses overall4E13<8 directly, then the original LD A,R / AND1F /
repeated-subtract algorithm with divisor8. Eighth triple87B2 is38/09/0D.
Dot thresholds40/B0, release flags and87CD path selection stay original.

Score index0D uses packed BCD50/76 at2B31/32 and its enabled daughterboard
overlay8111/8112. Changing only base6H would leave the live award at5000.
Collection8818 still enqueues task19 with the score index, clears active
fruit and schedules original task05. Entry8030 tail-jumps8170 to choose popup3E for index0D
and the original index+2 for all other bonuses. It restores the score index
before19B2; the ordinary task dispatcher passes it in B to2A5A. Existing
BCD carry, high score, extra-life checks and popup duration remain intact.

Galaxian's12x12 red/yellow/blue shape follows the supplied image and matches
the usual fruit footprint. The HUD uses the same artwork. Its white7650 popup
uses stock-sized3x5 digits staggered down-right at(1,1),(5,4),(9,7),(13,10),
matching banana5000's15x14 diagonal footprint. Physical5F frame38 was an exact duplicate of34;
3E duplicated36. Neither alias appears in the live normal player/death or
intermission selectors. Packaging verifies those relationships before reuse.
Original sack07, baby0F and blank1F are actively used by intermissions and
remain byte-identical. No new sprite slot or RAM is allocated.

History entry8793 clamps the one-based count to15. Zero count from the board256 increment wrap is mapped to15 at8033.
Helpers803A/80B0 draw
only the last seven pairs from table8060: eight fixed-stage pairs followed
by seven question marks. These helpers/table occupy reviewed FF padding in
U5, outside all40 daughterboard overlay source windows;8048/8058/8082/80A8/
80C0 boundaries are preserved. Source assembly uses no binary includes.
Galaxian history glyphs78-7B and question glyphs7C-7F occupy blank5E slots.
Bottom HUD quadrant order is top-right,top-left,bottom-right,bottom-left.
Existing palette09 supplies red/blue/yellow, and01 supplies the white popup;
this addition needs no further color PROM changes.

## Verification and limits

`python tools/test_galaxian_bonus.py` and `--installed` test the exact built
and installed archives plus all eight clone overrides. Each run covers:

- 250 isolated source-code scenarios: both releases on all eight fixed stages,
  all32 controlled refresh inputs on six later boards, all eight awards for
  both players, and26 rolling-history cases including rotated/later boards and the board256 count wrap.
- Every pixel/color of moving Galaxian,7650, Galaxian HUD icon and question
  mark, rendered by MAME from the physical graphics outputs.
- Six coin/start/main-loop scenarios on boards8,30 and46 for both players.
  Normal source-code releases/collection and queued scoring add7650 to2350,
  update high score to10000, award one extra life, and clear the7650 popup
  through its original timer. Random stages retry real releases until Galaxian.
- No decoder-disable trap reads during isolated calls; lives cells unchanged.

The random input test seeds R with a RAM call stub. Seven M1 cycles from
LD R,A through the direct selector's LD A,R establish the sampled counter
value;32 seeds exhaust its masked range. It does not alter the shipped ROM.
Main-loop tests seed board/collision/score RAM and remove incidental dots;
they do not simulate full maze play. They do not validate physical-board
timing, complete gameplay or audio playback.

Existing intermission, rotation/READY, maze and board-start color tests are
also required after this rendering change. ROM-free tests verify blank/alias
protection, source paths and real -SkipPackaging builds without ROM inputs.

## Physical outputs

Relative to the previous intermission version, this addition updates CPU6H,
U5,U6 and graphics5E/5F. The complete variation also requires earlier6E/6F/6J
and lookup4A changes. Physical programmer images are full-size files under
src/mspac-is-back/build/chips, plus assets/5e and assets/5f (4096 bytes each),
and the previously modified assets/82s126.4a (256 bytes). The four64-byte
bonus graphics .bin files are intermediate strips, not programmer images.
U7, primary7F and sound PROMs remain unchanged. Board revision, compatible
chips/pinouts, programmer settings and hardware timing still need confirmation
before calling the images suitable for physical installation.

Normal build deploys merged mspacman.7z (85 members,76 unrelated members
preserved) plus eight clone-local files in the installed mspacmnf directory.
Reports are galaxian[-installed]-report.json, with snapshots in galaxian*/snap
and main-loop7650 screenshots under galaxian*/gameplay/snap.
