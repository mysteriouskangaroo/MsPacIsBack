# Stock Ms. Pac-Man hardware and ROM layout

Initial map, derived from the pinned MAME 0.256 `pacman.cpp` implementation
and the downloaded research. No cabinet/PCB has been inspected; connector and
physical-driver details remain untraced. A board schematic and inspection of
the intended board remain necessary before an EPROM deployment.

## CPU-visible regions

| Range | Purpose |
| --- | --- |
| `0000-3FFF` | Banked program ROM: base Pac-Man or daughterboard-patched view. |
| `4000-43FF` | Tile/video RAM. |
| `4400-47FF` | Color RAM. |
| `4800-4BFF` | Unmapped read/no-op area in this driver, not normal work RAM. |
| `4C00-4FEF` | Work RAM. |
| `4FF0-4FFF` | Sprite image/color attributes. |
| `5000` | Read IN0; write interrupt enable. |
| `5001` | Sound enable write. |
| `5003` | Screen flip write. |
| `5007` | Coin counter write. |
| `5040` | Read IN1; writes `5040-505F` select sound registers. |
| `5060-506F` | Sprite coordinates. |
| `5080` | DIP-switch inputs. |
| `50C0` | Watchdog reset write; game-specific input read mapping. |
| `8000-BFFF` | Additional/mirrored ROM, dependent on decode bank. |
| I/O port `00` | Interrupt vector selection. |

There are address mirrors; see `mspacman_map` in the pinned driver for exact
decode masks. The simplified Ghidra map does not implement all mirrors.

## Physical program chips

| Filename | Raw MAME loader origin | Size | Decode-enabled CPU role |
| --- | --- | ---: | --- |
| `pacman.6e` | `0000` | 4096 | `0000-0FFF`, with patches. |
| `pacman.6f` | `1000` | 4096 | `1000-1FFF`, with patches; high half also mirrors at `9800`. |
| `pacman.6h` | `2000` | 4096 | `2000-2FFF`, with patches; unpatched mirror at `A000`. |
| `pacman.6j` | `3000` | 4096 | Replaced at `3000` by U7; original mirrors at `B000`. |
| `u5` | `8000` | 2048 | Decrypted to `8000-87FF`, including overlay storage. |
| `u6` | `9000` | 4096 | Decrypted halves at `9000-97FF` and `8800-8FFF`. |
| `u7` | `B000` | 4096 | Decrypted to `3000-3FFF`. |

The raw loader origin is not the decoded CPU address. `5e` and `5f` are
graphics ROMs on the main board, not U5/U6 program ROM aliases. The two color
PROMs and two sound PROMs are kept separate from the CPU program.

## Daughterboard switching

Reads/writes at `3FF8-3FFF` enable decoding. The following ranges disable it:
`0038-003F`, `03B0-03B7`, `1600-1607`, `2120-2127`, `3FF0-3FF7`,
`8000-8007`, and `97F0-97F7`. This includes instruction fetches.

The enabled bank contains forty eight-byte low-ROM overlays. The actual
pairs and decoded regions are emitted in each build's `layout.json`.
Ghidra's two static programs cannot switch banks on accesses; follow these
transitions in MAME when tracing interrupts, startup, and gameplay.

The original reset loads `I=3F`, unlike the flat reference's `I=00`.
Do not transfer the bootleg's IM1/checksum patches into stock code.

## Stack boundary and variation RAM

The stock stack starts at `4FC0` and grows downward. The reference RAM map
marks `4FC0-4FEF` unused; reconstructed direct references to `4FC0` are stack
initialization. The ghost-speed variation allocates `4FC0-4FC1` as its16-bit
fractional roaming cadence and `4FC2` as the preceding overall board.
The clearing bonus owns `4FC3-4FC6` for two player clocks, `4FC7` for its
natural-clear latch, `4FC8-4FCC` for formatting scratch and `4FCD` for sound
ownership. These remain above the downward-growing stack.
The continue screen allocates `4FCF-4FD1` for countdown, divider and prior
Start bits, also above the stack; see `GAME_RULE_TRACES.md`.
It leaves `4FF0+` sprite RAM untouched. Detailed cadence and
movement evidence belongs in `GAME_RULE_TRACES.md` and assembly comments.

## Optional Dallas SRAM adapter

The user identified Slava Madrit's DS1220 adapter: original2114s at4K/4N are
retained on the adapter, with its select wire at74LS1395L pin10. The matching
[published wiring](https://arcade.souzaonline.com/nvram.html) selects an added
1KiB4800-4BFF window with A10 tied low. This variation uses4B00-4B26 for HSS;
stock MAME leaves the window unmapped. Actual adapter decoding, installation
and retention still require physical confirmation. HSS working RAM is
4C44-4C66 (table),4C67-4C6E (number scratch),4FD2-4FD9 (entry/repeat),4FDC (previous Start), and
4FDA/4FDB (P1/P2 extra-life flags); see `GAME_RULE_TRACES.md` and `docs/HIGH_SCORES.md`.
