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
| 6 | Mixture 1: 1 top / 3 bottom, split row 18 | Normal |
| 7 | Mixture 2: 1 top / 4 bottom, split row 16 | Normal |
| 8 | Mixture 3: 2 top / 3 bottom, split row 16 | Normal |
| 9 | Mixture 4: 2 top / 4 bottom, split row 16 | Normal |
| 10-13 | Native Ms. Pac-Man 1, 2, 3, 4 | 180 degrees |
| 14 | Original Pac-Man | 180 degrees |
| 15-18 | Mixtures 1, 2, 3, 4 | 180 degrees |

Mixtures use the exact user-supplied28x31 grids in
`src/mspac-is-back/asm/hybrid-mazes.json`. Ordinary-dot counts are230,222,236,228,
with four energizers each. All supplied corridor graphs have no dead ends,
unreachable cells or open2x2 areas; paired wraparound tunnels are retained.
The classic maze uses the source-reconstructed original Pac-Man geometry.
Its moving bonus uses generated valid routes through that maze.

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

All nine wall streams plus their63-pair dictionary occupy1178 bytes; packed
dot streams plus the seven-value dictionary occupy1030 bytes. Wall expansion
is acyclic with maximum depth3. Dot words encode bit cursors, not CPU pointers;
the decoder consumes exactly240 offsets and retains the existing30-byte saved
bitmap. A sentinel protects the final two-byte read window. No new persistent
RAM, emulator memory or runtime Lua is used by the delivered game.

| Data pool, CPU address | Capacity | Used | Free |
| --- | ---: | ---: | ---: |
|U6 88C1-93DB|2843|2843|0|
|U6 93F9-9469|113|111|2|
|HIGH6J B9D2-BA4E|125|114|11|
|HIGH6J BD00-BE4E|335|188|147|

These pools include geometry tables, dictionaries, native/new fruit scripts,
scatter and tunnel metadata. Their160 remaining bytes are scattered, not a
promise that another complete maze fits. HIGH6J B7CB-B909 holds the decoders,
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
MAME tests use the complete merged archive and nine clone-local overrides;
`--installed` uses the deployed files. Focused checks cover:

- All256 level bytes/eight tables;93 renders; independent source-grid collision
  masks; partial dot/energizer save/restore, completion and two-player exchange.
- All18 presentations;72 actual fruit lifecycles across every entrance/exit
  choice;5824 corridor centers; no decoder-trap reads; all64 rotated wall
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
