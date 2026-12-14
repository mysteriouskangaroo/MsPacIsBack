# Ms. Pac Is Back rules

Based on the original `mspacmnf` speedup-chip version.

- Ms. Pac-Man retains the original fast-chip movement behavior.
- Free play keeps the introduction, rules screen and demo game cycling.
  Press 1P or 2P during attract mode to start that game immediately.
- Normal roaming ghosts move +33% on boards 1-5, +50% on boards 6-18,
  +60% on boards 19-36, and +70% on boards 37-54, relative to unmodified
  board-1 normal ghosts. The table's 33.33% preserves the existing exact +33%.
  These targets
  cancel the stock board-2/5 speed increases instead of compounding them.
- Blinky retains the original per-board low-dot speed boosts. Tunnels retain
  their proportional slowdown, with the same board-specific multiplier.
- Frightened blue ghosts retain their original, unmodified frightened speed,
  including in tunnels and while flashing. Each ghost's own blue flag controls
  the bonus, so non-blue ghosts can stay fast while others are blue.
- Returning eyes and movement inside the ghost house retain their speed.
- Normal roaming ghosts give four eye and body warning pulses during the final
  96 game ticks (about 1.6 seconds) before a scheduled reversal, even when the
  interval is only 5 seconds. Closed eyes become two 3x2-pixel bars: cyan on
  the red ghost, red on pink, blue on cyan, and violet on orange. Bodies become
  hollow outlines in dark red, dark pink, teal and amber; feet stay visible.
  The first two pulses each use16 closed/16 open ticks; the last two use
  8 closed/8 open ticks, twice the speed. Four blinks take the time of three
  normal blinks. Open frames retain normal eyes and body colors. Foot animation stays native. The warning pauses with the energizer/reversal
  timer and excludes blue ghosts, returning eyes, house movement and cutscenes.
- Repeat eighteen presentations: native Ms. mazes1-4, original Pac-Man,
  four hybrid mazes, then those same nine geometries rotated180 degrees.
  The hybrids are Ms.1 top/Ms.4 bottom, Ms.4 top/Ms.2 bottom,
  Ms.2 top/Ms.3 bottom, and Ms.3 top/Pac-Man bottom. The third hybrid's
  original difficult layout remains unchanged. The second hybrid has two tunnels.
- Maze colors change each board through palettes1D,16,14,07,10,18.
  Palette progression uses the overall board independently of maze geometry.
- Boards1-9 of each eighteen-board cycle are upright;10-18 are rotated.
  Scores stay at the top; current bonus/stage display
  and remaining-life icons stay at the bottom, all upright. Moving fruit and
  actor positions rotate; artwork stays upright and faces travel. Controls stay
  screen-relative. The maze keeps its original center and READY sits above the
  rotated ghost house. Attract/intermissions stay unrotated.
- After board 14, the second Act III becomes ACT 4 MISSY. Junior waits beside
  his parents; the stork reveals a baby girl with a tiny red bow. Original
  animation/timing remain.
- After board 18, the third Act III becomes ACT 5 SURPRISE. The same stork
  delivery reveals a baby-sized Galaga alien, with cyan/orange/yellow art.
  Both older children face outward beside Ms. Pac-Man. The delivered native
  baby stays hidden through the closing pause until the scene clears.
  Junior after board 9 stays original.
- Galaxian follows two banana boards: board9 awards7650 points. From board10, maximum
  bonuses cycle apple, pear, banana, Galaxian. Each eaten energizer lowers the
  next release by one rank; remaining pellets are sampled separately at each
  appearance. Original fruit paths, awards and popup expiry remain.
- Bottom HUD shows one full-size stage-bonus icon and STAGE01-54. The icon
  retains question-mark apple/pear/banana/Galaxian maxima from stage10, regardless
  of energizers remaining; active moving fruit keeps its sampled award.
- Each player's ordinary last-life death offers a10-second continue. An accepted
  coin resets it to10; a fresh press of that player's Start spends one credit
  (free in free play), resets that player's score to zero, restores configured
  lives and resumes the same saved stage/maze/stopwatch. The opponent's score
  and high score remain intact. Timeout hands off normally. Stage54 victory stays final.
- Walls, dots, power pellets, completion totals, fruit routes and ghost scatter
  destinations follow that shared layout selection.
- Overall level, difficulty, fruit selection, palette/intermission progression
  and early-level tunnel slowdown policy are not reset by returning to layout 1.
- Attract, intermissions, frame timers, fruit and animations retain their cadence.
- Below the question-mark fruit explanation, the rules screen shows
  TIME BONUS FOR / COMPLETING LEVELS FAST! in
  the original font and paced reveal sequence.
- Natural clears earn a speed bonus: 7,500 points at zero elapsed time,
  decreasing by 100 points for each completed game second to zero at 75
  seconds. Only whole 100-point increments are awarded: a displayed time of
  17 sec awards 5800 points, including any fraction before 18 sec.
  The timer uses the native 60-tick game second, starts after READY and stops
  on the final pellet. Energizer play counts; ghost-eating pauses, death
  animations and READY delays do not. Each player's time survives deaths and
  player changes, resetting only when that player clears a board.
- The flashing maze's house shows two upright rows with actual values, such
  as `45 sec` and `3000 pts!`, separated by an empty row. Eight half-flashes
  hold the results about four game seconds from the first blink, with white
  text visible through both flashing colors. The pre-blink pause is about0.2
  game seconds. Positive awards play three repetitions of the ORIGINAL
  Pac-Man dot-eating sounds; zero plays the ORIGINAL Pac-Man death sound.
  When the bonus earns an extra life, its original jingle takes priority over
  the clearing cue.
  Ordinary Ms. Pac-Man sounds remain. Rack-test skips earn no timed clearing award or cue. Skipping board54
  still plays Act6 and awards the100,000-point win bonus, like the earlier
  acts in the rack-skip sequence.
- Existing scoring and collision handlers remain in use. Extra ghost movement
  checks contact before and after its additional step.
- Energizer blue time follows the table - native difficulty is obsolete.
  No-blue energizers retain the native reverse-only timer value1, not zero.
- After each new level or life, pursuit begins after240 unpaused game ticks
  (4 seconds of active play), and the first blinks begin at324 ticks (5.4 seconds).
  The first timed reversal follows the full96-tick warning, at420 ticks (7 seconds).
  Later timed reversals use fresh random whole-second intervals:
  27-34 seconds on boards1-5,19-26 on6-9,
  12-19 on10-18 and5-12 on19+. Both endpoints are included; repeats are possible.
  One schedule requests reversal for all four ghosts, continuing until the
  level ends. Energizer effects pause the countdown; their immediate reversals
  do not restart it or draw another interval. Eye warnings follow the actual
  paused schedule and begin1.6 game seconds before each timed reversal.
- HUD speed fills are8/13/18/21 of21 pixels for the33/50/60/70% tiers.
  These are user-approved approximate cached steps, reusing the existing art.
  The70% boost fills the meter;
  board1 remains visibly filled. Blinky's extra low-dot boost is not the meter input.
  Energizer fill is floor(duration*24/6) pixels, with6 seconds equal100%;
  it reads the full board duration, not its remaining countdown.
- Completing board54 awards100,000 extra points and plays ACT6 YOU WIN.
  After the celebration, clear the screen to GAME OVER, FINAL SCORE with its
  value, and credits only. Remove all actors, icons and other messages.
  A native clapperboard introduces ACT6 / THE END.
  The congratulations screen shows the winning player's final score including
  both the clearing bonus and the win award. Pac-Man, Ms. Pac-Man, Junior,
  Missy, baby Galaga and all four ghosts celebrate together while the original
  Chase music plays at its normal pace. Pac-Man, Ms.Pac-Man, Junior and Missy
  repeatedly jump; baby Galaga rises upright, holds at the top for two spins,
  then descends upright and repeats. The bonus is
  shown above the cast; FINAL SCORE, TRY FOR HIGHER SCORE! and THANK YOU FOR
  PLAYING! appear below. Act2 keeps its existing faster pace.
  The winner's run ends; in a two-player game the other player continues with
  their own board, lives and score. No winning player advances to board55.

## Five Best Players

- Show five ranked scores with three-letter initials in attract mode after
  the instructions, for ten seconds.
- Offer initials for a qualifying score after a last-life continue expires
  or is declined, or after completing Act6. Accepted continues keep the current
  zero-score restart and do not open initials entry. Before resetting, save
  any qualifying completed score with three blank initials, for either player.
  A later lower score must not replace that higher table entry.
- Up/down selects A-Z; holding a direction repeats after 0.4 seconds, then every 0.1 seconds. Either 1P or 2P Start
confirms each letter once per press.
  On the second/third initial the order is space, left arrow, A-Z: one Down from A selects back.
  Selecting back displays a single left-arrow character; inserted coins update the credit display during entry.
  The selected letter blinks. Show a60-second countdown; at zero, accept the current initials.
- Entry costs no credit. Complete it before the native handoff to the other
  player. Retired players cannot rejoin; P2 can continue alone on one credit.
- Save using the Dallas SRAM adapter's additional memory. Never initialize
  valid saved data on boot. Without that memory, keep the table for this session.
- Keep4A,7F and sound PROMs unchanged;5E/5F graphics may change. See `../../docs/HIGH_SCORES.md`.

## Board Parameter Configuration

The reversal ranges below apply after the fixed opening pursuit at4 seconds, warning at
5.4 seconds and first reversal at7 seconds on every board and life.

Board   Energizer Time  Ghost Speed                 Randomized reversal   Fruit
        (seconds)       (% incr of stock board 1)   interval (seconds)    (score)
===============================================================================================
1	      6	              33.33%                      27-34                   Cherry (100)
2	      5               33.33%                      27-34                   Strawberry (200)
3	      5               33.33%                      27-34                   Orange (500)
4	      4	              33.33%                      27-34                   Pretzel (700)
5	      4               33.33%                      27-34                   Apple (1000)
6	      3               50%                         19-26                   Pear (2000)
7	      3               50%                         19-26                   Banana (5000)
8	      3               50%                         19-26                   Banana (5000)
9	      3               50%                         19-26                   Galaxian (7650)
10	    2               50%                         12-19                  Apple-question
11	    2               50%                         12-19                  Pear-question
12	    2	              50%                         12-19                  Banana-question
13	    2	              50%                         12-19                  Galaxian-question
14	    2	              50%                         12-19                  Apple-question
15	    2	              50%                         12-19                  Pear-question
16	    2	              50%                         12-19                  Banana-question
17	    2               50%                         12-19                  Galaxian-question
18	    2               50%                         12-19                  Apple-question
19-27   1               60%                         5-12                  Continues rotation between 4 ? awards
28-36   0 (none)        60%                         5-12                  Continues rotation between 4 ? awards
37-54   0 (none)        70%                         5-12                  Continues rotation between 4 ? awards


Build: `./build.ps1`. Play: `./tools/Start-Mame.ps1` (selects `mspacmnf`).
Local movement/collision tests: `./tools/Test-GhostSpeed.ps1`.
See `GAME_RULE_TRACES.md` for addresses and the build directory's
`ghost-speed-report.json` for measured results.
Clearing-bonus checks: `python tools/test_clearing_bonus.py` and `--installed`.
See `../../docs/CLEARING_BONUS.md` for timing, sounds and test limits.

The source build, smoke test and controlled scenarios pass locally. Interactive
gameplay, service diagnostics, audio playback and board timing remain unverified.

The normal build retains the full merged `mspacman.7z` internally and deploys
the flat, thirteen-file `mspacman.zip` to `C:/games/mame/MAME 0.158 ROMs/`.
Launch the installed game with `mspacman`. The original color/sound PROMs stay
unchanged; conflicting older sets are retained in recoverable build backups.
The speed tiers use the overall board number; maze loops never reset them.
Blue ghosts keep their stock speed.

Local maze tests: `python tools/test_maze_cycle.py` after a normal build.

Rotation checks: `python tools/test_playfield_rotation.py` and
`python tools/test_ghost_speed.py --inverted`. See `../../docs/PLAYFIELD_ROTATION.md`.

Intermission checks: `python tools/test_missy_intermission.py --installed`.
See `../../docs/MISSY_INTERMISSION.md` for the implementation, screenshots,
physical-chip outputs and test limits.


Scores use eight digits (up to99,999,999), with leading zeroes suppressed.
The five-row table, heading and controls are centered. During a continue,
hold Up and press your own Start to decline without spending credit; Start
alone accepts. Qualifying declined runs still enter initials.

Initials include blank and A-Z. On the second or third character, select the
`←` option after space and press either Start to edit the previous character.
The60-second deadline keeps running; a pending back option becomes blank at
timeout. The back arrow uses one character in5E;4A/7F remain unchanged.
