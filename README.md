# Ms. Pac Is Back

Ms. Pac-Man arcade reconstruction and rule changes, with canonical references,
reassemblable Z80 source, Ghidra analysis, local MAME tests and source-only CI.

The current variation uses **mspacmnf**, the original speedup-chip version.
Ms. Pac-Man keeps her fast-chip behavior. All four roaming ghosts move **50%
faster than original while not blue**, including tunnel and Blinky's Elroy
speeds. Blue ghosts retain their original frightened speed, including in
tunnels and while flashing.
Returning eyes and movement inside the ghost house retain their original speed.

## Build and deploy

`./build.ps1` assembles and validates the variation, rebuilds the merged
**mspacman.7z**, tests that exact archive in MAME, and deploys it to
`C:/games/mame/MAME 0.158 ROMs/mspacman.7z`.

The merged template and extracted files come from the project's immutable
`roms/`. Only **mspacmnf/pacfast.6f** is replaced with the source-built chip;
all 76 other file entries are preserved. The original installed archive is
kept at `build/deployment-backup/mspacman.pre-build.7z`, and subsequent builds
never overwrite that first backup. Source-only `-SkipPackaging` builds do
none of this packaging or deployment.

The local output is `src/mspac-is-back/build/merged-roms/mspacman.7z`.
`merged-package.json`, `deployment.json` and `verification.json` in the build
directory record the member check, tested output and destination.
See [merged build details](docs/MERGED_BUILD.md).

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
./src/mspac-is-back/asm/test-mame.ps1           # narrow startup/coin/start smoke
```

## Layout and baseline

| Path | Purpose |
| --- | --- |
| `src/originals/` | Unchanged stock `mspacman` source and Ghidra analysis. |
| `src/speedup-originals/` | Unchanged fast-chip `mspacmnf` reference. |
| `src/mspac-is-back/` | Fast-chip variation with roaming ghost movement at 125%. |
| `src/mspac-is-back/BASELINE.json` | Recorded source-built fast reference and smoke evidence. |
| `src/<tree>/asm/` | Source, manifest, build and smoke scripts. |
| `src/<tree>/ghidra/MsPacMan.gpr` | Local analysis project with both ROM banks. |
| `src/<tree>/build/` | Generated chips, listings, symbols, views and reports. |
| `src/<tree>/build/roms/<driver>.zip` | Complete archive used by that tree's MAME tests. |
| `roms/` | Immutable, ignored local CPU/graphics/PROM inputs. |
| `docs/references/` | Downloaded documentation and disassembly snapshots. |
| `tests/` | ROM-free regression tests and local MAME Lua scenarios. |

The fast trees use driver `mspacmnf`. The unchanged fast reference uses its
local flat ZIP; the named variation uses the merged `mspacman.7z` with
`mspacmnf/pacfast.6f`. The slow reference uses `mspacman`. MAME tests and the
launcher select the exact archive directory recorded by the build. Supplied
ROMs remain immutable; only the authorized installed parent archive is replaced. The previous initial stock variation is preserved locally under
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

Local normal builds assemble all seven CPU chips and validate their sizes,
layout, entry and startup integrity. Reference ZIPs contain those chips plus
the supplied graphics/PROMs. The variation additionally rebuilds the merged
set as described above, replacing only the requested clone's changed chip. The modified 6F chip assembles
in two passes: independent even/odd checksum symbols produce zero byte-lane
sums. Its final listing agrees with its output; the stock checksum-failure
branch stays enabled. No original CPU binary or hash is read by normal builds.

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
reset/checksum code and the new scheduler are instructions, with comments and
a focused interrupt-to-ghost movement trace. This is not a fully understood game.
The Scott Lawrence and jawaidbazyar2 sources describe flat `mspacmab` code and
remain research references, not a replacement for the stock daughterboard.

- [Rule definition](src/mspac-is-back/gamerules.md)
- [Instruction and state trace](src/mspac-is-back/GAME_RULE_TRACES.md)
- [Hardware and bank map](src/originals/HARDWARE_MAP.md)
- [Ghost-speed validation](docs/GHOST_SPEED_VALIDATION.md)
- [Original setup validation record](docs/INITIAL_VALIDATION.md)
- [Downloaded research index](docs/REFERENCES.md)
- [Project instructions](AGENTS.md)

The 26 seeded MAME scenarios measure actual Z80 position/mask writes, compare
the 3:2 non-blue ratio and unchanged blue speed, preserve returning-eye/house speeds, and exercise two
contact handoffs. A smoke pass checks startup/attract/coin/start/RAM/video only.
Audio is disabled in automated runs. Interactive gameplay, service diagnostics,
audio playback and physical board timing remain unverified. Expected MAME
catalog-checksum warnings for the edited chip do not replace the retained
machine startup checks.
