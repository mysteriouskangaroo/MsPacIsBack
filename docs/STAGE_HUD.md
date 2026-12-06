# Stage bonus, stage number and wider meters

The bottom HUD keeps five full-size spare lives, widens both meters by one
8-pixel cell, and replaces the five-fruit history with one full-size stage-bonus
icon and a two-line STAGE/01-54 label. It stays upright on rotated boards.

| Region | Upright pixels |
| --- | --- |
| Five life slots | x0-79, y272-287 |
| Left gap | x80-87 |
| Speed meter | x88-119; 21-pixel track, last three columns blank |
| Energy meter | x120-151; 24-pixel track, icon's first three columns blank |
| Right gap | x152-159 |
| One bonus icon | x160-175, y272-287 |
| Icon/label gap | x176-183 |
| STAGE | x184-223, y272-279 |
| Two-digit stage | x192-207, y280-287 |

Both meter artworks remain vertically centered at y276-283. The six black
columns between their visible artwork are x117-122. Speed fills8/13/18/21
pixels for the existing33/50/60/70% tiers, preserving the prior approximate
fractions after widening. Energy uses floor(full4DBD/30), limited by the
24-pixel track:6/5/4/3/2/1/0 seconds give24/20/16/12/8/4/0 pixels. The actual
movement and frightened-duration rules do not change.

## Source and call flow

Initial task1B and difficulty070E still enter22FD. Its original attract/service
gate stays exact. Enabled2BF4 ->8793 ->8150 calls38DE to select fixed
fruit/palette pairs at8060 for stages1-9, or marked pairs at38ED for stages10+.
Later stages cycle question-mark apple, pear, banana and Galaxian maxima,
independent of remaining energizers.2BFD draws one quartet at4008/09 and4028/29;
80F0 retains the native full-size fruit and changes only its question corner.
0FF1 recognizes Galaxian palette pointer38F4 and817A paints that corner white.
2C13 jumps38F5 to draw the stage heading and number.

The HUD never samples or changes gameplay RAM. Release875F still calls9504
before8033/8128 to sample remaining energizers and choose the actual moving
fruit. Awards, both thresholds, independent route randomness, expiry and sound
remain unchanged. The stage icon communicates the original marked maximum.

The energizer-only load at1A70 CALLs38D6. The helper preserves BC, queues the
existing1B/00 HUD task and returns through81E8, which performs the displaced
LD HL,(4DBD). Native frightened setup then continues at1A73. There is no
per-frame polling, new persistent RAM or extra interrupt enable/disable.
An active fruit keeps its sampled award; the marked stage icon stays fixed.

38F5 reuses the five native letters inside ALL54STAGES? at3CE9. Stage digits
come from the overall4E13+1, using native binary-to-BCD2C44. The actual game
ends at54. Direct font-cell entry B668 avoids the meter lookup for letters
and digits, so the entire HUD is present from first READY, including restarts.

All five ordinary intermissions retain the existing2C2E gate and clear both
HUD rows through native2C19. State24 restores the display. Final game-over
0500 now clears4002-4012/4022-4032 and their colors,68 writes total, before
the unchanged credits writer. Life cells start at4014 and remain untouched.

## Physical storage and evidence

The existing readable decoded U7 module act6-overlay.asm now ends at390A
(242 bytes total from3818). Act6's handoff still RETs at38D5; the new helpers
use38D6-3909, preserving native diagnostics390A. The source-built predecessor
under build/stage-hud-baseline is audited with:

```powershell
python tools/test_fruit_table_allocation.py --stage-hud
```

The pre-change audit observed zero reads of that range across36375
boot/attract/all54-board/all-scene frames,446172 fruit-route frames (288
lifecycles) and3361 service frames. Positive selector controls accompany the
board/fruit flows. These are bounded observations, not proof of every path.

Only four already-owned centered-meter tiles change in5E:2B/AC provide the
two-pixel five-column speed cap;2C/AD provide a four-pixel energy partial.
Original instruction-meter art, native fruit/font/wall/sprite pixels and all
PROMs stay exact. Physical CPU6E/6F/6H/6J/U5/U7 change; U6 stays identical.
Chip capacities, startup checks and daughterboard scrambling remain required.

Focused tests are test_stage_hud.py and test_hud_meters.py, each normally and
--installed. The former covers1728 combinations of54 stages, both players
and all16 live energizer masks, plus108 native energizer/task refreshes.
This explicitly guards1440 later-stage question-mark cases and90 later-stage
refreshes, all four marked fruit types and their exact corner palettes;
the latter checks540 board/meter states, actual opening/restart READY,
68-write game-over cleanup, exact meter pixels and unchanged attract art.
Run board starts, rotation, intermissions, bonus and speed regressions too.
These scripted MAME checks do not establish complete interactive gameplay,
physical board compatibility or hardware timing.
