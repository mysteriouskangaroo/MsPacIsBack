[CmdletBinding()]
param(
    [ValidatePattern('^\d{8}$')]
    [string]$Date,
    # A previous physical release, used to label reburn requirements.
    [string]$CompareTo
)

$ErrorActionPreference = 'Stop'
$version = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'VERSION') -Raw).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') {
    throw 'VERSION must contain a numeric major.minor.patch release number.'
}
if (-not $Date) {
    $eastern = [TimeZoneInfo]::FindSystemTimeZoneById('Eastern Standard Time')
    $Date = [TimeZoneInfo]::ConvertTime([DateTimeOffset]::UtcNow, $eastern).ToString('yyyyMMdd')
}
[void][DateTime]::ParseExact($Date, 'yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture)

# Build and test the local MAME package; publish only physical chip images.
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

# Physical chip images. U5/U6/U7 are already daughterboard-encoded.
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

if ($verification.stock_color_proms_preserved) {
    $images = @($images | Where-Object { $_.Socket -notin @('4a', '7f') })
}

if ((Split-Path -Leaf $verification.archive) -ne 'mspacman.7z' -or $verification.package.entry_count -ne $verification.package.template_entry_count -or -not $verification.package.original_structure_preserved -or $verification.package.loose_files_required) {
    throw 'Local validation requires mspacman.7z with every original member and variation folder preserved.'
}

# Validate every input before creating or updating the dated release.
$comparisonFiles = @()
if ($CompareTo) {
    if (-not [IO.Path]::IsPathRooted($CompareTo)) {
        $CompareTo = Join-Path $PSScriptRoot $CompareTo
    }
    $CompareTo = (Resolve-Path -LiteralPath $CompareTo).Path
    $comparisonFiles = @(Get-ChildItem -LiteralPath $CompareTo -File)
}
foreach ($image in $images) {
    $source = Join-Path $buildDirectory $image.Source
    if ((Get-Item -LiteralPath $source).Length -ne $image.Size) {
        throw "Incorrect physical image size: $source"
    }
    $image.Hash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
    $image.FileName = "mspac-is-back-$($image.Socket)-$Date.bin"
    if ($CompareTo) {
        $pattern = '^mspac-is-back-' + [regex]::Escape($image.Socket) + '-\d{8}(?:-(?:CHANGED-REBURN|UNCHANGED-NO-REBURN))?\.bin$'
        $previous = @($comparisonFiles | Where-Object { $_.Name -match $pattern })
        if ($previous.Count -ne 1 -or $previous[0].Length -ne $image.Size) {
            throw "Expected one correctly sized comparison image for socket $($image.Socket) in $CompareTo"
        }
        $image.PreviousHash = (Get-FileHash -LiteralPath $previous[0].FullName -Algorithm SHA256).Hash
        $image.Reburn = $image.Hash -ne $image.PreviousHash
        $status = if ($image.Reburn) { 'CHANGED-REBURN' } else { 'UNCHANGED-NO-REBURN' }
        $image.FileName = "mspac-is-back-$($image.Socket)-$Date-$status.bin"
    }
}

$releaseDirectory = Join-Path (Join-Path $PSScriptRoot 'releases') $Date
$latestDirectory = "$releaseDirectory-latest"
if ((Test-Path -LiteralPath $latestDirectory) -and -not (Test-Path -LiteralPath $releaseDirectory)) {
    $releaseDirectory = $latestDirectory
}
if ($verification.stock_color_proms_preserved -and (Test-Path -LiteralPath $releaseDirectory)) {
    if (Get-ChildItem -LiteralPath $releaseDirectory -File | Where-Object { $_.Name -match '-(4a|7f)-\d{8}\.bin$' }) {
        throw 'Use a new release date for the stock-PROM build; preserve the historical color-PROM release.'
    }
}
if (Test-Path -LiteralPath $releaseDirectory) {
    $expectedNames = @($images | ForEach-Object { $_.FileName })
    if (Get-ChildItem -LiteralPath $releaseDirectory -File -Filter '*.bin' | Where-Object { $_.Name -notin $expectedNames }) {
        throw 'Existing release filenames differ; use a new release date to avoid duplicate or stale images.'
    }
}
New-Item -ItemType Directory -Path $releaseDirectory -Force | Out-Null
# Retire the archive copied by the old release flow. The complete ROM set is
# local build/test material and must never be included in a release.
$obsoleteArchive = Join-Path $releaseDirectory 'mspacman.7z'
if (Test-Path -LiteralPath $obsoleteArchive) {
    Remove-Item -LiteralPath $obsoleteArchive
}
if (Get-ChildItem -LiteralPath $releaseDirectory -File | Where-Object { $_.Extension -in @('.7z', '.zip') }) {
    throw 'Complete ROM archives must not be present in a release folder.'
}
foreach ($image in $images) {
    $source = Join-Path $buildDirectory $image.Source
    $target = Join-Path $releaseDirectory $image.FileName
    Copy-Item -LiteralPath $source -Destination $target -Force
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $image.Hash) {
        throw "Release copy verification failed: $target"
    }
}

# Include the requested companion ZIP in the local distribution/build and
# MAME directory. Physical releases/ folders still contain chip images only.
& python (Join-Path $PSScriptRoot 'tools/package_bitkit2.py') --free-play --deploy
if ($LASTEXITCODE -ne 0) { throw 'BitKit2 free-play distribution failed; release is incomplete.' }
$bitkit2Verification = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'build/bitkit2/verification-mspacman-bitkit2.json') -Raw | ConvertFrom-Json

@{
    Version = $version
    Date = $Date
    ComparedTo = $CompareTo
    SourceSHA256 = $verification.source_sha256
    ArchiveSHA256 = $verification.archive_sha256
    StockColorPROMsPreserved = [bool]$verification.stock_color_proms_preserved
    BitKit2FreePlayZIP = $bitkit2Verification.archive
    BitKit2FreePlaySHA256 = $bitkit2Verification.archive_sha256
    Images = $images
} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $buildDirectory "release-$Date.json") -Encoding UTF8

Write-Host "Release v${version}: $releaseDirectory ($($images.Count) verified physical chip images only)"
Write-Host "Companion BitKit2 free-play ZIP: $($bitkit2Verification.deployment.archive)"
if ($CompareTo) {
    Write-Host "Reburn compared with ${CompareTo}: $(($images | Where-Object { $_.Reburn } | ForEach-Object { $_.Socket }) -join ', ')"
    Write-Host "No reburn: $(($images | Where-Object { -not $_.Reburn } | ForEach-Object { $_.Socket }) -join ', ')"
}
