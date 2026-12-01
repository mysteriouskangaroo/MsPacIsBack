# Initial local validation

Recorded November 30, 2026 (America/New_York). These results describe
the initial unmodified stock baseline, not a completed game-rule analysis.

## Environment

- Python 3.13.2; SjASMPlus 1.24.1 (official Windows release).
- WolfMAME 0.256 at `C:/games/mame/wolfmame256/mame.exe`.
- Ghidra 12.2 with its built-in `z80:LE:16:default` language.
- 22 local reference files verified against their download manifest.

## Verified results

- Both source trees assembled all seven CPU chips with exact sizes.
- Both source trees passed `-SkipPackaging` builds.
- An isolated canonical source build passed with no ROM-input directory.
- All 11 ROM-free regression tests passed, including rejection of
  missing/duplicate chips, bad layout, binary inputs, checksum failures,
  checksum bypasses and stale packages after failed builds.
- Both trees generated complete 13-file archives from source CPU chips
  and the six directly supplied graphics/PROM assets.
- Both exact final archives passed the MAME scripted test for 1,100 frames:
  startup/attract, coin credit, one-player start, work-RAM changes and
  video-RAM changes. Both snapshots were inspected for the canonical run.
- Both local Ghidra projects contain disabled/enabled bank programs
  with initial reset, checksum, RAM/I/O and decode-switch annotations.

## Artifact identity

### originals

- Source digest: `e9308ead7c3c3113774c1d03ed61db9e031843cbf9607f65ea53d04d8687df37`.
- Tested generated archive: `9e6c876a113061321e7f7f6e9514212c6d1895ea25c7f39c2e400939797aa406`.
- Main mode after start: `3`;
  credits `0` to `1`.
- Detailed structural report: `src/originals/build/verification.json`.
- MAME report/log/screenshots: `src/originals/build/mame-smoke*`.
- Local project: `src/originals/ghidra/MsPacMan.gpr`.

- Ghidra disabled view: 1729 automatically disassembled instructions (partial analysis).
- Ghidra enabled view: 1740 automatically disassembled instructions (partial analysis).

### mspac-is-back

- Source digest: `e9308ead7c3c3113774c1d03ed61db9e031843cbf9607f65ea53d04d8687df37`.
- Tested generated archive: `cc83c322ddad43adfb93dd9dbec314f8a491724be915cba025f142f8bf22b233`.
- Main mode after start: `3`;
  credits `0` to `1`.
- Detailed structural report: `src/mspac-is-back/build/verification.json`.
- MAME report/log/screenshots: `src/mspac-is-back/build/mame-smoke*`.
- Local project: `src/mspac-is-back/ghidra/MsPacMan.gpr`.

- Ghidra disabled view: 1729 automatically disassembled instructions (partial analysis).
- Ghidra enabled view: 1740 automatically disassembled instructions (partial analysis).

The variation source is initially identical to its canonical baseline.
Its `BASELINE.json` retains the validation evidence recorded when it was created.

## Limits

Most source regions remain byte declarations, especially scrambled
daughterboard storage. Static Ghidra programs do not model live bank
switches or all address mirrors. The smoke test disables audio and
does not validate ghost rules, scoring chains, fruits, all levels,
two-player behavior, service mode, sound playback or physical hardware
timing. Interactive gameplay, focused game tests and hardware review
remain necessary before broader readiness claims.
