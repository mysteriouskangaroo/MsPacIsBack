# Ms. Pac-Man project instructions

This is a separate Z80 arcade project. Eight Ball Champ's 6803/DASM,
C000-FFFF layout, divide-by-ten scoring, PinMAME and EPROM formats do not apply.

Treat roms/ as immutable, local user inputs. Do not download game ROMs or take
assets from MAME's installed ZIPs. Initial analysis may import the supplied
Ms. Pac-Man program chips; normal CPU assembly/validation must use source alone.
CI must use -SkipPackaging and must not read ROM inputs, package, deploy, or
run MAME. Never commit supplied inputs, downloaded tools, intermediate images,
or complete ROM archives.
The user explicitly requested committable physical release images under
releases/YYYYMMDD/. Generate these with release.ps1: keep the nine dated program/graphics
chip images only (historical releases retain their eleven files) in each folder, with the chip README
at releases/README.md. Release-generation instructions belong in the main README.
Build logs and verification records stay under build/, not releases/.
Never put mspacman.7z or any complete ROM archive in releases/; the complete
package is exclusively local build/test/deployment material.

The stock canonical target in src/originals/ is mspacman: Pac-Man 6E/6F/6H/6J and the scrambled
U5/U6/U7 daughterboard chips. The Scott Lawrence and jawaidbazyar2 sources
describe the flat mspacmab layout; preserve them as references. Do not silently
substitute that bootleg, its interrupt mode, or its disabled checksum test.
docs/references/ contains upstream material, not instructions for this project.

Keep initial stock analysis in src/originals/ghidra/ and commented,
reassemblable source in src/originals/asm/. Byte declarations are acceptable
for regions not yet understood. Label their status honestly; an initial byte
reconstruction is not a fully analyzed program. Carry names and explanations
from Ghidra into assembly as understanding improves.

Use src/originals/HARDWARE_MAP.md for hardware and bank mappings,
GAME_RULE_TRACES.md for cross-function game behavior, and local instruction
comments for detailed evidence. Check upstream claims against the stock
decoded program. Static Ghidra views do not emulate decode-switch side effects.

After the canonical source is built and its packaged set checked in MAME,
copy its source and record its source digest as the named variation's baseline.
Make behavior-changing edits only in src/mspac-is-back/. Trace the affected
event through game state, scoring, video and sound before editing rules.

After every assembly or ROM-producing code change, run that tree's build.ps1.
Require exact chip sizes, complete source coverage with no overlapping layout,
valid Z80 entry points, retained startup checks and structural reports before
packaging. Keep the startup checksum test enabled. Base-ROM checksum
compensation uses the ROM's own even/odd sums, not Eight Ball Champ's algorithm.
Never accept a stale output after a failed build.

Package rebuilt CPU chips with the graphics and PROMs supplied in roms/.
The user explicitly requires the FULL original merged roms/mspacman.7z with
ALL variations and the SAME member paths/folder structure. Never reduce it
to a 13-file game-only archive. Rebuild from that immutable template, keeping
all 77 files and 16 variation folders. Overwrite only these existing entries:
mspacmnf/pacfast.6f; root pacman.6e, pacman.6h, pacman.6j, u5, u6, u7,
5e, 5f, 82s123.7f and 82s126.4a. The seven replacement CPU images come only
from assembly. Preserve the other 66 entries byte for byte, including stock
pacman.6f and sound PROMs. Do not add clone-local duplicates: MAME's CRC lookup
can prefer stock shared entries, so the shared root ROMs must be replaced.
These shared replacements also affect other variants that use them; keeping
all variants packaged does not establish that each one still runs unchanged.

Retain the full merged mspacman.7z under the source build's mame-roms/ for
internal regression/history validation. Compare all original/output paths,
folder structure and unchanged bytes; reject unexpected changes. The user's
latest deployment instruction supersedes the former merged-archive deployment:
**the flat mspacman.zip is the standard installed game in C:/games/mame/MAME 0.158 ROMs/**.
Its thirteen original root filenames include the current fast program under
pacman.6f, with no directories. Run this installed game as mspacman. Normal
builds must test the exact flat ZIP and deploy it through format=flat-mspacman.
Retire conflicting mspacman.7z, mspacmnf archives and loose sets outside rompath
with recoverable backups; never restore the merged set alongside the ZIP.
Preserve the first archive backup under build/deployment-backup/.
release.ps1 still validates the local internal FULL merged archive, then copies
only nine physical program/graphics images to releases/ for stock-PROM builds.
Keep both supplied color PROMs unchanged in every complete local package.

Use tools/test_mame_package.py for isolated/installed checks, multiple MAME
versions and real service entry/exit. Older clone-local-override packaging
notes are historical. Never alter supplied inputs. Assembly/structural CPU
validation remains source-only. Packaging may copy unrelated supplied ROMs
to preserve the merged archive, without using them to validate assembled CPU
outputs. -SkipPackaging must not read any ROM/template/installed inputs,
package, deploy or run MAME; CI uses that mode.

The user separately requested a flat BitKit2 export. This exception is
`build/bitkit2/mspacman.zip`: thirteen root files with the original stock ROM
names, no subfolders or other variants. Use tools/package_bitkit2.py; put the
current source-built fast 6F bytes under pacman.6f and preserve original color
and sound PROMs. Keep this local ZIP separate from the full merged MAME package
and physical release folders. CI must not create it.
The user selected the standard `mspacman` name for this export and launching
it. Keep `mspacman.zip` with `pacman.6f` as the default/recommended BitKit2
package; its CPU bytes still implement the custom fast game. To test/launch
this export, explicitly select build/bitkit2 as rompath and mspacman as driver.
`--set mspacmnf` also exports a standalone flat `build/bitkit2/mspacmnf.zip`,
with the same thirteen files except `pacfast.6f` replaces `pacman.6f`, matching
the fast-set MAME definition. Validate each against its selected set in isolation.

The user additionally requested a companion `mspacman-bitkit2.zip` that always
boots into free play, as part of the local distribution and in the configured
MAME ROM directory. This named ZIP may coexist with the standard mspacman.zip.
Generate it with package_bitkit2.py --free-play --deploy; release.ps1 includes
that step. Keep it in build/bitkit2/ and the installed ROM directory, outside
the physical-chip releases/ folders; do not commit complete ROM archives.
Its thirteen root member names remain standard mspacman; rename a copy to
mspacman.zip for uploading/isolated testing. BITKIT_FREEPLAY conditionally
assembles6H26D4 AND03 as XOR A/NOP, preserving B's real DIP settings. Assemble
twice and retain native even/odd checksum sums0. Only6H6D4/6D5/FFE/FFF may
differ from the standard source build. No extra code/RAM/PROM changes.
Test all four real coinage DIPs, both starts, intro/help/demo/idle and other
DIP settings with the exact ZIP before deployment. CI source-only tests may
assemble this option but never package, deploy, read supplied ROMs or run MAME.

## Protected color PROMs

The user's current hardware constraint protects **only color PROMs4A and7F**
(`82s126.4a` and `82s123.7f`) from modification: these use different chip types
on the Ms. Pac-Man board and must not need reburning. Preserve their original
bytes exactly in every build and package. **Graphics ROMs5E and5F may change**,
including adding a single-character initials back arrow. This instruction
supersedes earlier high-score notes requiring5E/5F to stay unchanged. Preserve
unrelated artwork and audit any reused character slots before changing them.

## Physical-ROM invariant

The user intends to burn this game onto ROMs for a real Ms. Pac-Man machine.
Every variation must remain implementable by replacing physical ROM chips on
the intended board. Emit programmer-ready images in physical chip byte order,
with exact chip capacities and daughterboard address/data scrambling; decoded
CPU/Ghidra images and MAME archives are not EPROM programming images. Preserve
the actual board's address decoding, bank-enable/disable traps, mirrored ROM
access, interrupts, startup integrity checks, RAM limits and watchdog behavior.
Do not depend on emulator patches, runtime Lua/RAM injection, extra emulated
memory, or bypassed protection/checks to make the shipped game work. Test-only
RAM seeding is acceptable evidence for isolated scenarios, never a runtime
requirement of the delivered ROMs.

For every ROM-producing change, retain chip-size/address-layout/checksum and
encoding verification, and test the exact packaged physical-chip outputs in
MAME. Review new code/data locations against decode traps, including operand
fetches. Identify all changed CPU, daughterboard, graphics or PROM chips needed
for the physical installation. Confirm board revision, chip type/pinout and
programmer configuration, and review interrupt/frame timing and hardware I/O
before declaring an image ready to burn/install. Record unresolved hardware
questions explicitly. Emulator success alone is not proof of physical-board
compatibility or timing; never describe a decoded flat image as burnable.

A source build proves structure only. A MAME smoke pass proves only the
scripted startup/attract/input/video checks reported by that test. It does
not validate every game rule, sound playback, physical hardware or timing.
Require focused game tests and interactive testing before gameplay-ready
claims; verify board wiring, chip types and timing before EPROM deployment.

The user selected the original speedup-chip version for current rule changes.
Keep its unchanged canonical source/analysis in src/speedup-originals/ (driver
mspacmnf); mspac-is-back now derives from that verified reference. Its package
is the full merged mspacman.7z with shared replacements and the fast clone ROM. Keep the slow stock originals
as a separate reference. The authoritative progression is the board table in
src/mspac-is-back/gamerules.md. Normal roaming ghost speeds are +33% on boards1-5,
+50% on6-18,+60% on19-36 and+70% on37-54, relative to stock board-1 normal ghosts.
The table's33.33% explicitly means the existing exact+33% implementation.
Cancel the stock board-2/5 acceleration rather than compounding it. Preserve
Blinky's original per-board Elroy/normal ratios and proportional tunnel slowdown.
Use the overall board, not the cycling maze number, to select the speed tier. Blue
ghosts retain original frightened speed, using per-ghost 4DA7-4DAA flags.
Returning eyes and house movement are explicitly excluded by the user.
Full energizer duration is one second on boards19-27;28+ retains native
reverse-only sentinel1. The24px HUD already has a four-pixel fill segment.
Timed clearing awards use completed60-tick seconds:7500-100*floor(frames/60),
clamped at zero. Every award ends in00; displayed17 sec must award5800.
Do not restore nearest-ten rounding or partial-second deductions.

Maze progression now repeats EIGHTEEN single-board presentations from a new game:
1-4 native Ms. mazes1-4;5 original Pac-Man;6-9 mixtures1-4.
10-18 repeat those same nine mazes in the same order, rotated180 degrees.
Mixtures are Ms.1 top/Ms.4 bottom(split16), Ms.4 top/Ms.2 bottom(split16),
Ms.2 top/Ms.3 bottom(split16), Ms.3 top/Pac-Man bottom(split15), using exact
28x31 grids in asm/hybrid-mazes.json. Mixture2 has two tunnels at zero-based
rows13/23. Preserve mixture3's difficult layout and the approved mixture4.
Keep overall4E13 authoritative for difficulty, bonuses, speed tiers, colors and
intermissions; modulo18 changes geometry/orientation only. U6 source is decoded
8800-97FF, U5 decoded8000-87FF; preserve reviewed physical-chip encoding.

Generate all nine geometries from source with tools/generate_hybrid_mazes.py
--write; a normal build independently rejects stale generated assembly/art/data.
maze-sources.json and graphics/hybrid-wall-source.json are source descriptions,
not permission to read original CPU ROMs during builds or CI. Eight keyed
nine-word tables serve walls/dots/totals/energizers/scatter/fruit entry/exit and
early tunnel masks. Dot words encode BIT cursors, not CPU addresses. Walls use
an acyclic63-pair dictionary with maximum depth3; dots retain exactly240 offsets
and the native30-byte saved bitmap. No new persistent RAM is allocated.

Data pools are decodedU6 88C1-93DB and93F9-9469 plus HIGH6J B9D2-BA4E and
BD00-BDBF. BDC0-BE4E holds board-configuration helpers; never allocate maze data there.
The scenic-fruit update also reuses52 bytes of obsolete native pointer CONTENTS:
U6 8800-8807,9474-947B,9499-94A0,94B5-94BC,951C-9523,9578-957F,95DF-95E2.
Selector94BD uses their address low bytes as keys, never their old contents.
Preserve those identifiers/callers and adjacent code;95E3 begins LIVE cutscene
dispatch, and8808 is the unchanged common fruit circuit. Source trace and
pre-change cold-boot/attract/all54-start/all-scene/288-fruit/service read audits
are recorded by tools/test_fruit_table_allocation.py. Author mashup entrance
tours in asm/fruit-routes.json; keep their outer-lane waypoints, independent
exit selection, no U-turns and full wall checks in both orientations.
Preserve executable island93DC-93F8. HIGH6J B7CB-B909 holds bounded
helpers; never confuse its physical bytes with enabled lowU7 code. Preserve
startup pointer table36A5, diagnostics390A-39D1, Easter egg3A4F+, sound/music
3B30-3CDF, physical6J fruit repair at HIGH BCE0-BCF8, diagnostic3E5C and all decode traps.

The distinctive set additionally reclaims U5 entrance-pointer contents87F8-87FF,
unused greeting tail97F8-97FF AFTER the97F0-97F7 trap, and HIGH6J legacy text
BE4F-BE5B AFTER the reserved board helpers and BEFORE the fixed BE5C entry table.
Enabled LOW3E4F belongs to separate U7 and must stay intact. The saved source-built
baseline/read audit is tools/test_fruit_table_allocation.py --distinctive.
Share only unexecuted padding bits when packing fruit scripts; preserve every
executed direction, count and starting position. Do not shorten the fruit tours.

Keep scores, the single bonus/stage display, lives and meters fixed/upright. Actor positions and
moving fruit rotate, artwork stays upright and controls stay screen-relative.
Occupied maze rows1..31 share the original center, row0 remains blank. READY
uses the clear corridor above the rotated house(offset024E). Never implement
this with whole-screen flip latch5003. Retain two-pass6E/6F/6H startup checks.
Besides priorC2-C7 rotated wall glyphs, onlyC8-CD andF6-F9 are allocated for
thin outline-only hybrid joins; native uses of duplicateF6-F9 remap to pixel-identical
E6/E7/EA/EB. Mixture3 joins must stay two pixels wide: filled bodies overlap
adjacent actor artwork. Preserve every other native wall/filler bitmap. Tunnel mouths use
native curl tiles, including the non-walkable outside cells when needed.

0988 CALLB7DA retires4F00 only for mode3/state23 BEFORE queuing maze drawing,
then performs original RST28/task00,param01. Do not defer this to actor reset:
The pre-reorder boards6/14/18 demonstrated upright mazes with rotated actors.
Keep the later93DC sprite-retirement guard as well. Real transition tests must
compare rendered walls with the expected orientation, not only actor colors.
Run test_maze_cycle.py, test_playfield_rotation.py, test_hybrid_mazes.py and
board-start checks both normally and --installed. Also run board-start checks
with --rack-skip, ghost_speed --inverted, HUD, palettes, bonuses and intermissions.
See docs/HYBRID_MAZES.md for source ownership, test evidence and hardware limits.

Sprite initialization must retire stale cutscene copying before writing new
actor colors during gameplay next-board state 4E04=24. Preserve intermission
copying during actual cutscenes and attract; READY's later flag clear alone is
not sufficient when the enlarged renderer spans vblanks. Run
`python tools/test_board_start_colors.py` and `--installed` after rendering or
transition changes. The test advances by seeding dots eaten and checks54 natural
starts or54 rack-skip starts through Act6 plus shadow/buffer/hardware colors; it does not simulate complete play.
When reversing player-facing animation, reflect coordinate phase bits with
XOR 06 before stock frame indexing. Preserve half/closed/wide mouth opening;
do not change logical position RAM. Keep all 64 X/Y subpixel cases in the
focused rotation tests.

## Cutscene schedule

Use overall completed stages2,5,9,14,18 for ActsI,II,III Junior,IV Missy,V
Surprise, respectively. Stages13 and17 have no cutscene. Stage19 begins the
second maze loop; retain the native no-scene tail through53, then Act6 YOU WIN
after completion of54, including rack-test skips. Dispatch table
0A45-0A6E retains21 words and the original clamp. IV/V custom gates use levels
0D/11; numeral rendering must discard their low bit before rotation to04/05.
Preserve scene scripts, Chase2x animation/music and shared completion2195.
Natural and rack-test54-board checks must observe2,5,9,14,18,54.
Both paths play Act6 and end the completed player's run.

## Act IV Missy

Act II THE CHASE now runs at2x through enabled21A1->8796 CALL344F ->93F1.
The continuation returns if native2195 advanced20->21; otherwise tail-JP349C
performs the second tick. Keep this completion guard: never queue the end timer
twice. Reuse only skipped8796..879C and spare93F1..93F8; preserve live879D,
sprite retirement93DC..93F0 and maze data93F9. All six native scripts stay exact;
other scenes stay native. Chase music also runs at2x: U7 CHASE_NOTE declarations
halve high3 duration bits of207 notes/rests at3BDC..3C34 and3C60..3CD5, retaining
low5 pitch/rest bits and all control commands. Both voices run640 ticks instead
of1280; melody, computed pitch and other songs remain exact. Do not double the
shared sound tick or change hardware pitch/clock. Expected Chase active duration637
frames (reference1275; ActI590). Tests must compare the full native tick stream
and appropriately buffered rasters rather than demand native Chase wall time.
Animation changes U5/U6; the music follow-up changes only U7. See docs/CHASE_SPEED.md.

Only the second Act III appearance, after completed board 14 (4E13=0D), becomes
ACT 4 MISSY. The third appearance after board18 (4E13=11) becomes ACT5
SURPRISE, revealing a Galaga alien traced from the user image. Board9 stays Junior.
Keep every original six-channel animation script, stork/sack/baby frame,
position, color, music-command cadence and completion handoff unchanged.
The boy faces the opposite direction from the native baby and waits close
to his parents (x56..62,y207..213); the revealed baby keeps the original
sprite body and gains a tiny red bow via a background glyph.

The canonical Ghidra trace establishes the enabled U5 jump at 21A1 to 344F;
21A8-2296 is inactive Pac-Man-only cutscene-II body. The variation reuses
that region for Missy helpers, preserving shared finish2195, overlay 21A0-21A7
and entry 2297. The enabled229A ->3469 overlay also bypasses legacy
22A7-230A, now used for Surprise data/shared scene gate. Preserve startup230B.
Gate custom scenes by4E00=3,4E04=20,4F00=1, and board0D or11. The hook
is at97A9 AFTER the original LDIR, preserves BC/DE/HL and tail-jumps original
BE7D for cabinet-art A/flags. Keep9797 LD A,(4F00) and READY fallback intact.
Require the sack pointer past84C2 (4F0A>=C5) and frame0F before alien reveal;
initial stale0F is not a reveal. In Act V, both older children face right
beside Ms. Pac-Man (boy56..62, girl64..70), using the horizontal reflection
of the stock baby body; keep the approved Act IV artwork.
Galaga is7x8 pixels at96..102,206..213. Hide only copied baby palette4C0B=0.
Keep suppression while reserved alien tile4238=1A remains on screen, including
closing state21 and the board increment in state23; the ordinary scene clear
ends ownership. Never restrict this suppression to active animation state20;
never alter script/animation state4F50..4F5B.

Character slots16-18 hold Act IV boy/bow;19/1A hold the tiny Galaga,1B/1C
the outward-facing older boy, and1D/1E his sister including her red bow.
Assemble their144 bytes from asm/graphics/missy.asm even with -SkipPackaging;
CI must not read supplied graphics to build this patch. Normal packaging
merges only into blank supplied glyphs, then emits the complete 4096-byte 5E.
Use stock palette18 for Baby Galaga in ActV and Act6: cyan/pink/yellow.
Keep its existing pen art, geometry, motion and lifetime; former orange accents
become native pink. Do not assemble/apply the historical surprise-palette patch.
Both4A and7F must match the locally supplied stock PROMs byte for byte.
Verify the actual loaded lookup/RGB in MAME; physical boards retain both PROMs.
Keep all intermission sprite artwork intact; the Galaxian bonus below reuses
only5F aliases38/3E. Primary7F and U7 remain unchanged. No extra RAM or sprite slot is allocated. The
physical-ROM invariant applies to the new CPU helpers and character output.

After intermission/title/character changes, run tools/test_missy_intermission.py
and --installed, rotation/READY checks, and board-start color tests. The Missy
test exercises the five real intermissions with only board/dots seeding,
compares all script/sprite/position/music-command frames against the
source-built fast reference, verifies exact boy/bow pixels and limits all
other raster differences to the requested title/number and alien rectangle; verify all alien pixels and
renderer-only suppression through the full closing pause, checking shadow,
buffer, hardware color and pause raster samples. Confirm clean
next-board colors and removal of all custom scene glyphs. This is emulator
evidence, not physical-board or audio-playback validation.

## Galaxian bonus and rolling history

Boards7/8 are banana; board9 is Galaxian,7650 points. Board10 onward is
energizer risk/reward: maximum bonuses repeat apple,pear,banana,Galaxian.
Each eaten energizer lowers the next released bonus by one rank. At each
release, call9504 to refresh live mapped tiles4E34..37, then count glyph14.
Saved tiles can be stale and flashing changes only color. Index is
((zero-based overall4E13-1)&3)+remaining0..4. Never use frightened state, an
extra counter, or the cycling maze index. Keep the active bonus fixed;
each of the two40/B0 releases samples separately. Original route randomness
at87CD remains. Never reset overall4E13 or alter inactive-player4E38..65.
Use index0D in the original packed-BCD award table:2B31/32 must be50/76 in
BOTH base6H and enabled U5 overlay8111/8112. Keep the original task19 award,
score carry, high score, extra life and timed popup clear paths.

Moving Galaxian is5F frame38,palette09;7650 popup is3E,palette01. Keep the
Galaxian fruit-sized12x12 in both moving and HUD artwork; arrange7650 as
stock5000-style diagonal3x5 digits at(1,1),(5,4),(9,7),(13,10). Original
sack07,baby0F,blank1F are used by scenes and must remain exact. Frames38/3E
were duplicate aliases of34/36. Their death selectors must use34/36 instead
(1317/134C, including U5 overlay804C); normal-player/scene selectors stay native. Normal packaging verifies those duplicates before replacement;
CI assembles all new assets from source without reading graphics inputs.
5E78-7B is fixed Galaxian. Risk7C..7F are exact native top-left fruit corners
plus a3x5? atx0..2,y0..4 (six previously empty pixels): white for apple/pear/banana, yellow for Galaxian. Other three
quadrants reuse native A0/A4/A8/78 quartets; no fruit pixels/size/colors change.
Use native palettes14/17/16/09, including Galaxian's question corner09.
Remap only7F pen indices to preserve every native fruit RGB pixel, adding six
yellow question pixels. No new PROM palette: stock09 cannot combine red,
yellow and white. The user selected yellow in place over a separate white mark.
Risk corners7C..7F must be blank before patching and absent from live maze
output.6E/6F stay original blanks. Blank data does not imply a free glyph:
FD is live invisible maze filler. Never allocate HUD artwork inC0-FF; preserve
that whole set except the six earlier rotated copiesC2-C7. Emit full4096-byte
5E/5F outputs; run emitted-glyph and wall-bitmap regressions.
Both color PROMs4A/7F and both sound PROMs stay unchanged.

The HUD shows one full-sized stage bonus and overall STAGE01-54. See
docs/STAGE_HUD.md.8150 calls38DE: fixed8060 pairs on1-9; question-mark
apple/pear/banana/Galaxian maximum pairs38ED..38F4 on10+, independent of
remaining energizers.80F0 preserves full-size fruit artwork;0FF1 recognizes
palette pointer38F4 and817A retains native09 for its yellow question corner.
Drawing changes no gameplay RAM. Actual release875F calls9504 then8033/8128
for the energizer-dependent fruit award. Keep HUD quadrant order/upright art.

Helper8030/8170 maps score-index to popup without changing queued award.
Risk/history helpers use only reviewed U5 padding8030-8047,8060-807F,
80B0-80BF,80F0-80FF,8108-810F,8128-813F,8150-815F,8170-817F,81B0-81BF,
81E8-81EF, all outside
40 overlay source windows and decoder traps. Preserve adjacent live bytes.
CI source-builds four64-byte bonus strips; no color-PROM patches
with no ROM inputs.8769-876F reuses the skipped old bonus-random body.
Run tools/test_galaxian_bonus.py and --installed, existing intermission,
rotation/READY, maze, inverted ghost-speed and board-color tests. Bonus checks
cover all247 later board values/all remaining counts, all16 spatial masks,
both releases/players/all maze/orientation/phase combinations, within-board
4->0 changes, all256 history windows, ten exact bitmaps and62 main-loop
award/high-score/extra-life/clear scenarios. This is seeded emulator evidence,
not complete gameplay or board timing validation. See docs/GALAXIAN_BONUS.md.

Regression requirement for HUD art: test actual full-board glyph usage and
unchanged wall/filler bitmaps; isolated icons or unchanged tile RAM are not
sufficient. Real board-start tests must reject HUD glyphs outside4002-400B/
4022-402B on all93 starts, including rotations and intermission handoffs.

Risk-icon visual requirement: normal fruit artwork must match pixel-for-pixel
at native size and RGB colors. Only six question pixels may be added (white for three fruits, yellow for Galaxian),
in empty upper-left space. Compare against the actual normal icons rendered
from the packaged5E/4A, not only a hand-authored fixture. Never approximate the
fruit silhouettes or force all four into a shared palette.

## Maze palettes

From board1, change the palette every board and repeat1D,16,14,07,10,18.
These are first-board orange/peach, light blue/yellow dots, tan/red dots,
dark blue, original Pac-Man, and the original second visit to maze3
(boards14-17), respectively. The user's sixth/"grey" scheme means palette18,
not end-board flashing palette1F. No graphics or PROM patch is needed.
Selector9590-95C2 uses overall4E13 modulo6; preserve E for24E1 and the9580
white-flash/logo/demo gates. Never tie colors to the geometry index or restart
level/difficulty. The18-board maze cycle contains three complete color cycles,
so each presentation repeats its palette when the maze cycle restarts.
Run test_maze_palette.py both normally and --installed, plus real board-start
color tests. Preserve native actor, HUD, door, flashing and tunnel behavior.

## Timed reversal eye warning

Use the real paused scheduler0E36:4DC1 indexes thresholds4D86;4DC2 is its
absolute counter and4DA6 pauses it. Enabled Ms.Pac-Man0E5C resets the index to1,
so never assume Pac-Man's seven-phase sequence. Warn for the final96 ticks:
two16-closed/16-open cycles, then two8-closed/8-open cycles, four pulses in
the time of three normal cycles (1.6 seconds), beginning exactly96 ticks before
the scheduled reversal. Change sprite shadows only; never the timer, reversal
flags, direction, collision or speed. Exclude inactive play, death/ghost-eaten
pauses, global energizers, individual blue/dead ghosts and house states!=1.

15B4 calls15E6 once per rendered frame before original cabinet art flipping.
The helper reuses inactive Pac-Man-only15E6-1686 bodies (Ms.Pac-Man counters
4E06..08 stay zero). Jump over decoder-disable1600-1607, preserving those eight
bytes, the1688 overlay and168C player entry. All registers/stack are preserved;
no new RAM.5F39/3A hold native20/21 bodies/feet with two3x2 eyelid bars at
x4..6/9..11,y6..7. MAME's first plane is the HIGH pen bit; eyelid=pen1,
body=pen3, unused pupil=pen2. Use white eyelids and the original full-strength
red/pink/cyan/orange body palettes01/03/05/07. Color PROMs remain stock.
Normal eyes and ALL native palettes remain intact. Mixed-speed cadence is
confined to CPU6F1633..1641: DEC L / LD A,5F / SUB L gates remaining1..96;
CP40 / JR C skips doubling for the first64 ticks; ADD A,A doubles only the
final32 ticks; AND10 selects the closed half. All helper entry/exit addresses
and instruction layout outside this block stay fixed. Pursuit onset and
reversal deadlines are unchanged; no new RAM or graphics/PROM modifications.
Closed-frame interiors are hollow: remove pen3 above row12 when all eight
neighbors remain inside the filled silhouette. Retain exact native bottom
three foot rows12..14, the outline and12 eye-bar pixels. Result:64/66 body
pixels versus146/148 in the earlier filled warning. Never hollow open sprites.
00E0 calls2145 after native4C02->4C22 copy, before native flip/priority swaps.
Only copied39/3A frames get native ghost-slot palettes01/03/05/07. Never recolor persistent
4C03/05/07/09 shadows: native0AC3 does not restore those every frame. Each IRQ
freshly copies the normal color before filtering; no leaked palettes or new RAM.
2145..216A is padding after loader2140's tail-JP, before fixed HUD216B; keep all
reversal hooks unchanged. Preserve IX=4C20 and original AF/BC/DE/HL outputs.
The historical ghost-blink-colors.asm data belongs to v2.0.1 and must not be
applied by stock-PROM builds. The manifest pins stock_color_proms=true and
rejects every color-PROM patch. Keep stock4A/7F byte-identical in output and
loaded memory. Original spare-palette/RGB allocation audits remain historical
evidence only. Current tests verify white bars/native bodies with unchanged
warning timing, feet, hollow silhouettes, death sequence and cold-boot grids.

39/3A are duplicate aliases of35/36, BUT native death animation references
those aliases. Remap131F->35 and1327->36. Also release Galaxian/7650 aliases by
1317->34 and134C->36 in BOTH base6F and enabled U5 overlay804C. This keeps every
death frame pixel-identical. Never label a duplicate unused without checking
all selectors. Assemble128 bytes from graphics/ghost-blink.asm in CI without
ROM inputs; normal packaging validates duplicate guards and exact native
silhouette/feet/hollow interior/two-pixel eyelid bars before emitting full4096-byte5F.

Run tools/test_ghost_blink.py and --installed:2656 cases,32 exact MAME ghost
bitmaps, real main-loop warnings against the selected board-tier deadlines, and the
entire native death sequence against source-built fast-reference code. Also
run existing intermission, bonus-art, rotation, maze, board-start color and
inverted-speed checks. Physical board/chip/timing review remains required.


## Randomized reversals on every board

Each new life/board installs420-tick deadlines through HIGH BC05: pursuit starts
at240 unpaused active-play ticks (4sec), the first warning at324 (5.4sec),
and the first reversal follows at420 (7sec).0E46->HIGH BC50 preserves the
native counter store and changes phase0->1 exactly at240 in gameplay mode3;
both opening slots stay420, with no early reversal or random draw.
Later intervals use the shared picker at physical6J HIGH BC00..BC4F. Use overall4E13: boards1-5
27..34 seconds,6-9 19..26,10-18 12..19,19+ 5..12; whole60-tick seconds,
inclusive endpoints. Sample physical Z80 R low3 once per selection, no frame RNG.
0837->2140 performs the native fourteen-byte LDIR, then tail-jumps BC05.
0E62->2130 gates active state3, calls the same picker, restores HL0101 and
publishes native reversal flags at0E65. Picker gates gameplay mode3, preserves
AF/BC/DE/HL/IX/IY and writes only4D86/88 deadlines and scheduler counter4DC2=0.
Keep phase0 until pursuit starts at240 and phase1 thereafter for chase AI.
Rebasing prevents16-bit overflow. Preserve energizer pauses, immediate pellet
reversals (which do not reroll the timed delay), and96-tick mixed-speed eye warnings.
No new RAM or ordinary-frame RNG. Retain2120..27 trap and2195 shared finish.
HIGH BC00..BC7F replaces inactive raw Pac-Man music, independent of live low U7
music:2CC1 uses low3BC8/CC/D0 pointers, while clearing cues select HIGH BB80
effects only. Four source-built predecessor audits observed zero reads of
physical3C00..3C4F; retain sound terminators3CDE/DF. See
`docs/GHOST_REVERSAL_WARNING.md` for allocation evidence and timing limits.
Run `tools/test_ghost_reversal_random.py` and `--installed`:2589 initial/repeated
cases across all256 board values,128 seeds/both players at tier boundaries,
fixed opening/phase onset, all8 recurring choices, paused/wrap/warning checks, and six real events
per life on two lives of nine boards including tier-changing completions.
Also run eye/death/intermission/bonus/rotation/maze/color/speed regressions.

## Fixed board-stat meters and stage HUD

The user replaced the five-fruit history with ONE stage-bonus icon
and STAGE01-54, and approved widening both meters by8px while retaining space.
Five full16x16 lives remain atx0..79; left gap80..87; meter group88..151;
right gap152..159; fruit160..175; gap176..183; STAGE184..223 upper row;
number192..207 lower row. Meter art stays centered aty276..283. Speed has21
track pixels and cached8/13/18/21 fills for33/50/60/70%; energy has24 track
pixels, floor(full4DBD/30). Six black columns117..122 separate visible art.
No movement, frightened-duration, life, award or fruit-tour rules change.

Initial task1B/difficulty070E still use22FD, retaining the original attract
path. One-icon selector8150/38DE indexes8060 or marked38ED and enters2BFD
with HL4008. Preserve all four question-mark maxima from stage10.2C13 jumps
38F5; the label reuses STAGE at3CE9 and native BCD2C44. Direct font entryB668
avoids lookup work and must show the complete HUD from the first READY frame.
38DE selects only the stage icon and never changes gameplay state.1A70 CALL38D6 queues task1B once per energizer, preserves BC,
and returns through81E8's displaced LD HL,(4DBD). Keep active fruit awards
fixed; the icon represents the stage maximum with its question mark. No per-frame polling or new RAM.

The decoded U7 module now spans3818..3909 (242 bytes). New code starts38D6,
after Act6's unchanged RET38D5, and stops BEFORE native diagnostics390A.
Reproduce the source-built predecessor read audit with
`python tools/test_fruit_table_allocation.py --stage-hud`; preserve the complete
baseline in build/stage-hud-baseline. Physical6E/6F/6H/6J/U5/U7 and four
already-owned centered-meter5E tiles change; U6, other art and PROMs stay exact.
Keep original instruction-meter glyphs and all native fonts/walls/sprites.

The existing2C2E intermission gate clears both full HUD rows and state24
restores them.0500 final game-over cleanup clears4002..4012/4022..4032 and
matching colors (68 writes), then native2BA1 credits. Never touch life cells
4014 onward. Preserve first READY for initial/restarted one/two-player games,
normal/rotated boards, all intermission closing frames and final-game cleanup.

Run tools/test_stage_hud.py and tools/test_hud_meters.py normally/--installed,
board starts normally/--rack-skip/--installed, rotation, bonuses, intermissions,
speed and startup-grid checks. Keep source-only CI, exact merged packaging,
startup checks and physical scrambling. See docs/STAGE_HUD.md for layout,
allocation evidence and physical limitations; docs/HUD_METERS.md retains the
historical five-fruit implementation notes.

## Attract title

Stage0F additionally draws CAN YOU BEAT / ALL 54 STAGES? below centered
Ms.Pac-Man. U7 table3E86->3B1A runs native3497 once, drawing only on logical
X113->114; records3B08/3CE0 and draw tail3CF4 consume bypassed low-U7 history
and post-sound padding. Preserve live3CDE/DF and independent HIGH6J fruit
helper. Guarded font26 replaces only the unused opening quote. Run
test_attract_challenge.py normally/--installed; retain allocation evidence
and native animation/pixel/input comparisons. See docs/ATTRACT_TITLE.md.

The user renamed the attract title to Ms. Pac Is Back!!!, displayed with the
native uppercase font. U7 changes the21 text cells at decoded37FF-3813 and
header37FD=25 (offset0325) to center the title at x128 over the marquee box.
Manufacturer glyph3D4D=57 adds W for MIDWAY MFG COW. Retain colors87/81,
record sizes, terminators and all executable bytes.
Earlier notes that U7 remains unchanged describe the preceding features.
Include source-built u7 inside the complete archive; test the exact loaded
CPU region. Run tools/test_attract_title.py and --installed, plus the title
regressions above. See docs/ATTRACT_TITLE.md for the native text trace,
physical-byte encoding and source-built baseline evidence.

The separate yellow STARRING name now reads MS. PAC-MAN, including the period
AND space. Enabled text-table33 at370B/C selectsB630, an11-cell record in the
already audited physical6J high-mirror instruction allocation. Native3D95
has only10 cells and stays intact. Preserve header026E (x80/y128), yellow89
and draw/clear terminators2F/89/2F/80. This follow-up changes only physicalU7
pointer bytes and6J0630..0640; all graphics, other CPU code and timings remain
native except the extra glyph's renderer work. Full native first-cycle
rasters are compared; later demo routes can differ through Z80 R randomness.

## Illustrated attract instructions

After native3497/35CB finishes the ghost/Ms.introductions, stage10 table3E88
selects0471 instead of3EC9. Reveal one sheet, fruit values FIRST, then aligned
images left/text right atx56. Use exact in-game score art, gameplay meter
glyphs with empty palette19, an animated eye example, and four marked fruit
in a spaced2x2 grid. Nine reveals45 frames apart, including TIME BONUS FOR /
COMPLETING LEVELS FAST! at y248/256, then hold900 frames and
tail-jump unchanged3EC9. Preserve native coin/start/service and repeat cycles.
Only retired intro RAM4F01..07 is owned; bulbs clear the marker next cycle.
Helpers/data occupy physical6J high mirrorB400..B6A4; low enabled3400 isU7.
Keep raw36A5 text pointers and all following service/startup/sound data.

Eighteen exact native score-popup quarters use5E60..6D/70..73, audited zero
writes over10000 baseline attract frames and93 real board transitions/all
intermissions. They are legacy Pac-Man art, not blank/free-by-assumption.
Never move them into wall/fillerC0..FF, live fruit, or blank6E/6F. Assemble
336 bytes from graphics/help-scores.asm in CI without ROM inputs; local
packaging guards each original tile before merging. Existing5F/PROM/HUD art
remain exact. Regular-playfield fruit quadrants differ from wrapped HUD order.

Instruction-only74..76 shift the speed example3px right so both meters'
visible edges align atx19..39. They had zero writes in the same baseline
audit; preserve the original gameplay meter pixels. The whole sheet occupies
y32..263, with16px above and8px below inside the playfield. The fruit
explanation is at y208/224 and its2x2 icons at y200/224, leaving more room
after the eye-warning lines at y160/176.
The eight fruit/score pairs use equal24px horizontal pitch atx16,40,64,88,
112,136,160,184. Keep each score's16px frame directly under its fruit frame.

Run tools/test_attract_instructions.py and --installed, existing title/HUD,
intermission, rotation/READY and93-board-color checks. The instruction test
checks real repeated reveals/demo/input/service, exact native art pixels and
emulated interrupt duration. Gameplay starts reject all21 instruction glyphs.
The attract HUD audit permits meter glyphs only at six exact help cells while
mode1/stage10 owns the page. See docs/ATTRACT_INSTRUCTIONS.md. Physical chip
changes are6E/6J/U7/5E; physical timing/chip review remains outstanding.


## Fruit popup ownership

Ghost tile-swap fix: after player1044,1047 CALL1FE8 checks native171D/1789;
LD A,(4DA4)/OR A/RET NZ stops on contact. Scheduler CALL1F9A is now104F,
one NOP remains1052, continuation1053 intact.8 of9 existing NOP bytes used;
no RAM/chip capacity growth. Only6F/checksum changes. Preserve native
normal/blue/eyes contact rules and single score/pause/death handoff.
Run test_ghost_collision.py normally/--installed/--reproduce-only and
--gameplay; --lifecycle-control permits identical preexisting-contact
old/new transition comparisons.11,648 movement cases plus64 real IRQ cases.
Retain speed, fruit, HUD/maze/board, score, attract and intermission tests.
Report active-play IRQs separately from existing multi-frame redraw intervals;
never claim all IRQs fit a frame based on active-play samples alone.
See docs/GHOST_COLLISION_FIX.md; physical timing and interactive play remain
unverified by scripted MAME scenarios.

Fruit collision now checks active moving fruit BEFORE the edge-tunnel gate.
Existing6F198E-19AF is reordered in place;19A0 consumes/clears4DBF on every
exit, returning for tunnel steps before dot/energizer lookup.19CD jumps19A0.
U5 overlay80A8-80AF MUST mirror relocated base6F19A8-19AF. Preserve native
award19B2, expiry19C4, pickup sound19CB and item entry19D2. U6 changes only
four constants for10x10 signed -5..+4 bounds; no new ROM/RAM/graphics.
Run tools/test_fruit_collision.py normally/--installed/--reproduce-only:
7272 boundary/active-state/player/orientation/native-movement/item cases;
retain real IRQ popup/sound/bonus regressions. Physical chips6F/U5/U6 change.
See docs/FRUIT_COLLISION_FIX.md for placement, evidence and timing limits.

Release8784 now CALLs04EA, an8-byte thunk in prior6E04EA-04F1 padding:
LD HL4EBC / RES2,(HL) / JP BCE0. Retire the obsolete pickup-sound request
before fruit2 bounces can repeatedly preempt/restart it; preserve all other
request bits and the native24-tick tone. BCE0's timer scan/register contract
stays exact. Adds35 T-states per release (1022 worst total including CALL),
no RAM/recurring work/graphics/chip growth. Run test_fruit_sound.py normally,
--installed and --reproduce-only, plus the71 lifecycle/642 helper checks;
the helper checks now cover all256 sound masks. See docs/FRUIT_POPUP_FIX.md.

Retire obsolete timer05 before878E publishes a new fruit position. Native
19B8->1000 clears4DD4 but leaves4DD2/3 for points;19C4 schedules54/05, whose
100B->3678 callback otherwise erases a replacement fruit or its new popup.
8784 CALL04EA tail-jumps BCE0, which scans16 native timer triples and cancels only id05 timer bytes
and returns HL87F8 before unchanged87CD. Native IRQ018F dispatches timers
before0192/0909 game update: existing DI until01D9 serializes both paths.
Do not add DI/EI; review the extra977 T-state bound as RELEASE IRQ work.
Preserve all other timers, ids,
parameters, thresholds, score/sound, popup duration and native8810 exit.
No extra RAM or per-frame work. Do not solve this by delaying the next fruit.

Physical6J helper3CE0..3CF8 executes ONLY through HIGH BCE0. Native silent
streams3CDE and3CDF are live, referenced by3BD0/3BD2; preserve BOTH zero
terminators. All32 following padding bytes had zero high-mirror reads across
10000 source-built baseline attract frames and93 actual board starts/all
intermissions. Enabled low3CE0 is independent U7, outside the live music
terminators3CDE/DF. The later attract-challenge allocation separately audited
and reuses only low-U7 padding3CE0-FF; preserve HIGH BCE0's fruit helper. Keep
physical U5 scrambling and full chip sizes. This repair changes only6J/U5.

Run tools/test_fruit_popup.py and --installed:71 real lifecycle cases plus642
all-slot/task-type/timer/register/RAM/decoder checks. --reproduce-only retains
source-built canonical/before-fix bug evidence and the padding-read audit.
Run existing bonus, HUD, maze/rotation/color/border, intermission, ghost and
attract regressions after this lifecycle change. Record actual installed
archive/override hashes; no original CPU ROM inputs. See docs/FRUIT_POPUP_FIX.md.


## Act6 YOU WIN and final score

The post-celebration game-over screen keeps only GAME OVER, FINAL SCORE with
its value, and credits. B418 redirects to the separately audited U7 overlay
tail38BC-38DB: retire4FCE/4F00,2675 hide actors,2400 clear,2C62 draw384C,
B3DA copy winner score, returnA0. Preserve ordinary game overs, opponent
continuation and existing win music/awards. test_act6_allocation.py --gameover
records the source-built pre-change read audit; test_act6.py checks exact
blank tiles, hidden positions and full static game-over rasters. The readable
overlay is now196 bytes at3818-38DB; retain generated physical-byte checks.

Last clamped cutscene word0A6D enters0558, like the existing scene schedule.
With4FCE=0, HIGHB78B checks completed overall4E13=53 and initializes Act6
for BOTH natural completion and rack skip; other boards retain0A6F.
4FCE=54..41 awards twenty native5000-point BCD adds,
40 displays the completed total. Use native scoring/high-score/extra-life paths.
Final score now uses the four-byte/eight-digit BCD extension described below. New-game BE9B
clears25 bytes4FC3-4FDB; retain both existing per-player clearing timers.

Use physical6J330F-33FF only through HIGHB30F. Adjacent32FF-330E direction tables are LIVE and must remain. Preserve U7's independent active low330F movement tables, startup/service data and all decode traps. The source also retains its reviewed prior padding helpers. New U7 decoded3818-38BB replaces audited unused legacy Pac-Man text: readable act6-overlay.asm assembles independently and must match generated physical U7 declarations exactly. Regenerate with tools/generate_act6_overlay.py --write after editing that module. Native Ms. text/pointers remain intact.

Initialize the native six-channel clapper at361F/offset0C, render ACT6/THE END, and run34A3 once/frame. Skip only the common F7 title erase858B.8593 clears the middle screen;8594 defers tableau setup to the next frame, keeping IRQ work under50,688 cycles. Then start normal Chase and1280-frame celebration.4FCE=80 owns intro;54..40 owns award/celebration.4F02/03 is retired as countdown after the intro;4F04 holds transient child tile height.

Six sprites hold four ghosts and both parents. Both parents jump smoothly31px/64 frames; Junior/Missy use their original tile pairs in five-row columns; baby repeats a128-frame sequence:32-frame upright ascent,64-frame hold at24px with two spins,32-frame upright descent. Only six retired glyphs27/11/1F/2F/77/8F are assigned to rotations and punctuation. Native diagnostic digits30-39 and ALL startup-grid glyphs3C-3F remain intact. Audit evidence starts at frame1:36283 board/attract/all-scene,66919 fruit and3271 service frames against source-built act6-celebration-baseline. Exclude only native RAM-test pattern store304F/PC3050, and require positive startup-grid writes. The earlier frame800 audit MISSED native grid3C-3F and must not be used to justify their reuse. Preserve unrelated font/HUD/fruit pixels; source-built preimage guards are mandatory. No extra sprites/PROM/I/O or hardware RAM. Copy six actual score-header glyphs to425A with stride-32 under the characters. Render all message lines within224px.

Enabled0A34 skips Pac-Man's song request. Act6 explicitly requests both voices
through21FA/2FFA and selects Chase index2 through enabled2D62->1670.95B0 doubles
only finale-owned note durations, restoring the original1280 ticks per voice;
Act2 retains640 ticks and its2x animation. Never change the shared sound clock,
pitch, waveforms, sound PROM or original note/control streams for this finale.

Use original2195 closing timer once. State34 gate04F2 retires4FCE/4F00, zeros
winner lives4E14/15 even if the award earned a life, and invokes0940/state06.
Native two-player swapping preserves the opponent; two winners end the game.
Never initialize board55 for a winner. Rack skip plays Act6 and awards the
100000-point win bonus; it still earns no ordinary timed clearing award.
Run test_act6.py normally/--installed,
test_missy_intermission.py, clearing-bonus, all-board parameters, HUD, natural54
and rack54 start/color checks, rotation and normal/inverted ghost-speed checks.
See docs/ACT6_YOU_WIN.md. Emulator evidence does not establish physical I/O
safety or complete interactive gameplay/audio validation.

## Native startup/service alignment grid

Native3253 loads stack table3AE2, then325F-327C draws the monitor grid with
ALL FOUR glyphs3C-3F. They are live during cold boot and after leaving service.
Never allocate them to animation or text. Normal packaging must check all64
original grid-art bytes against startup_grid_graphics, after every graphics
patch. Finale quarter-turns use27/11/1F/2F; the latter three are obsolete HUD
source art already remapped into centered glyphs, with no active rendering use.
Allocation taps must start at frame1, include the cold grid and retain a positive
grid control. Do not infer freedom from gameplay-only or post-frame800 audits.
Run tools/test_startup_grid.py and --installed: actual cold boot AND service
exit, unchanged video/color RAM and exact224x288 native-grid rasters against a
source-built pre-finale complete package. --reproduce-only retains the faulty
source-built package and demonstrates the original34,272 wrong pixels/grid.
MAME Service Mode is a toggle: pulse/release to enter and pulse/release again
to exit. Merely releasing it does not exercise the service-exit grid.

## Per-player continues

Ordinary last-life0919 now requests a continue through0934/state5. State5
dispatch06CC points HIGH B957; first-divider0 initializes B92A on the next
IRQ, separate from expensive native dot-save2487. Restore configured lives,
clear only the accepting player's three score bytes and redraw native zero;
retain high score/stage/extra-life flag/saved dots and energizers/stopwatch/opponent,
and set state9 without swapping the current player when accepting. Timeout
092B/state6 retains0940's native handoff. Stage54 victory bypasses0919 and
never offers a continue. No continue after an ordinary nonfinal life/demo.

Count4FCF=10/divider4FD0=60/previous Start4FD1 are above the4FC0 stack.
Native coin conversion02DF calls BA80: mode3/state5/active offer only, reset
10/60 for each debounced accepted coin (including partial coin ratios),
restore displaced A=(4E6B), preserve BC/DE/HL. Held coins do not loop-reset.
Match fresh active-low Start bits5/6 to4E09; spend ONE BCD credit or free play.
New-game BE9B clears15 bytes4FC3..4FD1. Keep both player states intact.
AcceptB992 calls B9B7: native2B0B selects4E80/4E84, clear three BCD bytes,
then2AAF redraws only that header. The fourth-byte extra-life flag stays.
Never clear scores on offers, coins, rejected Start presses or timeout.
Saved-maze enqueue B8B6 tail-jumps B9C7 to blank the native credit ones digit
at4033, outside the gameplay meters. Restore AF and original task00/01; the
life redraw replaces tens4034. Cover accepts and timeout/player handoffs,
with no score/credit RAM changes. Keep B9C7-B9D0 inside the audited padding.
Test P1 timeout with one credit, then P2 acceptance consuming exactly one;
assert the native credit counter before reseeding P2 and check gap4033
throughout restored READY/play, including after timeout handoff.

Allocate only audited inactive physical6J HIGH B92A-B9D1 and BA4F-BAE1.
Independent LOW U7392A diagnostics and3A4F Easter-egg data remain exact;
preserve physical390A-3929 failure text,3AE2-3AF3 stack table and3AF4-3B07
renderer. Audit retained source-built build/continue-baseline with
tools/test_continue_allocation.py. No graphics/PROM/maze/fruit-route changes.

Run test_continue_screen.py normally and --installed, plus source-only build,
HUD/question marks, real natural/rack board starts, rotated saved dots, finale,
intermission, ghost/bonus and attract regressions. Compare new continue IRQs
(<50688 cycles) separately from unchanged native pellet-save overruns; retain
predecessor timing evidence. Do not report all death IRQs as fitting a frame.
See docs/CONTINUES.md; refresh variation-only AnnotateMsPacManContinue.java.

Energizer1AA1..1AB0 must refresh through state-aware154B (preserve BC/DE,
native BE7D cabinet art inB), rather than blindly writing frightened1C.
Post-player1047 can start another score popup in the same slice, making
1509 skip the normal renderer while existing eyes still move home. Preserve
returning20..27 artwork and native0BD6 palette19 throughout that pause.
Run test_returning_eyes.py normally and --installed after energizer, contact,
ghost-render or continue changes; --quick --reproduce-only uses retained
source-built ghost-eyes-baseline to prove the old hollow-body defect.

## Free-play attract

Free-play0401 calls HIGH BACD in remaining6J padding BACD-BAE1; BC70-BC7E
starts through native062C/0407 at mode2/state2, skipping credit page05F3.
Keep native paid credits, P2/P1 choice, high score and continue behavior.
No extra RAM; LOW U7 Easter egg/music remain independent. Preserve the
source-built freeplay-baseline and run test_freeplay_allocation.py plus
test_freeplay_attract.py normally/--installed, continue, attract and package
checks. The build pins exact hook/helper bytes; see GAME_RULE_TRACES.md.

## Stock color PROM compatibility

The current variation keeps the original4A (82S126) and7F (82S123) installed.
From v2.0.1, only program6H,6J,U5 and character5E change. No new ROM space,
RAM, sprites or per-frame work. Exactly the old six pen-3 question pixels
become native yellow; all fruit silhouette/colors remain exact. Release builds
emit nine replacement images; historical eleven-image releases are immutable.
Run test_stock_color_proms.py, blink, Galaxian, Missy, Act6, HUD, board colors,
maze palettes, rotation, returning eyes, continues, bonus, attract and package
checks against the exact built/deployed package. Source-only CI reads no PROMs.

## Top-five high scores

Only color PROMs4A/7F are immutable. The user explicitly permits graphics
ROMs5E/5F to change. Show the back selector as one left-arrow character in the
active initial slot, not a separate BACK caption; empty records retain
hyphen3B. Use an audited unused glyph and preserve unrelated artwork.
Blank/A-Z wraps on the first letter. Second/third cycle blank, back, A..Z;
back remains transient5B internally, so one Down from A selects it. Start on that option clears its slot to blank and edits the previous
letter. Timeout normalizes a pending back option before saving; never persist
it as a literal exclamation or reset the absolute3600-tick deadline on editing.

Readable code/text is asm/high-scores.asm; tools/high_scores.py emits/checks
the exact source-built physical declarations, reserving its audited pool tails
as zero padding. Do not reclaim those islands again. Native LOW U7 music,
HIGH BB80-BB8F/BBA0-BBAF clearing effects,15B4-15E5 cocktail artwork and
unrelated graphics remain exact;4A/7F must remain original. The module changes6E/6F/6H/6J/U5/U7.

State6 word06CE qualifies only mode3/zero-life final runs, after an expired
continue or Act6. Accepted continues keep B992/B9B7, but first rank/save the completed run
with three native spaces40/40/40 before clearing the current score. Never open
initials or spend an extra credit for that save; never charge for initials
or admit retired/new players. Act6's0456 sets state6 then returns so HSS setup
does not share its cleanup IRQ. Keep clear/text setup and rows in separate IRQs.
Use up/down and either fresh Start for each letter or back; a visible3600-frame/60sec timer saves current initials.
Attract0471/4F01=FE adds600 frames after the original900-frame help hold.

4C44-4C66 is the35-byte session table;4C67-4C6E formats eight digits.
4FD2-4FD9 is entry/repeat state,4FDC previous Start;4FDA/DB are per-player extra-life flags. Optional Dallas
SRAM4B00-4B26 is outside the native RAM-test bank. Never write it on boot.
Validate HQ format signature and payload sum, load valid records after native clears,
and restore4E88 through the native header renderer. Without the adapter the
same ROM must run with a session-only table. Tests may explicitly model the
added adapter window; runtime injection is not a requirement of shipped ROMs.
Physical adapter decoding/retention is still unverified.

Run test_high_scores.py normally/--installed, continue/Act6/attract/freeplay,
natural/rack54-board starts, startup grid, sound and package checks. Preserve
source-built high-score-baseline and allocation-v5 evidence; classify native
startup reads/clears and retired039D guard, and require no other claimed-code
reads or working-RAM writers. Keep source-only CI free of ROM inputs. See
docs/HIGH_SCORES.md and variation-only AnnotateMsPacManHighScores.java.


Eight-digit scoring uses4E80-83/4E84-87 and4E88-8B as four-byte BCD.
2A78 carries into byte4 without changing awards;2A89 compares/copies all4 bytes.
Move the old extra-life bits to4FDA/DB through the enabled2B33 U5 overlay;
never treat the fourth score byte as a life flag. New-game BE9B clears25 bytes,
while accepted continues clear all4 current-player score bytes and keep both
life flags/opponent/high score. Preserve both native checksum lanes and U5
scrambling. Above99,999,999 the counter rolls over; no arbitrary RAM expansion.

Keep score rows in fixed eight-cell, zero-suppressed fields, with rank/name
columns centered as a14-cell block at x56. Center the14-cell title5BESTPLAYERS at x56;
controls read UP/DOWN: CHANGE LETTER (22 cells at x24,y248) and
1P/2P: ENTER LETTER (19 cells at x40,y264). Timer digits are centered at
x104/112,y72 below the heading. Zero displays as one0.
Attract clear/title and row rendering must run in separate IRQs too.
Player HUD fields start at43FD (P1) and43EA (P2), one character left of the
native anchors. Keep initial draws, current-score updates and Act6's source
copy aligned; the high-score digits also move one character left to43F3.

During a continue, Up plus a fresh matching Start declines through092B BEFORE
coinage checks or credit subtraction. Start alone accepts; wrong Start and
held Start retain their existing behavior. Upright shares IN0; cocktail P2 uses
IN1. Keep on-screen YES/NO instructions and cancellation tests for both players.
Extra audited allocations are LOW39D2-3A4E (alternate-name text), orphan
3D34-3D3B after the complete native bonus record including erase terminator,
redundant copyright tail3D55-56 after its complete erase record, old starring
3D95-3DA4 whose pointer33 already targets B630, retired hook tail0474-78,
and skipped2537-3C
(door helper returns at253D), and HIGH B3F9-B3FF (after Act6's tail JP2400).
Never allocate16B4-7,16DC-F or16FD-FF: daughterboard overlays own those bytes.
Allocation v8 extends the retained v5 predecessor audit across3D00-3DA4.
Keep active bonus3D00-3D33, copyright3D3C-3D54 and Blinky/Pinky3D67-75/3D86-94
byte-identical. Use test_high_score_allocation.py --verify-existing to classify
startup/PRNG accesses and host fixture bulk-clears separately from native writers.

HSS controls layout retains all814 previously reserved bytes and owns the
existing16-byte continue reset at HIGH B9B7-B9C6 in place. Native2359-2361
already clears4C00-4FBD, so BOOT need not clear the session table twice.
SUM requires A=0 from either BOOT's state/signature path or SAVE's signature
invalidation through LDIR; returns checksum in A/C and HL at payload end.
BACK at0580 uses a relative branch to DRAW at0593; preserve their placement.
CELL and blank-column skips share the existing HIGH B7C4 advance tail.

Continue caption layout shares the HSS readable source and digit writer. Keep
UP AND matching1P/2P START above NO, with ADD COIN or blinking matching Start
above YES. Use ASCII31/32 text digits so P aligns. GAME OVER and the countdown
identify the offer; the duplicate CONTINUE line was removed under the user's
instruction to simplify prompts and keep the attract challenge tagline.
The user also approved one title exclamation and none on the help sheet.
LOW39A3-39AF and3E4F-3E5B are audited orphan PUCKMAN/OTTOMEN records,
not diagnostic instructions; allocation-v9 observes no predecessor reads.
Preserve diagnostic3E5C onward. Continue edge compaction moves acceptance
B996->B992 and the cancel call B984->B980; BA80 coin reset preserves HL
while storing10/60 together, with displaced coinage return now BA9C.

Initials Up/Down holds must edit immediately, pause24 ticks, then repeat every6.
Changing direction restarts24; released input never edits. Start remains a
fresh edge from either Start button. Keep the absolute3600-tick deadline. JOY4FD8 and repeat
4FD9 must stay adjacent (source assertion); previous Start is4FDC and is captured
at entry. The v9 RAM audit already watches4FDC; only native3050/30CB startup
writes were observed. Do not move the life flags4FDA/DB or change SRAM format.

Initials credit redraw calls native2BA1 each tick after the countdown. Leave
native0267/02AD as the sole IRQ coin-processing calls; never double-convert
coins. Both1P/2P Start edges confirm a letter (mask60), while continue
eligibility/cancellation remains matching-player only. The prior separate
BACK caption is retired in favor of a single arrow in the selected initial
cell. Do not restore that caption or its native draw/erase helper.

The initials left arrow uses5E glyph85 (16 bytes), built from
graphics/high-score-arrow.asm. Its pen3 strokes inherit the row's native
color. Retained source-built allocation-v9 has zero rendering writes of85
across boot/54 boards/all scenes/288 fruit tours/service; exclude only native
RAM-test pattern writes at3050. Native marquee code3ED0-3F7E stays exact.
Preserve all other5E bytes,5F, both sound PROMs and especially original4A/7F.
The HSS code/text module now emits954 bytes within the same963-byte pools.
B418's jump must remain C3BC38;B41B-41F is already reserved HSS padding/code,
so do not require that owned tail to remain zero.

PICK_LETTER shares CHECK_BACK's sentinel test, then chooses lower bound40
for first initial and41 for later initials using CP3 carry/RL B. Later
blank+Up and A+Down select5B; leaving5B selects A with Up or blank with Down.
Blank+Down wraps Z and Z+Up wraps blank. Keep both starts/hold repeat/deadline
unchanged. Entry clear/title shares ATTRACT_SHOW; TIMER_DIVIDE is a small
owned-island helper. No further graphics/PROM changes are needed for ordering.

Accepted-continue ranking and final initials must share FIND_SETUP/INSERT/COPY.
Carry means no qualifier (leave table/SRAM alone); success returns HL at the
initials and B=3, with carry cleared by native2B0B and preserved by LDIR/loads.
CONTINUE_SAVE fills three spaces and calls the same PERSIST transaction as
completed initials. Clear only the accepting score afterward, then native2AEC
redraws existing headers (skip2AE5, which clears both scores). Preserve the
native high-score header, opponent, life flags, credits and same-player restart.
Retarget B941/B954/B964 through source-built symbols when relocating the
continue captions/clocks; their exact hooks remain verified. Test both players,
320 then continue then310, repeated/higher/tied/nonqualifying runs, P2 solo and
fresh-process SRAM reload. No new RAM or graphics/PROM changes for this fix.
