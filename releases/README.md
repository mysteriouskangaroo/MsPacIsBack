# Ms. Pac Is Back releases

The current dated folder contains nine physical chip `.bin` images only.
Historical releases contain eleven, including their custom color PROMs.
The current release has a `-latest` suffix; earlier releases are under `old/`.
Never include `mspacman.7z` or another complete ROM archive in a release.
The MAME package stays in the local build and installed MAME directories.

The v2.0.4 distribution also includes a separate BitKit2 free-play ZIP:
`build/bitkit2/mspacman-bitkit2.zip`, copied to
`C:/games/mame/MAME 0.158 ROMs/mspacman-bitkit2.zip`. It always boots into
free play and keeps attract mode running until 1P or 2P is pressed.
Rename a copy to `mspacman.zip` for upload. Only its6H member differs from
the standard release; original color/sound PROMs and other settings remain.
It is generated with every release and stays outside the physical-chip
folders. See the main README for generation and validation instructions.

## Release history

| Version | Date | Physical chip images |
| --- | --- | --- |
| **2.0.4** | December 14, 2026 | [20261214-latest](20261214-latest/) |
| 2.0.3 | December 13, 2026 | [20261213](old/20261213/) |
| 2.0.2 | December 11, 2026 | [20261211](old/20261211/) |
| 2.0.1 | December 10, 2026 | [20261210](old/20261210/) |
| 2.0.0 | December 6, 2026 | [20261206](old/20261206/) |
| Earlier snapshot | December 2, 2026 | [20261202](old/20261202/) |

Version 2.0.4 adds five ranked scores with initials, eight-digit scoring and
optional Dallas SRAM persistence. Boot validates existing saved data without
writing it. Without the adapter, the table works for the powered session.
Either Start confirms initials; Up/Down selects letters with hold repeat.
Positions two and three include a single-character back arrow after space.
Inserted coins update the credits while entering initials.

Accepting a continue saves any qualifying completed score with three blank
initials before resetting only that player's score. An earlier higher run
remains in the table if the next run scores less. Final qualifying runs still
receive initials after a declined/expired continue or Act6. P2 can continue
alone for one credit; retired or new players cannot join a continue prompt.

The v2.0.4 filenames describe upgrading **from v2.0.3**:

| Sockets | Filename suffix / action |
| --- | --- |
| **6E, 6F, 6H, 6J, U5, U7, 5E** | **`CHANGED-REBURN.bin`** - replace these seven images |
| U6, 5F | `UNCHANGED-NO-REBURN.bin` - identical to v2.0.3 |
| **4A, 7F** | No replacement images: keep the **original** color PROMs |

For a first installation from stock Ms. Pac-Man, all nine program/graphics
images are required. The suffix compares only with v2.0.3. The5E change is
one arrow character; unrelated artwork and5F stay unchanged. Both color PROMs
and the sound PROMs retain their original bytes.

Validation covers84 installed high-score scenarios,25 continue scenarios,
startup checks, natural/rack board54 transitions, attract, startup grid and
13 forced-free-play scenarios. The release's program/graphics bytes match
the tested stable build; see [high-score validation](../docs/HIGH_SCORES.md).
Physical adapter retention and physical-board timing remain unverified.

Version 2.0.3 keeps the introduction, rules screen and demo game cycling in
free play. Pressing 1P or 2P starts that game directly through the normal
READY sequence. Paid starts, per-player continues and high scores retain
their existing behavior. MAME tests cover both buttons from introduction,
rules and demo, two idle attract loops, paid credits and both players' continues.

The v2.0.3 filenames describe upgrading **from v2.0.2**:

| Sockets | Filename suffix / action |
| --- | --- |
| **6E, 6J** | **`CHANGED-REBURN.bin`** — replace these two images |
| 6F, 6H, U5, U6, U7, 5E, 5F | `UNCHANGED-NO-REBURN.bin` — identical to v2.0.2; keep those chips |
| **4A, 7F** | No replacement images: keep the **original** color PROMs |

For a first installation from stock Ms. Pac-Man, all nine program/graphics
images are required. The filename status compares only with v2.0.2.

Version 2.0.2 introduced the original 4A and 7F color PROM compatibility. Blinking ghosts have
white eyelids and their original body colors; Baby Galaga has cyan/pink/yellow
colors; the Galaga bonus question mark is yellow in its original position.
Apple, pear and banana question marks remain white. Game rules are unchanged.

The v2.0.2 filenames describe upgrading **from v2.0.1**:

| Sockets | Filename suffix / action |
| --- | --- |
| **6H, 6J, U5, 5E** | **`CHANGED-REBURN.bin`** — replace these four images |
| 6E, 6F, U6, U7, 5F | `UNCHANGED-NO-REBURN.bin` — identical to v2.0.1; keep those chips |
| **4A, 7F** | No replacement images: keep the **original** color PROMs |

If the modified color PROMs from an earlier release are already installed,
restore the original 4A and 7F PROMs for v2.0.2. Do not retain the earlier custom
PROMs. For a first installation from stock Ms. Pac-Man, all nine program/graphics
images are required; the filename status only compares with v2.0.1.

Version 2.0.1 fixes continues: accepting resets only that player's score to
zero, preserving the high score, opponent's score and saved board progress.
The credit digit now clears when gameplay resumes, including player handoffs.
Tests cover both players, repeated continues, P1 declining while P2 continues
for one credit, and keeping retired players out. The other Start button
cannot join or take over a continue prompt. Only the 6J image differs from 2.0.0.

Version 2.0.0 includes the revised four hybrid mazes and full fruit tours,
the single stage-bonus icon and stage number, per-player continues with
preserved stage progress/timers, and the returning-ghost eyes fix.

The second release was refreshed on December 7, 2026 with the7,500-point
clearing bonus, decreasing by100 points per completed game second (17 sec
awards5,800). Its timer pauses during ghost-eating score animations.
Energizers last one second on boards19-27 and give no blue time from28;
ghost speeds remain+60% on19-36 and+70% on37-54.
The reversal warning now gives two normal blinks followed by two at double
speed, taking the time of three normal blinks (96 game ticks, about1.6 seconds).
Pursuit onset and timed reversal deadlines are unchanged.

## Chips needed

For an original Pac-Man main board with the Ms. Pac-Man daughterboard,
install the nine v2.0.4 images below, retaining both original color PROMs:

| Board | Sockets / filename labels | Image size per chip |
| --- | --- | ---: |
| Main board, program | `6e`, `6h`, `6j` | 4,096 bytes |
| Main board, **speedup/program** | **`6f`** | 4,096 bytes |
| Main board, graphics | `5e`, `5f` | 4,096 bytes |
| Ms. Pac-Man daughterboard | `u5` | 2,048 bytes |
| Ms. Pac-Man daughterboard | `u6`, `u7` | 4,096 bytes |
| Main board, color lookup PROM — **keep original** | `4a` (not included) | 256 bytes |
| Main board, RGB color PROM — **keep original** | `7f` (not included) | 32 bytes |

Keep the existing sound PROMs at **1M and 3M**.

The files use physical chip byte order; U5/U6/U7 are already encoded for
the original daughterboard. Program the complete files without transforming
or combining them.

**The speedup chip is the file labelled `6f`, for main-board socket 6F.**
It includes both our game changes and the fast-chip behavior. Its bytes
match `mspacmnf/pacfast.6f` inside the generated MAME package. `mspacmnf` is
the MAME set name; there is no additional chip with that name.

**4A (82S126 class) and 7F (82S123 class) are bipolar PROMs. Version 2.0.4
preserves their original contents byte for byte, so neither needs reburning.**
The release has source-build and MAME validation; physical-board timing and
installation remain unverified.
