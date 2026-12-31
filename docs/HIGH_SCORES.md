# Five best players

The working source adds five ranked scores with three-character initials, using
the current character font, a one-cell back arrow and original color PROMs. The table appears for ten
seconds after the attract instructions. Both players keep their existing
score headers; the saved top score is restored into the native high-score header.

Initials entry follows an expired/declined last-life continue, or Act6 after
board54. A score must beat an existing entry; later ties follow earlier ties,
and tying fifth place does not displace it. Up/down chooses a blank or A-Z,
wrapping in
both directions. On letters two and three, a back option
is also selectable (immediately after blank, or Down once from A). Press either Start on it
to return one letter and edit it; the skipped slot becomes blank. The first
letter has no back option. A blank is saved as native space40. The current
player's initials can be confirmed with either fresh Start button. The selected letter blinks. After60
seconds the current initials are accepted; a pending back marker becomes a blank. Returning to earlier letters never resets the deadline.
Initials entry never charges a credit. Accepting a continue first saves that run if it qualifies, using three blank
initials. It then skips initials entry and resets the current-player score to
zero. A later lower score cannot remove the earlier higher entry; the native
high-score header remains unchanged. This applies to either player and every
accepted continue.

After initials, the final score returns before the native player/game-over
handoff. A retired P1 cannot rejoin P2. P2 can continue alone on one credit;
P2 cannot join a one-player P1 continue. Upright cabinets share the P1 joystick;
cocktail P2 uses the P2 joystick; either Start confirms initials.

## Dallas adapter and startup

The target is Slava Madrit's DS1220 adapter retaining the two original2114s at
4K/4N, with the extra select wire to74LS139 at5L pin10. The matching designer's
[adapter wiring](https://arcade.souzaonline.com/nvram.html) ties A10 low and
selects the additional1KiB RAM window at4800-4BFF. His
[kit documentation](https://arcade.souzaonline.com/4n1hack_3.htm) identifies
Madrit's adapter as a supported implementation. This is an added SRAM window,
rather than battery backing the ordinary work-RAM bank.

The table uses4B00-4B26, away from native tunnel-coordinate accesses near4800.
The actual adapter's decoding/installation and retention still need checking
on the physical board. Install this project's integrated program chips; the
seller's generic replacement6E would replace this game's program.

| Address | Contents |
| --- | --- |
| 4B00-4B22 | Five entries: four little-endian packed-BCD score bytes, three native-font initials |
| 4B23 | Eight-bit sum of the35 payload bytes |
| 4B24 | Unused byte, retained |
| 4B25-4B26 | `HQ` format signature |
| 4C44-4C66 | Session working copy |
| 4C67-4C6E | Eight temporary score glyphs |
| 4FDA-4FDB | P1/P2 extra-life-earned flags, formerly the fourth score bytes |
| 4FD2-4FD9 | Entry flag, character index/pointer, frame timer, previous joystick, repeat counter |
| 4FDC | Previous Start bits, captured explicitly at entry |

**Startup never writes the persistent table**, including when its signature or
checksum is invalid. Valid data loads after the unmodified native RAM test and
work-RAM clear. Missing/corrupt data gives an empty working table. A completed
entry invalidates the signature, writes payload/checksum, and publishes the
signature last. A power interruption during that short save can invalidate
the table; an invalid record is ignored on the next boot.

Without the adapter, including stock MAME's unmapped4800-4BFF, the same ROMs
provide a table for the current powered session. Persistence on BitKit2 or
other hardware depends on that hardware exposing the added SRAM window.

### MAME persistence

The normal MAME Ms. Pac-Man driver does not expose this Dallas SRAM window as
RAM or an NVRAM device. Selecting `-nvram_directory` alone therefore does not
persist this game's table; the current launcher supplies that directory but
does not install a persistent adapter model.

MAME's [hiscore plugin](https://docs.mamedev.org/plugins/hiscore.html) saves
scores to `.hi` files. Its stock Ms. Pac-Man definition does not describe our
five-entry table or shifted eight-digit display. Do not enable that unchanged
definition for this custom game as a five-score save solution. It saves the
native high-score bytes and older screen locations, not35 bytes at4C44.

A companion MAME Lua adapter can instead expose the existing39-byte4B00-4B26
save block and back it with a disk file. Loading before the ROM's startup
validation and saving completed HQ/checksum transactions would preserve the
five scores, initials and blank continued-run entries without changing ROMs.
The existing HSS tests already model that adapter with file-backed fixtures
and verify fresh-process reloads. This is test infrastructure, not an enabled
interactive save feature. Physical cabinets still require their save hardware.

### Retained header when starting a new game

The reported older-game symptom distinguishes stored state from display: a
retained score can remain in4E88 while its digits are erased. In the current
version, new-game2AE2 calls HEADER to draw the native label and explicitly
render all four high-score bytes through2AA7. Clearing player scores at2AE5
then touches4E80-4E87 only. A new lower score need not exceed the high score
to make that header visible.

`python tools/test_freeplay_attract.py --installed --high-score-header` seeds
a retained12,345,670, deliberately blanks all eight displayed digits, then
starts through the actual paid/free-play controls. Eight cases cover1P/2P
starts from the paid credit page and free-play intro/help/demo. Each checks
the unchanged score in RAM, the correct digits and visible palette0F in READY
and active play. All eight pass on the unchanged v2.0.4 archive. The ordinary
nine no-seeding attract/start cases pass separately. This is focused emulator
regression evidence, not a reproduction of the unidentified older hardware ROM.

## Program space reclaimed

The seven CPU images remain26,624 bytes in their original chip sizes. The HSS
module emits954 bytes of code/text within963 reserved bytes (including the
16-byte in-place continue reset); remaining tails
are zero padding. Only one16-byte5E arrow glyph changes; color and sound PROMs stay exact.

| CPU allocation | Retired contents |
| --- | --- |
| 039E-03AF,03B8-03C7 | Obsolete Pac-Man large-actor helper;039D now returns;03B0 trap preserved |
| 0580-0584,0593-05E4 | Unused Pac-Man name/demo helper bodies |
| 1690-16AF,16B8-16D5,16E0-16F6,1700-171C | Bypassed Pac-Man sprite-body tails; live Ms. overlays and16F7 prefix preserved |
| LOW U7 37C7-37FC | Unused BONUS PUCKMAN/old copyright records |
| LOW U7 39D2-3A4E | Unused Japanese/alternate ghost text |
| LOW U7 3D34-3D3B,3D55-3D66,3D76-3D85 | Orphan bonus-text tail, redundant copyright terminator, unused MAD DOG/KILLER alternatives; retain complete active draw/erase records |
| LOW U7 3D95-3DA4 | Old starring record; text pointer33 already targets B630 |
| 0474-0478 | Retired tail after the0471 high-score/help gate jump |
| HIGH6J BB30-BB7F,BB90-BB9F,BBB0-BBFF,BC80-BCDD | Duplicate original Pac-Man sound/music data |

No live feature is removed. Actual enabled LOW U7 sound/music stays identical.
The clearing cue's live HIGH BB80-BB8F/BBA0-BBAF data, native cocktail sprite
flips at15B4-15E5, hidden-message data, diagnostics and startup grid remain.

Relative to the pre-HSS build, the changed physical program chips are **6E,
6F,6H,6J,U5,U7 and5E**. U6,5F,4A,7F and both sound PROMs stay byte-identical. Only5E glyph85 changes.
The normal build tests/deploys the flat `mspacman.zip`; this work does not
automatically create a numbered physical release.

## Verification and limits

`tools/high_scores.py` assembles readable `asm/high-scores.asm`, verifies every
generated physical source byte and its enabled-bank mapping, and rejects
overlaps or allocations outside the reviewed islands. CPU validation reads no
original CPU ROM. Native even/odd startup checksum compensation remains enabled.

The retained source-built predecessor audit covers36,375 cold-boot/attract/
54-board/all-scene frames,446,172 frames for288 fruit tours, and3,361 service
frames. It observes no reads of the reclaimed HIGH copies. Native startup
reads, the deliberately retired039D guard, and ROM-data PRNG reads are classified
separately. Work-RAM candidates have only native startup-test/clear writers.
Original evidence is under `build/high-score-allocation-v5/`; extended v8
covers3D00-3DA4. It rejects the live bonus/copyright and Blinky/Pinky records.
The fruit fixture clears working RAM on the host for each isolated tour; its
exact writes are classified separately from native CPU writers.

Run `python tools/test_high_scores.py`, then `--installed`. Tests use the exact
packaged ROMs, real joystick/coin/Start inputs and controlled game-state seeds.
They cover sorting/ties, both players, accepted/declined continues, P2 solo on
one credit, absent/blank/corrupt SRAM, service restart, a fresh-process power
cycle, cocktail input selection, idle entry and natural board54 completion.
The optional SRAM fixture models the actual additional hardware; the no-adapter
case uses stock MAME's normal address map.

Screen clear/text setup and row drawing use separate IRQs. Act6 queues state6
and returns before qualification, so finale cleanup and initials setup do not
share an IRQ. The existing continue, finale, attract, board-start, sound, grid
and package regressions remain relevant. Emulator checks and bounded interrupt
measurements do not establish physical adapter retention, hardware timing or
complete interactive play.


## Eight-digit display and continue cancellation

All player scores, the native high score, final scores and table records use
four packed-BCD bytes. The range is0?99,999,999; rollover moves to100,000,000.
Award values, extra-life thresholds and once-only behavior remain unchanged.
Rows reserve eight right-aligned score cells, with spaces instead of leading
zeroes; an empty score displays0. The14-cell rank/score/name block is centered
at x112. Initials controls read `UP/DOWN: CHANGE LETTER` and
`1P/2P: ENTER LETTER` on separate lines. The white countdown is centered
below the heading at x104/112,y72. It saves the current initials automatically
at zero; input does not restart the60-second deadline.

At a continue, **Start = YES** and **Up + your Start = NO**. The screen shows
both instructions. Cancellation needs a fresh matching Start edge, costs no
credit and proceeds to initials if the score qualifies. The other player's
Start cannot cancel. Upright cabinets share the P1 joystick; cocktail P2 uses
its own joystick. Coin countdown resets and ordinary Start acceptance remain.

The wider record format uses the `HQ` version signature at4B25/26 and checksum
at4B23. Older six-digit `HP` records are not loaded as the wider format; the
first completed entry saves the new format. Startup never writes either format.
The byte at4B24 remains untouched.

Two additional source-reviewed gaps hold small tails:2537-253C is skipped by
the existing door-color JPBE74 (return253D), and HIGH B3F9-B3FF is after the
Act6 clear's JP2400. Native score routines2A89-2AA6,2AAF-2ABD and2B33-2B3B
are rewritten in place for their existing roles. The source verifier also
checks enabled U5 overlay operands and preserves the diagnostic/bank traps.

Installed-game tests cover visible countdown at every tick, exact zero timeout,
eight-digit rows, carries through1,000,000 and10,000,000 using actual awards,
both players/cabinet modes, cancellation, accepted continues and SRAM power
cycles. Continue, finale, score-award, startup-grid and all54-board tests supply
separate evidence. These remain emulator checks, not physical adapter or board
timing/retention validation.

Blank/back verification uses real Up/Down and both Start buttons for both
players and cocktail P2, revisits both earlier positions, checks first-letter
wrapping, preserves blanks across a fresh-process adapter-model boot, and
times out while back is selected. The user clarified that only4A/7F are immutable.5E/5F may change; the current
implementation changes only glyph85 in5E, with all other artwork preserved.

## Player score spacing

Both eight-digit player score fields are inset one character (8 pixels) to the
left: P1 starts at43FD and P2 at43EA. Initial drawing, score updates, continue
redraws and the finale's header copy share these positions. The high-score
digits also move one character left, starting at43F3. All three labels keep
their existing positions.


The longer controls fit by sharing the existing cell-advance routine, keeping
blank separator cells from the initial clear, and using the native four-byte
fill for accepted continues. Startup2359-2361 already clears the session table
and native score bytes, so the extra working-table clear was removed. The
optional Dallas SRAM is still never written on boot. Checksum accumulation
shares the callers' known zero accumulator. No additional live feature or
text was removed for this layout.


The current continue captions are implemented in the same readable module.
Its byte count is reported by high-scores-structure.json (currently954
emitted bytes in963 reserved bytes). The two-digit BCD output is shared by
initials and continue clocks; header, joystick and insertion tails are inlined
where they remove jumps. Continue edges use the same press/hold semantics;
coin reset uses one word store while preserving HL.

The user approved removing two title exclamation marks and the help sheet's
three exclamation marks, and chose to keep CAN YOU BEAT / ALL54 STAGES?.
Unused alternate-name PUCKMAN39A3-39AF and OTTOMEN3E4F-3E5B provide26 bytes.
The retained source-built allocation-v9 audit observed no reads of these
records in36375 board/attract/scene frames,446172 fruit frames and3361 service
frames. Diagnostic instructions begin at3E5C and remain intact. Both color PROMs remain byte-identical; the later arrow exception changes only5E glyph85.


Holding Up or Down now changes once immediately, waits24 video ticks (0.4s),
then changes every6 ticks (0.1s). Reversing direction moves immediately and
restarts the delay. Release stops scrolling; short taps still change one
letter. Start remains edge-triggered, so holding it confirms only one letter.
The absolute60-second entry deadline is unchanged, including during a hold.

The counter uses4FD9 adjacent to the previous joystick at4FD8; the previous
Start byte moves to4FDC and is explicitly captured at entry. The retained v9
write audit already covered4FDC and recorded only native RAM-test/clear writes
at3050/30CB across all three scenarios. Both per-player life flags remain at
4FDA/DB. No persistent-memory format change or SRAM initialization was added.
The module fits954 emitted bytes in its existing963 reserved bytes; the
letter-selection branches share one block, and small input tails use existing
owned islands. No screen text or artwork was removed to fit repeat scrolling.


Coin handling and clearer back selection
--------------------------------------

Either fresh1P or2P Start edge confirms one letter, including for player two
and cocktail cabinets. Simultaneous starts count once; holding a button does
not repeatedly confirm. Continue offers still require the correct player
button and preserve all existing eligibility and credit rules.

Selecting back shows a single left-arrow glyph in the active initial cell.
There is no separate BACK caption. The centered5BESTPLAYERS heading and
UP/DOWN: CHANGE LETTER /1P/2P: ENTER LETTER controls are restored. The module
uses954 of963 reserved bytes; the simpler inline selector frees program
space. Either Start still confirms, coins update during entry, hold repeat
and the absolute sixty-second deadline are unchanged.

The user explicitly permits5E/5F modifications; only4A/7F are immutable
because those color PROMs use different chip types on the Ms. Pac-Man board.
The arrow occupies16 bytes in5E glyph85;5F is unchanged. It uses existing
font pen3 and each row's existing palette, so it needs no color PROM change.
The original85 bitmap is guarded before replacement, and validation permits
no other5E differences from the approved high-score baseline.

The retained source-built allocation-v9 audit recorded zero rendering writes
of85 across36375 boot/54-board/all-scene frames,446172 frames for288 fruit
tours and3361 service frames. Only native RAM-test pattern stores3050 are
excluded. Native marquee code3ED0-3F7E is unchanged; its odd phases initialize87/87/8A/81/81/84 and the even phases decrement
those once, then write88/88/8B/82/82/83. The last writer at3F7C uses83,
leaving85 unused. Build guards pin these writers/decrements, so a future
marquee correction selecting85 requires a different arrow allocation. This is bounded
emulator/source evidence, not exhaustive physical-board validation.

The coin bug was a stale display: the native IRQ still debounced and converted
coins after the initials handler returned, but that handler never redrew the
credit counter. Each initials tick now calls native2BA1 to redraw CREDIT or
FREE PLAY, without drawing a separate caption. Native0267/02AD remain the only coin
processing calls. Input tests cover held and repeated coins, both players,
BCD9 to10 and two-coins-per-credit, without changing letters or resetting the
absolute sixty-second deadline. The screen can trail the native coin update
by one video tick because coin processing follows the UI in the IRQ.


The selectable order is blank, left arrow, A through Z on initials two and
three. One Down from A selects the arrow; another selects blank. Up from
blank selects the arrow, then A. Z/blank still wrap in both directions.
The first initial remains blank/A-Z with no back option. The entry clear/title
now shares the attract helper; the centered heading drops THE to keep the
new selector in the same963-byte program allocation. Full controls remain.
The module emits954 bytes; the arrow artwork and original4A/7F are unchanged.

## Scores before continuing

B992 calls the existing B9B7 reset hook. It now invokes CONTINUE_SAVE before
clearing the accepting player's four BCD score bytes. The shared callable
FIND_SETUP/INSERT/COPY ranks the completed run: carry returns no qualifier;
success returns the initials pointer and three-character count. The accepted
path writes40/40/40 (three spaces), then PERSIST publishes the same checksummed
SRAM transaction as completed initials. The native2B0B selector clears carry
for either player; the copy preserves it. Nonqualifying scores write nothing.

Afterward, only the accepting score is cleared. Native2AEC redraws both
existing score fields without clearing their RAM;2AE5 must never be called
here because it clears both players. The high-score header, opponent, life
flags, credit cost, stages and continuation ownership remain intact. A later
final run still gets initials if it qualifies, including a lower or tied run.
Earlier ties remain ahead and a tie for fifth does not qualify.

The change uses954 of the existing963 bytes, with no extra RAM or artwork.
Shared persistence, countdown and caption tails make room; no feature was
removed. The exact320-to310 regression is tested for each player, with and
without modeled SRAM; larger, repeated, tied and nonqualifying runs and a
fresh-process reload also check that the earlier blank entry survives.
