# Optional extra kernel checks, with the Lean 4.36.0 Windows toolchain on PATH.
param([Parameter(Mandatory)][string]$Packages,[Parameter(Mandatory)][string]$OutputDir)
$ErrorActionPreference='Stop'
$packagesPath=(Resolve-Path -LiteralPath $Packages).Path
$dest=(New-Item -ItemType Directory -Path $OutputDir).FullName
Push-Location $PSScriptRoot
try {
  & ./check.ps1 -Packages $packagesPath
  $names=Get-Content VoteAudit.lean | ForEach-Object {if($_ -match '^#print axioms (\S+)'){$Matches[1]}}
  if($names.Count -ne 56){throw 'Expected 56 declarations'}
  $proof=Join-Path $dest 'proof.ndjson'
  $paths=@((Resolve-Path -LiteralPath build).Path)+@(Get-ChildItem -Directory $packagesPath|ForEach-Object { Join-Path $_.FullName '.lake/build/lib/lean' })
  $env:LEAN_PATH=$paths -join [IO.Path]::PathSeparator
  leanexport VoteAudit -- @names > $proof
  if($LASTEXITCODE){throw 'Export failed'}
  & ../theory/budget-lab/formal/replay.ps1 -ExportFile $proof -OutputDir (Join-Path $dest 'checks')
} finally {Pop-Location}
