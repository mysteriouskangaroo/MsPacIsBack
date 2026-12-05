# Nine mazes, eighteen presentations

The cycle begins with a new game and repeats after board18. This supersedes
the older thirteen-board opening/four-of-each cycle and board30 rotation rule.
Overall level still advances. Maze selection/orientation follow the18-board
cycle below; [colors](MAZE_PALETTES.md) change every level on a separate
six-color cycle.

| Boards in each cycle | Maze | Orientation |
| --- | --- | --- |
| 1-4 | Native Ms. Pac-Man 1, 2, 3, 4 | Normal |
| 5 | Original Pac-Man | Normal |
| 6 | Mixture 1: Ms. 1 top / Ms. 4 bottom, split row 16 | Normal |
| 7 | Mixture 2: Ms. 4 top / Ms. 2 bottom, split row 16; two tunnels | Normal |
| 8 | Mixture 3: 2 top / 3 bottom, split row 16 | Normal |
| 9 | Mixture 4: Ms. 3 top / original Pac-Man bottom, split row 15 | Normal |
| 10-13 | Native Ms. Pac-Man 1, 2, 3, 4 | 180 degrees |
| 14 | Original Pac-Man | 180 degrees |
| 15-18 | Mixtures 1, 2, 3, 4 | 180 degrees |

Mixtures use the reviewed28x31 grids in
`src/mspac-is-back/asm/hybrid-mazes.json`. Ordinary-dot counts are222,240,236,240,
with four energizers each. All supplied corridor graphs have no dead ends,
unreachable cells or open2x2 areas; paired wraparound tunnels are retained.
The classic maze uses the source-reconstructed original Pac-Man geometry.
Its moving bonus uses generated valid routes through that maze.

The current set moves the former mixture2 into slot1. Slot2 is a newly
generated Ms.4 top / Ms.2 bottom maze, with native paired tunnels at zero-based
rows13/23. Four opened cells at x1/26, y14/15 join the lower outer loops to the
upper tunnel without dead ends. Six house-approach dots become empty corridor
cells to retain the native240-dot bitmap capacity.
The difficult mixture3 and the approved mixture4 retain their exact grids,
wall glyphs, pellets, energizers and full fruit tours. The selected shapes
are stored in `asm/hybrid-mazes.json`; `asm/hybrid-mazes-test.json` retains
the earlier preview candidates. Boards15-18 rotate the
same four mixtures, as do later repetitions of the18-board cycle.

All four top halves and all four bottom halves differ. The following compares
walkable corridor cells in the same orientation, ignoring dots and wall art.
The percentage is the differing cells divided by the union of corridor cells;
shared outer walls and ghost-house filler do not inflate similarity.

| Mixtures | Differing corridor cells | Corridor difference |
| --- | ---: | ---: |
|1 / 2|168|42.2%|
|1 / 3|216|50.7%|
|1 / 4|186|45.8%|
|2 / 3|224|51.9%|
|2 / 4|194|47.1%|
|3 / 4|190|45.9%|

Mixtures1/2 are the closest pair;2/3 differ most. Undirected corridor
connections differ by53.0-64.3% across the six pairs. These measures support
a varied layout set; they do not establish difficulty or optimality over
every possible hybrid.

Mixtures3/4 have36/38 junctions (degree at least3) and20/22 independent
cycles, respectively. All four corridor graphs have zero bridges and zero
articulation cells, including the wraparound tunnel connections. A single
tunnel therefore accompanies substantial route choice through ordinary
corridor loops. This is graph connectivity evidence, not a ghost-escape
guarantee during play.

## Source and physical storage

`maze-sources.json` describes the source-built native walls, dot streams and
metadata; `graphics/hybrid-wall-source.json` describes native wall pixels.
No original CPU ROM is a generator/build/CI input. Regenerate reviewed blocks:

```powershell
python tools/generate_hybrid_mazes.py --write
./build.ps1
```

A normal build verifies that generated assembly, geometry data and graphics
match their source inputs. `-SkipPackaging` assembles all CPU/graphics changes
without original ROM inputs, packaging, deployment or MAME.

All nine wall streams plus their63-pair dictionary occupy1181 bytes; packed
dot streams plus the seven-value dictionary occupy1019 bytes. Wall expansion
is acyclic with maximum depth3. Dot words encode bit cursors, not CPU pointers;
the decoder consumes exactly240 offsets and retains the existing30-byte saved
bitmap. A sentinel protects the final two-byte read window. No new persistent
RAM, emulator memory or runtime Lua is used by the delivered game.

| Data pool, CPU address | Capacity | Used | Free |
| --- | ---: | ---: | ---: |
|U6 88C1-93DB|2843|2835|8|
|U6 93F9-9469|113|112|1|
|HIGH6J B9D2-BA4E|125|125|0|
|HIGH6J BD00-BDBF|192|190|2|
|U6 8800-8807 (retired exit pointers)|8|8|0|
|U6 9474-947B (retired wall pointers)|8|8|0|
|U6 9499-94A0 (retired dot pointers)|8|8|0|
|U6 94B5-94BC (retired total pointers)|8|8|0|
|U6 951C-9523 (retired power pointers)|8|8|0|
|U6 9578-957F (retired scatter pointers)|8|8|0|
|U6 95DF-95E2 (retired tunnel pointers)|4|0|4|
|U5 87F8-87FF (retired entrance pointers)|8|7|1|
|U6 97F8-97FF (unused greeting tail, after decode trap)|8|8|0|
|HIGH6J BE4F-BE5B (obsolete Pac-Man text)|13|12|1|

These pools include geometry tables, dictionaries, native/new fruit scripts,
scatter and tunnel metadata. Seventeen data bytes remain free. BDC0-BE4E is
reserved for board-configuration helpers, not maze data. HIGH6J B7CB-B909 holds the decoders,
selector and handoff helper. Existing startup, diagnostics, sound/music,
Easter egg, decode traps and93DC-93F8 executable island are preserved.
Physical chip sizes and daughterboard scrambling remain unchanged.

Eight keyed nine-entry tables share selector94BD. Fixed helper entries:
B7CB stage modulo18;B7CE geometry;B7D1 wall expansion;B7D4 packed dot offset;
B7D7 mirrored wall glyph;B7DA pre-draw board handoff. Modulo reduction has at
most four subtractions even at board256. The Z80 board byte is never reset.

Ten5E glyphs provide thin outline-only seam joins: six blank slotsC8-CD and
four duplicate aliasesF6-F9. Native uses of the latter first remap to
pixel-identicalE6/E7/EA/EB. Full native curl tiles close the new lower tunnel
mouths; outside non-walkable cells can contain those visual returns without
changing the supplied collision graph. Mixture3 uses the original two-pixel joins again: filled eight-pixel walls
visually overlapped actors in the neighboring corridors. Tile positions and
collision masks are unchanged. Each glyph has its exact mirrored and
rotated counterpart. Existing native wall pixels remain unchanged.

The prior fruit disappearing fix at8784->BCE0 remains intact. Native four-way
route selection and29-step house circuit are retained. Original four mazes
keep their original scripts; hybrids/classic receive graph-checked native
packed direction scripts for all entrances/exits.

## Continuous fruit routes

The former shortest-path generator joined an entrance, the native29-step
house circuit, and an exit without checking their headings. On mashups and
the classic maze, some handoffs therefore reversed along the corridor just
traversed. The reproduced old-ROM failure was at tile(16,17).

Route search now retains the previous tile as part of its state. It forbids
immediate retracing and accepts a house-circuit join only when the following
step also continues without a reversal. Every generated entrance/exit pairing
is checked as a whole against the source corridor graph. The four native
Ms. maze scripts and common29-step circuit remain unchanged. Upright and
rotated stages share these corrected logical routes; no runtime pathfinding,
new movement instructions, RAM, or hardware writes are added.

Longer scripts fit the existing physical pools by sharing exact byte-aligned
packed-script fragments, allocating the largest scripts first and filling
the smallest usable pool. The24-byte geometry directory is reserved first at
88C1; selector94BD uses generated `HYBRID_DIRECTORY`, replacing its formerly
hard-coded BDA4 pointer. All eight tables still share the same fixed entry ABI.
Relative to the preceding build, this fix changes physical6J and encodedU6
only; graphics/PROMs and all other CPU chips are byte-identical.

`tests/hybrid-fruit.lua` now independently chooses all16 entrance/exit pairs
for each of18 presentations:288 complete native fruit lifecycles. The initial
continuity build's built and installed archives passed24,832 corridor-center checks against
source geometry AND rendered wall tiles. All160 generated classic/mashup
cases also passed adjacent-step/no-reversal checks, including both script
handoffs. Source-only tests independently decode the packed ROM scripts and
the native house circuit. Records are under
`src/mspac-is-back/build/fruit-route-*` and `hybrid[-installed]-report.json`.

## Scenic mashup entrances

Continuity alone still chose the shortest heading-valid entrance and exit.
That made the first corrected mashup paths cluster near the house. The four
entrances now visit authored outer-lane waypoints before reaching the house:
choices0/1 tour the lower right/left and choices2/3 the upper left/right.
`asm/fruit-routes.json` owns those destinations separately from the reviewed
maze grids. Shortest-path search connects individual legs; it no longer picks
the shortest whole entrance. Exits retain independent four-way selection and
the native29-step house circuit remains unchanged. Stages15-18 rotate the
same logical tours; native Ms. mazes and classic Pac-Man routes stay intact.

| Mashup stage | Entrance0 | Entrance1 | Entrance2 | Entrance3 |
| --- | ---: | ---: | ---: | ---: |
|6|42|51|39|30|
|7|35|40|54|51|
|8|63|78|54|39|
|9|67|70|52|47|

Counts are corridor steps before the house circuit, including the entry from
outside. Every entrance is at least eight steps longer than the direct
heading-valid route, and every release must reach its waypoint. The paths
remain native two-bit scripts, below the signed128-step limit, with no new
RAM, runtime search, movement code, hardware writes or added per-step work.

Offline byte-aligned suffix/prefix overlaps pack all scripts into441 bytes.
Only unexecuted high bits of partial final bytes may change; the native mover
counts down through exactly the original low two-bit commands. Source tests
independently decode those commands, counts and starting positions. No fruit
tour is shortened, including mixture3's78-step entrance. No runtime decoder,
movement instruction, per-step work or timing is changed by this packing.
Small records can also alias exact byte spans in existing packed objects.
The directory, all eight pointer tables and all18 fruit descriptor arrays
are reserved before smaller objects to prevent unusable fragmented holes.

Additional space originally came from52 superseded pointer-table bytes:94BD
compares their address low bytes against the generated directory and never
reads the old contents. The source trace preserves all identifiers/callers,
8808's circuit and the live cutscene dispatch beginning95E3. A pre-change
source-built package is retained in `build/scenic-fruit-baseline`; the read
audit runs cold boot/extended attract, all54 starts/all six scenes, all288
fruit lifecycles, and service entry/exit. `tools/test_fruit_table_allocation.py`
records bounded evidence, not proof of every possible runtime state.

The distinctive set also reclaims29 bytes: U5 entrance identifier87F8-87FF,
the unused greeting tail97F8-97FF, and HIGH6J BE4F-BE5B legacy Pac-Man text.
The full97F0-97F7 decode trap and live code before87F8 stay intact; BE4F is
outside the reserved BDC0-BE4E helpers and before the fixed BE5C entry table.
Enabled LOW3E4F text/diagnostics belong to separate U7 and remain unchanged.
`python tools/test_fruit_table_allocation.py --distinctive` audits these spans
against the saved source-built pre-change archive in
`build/distinctive-maze-baseline`, across cold boot/extended attract, all54
starts/all six scenes,288 fruit lifecycles and real service entry/exit.
The report is `build/distinctive-maze-allocation-report.json`.

The focused motion test additionally requires all128 mashup cases (four
mazes, two orientations,16 entrance/exit pairs) to visit their authored
waypoints before exit selection. Every observed center is checked against
both source corridors and rendered walls, with adjacent steps and no immediate
retracing across all three route phases. The latest counts and exact archive
hashes are in `hybrid-report.json` and `hybrid-installed-report.json`.
The earlier scenic-update archives passed288 lifecycles and27,008 corridor-center checks each,
including128 waypoint tours and160 reversal-free generated routes. The53
source tests,21 regression commands and two additional attract/help runs
also passed. `build/scenic-fruit-verification.json` records the exact source
and archive hashes; `build/scenic-fruit-routes.svg` previews all16 entrances.

## Post-intermission placement repair

Before the current reorder, rack-skip reproduction exposed three first-cycle
mismatches on boards6,14,18,
following Chase, Missy and Surprise. `4F00` still marked the finished cutscene
while queued wall/dot drawing ran; actor initialization cleared it later.
The maze drew upright, but actors/collisions then used rotated coordinates.

0988 now callsB7DA. Only mode3/state23 clears the completed scene flag before
queuing any board drawing. The helper retains original task00/parameter01,
register behavior and all subsequent tasks. Attract and live intermissions
keep their flag. The later93DC sprite/color handoff guard remains intact.
The real-transition test now compares wall orientation as well as actor colors,
and can advance using the actual rack-test DIP with `--rack-skip`.

## Verification and limits

Both bank views were refreshed in the variation Ghidra project, with reproducible
annotations in `AnnotateMsPacManMazeCycle.java` and no script errors.

Source assembly validates exact capacities, complete coverage, encoding,
startup checksums, all allocated bytes and fixed entries before packaging.
MAME tests use the complete merged archive with shared/root replacements;
`--installed` uses that exact deployed archive. Focused checks cover:

- All256 level bytes/eight tables;93 renders; independent source-grid collision
  masks; partial dot/energizer save/restore, completion and two-player exchange.
- All18 presentations;288 actual fruit lifecycles across all16 entrance/exit
  pairs;27,008 corridor centers; no decoder-trap reads; all64 rotated wall
  bitmaps and four native alias bitmaps.
- 93 real board starts and all opening intermissions, including rack skipping;
  wall orientation, shadow/buffer/hardware colors, HUD confinement and stack/
  interrupt observations. The pre-fix test reproduced boards6/14/18 exactly.
- Fixed HUD, READY placement, controls, actor artwork/mouth phases, ghost-speed
  tiers, timed reversal warnings, colors, bonuses, fruit popup repair and scenes.

The installed transition runs passed93 starts each through dot completion and
rack skipping. Their lowest observedSP was4F80, above native animation state
ending4F5B. Maximum measured IRQ work was30204 and45553 T-states respectively,
against50688 T-states per frame. Rack tests include300 active frames on board6;
these observations are bounded and do not prove every possible game state.

These tests seed RAM/registers or inputs to reach scenarios; shipped ROMs do
not require those scripts. Samples bound observed stack/interrupt work, not
every possible runtime path. Interactive play, sound playback, service testing,
board revision/chip pinout/programmer settings and real-board timing review
remain necessary before physical installation. The game retains its original
byte-sized level counter and other unrelated late-game behaviors.

Relative to the preceding variation, this feature replaces physical CPU chips
6E,6H,6J,U6 and graphics5E. A complete installation still needs all previously
modified chips/PROMs recorded by the build; do not program decoded CPU images.
