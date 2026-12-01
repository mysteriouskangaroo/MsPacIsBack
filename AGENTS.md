# Ms. Pac-Man project instructions

This is a separate Z80 arcade project. Eight Ball Champ's 6803/DASM,
C000-FFFF layout, divide-by-ten scoring, PinMAME and EPROM formats do not apply.

Treat roms/ as immutable, local user inputs. Do not download game ROMs or take
assets from MAME's installed ZIPs. Initial analysis may import the supplied
Ms. Pac-Man program chips; normal builds must use assembly source alone.
CI must use -SkipPackaging and must not read ROM inputs, package, deploy, or
run MAME. Never commit supplied ROMs, downloaded tools, or generated images.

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
Keep reference ZIPs under each tree's build/roms/. The user explicitly
authorized the named variation build to rebuild and deploy mspacman.7z into
C:/games/mame/MAME 0.158 ROMs/. Use the immutable project roms/mspacman.7z
and roms/mspacman/ as the merged-set packaging reference. Replace
mspacmnf/pacfast.6f and add mspacmnf/u6 from source-built chips;
preserve all parent and other clone entries. The user also authorized a loose
clone-specific U6 at C:/games/mame/MAME 0.158 ROMs/mspacmnf/u6. MAME prefers
CRC matches over nested archive names, so that loose override is required to
select modified U6 without changing the parent. Verify/deploy the archive and
that exact override together; verify the U6 actually loaded into MAME.
Do not deploy a separate mspacmnf.7z. Package under
build/merged-roms/, test that exact merged archive, and preserve the first
installed mspacman.7z under build/deployment-backup/ before atomic replacement.
Never alter supplied inputs. -SkipPackaging must not package, deploy or read
the merged template/destination.
The exact built complete archive plus the recorded clone-local U6 must be
the files tested. -SkipPackaging must not package/deploy the override either.

A source build proves structure only. A MAME smoke pass proves only the
scripted startup/attract/input/video checks reported by that test. It does
not validate every game rule, sound playback, physical hardware or timing.
Require focused game tests and interactive testing before gameplay-ready
claims; verify board wiring, chip types and timing before EPROM deployment.

The user selected the original speedup-chip version for current rule changes.
Keep its unchanged canonical source/analysis in src/speedup-originals/ (driver
mspacmnf); mspac-is-back now derives from that verified reference. Its package
is the merged mspacman.7z plus clone-local U6. Keep the slow stock originals
as a separate reference. The ghost-speed multiplier applies to roaming ghosts,
at 150% of original speed while not blue, including tunnel speeds. Blue
ghosts retain original frightened speed, using per-ghost 4DA7-4DAA flags.
Returning eyes and house movement are explicitly excluded by the user.

Maze progression retains the stock first thirteen boards (2 on layout 1, 3 on
layout 2, 4 each on layouts 3 and 4). Board 14 begins a repeating sixteen-board
cycle: four each on layouts 1, 2, 3 and 4. Use shared selector 94BD, not a
reset of overall level 4E13. Difficulty, fruit, palettes and intermissions
continue using the overall level. U6 variation source is decoded assembly at
8800-97FF; the reviewed source_encoding=u6-decoded build step scrambles it
back into the physical 4096-byte U6. Other trees retain physical byte source.
