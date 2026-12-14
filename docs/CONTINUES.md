# Per-player continue screen

An ordinary last-life death offers the current player a10-second countdown.
Each accepted debounced coin resets the countdown and its divider to10 and60.
This includes a partial coin under2-coins-per-credit. Holding a coin switch
does not repeatedly reset it; native coin counting, credit sounds and lockout
remain in use.

The matching player's Start button spends one BCD credit and restores the DIP
configured starting lives. A fresh press is required: a held button or the
other player's Start does not spend credits. Free play requires no credit.
Accepting a continue resets that player's score to zero and immediately redraws
the native score header. Their stage, extra-life-earned state, remaining
dots/energizers and stage stopwatch stay saved. The opponent's score and high
score remain intact. Offers, coins, rejected Start presses and timeout never
reset scores.
Repeated continues are allowed. On expiry, the original player handoff or
final GAME OVER/attract transition runs. Completing stage54 remains a victory
and offers no continue.
An expired run stays retired for the rest of that game. The surviving player
may continue alone; the other Start button never joins or takes over a prompt.

The screen keeps scores, identifies PLAYER ONE/TWO, shows GAME OVER,
the count and two columns. Left: UP AND1P START (or2P) above NO. Right:
ADD COIN at zero credits, otherwise a blinking1P START or2P START, above YES.
These compact labels replace the duplicate CONTINUE? line and longer prompt. Native credits replace the
gameplay meters/stage display during the offer. The complete gameplay HUD
returns with the normal READY and saved-maze redraw.

## Source and physical allocation

Native death090D/0912 saves the player bitmap and advances4E04 to5.0919 now
gates real last-life deaths into0934; ordinary life loss and demo retain093E.
0934 hides actors and sets4FD0=0. State5's dispatch word06CC enters HIGH B957;
its first invocation draws the offer through B92A. Drawing is separated from
the existing expensive pellet-save IRQ. Later invocations handle inputs and
the60-video-tick divider. Zero reaches092B/state6 and original0940. Accept
sets state9 without swapping players, using native0988 and saved240-bit dots.
Before that handoff, B992's CALL B9B7 retires the offer and uses native2B0B
to select4E80 or4E84. It clears all four packed-BCD bytes, leaves the
separate extra-life flags4FDA/DB intact, then tail-jumps native2AAF to redraw the
accepting player's eight score cells. It never calls the scoring/extra-life
award path or touches4E88 high score. This16-byte helper occupies existing
read-audited padding B9B7-B9C6, within the original continue allocation.
Relative to its preceding build, the score-reset portion changes only19 bytes
in physical6J: the three-byte call and16-byte helper. All other chips match.
The saved-maze enqueue at B8B6 now tail-jumps B9C7 to blank4033, the native
credit ones digit in the gap left of lives. It restores the caller's AF and
queues the original task00/01. Native life drawing replaces the tens digit
at4034. This also clears the gap when a timed-out player hands off to their
opponent; the credit counter and all scores remain untouched. The ten-byte
tail uses the remaining audited padding B9C7-B9D0, before maze data B9D2.
No executable RAM, new tasks, hardware latch, interrupt masking or larger
physical chips are required.

Three existing unused work-RAM bytes above the downward-growing4FC0 stack
are allocated:4FCF seconds,4FD0 divider,4FD1 previous Start bits. New-game
BE9B clears15 bytes4FC3..4FD1 instead of12.02DF calls BA80, which guards
mode3/state5, resets an active offer, preserves BC/DE/HL and restores the
displaced LD A,(4E6B) before native coin-to-credit arithmetic.

Only physical CPU6E and6J change. HIGH6J B92A-B9D1 reuses inactive diagnostic
text copies; BA4F-BAE1 reuses the inactive pellet-data copy. Independent LOW
U7 diagnostics and Easter-egg data are unchanged. Physical390A-3929 failure
text,3AE2-3AF3 startup stack table and3AF4-3B07 renderer remain exact. All
graphics, PROMs, maze geometry, fruit tours and other CPU chips stay exact.
No existing game feature was removed.

The retained source-built complete package under build/continue-baseline
was audited from cold boot with tools/test_continue_allocation.py. There
were zero high-copy or corresponding disabled-bank reads in36375
board/attract/all-scene frames,446172 fruit frames (288 full lifecycles) and
3361 service frames. The source build pins the allocation, entry hooks,
timer constants, input gate and displaced coin instruction. Reproducible
variation comments are in AnnotateMsPacManContinue.java.

## Validation and limits

Run python tools/test_continue_screen.py, also --installed. Cases exercise
both players, native/hybrid/rotated stages and stage54 death, full timeout,
coin resets/held coin/partial coins, BCD credit boundaries, wrong/held Start,
free play, repeated continues for both players, sequential two-player offers, service and
ordinary-life/demo exclusions. Compare physical chips/assets against the
saved source-built predecessor. The stage54 victory itself is covered by
test_act6.py and natural/rack54-board checks. Continue IRQs must fit within
one50688-cycle video frame; separately compare the pre-existing dot-save
IRQ with the retained predecessor instead of attributing its existing
overrun to the new UI. Reports include both measurements and stack bounds.
Each scenario seeds distinct nonzero scores for both players and high score;
acceptance must zero only the three selected score bytes and the visible
header, preserving the opponent, high score and both extra-life flags. The
zero must survive the saved-maze/READY redraw. Repeated continues reseed a
nonzero score to prove each accepted credit resets it again.
Check blank credit-gap cells throughout READY and active gameplay, including
the handoff after timeout. The two-player case starts with one credit: P1's
timeout leaves it available, then P2's accepted continue spends exactly that
one credit. Check the real counter before any P2 fixture setup.
Then end P2's solo run and require final game over without reviving P1.
Press the other Start during both players' timeout offers; it must have no
effect, including P2 Start while P1's offer still has one available credit.

Also run source-only unit/build checks, HUD/question-mark icons, board/rack
starts, rotated saved dots, intermissions/finale, ghost/bonus and attract
regressions. The normal build validates/deploys the exact full merged archive.
These are scripted emulator checks, not complete interactive gameplay/audio
or physical hardware timing validation. Board revision, chip type/pinout and
programmer configuration remain unresolved for physical installation.

## Returning-eyes visual regression

The reported post-continue ghost-body artifact reproduces when an already
eaten ghost is returning and a second energizer is followed by another ghost
contact in the same movement slice. Native1AA1 wrote frightened1C artwork to
every ghost;1509 then skipped the ordinary frame refresh during the score
popup. Existing eyes kept moving through1094..10B4 with palette19 and the
wrong frightened outline. Continue was the context, rather than the cause.

Historical controls reproduce27 wrong-body frames in both the retained
pre-contact-fix variation and the source-built unchanged speedup reference.
Native08EB/08EE runs1017 twice before the frame refresh, so1039/103C in
the second slice can start the popup after a first-slice energizer even
without our additional1047 checkpoint. This is a pre-existing timing edge
case; the earlier ghost lifecycle tests stopped when the first eyes began
returning and did not overlap that return with another energizer/capture.

The16-byte1AA1..1AB0 sprite reset now calls existing state-aware154B with
native cabinet orientation, preserving BC/DE. Returning ghosts keep20..27
directional eyes; living ghosts become frightened. Native palette writes,
eye-color pass0BD6, score pauses, movement and regeneration are retained.
Only physical6F plus its two native startup checksum bytes change from
build/ghost-eyes-baseline. No additional ROM space, RAM or art is used.

test_returning_eyes.py exercises real continues, two native energizer
pickups, both eaten pauses, home entry and regeneration, checking logical
art/palettes and observed hardware sprite writes. The full matrix includes
all four ghosts, both players, native/hybrid/rotated presentations and late
speed tiers. The fixture seeds board1's720-tick frightened interval on later
stages that intentionally have no useful blue time; production rules remain
unchanged. --quick --reproduce-only requires the preserved source-built
pre-fix package and must observe body frames; repaired runs require zero.
Use --reference to reproduce all four ghosts on the source-built unchanged
speedup package without continuing, confirming the defect predates our changes.


The latest caption layout is generated from asm/high-scores.asm. Its allocator
also owns the continued-screen text/BCD writer. See docs/HIGH_SCORES.md for the
additional source-built orphan-text audit and shared code changes. Current
source-built CPU offsets and the exact caption metadata are verified at build;
all graphics, color PROMs and attract challenge text are retained.


Current caption code and text are generated from asm/high-scores.asm. See
HIGH_SCORES.md for its additional orphan-text audit and shared BCD writer.
Both graphics ROMs, both color PROMs and the attract challenge text are retained.
The legacy two-chip change description above records the original continue
feature; the current HSS/caption module spans six CPU chips.
