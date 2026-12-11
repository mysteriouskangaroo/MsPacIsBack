# Ms. Pac Is Back releases

Each dated folder contains the eleven physical chip `.bin` images only.
The current release has a `-latest` suffix; earlier releases are under `old/`.
Never include `mspacman.7z` or another complete ROM archive in a release.
The MAME package stays in the local build and installed MAME directories.

## Release history

| Version | Date | Physical chip images |
| --- | --- | --- |
| **2.0.1** | December 10, 2026 | [20261210-latest](20261210-latest/) |
| 2.0.0 | December 6, 2026 | [20261206](old/20261206/) |
| Earlier snapshot | December 2, 2026 | [20261202](old/20261202/) |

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
replace all 11 chips below:

| Board | Sockets / filename labels | Image size per chip |
| --- | --- | ---: |
| Main board, program | `6e`, `6h`, `6j` | 4,096 bytes |
| Main board, **speedup/program** | **`6f`** | 4,096 bytes |
| Main board, graphics | `5e`, `5f` | 4,096 bytes |
| Ms. Pac-Man daughterboard | `u5` | 2,048 bytes |
| Ms. Pac-Man daughterboard | `u6`, `u7` | 4,096 bytes |
| Main board, color lookup PROM | `4a` | 256 bytes |
| Main board, RGB color PROM | `7f` | 32 bytes |

Keep the existing sound PROMs at **1M and 3M**.

The files use physical chip byte order; U5/U6/U7 are already encoded for
the original daughterboard. Program the complete files without transforming
or combining them.

**The speedup chip is `mspac-is-back-6f-YYYYMMDD.bin`, for main-board socket
6F.** It includes both our game changes and the fast-chip behavior. Its bytes
match `mspacmnf/pacfast.6f` inside the generated MAME package. `mspacmnf` is
the MAME set name; there is no additional chip with that name.

**4A (82S126 class) and 7F (82S123 class) are bipolar PROMs**, requiring
compatible devices and programmer support. Confirm the actual chip types,
pinouts and programmer settings before burning. The release has source-build
and MAME validation; physical-board timing and installation remain unverified.
