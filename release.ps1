[CmdletBinding()]
param(
    [ValidatePattern('^\d{8}$')]
    [string]$Date
)

$ErrorActionPreference = 'Stop'
if (-not $Date) {
    $eastern = [TimeZoneInfo]::FindSystemTimeZoneById('Eastern Standard Time')
    $Date = [TimeZoneInfo]::ConvertTime([DateTimeOffset]::UtcNow, $eastern).ToString('yyyyMMdd')
}
[void][DateTime]::ParseExact($Date, 'yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture)

# Always publish a fresh normal build, including its existing MAME checks.
& (Join-Path $PSScriptRoot 'build.ps1')
if (-not $?) { throw 'Build failed; no release files were copied.' }

$buildDirectory = Join-Path $PSScriptRoot 'src/mspac-is-back/build'
$verification = Get-Content -LiteralPath (Join-Path $buildDirectory 'verification.json') -Raw | ConvertFrom-Json
if ($verification.status -ne 'passed' -or -not $verification.packaged -or -not $verification.startup_smoke_validated) {
    throw 'The release requires a successful packaged build and MAME startup check.'
}
if ((Get-FileHash -LiteralPath $verification.archive -Algorithm SHA256).Hash -ne $verification.archive_sha256) {
    throw 'The tested build archive has changed.'
}

# Complete physical images only. U5/U6/U7 are already daughterboard-encoded.
$images = @(
    @{ Socket = '6e'; Source = 'chips/pacman.6e'; Size = 4096 }
    @{ Socket = '6f'; Source = 'chips/pacman.6f'; Size = 4096 }
    @{ Socket = '6h'; Source = 'chips/pacman.6h'; Size = 4096 }
    @{ Socket = '6j'; Source = 'chips/pacman.6j'; Size = 4096 }
    @{ Socket = 'u5'; Source = 'chips/u5'; Size = 2048 }
    @{ Socket = 'u6'; Source = 'chips/u6'; Size = 4096 }
    @{ Socket = 'u7'; Source = 'chips/u7'; Size = 4096 }
    @{ Socket = '5e'; Source = 'assets/5e'; Size = 4096 }
    @{ Socket = '5f'; Source = 'assets/5f'; Size = 4096 }
    @{ Socket = '4a'; Source = 'assets/82s126.4a'; Size = 256 }
    @{ Socket = '7f'; Source = 'assets/82s123.7f'; Size = 32 }
)

# Validate every input before creating or updating the dated release.
foreach ($image in $images) {
    $source = Join-Path $buildDirectory $image.Source
    if ((Get-Item -LiteralPath $source).Length -ne $image.Size) {
        throw "Incorrect physical image size: $source"
    }
    $image.Hash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
}

$releaseDirectory = Join-Path (Join-Path $PSScriptRoot 'releases') $Date
New-Item -ItemType Directory -Path $releaseDirectory -Force | Out-Null
foreach ($image in $images) {
    $source = Join-Path $buildDirectory $image.Source
    $target = Join-Path $releaseDirectory "mspac-is-back-$($image.Socket)-$Date.bin"
    Copy-Item -LiteralPath $source -Destination $target -Force
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $image.Hash) {
        throw "Release copy verification failed: $target"
    }
}

Write-Host "Release: releases/$Date/ (11 physical chip images)"
