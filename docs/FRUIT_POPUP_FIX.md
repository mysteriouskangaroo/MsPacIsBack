# Fruit disappears after a quick second release

## Follow-up: repeated pickup tone during the second fruit

The retained source-built package in build/fruit-sound-baseline/ reproduces
another ownership issue:19CB requests fruit pickup with channel3 bit2 at4EBC.
When fruit2 spawns before that tone ends, its bounce repeatedly requests the
higher-priority bit5 at8729. Each bounce preempts pickup; when the bounce
ends, native2DEE reselects the still-pending pickup and reloads its descriptor.
The pickup tone can therefore restart many times despite only two awards.
The normal descriptor3B90 is unchanged: two12-tick sweeps,24 ticks total.

Release8784 now CALLs04EA instead of directly calling BCE0. The eight-byte
thunk in existing6E04EA-04F1 padding loads4EBC, RES2,(HL), then tail-jumps
to the unchanged popup-timer helper BCE0. This retires the first fruit's
obsolete pickup request alongside its popup before new fruit coordinates
are published. Every other sound-request bit stays intact. The second
pickup sets bit2 normally and plays the complete native tone once.

The wrapper preserves AF/BC/DE/IX/IY and returns HL87F8 exactly as before.
It adds35 T-states once per release, for a maximum1022 including the caller
versus the replaced native10. It adds no RAM, recurring work, timer changes,
graphics, sound-table edits or chip capacity. Only physical6E (eight padding
bytes plus regenerated even/odd checksums) and scrambled U5's release CALL
change relative to the retained predecessor. No decoder trap is involved.

Run tools/test_fruit_sound.py --reproduce-only for the old repeated starts;
normally and --installed require at most one start per pickup, zero stale
pickup requests on release, and a full24-tick final tone. Ten real-IRQ cases
cover rapid/repeated/same-IRQ releases, ordinary single-fruit controls and
both players. Native score and full-duration popup checks remain active.
The existing642 helper cases now also exercise every sound-request mask,
checking only bit2 clears and all other RAM/registers remain exact.
The71 lifecycle cases retain their original thresholds/routes/awards/exits.
The139 release samples all retain IFF1=0; the observed maximum is947
T-states for the release helper and37970 for its full IRQ (<50688/frame).
Reports are build/fruit-sound[-installed]-report.json and the reproduction
report. These check sound arbitration/output-register traces; they do not
substitute for listening, interactive gameplay or physical timing review.

The first fruit's delayed score-popup cleanup could erase a second fruit that
had already spawned. The original speedup game has the same bug.

## Cause

The first pickup queues the ordinary score award at19B2.19B8 calls1000,
whose enabled U5 overlay returns after clearing active bonus index4DD4. The
shared position4DD2/3 stays in place for the score sprite.19C4 schedules
timer54/task05/parameter00, normally about120 frames. Timers occupy16 native
three-byte slots4C90..4CBF. IRQ0221 dispatches05 via0251->100B->3678.

3678 unconditionally stores zero to the shared position. If the player
reaches the second release thresholdB0 (176 dots) before that callback,
878E has already reused4DD2/3 for fruit2. The old callback erases it, leaving
4DD4 active but86FA unable to move it. If fruit2 was also collected quickly,
the same old callback instead cuts short its score popup. The first release
threshold remains40 (64 dots).

## Repair

8784 replaces LD HL,87F8 with CALL BCE0. A25-byte assembly helper visits
all16 native timer slots backwards and clears only timer bytes whose id is05.
Every id/parameter and every other timer stays exact. It preserves AF/BC/DE,
IX/IY and stack, returns HL87F8, and leaves original87CD route selection and
878E coordinate publication in place. Both run in the native video IRQ:
008D/0095 disable interrupts,018F dispatches old timers, then0192 game/mode
updates reach0909->0EAD->86EE->8784. Collection19B8/19C4 is also IRQ work.
Existing DI until01D9 serializes cancellation with expiry; no DI/EI is added.

The second fruit appears at its normal threshold. A later pickup schedules
one fresh, full-duration native timer. Scores, sounds, bonus rules, route
algorithm, normal popup cleanup and natural fruit exit8810 are unchanged.
There is no new RAM, per-frame work, scheduler change or interrupt masking.

## Physical placement

The complete4096-byte physical6J changes at3CE0..3CF8; execute those bytes
through unpatched HIGH BCE0..BCF8. Enabled low3CE0 is U7 music and remains
untouched. The source-built physical6J sound table references empty streams
3CDE and3CDF at3BD0/3BD2. BOTH zero terminators stay intact; zero artwork/data
is not automatically spare. Only the following32 bytes3CE0..3CFF had no
native pointer references, and high-mirror read audits confirm no use across
10000 baseline attract frames and93 real board starts/all five cutscenes.
Text record3D00, remaining padding and decoder traps are preserved.

The complete2048-byte physical U5 also changes for the release CALL, with
its address/data scrambling retained. Other physical chips are unchanged by
this repair. All native startup checks remain enabled and pass structural
verification. The helper takes at most970 Z80 T-states,987 including CALL,
versus the replaced10-T-state LD: at most977 extra T-states once per release.
This is additional work inside a release IRQ, ordinarily twice per board,
with no added work on other frames. All139 measured releases had IFF1=0,
confirming native serialization; the largest observed release cost was912
T-states and the largest sampled full IRQ34786 (<50688 per video frame).
These seeded measurements and instruction counts do not establish worst-case
physical-board timing safety.

## Evidence

`python tools/test_fruit_popup.py --reproduce-only` uses saved SOURCE-BUILT
chips, never original CPU ROM inputs. It reproduces disappearing fruit in
the variation and canonical speedup scenarios, including immediate second
releases; exact failure counts are retained in the reproduction report. An old
cleanup can also reduce the second popup to11 frames. Initial coin/start,
spawning, collision, award, IRQ timer and exit code execute normally; only
scenario RAM (dot thresholds, player position, board/player) is seeded.
Contacts are seeded only while the fruit is inside the visible maze.

`python tools/test_fruit_popup.py` and `--installed` require all71 corrected
lifecycles to pass: fixed fruit types, later risk boards, both players, normal
and inverted phases, first-to-second delays around the old expiry boundary,
natural fruit exits, second pickup awards and full-duration single popups.
Four cases explicitly collect fruit1 and spawn fruit2 in the SAME IRQ.
Three controls verify unchanged ordinary expiry with no second release.
642 additional isolated cases cover every timer slot, all ten task ids,
zero/one/54/FF timer values, saturated/all05 and no05 lists, exact remaining
RAM/AF/BC/DE/IX/IY/SP and zero decoder-trap reads. RAM stubs are test-only.

The runners verify the exact complete built/installed archive and all nine
clone-local overrides. Reports are `build/fruit-popup-reproduction.json`,
`build/fruit-popup[-installed]-report.json` and
`build/fruit-popup-final-verification.json`, under `src/mspac-is-back/`.
Other bonus, HUD, intermission, maze, ghost and attract regressions are also
required. Sound-command/timing checks do not validate actual audio playback.
Interactive gameplay and board revision, chip/pinout, programmer and hardware
timing review remain outstanding before declaring the game ready to install.
