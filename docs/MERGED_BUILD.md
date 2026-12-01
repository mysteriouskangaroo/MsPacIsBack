# Merged archive build and deployment

Run `./build.ps1` from `C:/code/MsPacIsBack`.

1. Assemble/validate all variation CPU chips, including two-pass startup checksums.
2. Rebuild a clean `mspacman.7z` from the immutable project `roms/` set.
3. Replace `mspacmnf/pacfast.6f` and add `mspacmnf/u6` from source-built chips.
4. Verify archive integrity, all 78 output file entries, and preservation of
   all 76 unrelated existing members against the supplied merged-set listing.
   Stage the same U6 as a loose `mspacmnf/u6` beside the built archive.
5. Run the exact archive plus its clone-local U6 in WolfMAME 0.256 for startup,
   attract, coin/start, RAM and video checks. Verify loaded decoded U6 against
   the source-built view so shared-ROM lookup cannot silently defeat the mod.
6. Preserve the first installed archive and any pre-existing loose clone U6,
   then deploy the tested archive and U6.

Destinations: `C:/games/mame/MAME 0.158 ROMs/mspacman.7z` and
`C:/games/mame/MAME 0.158 ROMs/mspacmnf/u6`. The user authorized the loose
clone override. Keep it alongside the archive when moving the built game.
MAME's archive search prefers CRC matches before a nested name, so an edited
U6 inside the merged archive alone would leave the old parent U6 selected.
Local output: `src/mspac-is-back/build/merged-roms/mspacman.7z`.
First backup: `build/deployment-backup/mspacman.pre-build.7z`.
Subsequent builds never replace that original backup. The project inputs
remain untouched. No separate `mspacmnf.7z` is installed.

`-SkipPackaging` only assembles/validates source. It does not read the merged
template, run 7-Zip/MAME, read the installed archive or deploy either file.
CI continues using that mode. Reference-tree builds retain local flat ZIPs.

The supplied original archive has trailing metadata unsupported by 7-Zip's
update operation. Rebuilding from its extracted project folder avoids that
problem; archive membership/content checks preserve the other games.

## Recorded verification

November 30, 2026 (America/New_York): build, archive integrity and startup
smoke passed. All source/deployment regression tests and all 26 local
ghost movement/collision scenarios passed. The installed file matches the
exact generated and tested merged archive.

Generated reports: `verification.json`, `merged-package.json`,
`deployment.json`, `mame-smoke.json`, `maze-cycle-report.json`, and
`ghost-speed-report.json` under
`src/mspac-is-back/build/`.

Current source/archive/override digests are recorded in the generated reports;
see also [maze-cycle checks](MAZE_CYCLE_VALIDATION.md).

These are the existing narrow automated smoke and RAM-seeded game scenarios;
they do not establish complete gameplay, audio playback or hardware timing.
