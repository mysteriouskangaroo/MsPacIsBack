# Timed clearing bonus

Natural clears earn7500 points at zero elapsed time, decreasing by100 points
per completed game second to zero at75 seconds, in whole100-point steps.30/45/60 seconds
award4500/3000/1500. The native convention is60 video ticks per game second.
The award uses the same whole seconds as the display: every time from17.000
through17.983 game seconds displays17 sec and awards5800;18 sec awards5700.
Saturation at65535 frames prevents wraparound and displays1092 sec.

READY, death animation and native ghost-eaten popup pauses do not count.
Ordinary play and energizer time count. Both players retain independent time
across deaths/player changes. Only a new game or that player's next board
resets it. Rack-test advances receive no award or cue.

## Presentation and audio

Two upright rows show actual values, for example `45 sec` and `3000 pts!`,
with an empty row between. Compact lowercase white3x5 units fit the six-cell
house interior. Normal digits retain their font; the7500 maximum fits the ordinary four-digit row.
The anchors follow the rotated house without rotating text. Eight30-frame
half-flashes hold results for240 ticks, about four game seconds.
The pre-flash handoff is12 ticks instead of120. The readout appears on the
first flash and stays white throughout both white and black maze phases.
HIGH SCORE and the other top-of-screen text remain intact.

Positive awards play three repetitions of the ORIGINAL Pac-Man dot effect; zero plays the
ORIGINAL Pac-Man death effect. Physical6J retains these definitions, which
differ from the enabled U7 Ms. Pac-Man definitions. The existing sound hardware
synthesizes the effects; no samples, waveform-clock edits or sound-PROM changes
are needed. The channel3 selector uses the original table only for this cue.

| Effect | Physical6J / CPU mirror | Eight parameter bytes |
| --- | --- | --- |
| Dot0 |3B80 / BB80 |42 18 FD 06 00 01 0C 00 |
| Dot1, repeated3 times |3B88 / BB88 |42 04 03 06 00 03 0C 00 |
| Death |3BA0 / BBA0 |41 20 FF 86 FE 1C 0F FF |

Positive awards request bit1 alone. Only BB8D's repeat count changes from1
to3; the original dot waveform, frequency sweep, six-tick duration and volume
remain. The engine restarts that full sweep twice, producing three chomps.
Death uses bit4 with all eight original Pac-Man parameters unchanged. Ownership
ends after the request mask drains, restoring ordinary Ms. Pac-Man effects.
Native scoring and extra-life awards remain intact. If a clearing bonus earns
a life, channel1 request bit0 queued by2B3F takes priority: B8FF returns no
competing dot/death request, and the original Ms. Pac-Man extra-life jingle
plays. Otherwise the selected clearing cue plays. Ordinary gameplay also
retains its extra-life jingle.

## Source and allocation

Assembly comments and `AnnotateMsPacManClearingBonus.java` record native
callers, pauses, player exchange, scoring and sound selection in canonical
and variation Ghidra projects. `GAME_RULE_TRACES.md` connects those traces.
06BE runs once/frame;1017 movement runs twice. Both base08E5 and enabled U5
81DD latch natural completion.09EC wraps the native color-task enqueue and
consumes the latch before awarding. Preserve09EA's direct black-flash entry
and the caller's BC0102/BC0100 parameters. Repeated flashes and rack skips
cannot award again. A bounded16-step division
implements `100*max(75-floor(frames/60),0)`. The bounded code divides positive
remaining frames upward by60, then multiplies by100; this matches flooring
elapsed seconds and prevents partial-second deductions. It fits the existing
B8BB-B8DB allocation and preserves the shared B8DC divider entry and all
downstream addresses. Native2A65 BCD scoring
retains extra life/high score; every award up to7500 uses one native update,
including the ordinary carry and rollover semantics.

Historically, the5000-maximum follow-up changed only physical6J offsets08CD/08D1: rounding
bias13->27 and divisor27->54. Code locations, instruction lengths and the
fixed16-step divide stayed intact. The obsolete10000 display branch has since
been reused by Act6;7500 still fits the native four-digit award. Historical evidence
is in `../src/mspac-is-back/build/clearing-bonus-5000-verification.json`.

The initial7500/75-second update is recorded in
`../src/mspac-is-back/build/rules-7500-verification.json`. It changes only
physical6J relative to its retained source-built predecessor, including the
new one-second energizer tier on boards19-36. The existing centered four-pixel
meter segment shows that duration; all graphics and PROM images remain exact.
Its initial nearest-ten calculation was corrected to whole100-point steps;
`../src/mspac-is-back/build/bonus-100-step-verification.json` records that fix.

RAM4FC3/4 and4FC5/6 are player clocks;4FC7 clear latch;4FC8-CC formatting;
4FCD sound ownership. All lie above initial SP4FC0, which grows downward.
Code occupies retired low6E0420-045E/051F-057B and HIGH6J B713-B7CA, plus existing
padding B8BB-B909/BE9B-BEBD. B54E now jumps to its unchanged subtraction
formatter at HIGH BB08-BB2D, with divisors at B551-B55A; the help-screen
message uses the reclaimed text bytes. The maze generator now stops at38BB.
The retained, now-unreachable compact10000 text lives at BCF9-BCFD, in the seven bytes of
zero-read padding after the fruit helper. B8FF-B909 now holds the clear-only
sound-priority selector; the fruit helper and silent streams3CDE/3CDF stay intact.
U7 text, raw36A5 pointers, diagnostics, sound tables/terminators, sprite RAM
and decoder traps remain intact. The channel3 sound-table hook is2D2E.
Native24D7 fills the whole playfield's color RAM before recoloring wall tiles;
24F3 now calls0420 to restore the twelve readout cells to white afterward.
The helper preserves BC/DE/HL and the native A/flags from `LD A,E; CP 1`.
It operates only during gameplay clearing states0F-1D.

Source-built pre-change audits found zero physical6J3713-37CA reads over
37070 board/cutscene frames,66973 fruit frames,3271 service frames and74359
control frames. Glyphs0A-0E/12/13 each had zero writes in the earlier10000
attract-frame/93-board audit. Their original source-built bytes are guarded
in `graphics/clearing-bonus.json`; packaging rejects mismatches. CI assembles
all112 graphic bytes from source without supplied graphics/sound ROM reads.
An additional10000-attract-frame/93-start audit of0420-045E found three
reads at044F, all from native ROM-data PRNG instruction2A30 (reported next
PC2A31), and no
dispatch use. Changing those bytes can change frightened/demo random choices.

Changed physical chips from the preceding variation: **6E,6H,6J,U5,5E**.
Full capacities, physical byte order, daughterboard scrambling and compensated
6E/6F/6H even/odd startup checks remain required. Other chip contents remain.

## Evidence and limits

`python tools/test_clearing_bonus.py` and `--installed` test the exact normal
build and installed full merged archive, checking hashes before/after.
5802 isolated cases cover every frame through4500, later/saturated values,
all pause/mode gates, both players, four orientation/board boundaries, score
carries/rollover/extra life, duplicate entry, the two lowercase rows,7500 maximum,
whole-second boundaries including every fraction of17 seconds and awards ending in00,
resets, sound ownership, priority clearing-earned life jingles, retained
ordinary extra-life jingles, and exact emitted white glyph pixels.

The main-loop scenario starts a two-player game and exercises a native
ghost-eaten pause, two death/READY/player handoffs and18 natural completions.
It verifies timer retention/exclusions, score awards, one-shot cues, original
Pac-Man parameter loads, exactly three complete dot sweeps per positive award
or one original death cue per zero award when no life is earned, a first-board
threshold-crossing life with its original jingle taking priority, sound-register
activity,240 actual flashing frames,
unchanged readout tiles and white colors on every flashing frame, the retained
HIGH SCORE header, a pre-flash handoff of at most20 frames, and upright/rotated
screenshots. Generated evidence lives in
`build/clearing-bonus-report.json` and `build/clearing-bonus-installed-report.json`;
chip/encoding/startup evidence is in `build/verification.json`.

Broader local regressions cover93 starts/rack skips, maze/dot restoration,
rotations, HUD, palettes, fruit/scoring/popup races, ghost speeds/blinks/
reversals, all intermissions, attract and service entry.40 ROM-free unit tests
also exercise actual SkipPackaging builds without a ROM input directory.

Active and bonus IRQs are sampled separately. A longer death/dot-save path
crosses a frame in the seeded two-player case; that path predates this feature
and remains a hardware timing review item. These bounded samples do not prove
physical timing or safety. Parameter/register checks do not replace listening,
interactive gameplay or service diagnostics. Board revision, chip type/pinout,
programmer configuration and hardware timing need review before burn/install.
