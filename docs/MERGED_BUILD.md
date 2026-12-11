# Full merged MAME package

The merged archive below is retained for internal regression/history checks.
Normal deployment now installs only the flat thirteen-file **mspacman.zip**,
with standard names and the current fast 6F bytes under `pacman.6f`. Run the
installed game as **mspacman**. No merged or clone archive is kept beside it.

Run `./build.ps1` from `C:/code/MsPacIsBack`.

The output is **src/mspac-is-back/build/mame-roms/mspacman.7z**. Packaging
starts from the immutable **roms/mspacman.7z**, keeping exactly the same
77 file paths and 16 variation folders. Seven replacement CPU images are
assembled from source; graphics and color PROM replacements come from the
normal generated assets. The originals are never used to validate our CPU
assembly. Packaging copies the unrelated ROMs solely to retain the full set.

Only 11 existing entries are overwritten:

- `mspacmnf/pacfast.6f`
- Shared root program chips: `pacman.6e`, `pacman.6h`, `pacman.6j`, `u5`, `u6`, `u7`
- Shared root graphics/color chips: `5e`, `5f`, `82s123.7f`, `82s126.4a`

The other 66 files, including root `pacman.6f`, sound PROMs and the other
variation-specific files, remain byte for byte unchanged. Shared replacements
can change the behavior or compatibility of other variants that use them.
They remain packaged; they have not all been gameplay-tested. MAME prefers
matching stock CRCs over modified clone filenames, so retaining stock shared
copies and merely adding clone-local duplicates would load the wrong ROMs.
Replacing the existing shared root files resolves that conflict without loose
ROM overrides or changes to the archive's layout.

Packaging rejects added/dropped/moved paths, changed folder structure, changed
unrelated entries or incorrect replacement bytes. The build tests that exact
archive alone, verifies loaded CPU/graphics/color regions and startup/coin/start,
then creates and independently tests the flat ZIP before deploying it to
**C:/games/mame/MAME 0.158 ROMs/mspacman.zip**. The first
original backup remains under `build/deployment-backup/mspacman.pre-build.7z`.
Conflicting merged archives, loose sets and separate
clone archives are retired outside rompath with recoverable backups. A failed
atomic replacement restores those moved sets.

Keep **mspacman.7z** only in the internal build directory. Launch the installed
flat ZIP as **mspacman** with the command line or project launcher.
Expected stock-catalog checksum warnings remain;
the stock menu's audit may reject modified ROMs.

`release.ps1` validates this exact FULL merged archive locally and rejects a
package that drops the original structure. It copies only the eleven physical
chip images to the release folder; complete ROM archives must never be released.
Release creation commands belong in the main README.
`package.json` records all replaced/preserved entries and variation folders;
`verification.json`, `deployment.json` and `mame-smoke.json` record structure,
archive hashes, deployment and loaded-region checks.

`python tools/test_mame_package.py --installed` checks a ROM path containing
only a copy of this archive, then the installed package. It verifies startup,
attract, coin/start, loaded ROM regions and real service entry/exit with clean
settings. Repeat `--mame <executable>` to test multiple versions. Results go to
`mame-package-report.json`. These scripted emulator checks disable audio and
do not establish full gameplay or physical hardware compatibility/timing.

`-SkipPackaging` assembles and validates source without reading any CPU,
graphics, sound, template or installed ROM inputs, packaging, deploying or
running MAME. CI uses that mode. Reference trees retain flat ZIP packages.
