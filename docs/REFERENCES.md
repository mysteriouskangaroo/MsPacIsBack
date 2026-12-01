# Downloaded research

These files are local reference snapshots, downloaded on November 30, 2026.
The machine-readable [manifest](references/manifest.json) records each upstream
revision, URL and downloaded-file digest. `tools/Update-References.ps1` restores
these exact snapshots; it does not silently upgrade them.

Start with Scott Lawrence's documented disassembly, its Pac-Man hardware
guide, and jawaidbazyar2's `Rom.Files.md`. The latter repository develops an
Apple IIgs port; its IIgs documents describe that port, not arcade hardware.
Both Z80 disassembly sources are based on the flat `mspacmab` program layout.
They are research references, not a substitute for our stock daughterboard set.

The MAME 0.256 driver matches the installed WolfMAME version and is the
reference for bit permutations, bank-switch traps and the forty overlays.
Preserve upstream copyright notices and the Scott Lawrence repository's
LICENSE. No additional license grant is inferred for the arcade program.

The upstream AGENTS file is saved as `UPSTREAM_AGENTS.txt`: it documents that
repository's workflow and is not this project's operating instructions.

## Local files

- [references/jawaidbazyar2/UPSTREAM_AGENTS.txt](references/jawaidbazyar2/UPSTREAM_AGENTS.txt) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/AGENTS.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/README.md](references/jawaidbazyar2/README.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/README.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/Rom.Files.md](references/jawaidbazyar2/Rom.Files.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/Rom.Files.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/UserTesting.md](references/jawaidbazyar2/UserTesting.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/UserTesting.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/docs/Blue-Maze-Bug.md](references/jawaidbazyar2/docs/Blue-Maze-Bug.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/docs/Blue-Maze-Bug.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/docs/ColorMap.md](references/jawaidbazyar2/docs/ColorMap.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/docs/ColorMap.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/docs/CompiledSprites.md](references/jawaidbazyar2/docs/CompiledSprites.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/docs/CompiledSprites.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/docs/IIgs-Design.md](references/jawaidbazyar2/docs/IIgs-Design.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/docs/IIgs-Design.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/docs/IIgs-LogicPort.md](references/jawaidbazyar2/docs/IIgs-LogicPort.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/docs/IIgs-LogicPort.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/docs/IIgs-MemoryMap.md](references/jawaidbazyar2/docs/IIgs-MemoryMap.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/docs/IIgs-MemoryMap.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/docs/MsPacManLift.md](references/jawaidbazyar2/docs/MsPacManLift.md) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/docs/MsPacManLift.md), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/mspac.asm](references/jawaidbazyar2/mspac.asm) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/mspac.asm), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/src/mspac.asm](references/jawaidbazyar2/src/mspac.asm) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/src/mspac.asm), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/jawaidbazyar2/src/ram.inc](references/jawaidbazyar2/src/ram.inc) — [jawaidbazyar2/mspacman](https://raw.githubusercontent.com/jawaidbazyar2/mspacman/e75f441a0a50534e358d977c54624f684e8f10d0/src/ram.inc), revision `e75f441a0a50534e358d977c54624f684e8f10d0`.
- [references/ScottLawrence/LICENSE](references/ScottLawrence/LICENSE) — [BleuLlama/GameDocs](https://raw.githubusercontent.com/BleuLlama/GameDocs/7f542ae50a2d0c7045c3ed826497b32941eafa0a/LICENSE), revision `7f542ae50a2d0c7045c3ed826497b32941eafa0a`.
- [references/ScottLawrence/README.md](references/ScottLawrence/README.md) — [BleuLlama/GameDocs](https://raw.githubusercontent.com/BleuLlama/GameDocs/7f542ae50a2d0c7045c3ed826497b32941eafa0a/README.md), revision `7f542ae50a2d0c7045c3ed826497b32941eafa0a`.
- [references/ScottLawrence/disassemble/mspac.asm](references/ScottLawrence/disassemble/mspac.asm) — [BleuLlama/GameDocs](https://raw.githubusercontent.com/BleuLlama/GameDocs/7f542ae50a2d0c7045c3ed826497b32941eafa0a/disassemble/mspac.asm), revision `7f542ae50a2d0c7045c3ed826497b32941eafa0a`.
- [references/ScottLawrence/guide/pacman/Coding.txt](references/ScottLawrence/guide/pacman/Coding.txt) — [BleuLlama/GameDocs](https://raw.githubusercontent.com/BleuLlama/GameDocs/7f542ae50a2d0c7045c3ed826497b32941eafa0a/guide/pacman/Coding.txt), revision `7f542ae50a2d0c7045c3ed826497b32941eafa0a`.
- [references/ScottLawrence/guide/pacman/GameDesign.txt](references/ScottLawrence/guide/pacman/GameDesign.txt) — [BleuLlama/GameDocs](https://raw.githubusercontent.com/BleuLlama/GameDocs/7f542ae50a2d0c7045c3ed826497b32941eafa0a/guide/pacman/GameDesign.txt), revision `7f542ae50a2d0c7045c3ed826497b32941eafa0a`.
- [references/ScottLawrence/guide/pacman/Hardware.txt](references/ScottLawrence/guide/pacman/Hardware.txt) — [BleuLlama/GameDocs](https://raw.githubusercontent.com/BleuLlama/GameDocs/7f542ae50a2d0c7045c3ed826497b32941eafa0a/guide/pacman/Hardware.txt), revision `7f542ae50a2d0c7045c3ed826497b32941eafa0a`.
- [references/ScottLawrence/guide/pacman/pacman.mmap.txt](references/ScottLawrence/guide/pacman/pacman.mmap.txt) — [BleuLlama/GameDocs](https://raw.githubusercontent.com/BleuLlama/GameDocs/7f542ae50a2d0c7045c3ed826497b32941eafa0a/guide/pacman/pacman.mmap.txt), revision `7f542ae50a2d0c7045c3ed826497b32941eafa0a`.
- [references/mame/pacman.cpp](references/mame/pacman.cpp) — [mamedev/mame](https://raw.githubusercontent.com/mamedev/mame/mame0256/src/mame/pacman/pacman.cpp), revision `mame0256`.
