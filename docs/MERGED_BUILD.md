# Merged archive build and deployment

Run `./build.ps1` from `C:/code/MsPacIsBack`.

1. Assemble/validate all variation CPU chips, including two-pass startup checksums.
2. Rebuild a clean `mspacman.7z` from the immutable project `roms/` set.
3. Replace only `mspacmnf/pacfast.6f` with the source-built modified chip.
4. Verify archive integrity, all 77 file entries, and preservation of the
   other 76 members against the supplied merged-set listing.
5. Run the exact merged parent archive in WolfMAME 0.256 for the startup,
   attract, coin/start, RAM and video smoke checks.
6. Preserve the first installed archive and atomically deploy the tested file.

Destination: `C:/games/mame/MAME 0.158 ROMs/mspacman.7z`.
Local output: `src/mspac-is-back/build/merged-roms/mspacman.7z`.
First backup: `build/deployment-backup/mspacman.pre-build.7z`.
Subsequent builds never replace that original backup. The project inputs
remain untouched. No separate `mspacmnf.7z` is installed.

`-SkipPackaging` only assembles/validates source. It does not read the merged
template, run 7-Zip/MAME, read the installed archive or deploy anything.
CI continues using that mode. Reference-tree builds retain local flat ZIPs.

The supplied original archive has trailing metadata unsupported by 7-Zip's
update operation. Rebuilding from its extracted project folder avoids that
problem; archive membership/content checks preserve the other games.

## Recorded verification

November 30, 2026 (America/New_York): build, archive integrity and startup
smoke passed. All 16 source/deployment regression tests and all 26 local
ghost movement/collision scenarios passed. The installed file matches the
exact generated and tested merged archive.

Generated reports: `verification.json`, `merged-package.json`,
`deployment.json`, `mame-smoke.json`, and `ghost-speed-report.json` under
`src/mspac-is-back/build/`.

Installed/tested archive digest: `c88bd0a099e1a70daca944c50d995035cb3276e45bf5568b4eab8afdeb3ddce3`.

These are the existing narrow automated smoke and RAM-seeded game scenarios;
they do not establish complete gameplay, audio playback or hardware timing.
