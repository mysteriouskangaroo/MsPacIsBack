# Faster Act II: The Chase

The named variation plays the complete Chase animation at twice the native
update rate. Its observed active duration drops from 1,275 to 637 frames
(about 21.3 to 10.6 seconds). Act I remains 590 frames (about 9.8 seconds).
The normal closing pause follows both scenes. Both music voices also play at
twice the native tempo, each shortened from 1,280 to 640 ticks. The tune finishes
during the ordinary closing pause. Melody and pitch stay unchanged; audible
playback still needs interactive review with sound enabled.

Canonical analysis starts in `src/originals/ghidra/MsPacMan.gpr` and is
reproduced by `AnnotateMsPacManIntermissions.java`. End-board dispatch
`0A2C` selects `219E`; the canonical enabled U5 overlay at `21A1` jumps to
`344F`. Initialization selects six script pointers at `81FC..8207`, queues
THE CHASE and numeral 2, and starts music through `4ECC/4EDC`. Interpreter
`349C` advances one command per channel per invocation. It updates script
pointers, repetition/fractional movement state, frame/color pairs in `4Fxx`
and positions in `4Dxx`; `9797` publishes sprites for ordinary hardware
buffering. Sound parsing and hardware refresh have a separate vblank cadence.

For the animation speedup, the variation's U5 overlay changes to `JP 8796`. The six-byte helper
calls native `344F` once, then jumps to `93F1` for a second native `349C`
tick. The second helper checks state `4E04` first: the first tick can leave
it at `20` (running) or `21` (native `2195` already scheduled the end timer).
Testing bit 0 prevents duplicate completion and a second end timer. Native
initialization, all six scripts, positions and fractional arithmetic remain
authoritative. Other scenes retain one update per frame.

Music initialization sets song bit `02` in `4ECC/4EDC`. The native sound path
`01BC -> 2CC1 -> 9797 -> 2CC4` runs once per vblank. Its two voices use tables
`9685` and `967D`; selector `364E` chooses song index 2 on completed board 5.
Pointers `9689 -> 3BD4` and `9681 -> 3C58` select exclusive Chase streams in
decoded U7. Notes occupy `3BDC..3C34` and `3C60..3CD5` (89 and 118 notes/rests).
Each stream ends with `FF`; its initial `F1/F2/F3/F4` commands select waveform,
octave, volume and envelope.

Parser `2DA5..2DC6` maps each note's high three bits through duration table
`3BB0 = 1,2,4,8,16,32,64,128`. Its low five bits select pitch or a rest. Every
Chase duration is at least four ticks, so subtracting `20` from each of its
207 note bytes halves duration exactly. `CHASE_NOTE` declarations retain the
native values and CPU/physical addresses, then emit the shortened duration
through the U7 data-pin permutation. Control commands, termination, waveform,
pitch, octave, volume/envelope settings and all other songs remain unchanged.
The shared parser and hardware refresh still run once per vblank; no additional
sound update, pitch shift, RAM allocation or hardware clock change is introduced.

`8796..879C` is skipped old bonus-selector space between the unconditional
history jump at `8793` and live bonus table `879D`. `93F1..93F8` is the end
of the previously reviewed spare maze-data gap; sprite retirement ends at
`93F0` and live maze data starts at `93F9`. There are no decode traps or new
RAM allocations. The animation changes physical U5 (2 KiB) and U6 (4 KiB);
the music follow-up changes only physical U7 (4 KiB). Programmer outputs retain physical
daughterboard scrambling; the rest of this variation's installed chips remain
required. No shared interrupt, sound, scoring or hardware-I/O routine changes.
The interrupt now executes up to twelve animation channel commands per frame,
so physical frame timing still requires board review.

Build validation retains exact capacities, address layout, source coverage,
startup sums, encoding checks and normal complete-archive deployment. The
normal build's packaged startup/attract/coin/start smoke test passed.

`python tools/test_missy_intermission.py` and `--installed` check both the
exact packaged set and deployed archive/clone overrides. Both passed:

- All 1,276 initialized interpreter-entry states match the source-built fast
  reference, including script counters, fractional state, frame lists and
  positions. No native update is skipped; at most two run per frame.
- Exactly one end-timer call; 637 active Chase frames and unchanged timing
  for Acts I, III, IV and V.
- All 207 Chase notes/rests load at exactly half the native intervals and
  durations in MAME. Both voices retain identical note order, waveform, octave,
  volume/envelope settings and computed frequency shadows, then terminate once
  at 640 ticks instead of 1,280. All four other scenes retain native music
  note durations and onset timing. Native muted post-`FF` parser work is
  excluded from audible note events.
- 29 sampled rasters, including corresponding buffered Chase frames. Raster
  buffering trails logical animation by two extra native ticks at 2x, so
  variation frame `n` matches reference raster `2n-1` while logical state
  matches reference `2n+1`.
- Hidden fruit/meters throughout active/closing scenes, five clean color/art
  handoffs, five restored HUDs and the existing Missy/Surprise artwork checks.
- Packaged and installed rotation/READY checks and all 93 real board-start
  color handoffs passed.
- U7 title/attract regressions retain exact surrounding rasters and 10,000
  unseeded attract frames on both packaged and installed outputs.

Generated evidence is in `src/mspac-is-back/build/verification.json`,
`missy-report.json`, `missy-installed-report.json`, rotation and board-start
color reports. `chase-music-chip-audit.json` records the 207 music-byte edits
and physical U7 scope. These are seeded emulator scenarios with audio disabled;
interactive viewing/listening and physical board/chip/timing review remain
necessary before gameplay-ready or burn/install claims.
