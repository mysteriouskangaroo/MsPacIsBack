# Ms. Pac Is Back releases

Each dated folder includes **mspacman.7z**, the full merged MAME package,
with every original variation folder retained. Copy
that file to your MAME ROM directory and launch `mspacmnf`. No loose ROM
folder or separate clone archive is needed. The `.bin` files are for chips.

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
