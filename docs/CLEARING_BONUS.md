# Timed clearing bonus

Natural clears earn10000 points at zero elapsed time, decreasing linearly to
zero at90 game seconds, rounded to the nearest10.30/45/60 seconds award
6670/5000/3330. The native convention is60 video ticks per game second.
The display shows whole seconds; score rounding uses the entire frame count.
Saturation at65535 frames prevents wraparound and displays1092 sec.

READY, death animation and native ghost-eaten popup pauses do not count.
Ordinary play and energizer time count. Both players retain independent time
across deaths/player changes. Only a new game or that player's next board
resets it. Rack-test advances receive no award or cue.

## Presentation and audio

Two upright rows show actual values, for example `45 sec` and `5000 pts!`,
with an empty row between. Compact lowercase white3x5 units fit the six-cell
house interior. Normal digits retain their font;10000 has a compact endpoint.
The anchors follow the rotated house without rotating text. Eight30-frame
half-flashes hold results for240 ticks, about four game seconds.
The pre-flash handoff is12 ticks instead of120. The readout appears on the
first flash and stays white throughout both white and black maze phases.
HIGH SCORE and the other top-of-screen text remain intact.

Positive awards play two ORIGINAL Pac-Man dot effects; zero plays the
ORIGINAL Pac-Man death effect. Physical6J retains these definitions, which
differ from the enabled U7 Ms. Pac-Man definitions. The existing sound hardware
synthesizes the effects; no samples, waveform-clock edits or sound-PROM changes
are needed. The channel3 selector uses the original table only for this cue.

| Effect | Physical6J / CPU mirror | Eight parameter bytes |
| --- | --- | --- |
| Dot0 |3B80 / BB80 |42 18 FD 06 00 01 0C 00 |
| Dot1 |3B88 / BB88 |42 04 03 06 00 01 0C 00 |
| Death |3BA0 / BBA0 |41 20 FF 86 FE 1C 0F FF |

The engine prioritizes request bit1, then bit0; death uses bit4. Ownership
ends after the request mask drains, restoring ordinary Ms. Pac-Man effects.

## Source and allocation

Assembly comments and `AnnotateMsPacManClearingBonus.java` record native
callers, pauses, player exchange, scoring and sound selection in canonical
and variation Ghidra projects. `GAME_RULE_TRACES.md` connects those traces.
06BE runs once/frame;1017 movement runs twice. Both base08E5 and enabled U5
81DD latch natural completion.09EC wraps the native color-task enqueue and
consumes the latch before awarding. Preserve09EA's direct black-flash entry
and the caller's BC0102/BC0100 parameters. Repeated flashes and rack skips
cannot award again. A bounded16-step division
implements `10*floor((5*max(5400-frames,0)+13)/27)`. Native2A65 BCD scoring
retains extra life/high score;10000 uses two5000 updates, including native
sequential rollover/high-score semantics.

RAM4FC3/4 and4FC5/6 are player clocks;4FC7 clear latch;4FC8-CC formatting;
4FCD sound ownership. All lie above initial SP4FC0, which grows downward.
Code occupies retired low6E0420-045E/051F-057B and HIGH6J B713-B7CA, plus existing
padding B54E-B57F/B8BB-B909/BE9B-BEBD. The maze generator now stops at38BB.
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
build archive and recorded clone-local overrides, checking hashes before/after.
6039 isolated cases cover every frame through5400, later/saturated values,
all pause/mode gates, both players, four orientation/board boundaries, score
carries/rollover/extra life, duplicate entry, the two lowercase rows,10000,
resets, sound ownership and exact emitted white glyph pixels.

The main-loop scenario starts a two-player game and exercises a native
ghost-eaten pause, two death/READY/player handoffs and18 natural completions.
It verifies timer retention/exclusions, score awards, one-shot cues, original
Pac-Man parameter loads, sound-register activity,240 actual flashing frames,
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
