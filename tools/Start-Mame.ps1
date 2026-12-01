[CmdletBinding()]
param([ValidateSet('originals','speedup-originals','mspac-is-back')][string]$Tree = 'mspac-is-back', [switch]$Debugger)
. (Join-Path $PSScriptRoot 'Project.ps1')
$manifest = Get-Content (Join-Path $ProjectRoot "src/$Tree/asm/manifest.json") -Raw | ConvertFrom-Json
$driver = if ($manifest.PSObject.Properties.Name -contains 'driver') { $manifest.driver } else { 'mspacman' }
$build = Join-Path $ProjectRoot "src/$Tree/build"
$verification = Get-Content (Join-Path $build 'verification.json') -Raw | ConvertFrom-Json
if ($verification.status -ne 'passed' -or -not $verification.packaged) { throw "Build $Tree before launching MAME." }
$archive = $verification.archive
if (-not (Test-Path -LiteralPath $archive)) { throw "Built archive missing: $archive" }
$runtime = Join-Path $build 'interactive'
New-Item -ItemType Directory -Force -Path $runtime | Out-Null
$arguments = @($driver, '-noreadconfig', '-rompath', (Split-Path -Parent $archive), '-window', '-skip_gameinfo', '-cfg_directory', (Join-Path $runtime 'cfg'), '-nvram_directory', (Join-Path $runtime 'nvram'), '-state_directory', (Join-Path $runtime 'sta'), '-snapshot_directory', (Join-Path $runtime 'snap'))
if ($Debugger) { $arguments += '-debug' }
Push-Location $runtime
try { & (Resolve-ProjectPath $ProjectConfig.mame) @arguments; if ($LASTEXITCODE -ne 0) { throw "MAME exited with $LASTEXITCODE" } }
finally { Pop-Location }
