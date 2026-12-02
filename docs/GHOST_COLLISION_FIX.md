# Ghost tile-swap collision

Stock1017 checks contact before player1044 and ghost movement. Normal171D
compares logical8x8 tile words. If player and ghost cross a shared boundary
in the same slice, both can exchange tiles without matching at either check.
The existing speed helper brackets its bonus pass, but its original ghost
pass can still miss this crossing. Frightened1789 adds its original asymmetric
pixel contact; preserve that behavior and each ghost's native blue/dead flags.

## Change and physical placement

1047 now CALLs existing1FE8 (CALL171D / JP1789), then reads4DA4 and returns
from1017 when a contact is pending. The intermediate shared tile is tested
before a ghost can step away. Native death, ghost score/chain/sound and
eaten-pause code process the contact once; no new collision geometry is used.
The original CALL1F9A scheduler moves to104F;1052 remains NOP and1053 stays
the continuation. Exactly8 of9 former padding NOPs are consumed.

Only11 physical6F bytes change including regenerated startup compensation;
its capacity remains4096 bytes. Other CPU chips and all graphics/PROMs match
the saved source-built predecessor. No additional RAM, ROM capacity, tables,
hardware I/O, interrupt masking or decoder-trap address is introduced.
Canonical originals/speedup-originals remain unchanged. Build-time guards
pin both banks' checkpoint/early return and the existing contact helper.

## Automated movement and gameplay verification

python tools/test_ghost_collision.py and --installed test11,648 native1017
movement/contact scenarios:54 boards, both players, all ghosts/directions,
all speed tiers/orientations, normal/blue/mixed flags and both bonus phases,
plus apart/parallel/returning-eyes/preexisting-contact controls. The saved
source-built ghost-collision-baseline reproduces5,184 missed swaps with
--reproduce-only; the fix misses zero. There are3,616 single blue awards;
second calls verify no duplicate score/chain increment. Stack and decoder
trap checks are retained. Only RAM seeds/CALL stubs are test-only.

--gameplay runs64 real-IRQ/main-loop scenarios after coin/start:28 native
deaths with animation, one life lost and same-player restart;28 edible
contacts with one200-point award,60-frame native pause and returning eyes;
8 normal/blue/mixed/tunnel timing stress cases at the highest speed tier.
The inactive opponent is seeded with zero lives to isolate restart ownership.
--gameplay --lifecycle-control starts with an existing shared tile, giving
an identical native death/pause control on old and new source-built packages.
Every runner verifies the exact built/deployed archive and nine overrides.

## Timing evidence and limits

Matching no-contact native1017 calls add448 normal or829 frightened T-states
per movement slice, relative to the eight displaced NOPs. At two slices/frame
this is896/1658 T-states. Every measured checkpoint executes under the native
IRQ's existing DI. The longest sampled active-play IRQ is38,666 of50,688
available T-states (old control37,770). No decoder traps are read.

Existing screen-redraw intervals can span multiple frames: the largest
all-state IRQ interval is258,269 T-states in BOTH old and new lifecycle
controls. It must not be hidden or described as an active-play frame. The
fix does not change that renderer. Reports retain both timing measurements.

These are scripted emulator gameplay and timing observations, not exhaustive
frame bounds, human gameplay/audio verification or physical-board timing
proof. Interactive play and board revision/chip/pinout/programmer review
remain necessary before declaring an image ready to install.
