[CmdletBinding()]
param()
. (Join-Path $PSScriptRoot '../../../tools/Project.ps1')
Invoke-ProjectPython @((Join-Path $ProjectRoot 'tools/project.py'), 'smoke', '--tree', 'speedup-originals')
