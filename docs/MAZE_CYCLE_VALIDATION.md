# Maze cycle validation

The variation repeats the18-board cycle documented in [Hybrid mazes](HYBRID_MAZES.md):
four native layouts, original Pac-Man, four hybrids, then all nine in the same
order rotated180 degrees. Difficulty, bonuses, colors and intermissions
continue from the overall level. Fixed score/lives/fruit/meters stay upright.

`python tools/test_maze_cycle.py` executes real source-built routines in the
exact archive and nine clone overrides. RAM call stubs disable interrupts and
halt after completion; the host services the watchdog. No CPU ROM is patched.

All256 levels/eight keyed tables verify selector registers, stack and unchanged
level.93 rendered boards match source tiles, including the supplied ASCII
collision masks, wall-glyph rotation, counts, partial dot/energizer save/restore,
completion/difficulty advance and incoming-player state. Native wall aliases
remain pixel-identical; new seam artwork is explicitly bounded.

`python tools/test_board_start_colors.py` additionally checks real queued wall
orientation across93 transitions, not merely isolated rendering. `--rack-skip`
uses the actual rack-test DIP. This reproduces the old post-intermission6/14/18
mismatch and verifies the pre-draw scene-flag retirement fix.

`python tools/test_hybrid_mazes.py` exhausts all72 entrance/exit combinations
through real native fruit motion and checks5824 corridor centers, stack depth,
decode traps, full-body seam pixels, native tunnel curls and64 rotated glyphs.
All three support `--installed` and record source/archive/override digests.

These are bounded seeded checks, not256 complete boards played. See
[rotation verification](PLAYFIELD_ROTATION.md) for controls, sprites, READY and
centering, and [packaging](MERGED_BUILD.md) for the complete single-file archive.
Interactive gameplay, audio, service diagnostics and physical timing remain
separate requirements; level-counter wrap and unrelated late-game bugs remain.
