# Ms. Pac Is Back

Ms. Pac-Man arcade reconstruction and rule changes, with canonical references,
reassemblable Z80 source, Ghidra analysis, local MAME tests and source-only CI.

Current release: **[v2.0.4 - December 14, 2026](releases/20261214-latest/)**.
The release number is recorded in [VERSION](VERSION).

Version 2.0.4 adds a five-player high-score table, eight-digit scores and
initials entry. Continuing saves a qualifying completed run with three blank
initials before resetting that player's score; a later lower score cannot
remove the earlier higher entry. The table supports the optional Dallas SRAM
adapter and never initializes its saved memory on boot.

Upgrading from v2.0.3 requires **6E, 6F, 6H, 6J, U5, U7 and 5E**; filenames
identify changed and unchanged images. U6 and5F are unchanged. The release
includes nine program/graphics images and preserves the original **4A and7F
color PROMs**. Historical v2.0.1 files remain archived with their custom color
PROMs. See [stock-PROM compatibility](docs/STOCK_COLOR_PROMS.md) and
[high-score behavior and validation](docs/HIGH_SCORES.md).

The current variation retains the original speedup-chip behavior and runs as
**mspacman** from the flat `mspacman.zip` package.
The attract-screen title reads **MS. PAC IS BACK!** in the native uppercase
font. See [title implementation and validation](docs/ATTRACT_TITLE.md).
An illustrated instruction sheet follows the character introductions, with
fruit values first and aligned image/text rows revealed one line at a time.
See [instruction layout and validation](docs/ATTRACT_INSTRUCTIONS.md).
Ms. Pac-Man keeps her fast-chip behavior. Normal roaming ghosts move **33%
faster on boards1-5,50% on6-18,60% on19-36 and70% on37-54**,
all relative to unmodified board-1 ghosts. These targets replace the stock
speed increases rather than compounding them. Blinky retains his low-dot
boosts on every board, and tunnels retain their proportional slowdown.
Blue ghosts retain their original frightened speed, including in tunnels
and while flashing.
Returning eyes and movement inside the ghost house retain their original speed.

Completing board54 awards100,000 extra points and plays **ACT6 YOU WIN**:
a native **ACT6 / THE END** clapper opens the scene, all nine characters
celebrate with family jumps and baby Galaga spins, the final score appears, and Chase
plays at its normal pace. That player's run ends; the other player continues
in a two-player game. See [ending implementation and checks](docs/ACT6_YOU_WIN.md).

The current source adds a **top-five table with three-letter initials** after
declined continues and board54 wins. Scores support eight digits without leading
zeroes, with a centered table and visible60-second initials timer. Hold Up and
press your Start to cancel a continue; Start alone accepts. It uses the existing graphics and color
PROMs, with optional saving through the Dallas SRAM adapter. See
[high-score controls, hardware and verification](docs/HIGH_SCORES.md).

The maze sequence repeats every **18 boards**, with one stage per presentation:

1. Boards 1-4: the four original Ms. Pac-Man layouts.
2. Board 5: the original Pac-Man maze.
3. Boards 6-9: mixtures 1, 2, 3 and 4.
4. Boards 10-18: those same nine mazes in the same order, rotated 180 degrees.

Maze colors change every level: orange/peach, light blue, tan with red dots,
dark blue, original Pac-Man, then the original returning-maze3 palette.
That six-color order repeats from board7. See [maze palettes](docs/MAZE_PALETTES.md).

Board19 returns to layout1. Overall difficulty, ghost speed, fruit, palettes
and intermissions continue advancing. Scores and bottom fruit/lives/meters
stay upright; actors stay upright and controls remain screen-relative. READY
appears above the rotated house. See [hybrid mazes and validation](docs/HYBRID_MAZES.md).

After board **14**, the second Act III becomes **ACT 4 MISSY**. Junior waits
beside his parents, and the stork reveals a baby girl with a tiny red bow.
The stork, drop/bounce animation and timing stay original. After board **18**,
the third Act III becomes **ACT 5 SURPRISE**: the stork reveals a baby-sized Galaga
alien while both older children face outward beside Ms. Pac-Man. The alien
is based on the supplied image. Junior after board 9 stays original.
See [intermission implementation and checks](docs/MISSY_INTERMISSION.md).

After **banana on boards7-8**, **Galaxian on board9** is worth **7,650 points**.
From board10, maximum bonuses cycle apple, pear, banana, Galaxian. Each eaten
energizer lowers each newly appearing bonus by one step. The bottom display
shows one stage-bonus icon beside the overall stage number, retaining the
question-mark fruit icons on later stages. See [bonus behavior and checks](docs/GALAXIAN_BONUS.md)
and [stage display](docs/STAGE_HUD.md).

Energizers last6 seconds on board1,5 on2-3,4 on4-5,3 on6-9,2 on10-18,
and1 on19-27; they give no blue time from28. Each life/board starts pursuit
after4 seconds of unpaused active play, begins blinking at5.4 seconds (1.6 seconds
before the first reversal, two normal blinks followed by two at double speed), reverses at7 seconds, then
uses the board-specific random reversal intervals.
See the complete [board table](src/mspac-is-back/gamerules.md).

## Build and deploy

`./build.ps1` assembles and validates the variation, tests both its internal
merged archive and a flat **mspacman.zip**, then deploys the flat ZIP to
`C:/games/mame/MAME 0.158 ROMs/mspacman.zip`.

The installed ZIP contains exactly thirteen root ROM files with standard
Ms. Pac-Man names, including the current fast program under `pacman.6f`.
There are no subfolders. Deployment removes conflicting Ms. Pac-Man archives
and loose sets from that ROM directory, preserving recoverable backups under
`build/deployment-backup/`. Launch the installed game as **`mame.exe mspacman`**.

The internal regression package starts from the original **roms/mspacman.7z**, retaining all
**77 files and 16 variation folders with exactly the same paths**. The build
replaces **mspacmnf/pacfast.6f** and ten shared root ROMs: `pacman.6e`,
`pacman.6h`, `pacman.6j`, `u5`, `u6`, `u7`, `5e`, `5f`, `82s123.7f` and
`82s126.4a`. The other **66 files remain byte for byte unchanged**. Shared
replacements also affect other variations that use those ROMs; their original
behavior is not guaranteed by preserving the archive's structure.

Local MAME gameplay uses **mspacman.zip** in the configured ROM directory. It
needs no loose ROM folder or separate clone archive. Stock MAME still reports expected checksum differences
for modified ROMs; its menu's stock-ROM audit can reject them, so use the direct
command or project launcher.

The installed ZIP is built at `src/mspac-is-back/build/flat-roms/mspacman.zip`.
The internal merged output remains `src/mspac-is-back/build/mame-roms/mspacman.7z`.
`package.json`, `deployment.json` and `verification.json` record exact archive
members, byte verification, tested output and destination. The first installed
archive remains recoverable at `build/deployment-backup/mspacman.pre-build.7z`.
The conflicting merged/clone archives and loose sets are retired to the backup
folder. Immutable inputs under `roms/` are untouched. Source-only
`-SkipPackaging` builds do none of this packaging or deployment.
See [package validation details](docs/MERGED_BUILD.md).

## Create a release

Run from the project root:

```powershell
.\release.ps1
# Or choose the release date:
.\release.ps1 -Date 20261211
# Label each image by comparison with an earlier release:
.\release.ps1 -Date 20261211 -CompareTo releases/old/20261210
```

Update `VERSION` for a new numbered release. The script reads that version,
builds, validates and runs the normal MAME startup checks, then
copies only the 9 program/graphics images for stock-PROM builds (historical builds used 11 physical chip images) into `releases/YYYYMMDD/`.
Each image must match the validated build exactly. The complete `mspacman.7z`
stays local for MAME testing/deployment and must never be included in releases.
With `-CompareTo`, filenames end in `-CHANGED-REBURN.bin` or
`-UNCHANGED-NO-REBURN.bin`, based on exact image hashes against that release.
Without it, files are named `mspac-is-back-<socket>-YYYYMMDD.bin`.
Reusing a date requires the same filenames, preventing stale duplicate images.
Commit the dated folder when ready.
Build reports stay under `src/mspac-is-back/build/`.
Each release also generates and deploys the companion free-play-only
`build/bitkit2/mspacman-bitkit2.zip`; it stays outside the physical chip folder.
After generation, mark the current folder with a `-latest` suffix and move
the previous release into `releases/old/`, keeping its original date and files.
Update the current-release link and the history in `releases/README.md`.
See [required chips](releases/README.md) for the socket list and hardware notes.

## BitKit2 ZIP export

After a successful local build, run:

```powershell
python tools/package_bitkit2.py --test-mame
```

This creates `build/bitkit2/mspacman.zip` with the thirteen original ROM names
at the ZIP root, without subfolders or other variants. It contains the current
game, including the fast 6F bytes named `pacman.6f`, both graphics chips and
the unchanged original color/sound PROMs. **Use this `mspacman.zip` for the
standard Ms. Pac-Man entry.** The script verifies every ZIP member
against the build and tests the exact ZIP alone in MAME. BitKit2 hardware still
needs testing. The normal merged MAME archive and physical release files stay
separate. See the [BitKit2 ZIP guidance](https://craftymech.com/bkm/BitKit2_Manual.pdf#page=45).

To run this flat export in MAME, select its ROM directory and standard set name:

```powershell
mame mspacman -rompath C:\code\MsPacIsBack\build\bitkit2
```

The optional `--set mspacmnf` export is `build/bitkit2/mspacmnf.zip`, containing
`pacfast.6f` instead of `pacman.6f`. Both exports use identical current game
bytes; only the ZIP name and 6F member name differ. Each ZIP is checked against
its own MAME set's filename list and tested alone, without a parent archive.

For automatic free play on BitKit2, use the companion distribution:

```powershell
python tools/package_bitkit2.py --free-play --deploy
```

This creates `build/bitkit2/mspacman-bitkit2.zip` and copies it to
`C:/games/mame/MAME 0.158 ROMs/mspacman-bitkit2.zip`. Rename a copy to
**`mspacman.zip` for uploading as the standard Ms. Pac-Man game**. It has the
same thirteen root member names. This variant always selects free play,
keeps attract mode cycling, and accepts 1P/2P starts without credits.
Lives, bonus life and difficulty still follow the hardware settings.
It reassembles only6H with `BITKIT_FREEPLAY`, including both startup checksum
bytes; all other CPU/graphics/color/sound members match the standard build.
The exporter always tests all four coinage settings, both Start buttons,
intro/help/demo starts and idle attract in isolated MAME before deployment.
The standard `mspacman.zip` and nine physical release images retain coin play.

## Play

From `C:/code/MsPacIsBack`, in Windows PowerShell 5.1 or PowerShell 7:

```powershell
./build.ps1
./tools/Start-Mame.ps1
```

Keys: **5** inserts a coin, **1/2** starts a game, arrow keys move, **Tab**
opens MAME settings, **Esc** exits. Use `-Debugger` for the MAME debugger.

```powershell
./tools/Start-Mame.ps1 -Tree speedup-originals # unchanged speedup-chip reference
./tools/Start-Mame.ps1 -Tree originals         # unchanged slow stock reference
./tools/Test-GhostSpeed.ps1                    # builds and tests both fast trees
python tools/test_maze_cycle.py                # maze draw/restore/progression
python tools/test_hybrid_mazes.py                # all18 presentations and native fruit routes
python tools/test_board_start_colors.py --rack-skip # real rack-test transitions
python tools/test_playfield_rotation.py         # orientation, HUD, controls and mouth phases
python tools/test_board_start_colors.py         # 93 real board transitions and sprite colors
python tools/test_ghost_speed.py --inverted      # movement in rotated presentations
python tools/test_missy_intermission.py --installed # Acts IV/V and original scenes
python tools/test_galaxian_bonus.py --installed      # bonus, scoring and rolling history
./src/mspac-is-back/asm/test-mame.ps1           # narrow startup/coin/start smoke
python tools/test_mame_package.py --installed  # single-file package and service checks
# Repeat --mame <path-to-mame.exe> to test multiple MAME versions.
```

## Layout and baseline

| Path | Purpose |
| --- | --- |
| `src/originals/` | Unchanged stock `mspacman` source and Ghidra analysis. |
| `src/speedup-originals/` | Unchanged fast-chip `mspacmnf` reference. |
| `src/mspac-is-back/` | Fast-chip variation with cycling/rotating mazes and board-based ghost speed tiers. |
| `src/mspac-is-back/BASELINE.json` | Recorded source-built fast reference and smoke evidence. |
| `src/<tree>/asm/` | Source, manifest, build and smoke scripts. |
| `src/<tree>/ghidra/MsPacMan.gpr` | Local analysis project with both ROM banks. |
| `src/<tree>/build/` | Generated chips, listings, symbols, views and reports. |
| `src/mspac-is-back/build/mame-roms/mspacman.7z` | Complete modified game package. |
| `src/<reference-tree>/build/roms/<driver>.zip` | Unchanged reference game packages. |
| `roms/` | Immutable, ignored local CPU/graphics/PROM inputs. |
| `docs/references/` | Downloaded documentation and disassembly snapshots. |
| `tests/` | ROM-free regression tests and local MAME Lua scenarios. |

The fast trees use driver `mspacmnf`. The unchanged fast reference uses its
local flat ZIP; the named variation uses the complete `mspacman.7z` described
above. The slow reference uses `mspacman`. MAME tests and the launcher select
the exact archive directory recorded by the build. Supplied ROMs remain
immutable. The previous initial stock variation is preserved locally under
`build/pre-speedup-variation/`.

## Source-only builds and CI

```powershell
./src/originals/asm/build.ps1 -SkipPackaging
./src/speedup-originals/asm/build.ps1 -SkipPackaging
./build.ps1 -SkipPackaging
python -m unittest discover -s tests -p 'test_*.py' -v
```

These builds require no supplied ROM inputs. CI uses this flow and does not
package, deploy, run MAME or download game ROMs. `-SkipPackaging` removes an
old generated package so it cannot be mistaken for the current build; build
normally again before launching. Failed builds also remove stale packages.

GitHub runs this workflow on pushes, pull requests and manual dispatches;
a local build does not itself start GitHub Actions. A failing test therefore
produces another failed workflow on each subsequent push until fixed.
The deployment-rollback test compares resolved destination paths and forces
an equivalent `path-alias/..` spelling, then checks that a failed archive
replacement restores retired loose files and preserves the prior archive.

CI validates source builds and build/deployment safeguards. Gameplay tests
under `tools/test_*.py` run locally in MAME against the exact built or installed
package; they are not discovered by the CI `tests/test_*.py` command. Normal
local builds automatically run the startup/attract/coin/start smoke test,
not the full gameplay suite. See [testing coverage and commands](docs/TESTING.md)
for what is covered, what must be run locally and remaining limitations.

Local normal builds assemble all seven CPU chips and validate their sizes,
layout, entry and startup integrity. Reference ZIPs contain those chips plus
the supplied graphics/PROMs. The variation creates the complete single-file
package described above. The modified 6E, 6F and 6H chips assemble
in two passes: independent even/odd checksum symbols produce zero byte-lane
sums. Their final listings agree with their outputs; the stock checksum-failure
branch stays enabled. CPU assembly and structural validation do not read
original CPU binaries or hashes. Packaging copies and verifies unrelated
original members to retain the full merged archive.

## Installed tools

[project.json](project.json) selects Python 3.13 from PATH, official SjASMPlus
1.24.1 under `tools/`, installed 7-Zip at `C:/Program Files/7-Zip/7z.exe`,
WolfMAME 0.256 at
`C:/games/mame/wolfmame256/mame.exe`, and the existing Ghidra 12.2 installation.
Ghidra's Z80 language is built in (`z80:LE:16:default`); DASM is not used.

```powershell
./tools/Get-Sjasmplus.ps1
./tools/Update-References.ps1
./tools/Initialize-Ghidra.ps1 -Tree originals
./tools/Initialize-Ghidra.ps1 -Tree speedup-originals
./tools/Initialize-Ghidra.ps1 -Tree mspac-is-back
```

The installer restores the pinned Windows assembler release. Ghidra import
replaces generated programs; preserve manual discoveries in reproducible
annotation scripts before reimporting. Static enabled/disabled views do not
model live daughterboard switching or every address mirror.

## Analysis and validation status

All chips build from text source. Most regions remain byte declarations;
reset/checksum code, the ghost scheduler and the maze selector are instructions,
with comments and focused movement/maze traces. The variation U5/U6 are assembled
in decoded CPU order and scrambled into its physical chip format during build. This is not a fully understood game.
The Scott Lawrence and jawaidbazyar2 sources describe flat `mspacmab` code and
remain research references, not a replacement for the stock daughterboard.

- [Rule definition](src/mspac-is-back/gamerules.md)
- [Instruction and state trace](src/mspac-is-back/GAME_RULE_TRACES.md)
- [Hardware and bank map](src/originals/HARDWARE_MAP.md)
- [Ghost-speed validation](docs/GHOST_SPEED_VALIDATION.md)
- [Maze-cycle validation](docs/MAZE_CYCLE_VALIDATION.md)
- [Playfield rotation](docs/PLAYFIELD_ROTATION.md)
- [Sprite-color and mouth-phase fixes](docs/SPRITE_RENDERING_FIXES.md)
- [Original setup validation record](docs/INITIAL_VALIDATION.md)
- [Downloaded research index](docs/REFERENCES.md)
- [Project instructions](AGENTS.md)

The 26 seeded MAME scenarios measure actual Z80 position/mask writes, compare
the 3:2 non-blue ratio and unchanged blue speed, preserve returning-eye/house speeds, and exercise two
contact handoffs. Maze tests execute all 256 level indices against seven
geometry tables, render boards 1-93, save/restore partially eaten dots and
energizers, exercise completion/difficulty advancement, and exchange player
state. Rotation tests cover all 256 phase inputs, both tile/color maps,
collision conversion, joystick directions, actor coordinates, energizer flashing,
and the fixed score/fruit/lives HUD. Ghost scenarios also pass on inverted board 30.
The transition test also advances through 93 real board starts and intermissions,
checking shadow, buffered and hardware sprite colors without correcting those
values from the test. Only its dots-eaten counter is seeded to advance.
These are controlled tests. A smoke pass checks startup/attract/coin/start/RAM/video only.
Audio is disabled in automated runs. Interactive gameplay, service diagnostics,
audio playback and physical board timing remain unverified. Expected MAME
catalog-checksum warnings for the edited chip do not replace the retained
machine startup checks.
