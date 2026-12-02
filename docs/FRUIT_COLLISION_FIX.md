# Fruit pickups at tunnel mouths

Stock movement sets4DBF when the player's logical X tile is below21 or at
least3B.198E previously cleared that flag and immediately returned for tunnel
steps, skipping fruit as well as dot/energizer detection. Even exact fruit
overlap was ignored there. The original U6 collision also accepted only
signed coordinate deltas -3..+2 on both axes, smaller than the visible fruit.

The variation checks fruit first. Its10x10 window accepts -5..+4 on each
axis, giving two extra pixels per side while retaining a center-based pickup.
An inactive points popup or zero fruit position still cannot be collected.
After a miss, no active fruit, or a successful native award, the common exit
consumes4DBF and keeps tunnel steps out of dot/energizer tile lookup.

## Placement

The existing34 bytes at6F198E-19AF are reordered;19CD-19D1 now jumps to the
relocated gate19A0. Its original LD A,FF / LD(4D9D),A / JP19D2 tail occupies
19A8-19AF and MUST match the daughterboard overlay at decoded U5 80A8-80AF.
U6 changes only constants8820/8822/8828/882A. All overlay destinations and
native award19B2, expiry19C4, sound request19CB, item lookup19D2 remain fixed.
No new padding, RAM, graphics, hardware I/O or decoder trap is used.

Changed physical chips are4096-byte6F (including regenerated startup-check
compensation),2048-byte U5 and4096-byte U6. All seven CPU capacities and
physical daughterboard scrambling remain exact. No additional ROM bytes are
allocated; the full build/deploy runs the retained startup checks normally.
The checks in tools/project.py require the reviewed code and matching overlay.

## Verification

Run python tools/test_fruit_collision.py, --installed and --reproduce-only.
The retained predecessor is a source-built package under
build/fruit-collision-baseline, never original CPU input binaries.
7272 cases cover both players/orientations, both edge directions and interior,
each pickup boundary on both axes, inactive/popup/zero-position states, dot
and energizer preservation, one award/timer/sound request per pickup, stack,
flag consumption and decoder traps.16 cases call actual1806 movement, which
sets the tunnel flag itself. Tests use RAM seeds and CALL stubs only; they
are not runtime dependencies of the game.

Real IRQ releases, rapid replacement pickups, native popup expiry, score
awards and sound arbitration are covered by the retained fruit-popup,
fruit-sound and Galaxian tests. Reports bind to the exact built/installed
archive and clone-local overrides; only the reviewed collision bytes and6F
checksum compensation may differ from the collision predecessor.

The new gate adds fruit checking on tunnel steps, so zero ROM growth does
not mean zero execution cost. Focused reports record call timing; real IRQ
lifecycle reports separately measure frame cost against50688 T-states.
The verified build changes41 physical6F bytes including compensation,7 U5
bytes and4 U6 bytes; every graphics/PROM byte matches the saved predecessor.
The focused suite records3232 pickups, including1620 edge pickups, with zero
decoder-trap reads. The retained predecessor records zero edge pickups.
Maximum focused CALL cost is3087 T-states (predecessor3102 across the same
scenario set); this aggregate includes energizer handling and is not a
per-path slowdown bound. Real71-case IRQ lifecycles retain139 serialized
releases,947 maximum release T-states and38738 maximum sampled full IRQ.
Emulator scenarios do not prove all frame combinations, real joystick timing
or physical-board timing. Interactive tunnel pickups and board/chip/pinout/
programmer review remain necessary before claiming installation readiness.
