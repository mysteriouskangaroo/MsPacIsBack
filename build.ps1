[CmdletBinding()]
param([switch]$SkipPackaging)
$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'src/mspac-is-back/asm/build.ps1') -SkipPackaging:$SkipPackaging
