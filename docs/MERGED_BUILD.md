# Merged archive build and deployment

Run `./build.ps1` from `C:/code/MsPacIsBack`.

1. Assemble/validate all seven CPU chips from source. Two-pass compensation
   preserves startup even/odd checksums in 6E/6F/6H; the failure branch remains.
2. Rebuild `mspacman.7z` from the immutable project's extracted merged template.
3. Replace `mspacmnf/pacfast.6f`; add clone-local `u6`, `u5`, `pacman.6e`,
   `pacman.6h`, `pacman.6j`, `5e`, `5f`, `82s126.4a` and `u7`. CPU members come from assembly. Graphics
   come from supplied 5e with six generated rotated wall glyphs and nine
   source-assembled scene glyphs in blank slots 16-1E. Lookup PROM4A changes
   only palette02 to cyan/orange/yellow for Surprise; 5F reuses duplicate aliases38/3E for Galaxian/7650;7F stays unchanged.
4. Verify archive integrity, all 86 output file members, and exact preservation
   of all 76 unrelated original members. Stage identical loose copies of the
   nine added members in `mspacmnf/` beside the archive.
5. Run that archive plus those companions in WolfMAME 0.256 for startup,
   attract, coin/start, RAM and video checks. Verify actual loaded decoded base
   CPU (including U7), U5/U6, high 6J mirror, character/sprite graphics and lookup PROM against built outputs.
6. Preserve first installed archive/companion backups, stage every output,
   then deploy. A failure replacing the archive restores prior companions.

Installed archive: `C:/games/mame/MAME 0.158 ROMs/mspacman.7z`.
Companions: the nine added files under `C:/games/mame/MAME 0.158 ROMs/mspacmnf/`.
The user authorized rearranging this ROM set as needed. MAME prefers matching
shared CRCs to nested clone names inside the merged archive, so the loose
companions are required. Keep that folder alongside the archive when copying
this game; no separate `mspacmnf.7z` is installed. Parent/other-clone members
and immutable project inputs remain unchanged.

Local output: `src/mspac-is-back/build/merged-roms/`.
First archive backup: `build/deployment-backup/mspacman.pre-build.7z`.
First companion backup records: `build/deployment-backup/mspacmnf-*.first-deployment.json`.
Later builds never overwrite the first backups.

`-SkipPackaging` assembles/validates CPU source and the 144-byte scene character
patch strip, four64-byte bonus/HUD strips and a four-byte palette13 strip, and the four-byte Surprise color lookup strip without reading graphics inputs. It does not read graphics,
merged templates, installed archives or other ROM inputs; it does not invoke
7-Zip/MAME or deploy anything. CI uses that mode. Reference builds retain
local flat ZIPs. The template's trailing metadata prevents an ordinary 7-Zip
update; rebuilding from its extracted project folder avoids that issue.

November 30, 2026 (America/New_York): build, archive integrity, startup smoke,
22 source/deployment regression tests, normal/inverted ghost scenarios and
maze/rotation scenarios passed. The installed archive and companions passed
the same maze/rotation scenarios and match their tested generated files.
Reports under the variation build directory record exact digests, including
`verification.json`, `merged-package.json`, `deployment.json`, `mame-smoke.json`,
`maze-cycle[-installed]-report.json`, `playfield-rotation[-installed]-report.json`,
and `ghost-speed[-inverted]-report.json`, and `board-start-colors[-installed]-report.json`.

December 1, 2026: 25 ROM-free regression checks, the isolated source-only
Missy build, all five intermissions and the installed game checks passed.
See [Missy validation](MISSY_INTERMISSION.md) and `missy[-installed]-report.json`.

See [rotation validation](PLAYFIELD_ROTATION.md) for scope and limits. Automated
startup and seeded execution tests do not establish full interactive gameplay,
audio playback or physical hardware timing.
