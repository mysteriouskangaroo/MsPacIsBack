# ROM-space audit: additional mazes

**Historical, pre-hybrid measurements.** The implementation now uses these
opportunities for nine geometries/eighteen presentations. See
[Hybrid mazes](HYBRID_MAZES.md) for current ownership and remaining space.
`tools/audit_rom_space.py` reports the current allocations when this feature is enabled.

Audit date: 2026-12-01. This is a capacity investigation, not a ROM change.
No game assembly, graphics, checksums, installed archive or overrides changed.
Only verified source-built CPU images were read; no supplied original CPU ROMs.

## Finding

Restoring the original Pac-Man maze, with its rotated version, looks practical
within the current physical chip capacities. The original geometry remains in
the untouched speedup-originals assembly. Its former storage in the variation
has already been reused for illustrated instructions and HUD helpers.

Lossless prototypes reduce the four current wall/dot streams from 2,445 to
1,399 bytes. All five including original Pac-Man need 1,736 bytes using a
shared sixteen-entry literal-pair dictionary for walls and a shared seven-value
three-bit dictionary with literal escapes for dot offsets. The five-maze total
is 709 bytes smaller than the current four uncompressed streams.

Those are DATA sizes, including dictionaries. New Z80 stream readers, fruit
routes, maze selection and metadata still need space and timing review. The
prototypes have exact byte round trips but are Python measurements; no Z80
decoder has been written or validated. This does not yet prove a complete
five-maze ROM fits or plays correctly. It is substantially stronger evidence
than merely finding runs of zero bytes.

The inverted Pac-Man maze can reuse the same geometry through the existing
rotation system. It does not need a second wall/dot copy. New maze selection,
tunnel markers, collision, ghost-house/READY placement, actor starts, energizer
mapping, fruit movement and rotated artwork still need focused validation.

## Current physical capacity and padding

Seven physical CPU chips contain 26,624 bytes total (26 KiB). CPU mirrors,
decoded views and overlay windows do not create storage. Graphics and sound
PROMs cannot be treated as extra CPU-addressable ROM.

Explicit target-aligned allocation padding in the current assembly listings:

| Physical chip | Bytes |
| --- | ---: |
| 6E | 112 |
| 6F | 4 |
| 6H | 21 |
| 6J | 87 |
| U5 | 9 |
| U6 | 2 |
| Total | 235 |

The largest individual gap is 93 bytes at physical 6E051F-057B. These gaps
are scattered, sometimes only one or two bytes long. They cannot be treated
as one contiguous allocation. Fixed-count DS declarations are excluded: many
are executed NOPs that retain an existing continuation or interface. This
inventory is intentionally narrower than every possibly reclaimable byte;
other original DB declarations are not automatically free.

Preserve decoder traps, startup checks, interrupt vectors, sound/music tables,
live empty sound sentinels 6J3CDE/3CDF and the fruit fix at 6J3CE0-3CF8.
The original 6J3400-36A4 maze/animation region and 6J3E5C-3FF9 padding already
belong to current features. Do not count those original allocations again.

## Existing maze-data measurements

| Maze | Wall allocation | Actual wall stream including terminator | Dot offsets | Whole geometry/route band |
| --- | ---: | ---: | ---: | ---: |
| 1 | 378 | 378 | 240 | 749 |
| 2 | 377 | 374 | 240 | 762 |
| 3 | 368 | 365 | 240 | 721 |
| 4 | 371 | 368 | 240 | 753 |

Wall starts are 88C1/8BAE/8EA8/9179; dot starts are
8A3B/8D27/9018/92EC. Whole bands also include completion/scatter/energizer
metadata, fruit entrance/exit routes and, in maze4's band, 29 bytes already
reused for sprite retirement and Chase continuation. Band totals are a rough
planning comparison, not the exact standalone cost of new maze data.

All thirty saved-dot bytes index 240 ROM offsets through native draw/save
loops. Zero offsets within those streams are live entries. In particular,
first-maze trailing zeros are not automatically unused padding. A new reader
must reproduce all 240 entries, saved-game behavior and existing register
contracts. The measured compression keeps every byte, including zeros.

## Compression opportunities

| Opportunity | Current bytes | Compressed data including shared dictionary | Saving before Z80 reader code |
| --- | ---: | ---: | ---: |
| Four dot streams: four-bit values with escapes | 960 | 534 | 426 |
| Four dot streams: seven common values, three-bit tokens/escapes | 960 | 460 | 500 |
| Four wall streams: sixteen literal pairs | 1,485 | 939 | 546 |
| Three-bit dots plus wall pairs | 2,445 | 1,399 | 1,046 |

The two dot formats are alternatives; their savings must not be added.
Wall tokens use otherwise absent values in 40-7F; sixteen dictionary entries
cost 32 bytes. Pair expansions contain only original literal bytes, with no
recursive dictionary references. Dot dictionary values are 1,3,4,7,6,0,12;
all other values use a three-bit escape followed by the original eight bits.
The dot dictionary costs seven bytes. Each stream is packed separately.

A stream reader can avoid a full decompression buffer, but its registers,
stack use and interrupt behavior must be designed and tested. Existing RAM
and frame timing constraints still apply; these measurements reserve no new
RAM and do not claim that a tested Z80 implementation already exists.

## Recovering the original Pac-Man maze

Source-built speedup reference 6J3435-35B4 allocates 384 bytes to walls;
the actual terminated stream is 381 bytes through 35B1. Dot offsets occupy
35B5-36A4, 240 bytes. Thus original allocation is 624 bytes, with 621 actual
stream bytes. That is recoverable from source even though the variation now
uses the same physical locations for other features.

Reoptimizing the same sixteen-entry wall and seven-value dot dictionaries
for all five mazes gives:

| Five-maze data | Bytes |
| --- | ---: |
| Walls, including shared pair dictionary | 1,175 |
| Dots, including shared value dictionary | 561 |
| Total | 1,736 |

The fifth maze adds 337 compressed geometry bytes over the compressed
four-maze version. This excludes its fruit routes, four energizer addresses,
completion total, scatter destinations, seven geometry-table selections and
new reader code. Existing maze metadata/routes occupy roughly 112-145 bytes
per layout; actual new routes must be designed for Pac-Man's corridors.
Ms. Pac-Man entrance/exit scripts cannot simply be copied blindly.

Adding a fifth layout also requires revising shared selector94BD and its
seven pointer-table consumers. The current AND0F progression explicitly
supports four layouts. Overall-level difficulty, fruit, intermissions and
rotation must keep their own intended progression; no cycle order is chosen
by this audit.

## Legacy-text candidates, not certified free space

A deliberately restricted first shortlist avoids the native pointer table,
diagnostic strings, sound/music tables and Easter-egg routine/data:

| Physical 6J range | Enabled high mirror | Bytes | Old contents |
| --- | --- | ---: | --- |
| 37CB-3909 | B7CB-B909 | 319 | Pac-Man attract/bonus/name text |
| 39D2-3A4E | B9D2-BA4E | 125 | Japanese ghost names/descriptions |
| 3D00-3E4E | BD00-BE4E | 335 | Legacy title/character text and placeholders |
| Total | | 779 | |

The enabled low3000-3FFF view comes from U7, while highB000-BFFF reads
physical6J. A low-address reference to these old addresses therefore does
not by itself establish physical6J use during ordinary enabled gameplay.
However, disabled-bank reads and computed pointers must also be checked.

The current source-built packaged set was monitored across 124,699 frames:

- 47,069 frames: 10,000 additional unseeded attract frames, coin/start,
  93 real board starts, normal/rotated layouts and all five intermissions.
- 3,271 frames: real service entry during the illustrated help hold,
  service exit and recovery; the service-entry assertion passed.
- 74,359 frames: 71 fruit lifecycle cases, including both players, real
  releases/collections/IRQ timers and fruit exits, with seeded setup.

None of the 779 shortlisted bytes was read in these scenarios, either
through the high mirror or low addresses while physical6J was selected.
Positive controls recorded 930/310 help-text reads in board/service runs,
and 139 release/139 helper entries in fruit tests. The monitor observed
all 25 bytes of the known live fruit helper; it is excluded from candidates.

The audit also DID observe physical6J36EB/36EC and390A-3917 being read at
startup (the MEMORY OK table entry/text). This rules out treating the entire
6J legacy-data area as unused. Preserve the full pointer table36A5-3712,
diagnostic text390A-39D1, Easter-egg data/code3A4F-3B07 and sound/music data
3B30-3CDF. Existing source comments/guards intentionally preserve these.

Zero reads is bounded evidence. Rare failure diagnostics, alternate DIP
settings, hidden service paths, every gameplay/death path and computed-pointer
reachability were not exhaustively proved. The broad monitored region includes
legacy code/data that Ghidra can misidentify as instructions; static listing
references require caller/table interpretation. Before actually reclaiming a
shortlisted range, trace all relevant disabled-bank consumers and update the
allocation guards with evidence. Do not silently turn this shortlist into a
free-space allocator.

## Planning conclusion

- A restored Pac-Man maze plus its inverted presentation has a credible path
  using compression, without increasing physical ROM sizes or removing
  current features. A complete implementation still needs the reader/route/
  selector budget and gameplay/timing checks.
- Two additional distinct layouts also look plausible if compression and
  audited legacy-text reuse are combined, but remain conditional on their
  geometry, routes and the final Z80 code sizes.
- Do not advertise 235+779+1046 as guaranteed free bytes: the latter two are
  candidate reclamation and gross compression opportunities, respectively.

Reproduce with `python tools/audit_rom_space.py --runtime` using the existing
source-built reference and variation builds. Without --runtime the tool only
measures allocation/packing. Generated detailed results and exact source/
archive hashes are in `src/mspac-is-back/build/rom-space-audit/report.json`;
per-scenario read maps, control counts, native test results and logs are beside
it. No original CPU ROM files are used, no game image is produced and no build
or deployment is required for these audit-only tools/documentation changes.

Recorded variation source digest:
`adc4a76215645e9e7cea58ae6e16616cc044c8b3979f02f99889d385111a8983`.
Recorded exact packaged archive digest:
`72f5b672998f14bed45624cbba0d8f6debd7de20a06b65d6d6a303d85c3fe521`.
The generated report also records the reference source digest. These identify
source-built evidence, not original-ROM catalogue hashes.
