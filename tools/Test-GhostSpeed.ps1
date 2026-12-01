[CmdletBinding()]
param()
. (Join-Path $PSScriptRoot 'Project.ps1')
& (Join-Path $ProjectRoot 'src/speedup-originals/asm/build.ps1')
& (Join-Path $ProjectRoot 'src/mspac-is-back/asm/build.ps1')
Invoke-ProjectPython @((Join-Path $ProjectRoot 'tools/test_ghost_speed.py'))
