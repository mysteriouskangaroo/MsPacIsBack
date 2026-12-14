[CmdletBinding()]
param([ValidateSet('originals','speedup-originals','mspac-is-back')][string]$Tree = 'originals')
. (Join-Path $PSScriptRoot 'Project.ps1')
$headless = Join-Path (Resolve-ProjectPath $ProjectConfig.ghidra) 'support/analyzeHeadless.bat'
$project = Join-Path $ProjectRoot "src/$Tree/ghidra"
$build = Join-Path $ProjectRoot "src/$Tree/build"
$settings = Join-Path $ProjectRoot 'build/ghidra-settings'
New-Item -ItemType Directory -Force -Path $project,$settings | Out-Null
$priorJavaOptions = $env:JAVA_TOOL_OPTIONS
$env:JAVA_TOOL_OPTIONS = "-Duser.home=$settings"
try {
    foreach ($bank in @('disabled','enabled')) {
        $image = Join-Path $build "cpu-$bank.bin"
        if (-not (Test-Path $image)) { throw "Build $Tree before importing into Ghidra." }
        $listing = Join-Path $build "ghidra-$bank.txt"
        if (Test-Path -LiteralPath $listing) { Remove-Item -LiteralPath $listing }
        & $headless $project 'MsPacMan' -import $image -overwrite -processor $ProjectConfig.language -scriptPath (Join-Path $ProjectRoot 'tools/ghidra_scripts') -preScript SeedMsPacMan.java -postScript AnnotateMsPacManGhostMovement.java $Tree -postScript AnnotateMsPacManMazeCycle.java $Tree -postScript AnnotateMsPacManIntermissions.java $Tree -postScript AnnotateMsPacManBonus.java $Tree -postScript AnnotateMsPacManAttractInstructions.java $Tree -postScript AnnotateMsPacManClearingBonus.java $Tree -postScript AnnotateMsPacManAct6.java $Tree -postScript AnnotateMsPacManContinue.java $Tree -postScript AnnotateMsPacManHighScores.java $Tree (Join-Path $build "high-scores.sym") -postScript ExportMsPacMan.java (Join-Path $build "ghidra-$bank.txt") -analysisTimeoutPerFile 120 -log (Join-Path $build "ghidra-$bank.log") -scriptlog (Join-Path $build "ghidra-$bank-scripts.log")
        if ($LASTEXITCODE -ne 0) { throw "Ghidra import failed: $bank" }
        if (-not (Test-Path -LiteralPath $listing)) { throw "Ghidra produced no listing for $bank; inspect its logs." }
        if (-not (Select-String -LiteralPath $listing -Pattern '^Instructions: [1-9][0-9]+$' -Quiet)) { throw "Ghidra did not export a populated instruction listing for $bank." }
    }
} finally { $env:JAVA_TOOL_OPTIONS = $priorJavaOptions }
