# Offline replay using a prebuilt, pinned mathlib and its Lake packages.
# Run in a fresh PowerShell process. No existing .olean in the source
# directory is on LEAN_PATH. Each module is built before its importers.
param([Parameter(Mandatory)][string]$Packages,
      [string]$Bin=(Split-Path (Get-Command lean.exe).Source))
$ErrorActionPreference='Stop'
$lean=(Resolve-Path -LiteralPath (Join-Path $Bin 'lean.exe')).Path
$pkg=(Resolve-Path -LiteralPath $Packages).Path
$out=Join-Path $PSScriptRoot 'build'
[void][IO.Directory]::CreateDirectory($out)
$paths=@($out)+@(Get-ChildItem -Directory $pkg | ForEach-Object { Join-Path $_.FullName '.lake\build\lib\lean' })
$env:LEAN_PATH=($paths -join [IO.Path]::PathSeparator)
$env:LEAN_NUM_THREADS='3'
$env:LEAN_ABORT_ON_PANIC='1'
$version=& $lean --version
if($version -notmatch 'version 4\.36\.0,'){throw 'Expected Lean 4.36.0'}
Write-Output $version
Push-Location -LiteralPath $PSScriptRoot
try {
  $order=@('VoteLoss','VotePool','VoteSigns','VoteCube','VoteSpatial','VoteTable','VoteBridge',
           'VoteOrbit','VoteGeometry','VoteRectangle','VoteAudit')
  foreach($m in $order){
    Write-Output "Checking $m"
    $src="$m.lean"
    $dest=Join-Path $out "$m.olean"
    $lines=& $lean -DwarningAsError=true -o $dest $src 2>&1
    if($LASTEXITCODE -ne 0){ $lines | Write-Output; throw "Failed $m" }
    if($m -ne 'VoteAudit'){continue}
    $lines | Set-Content -LiteralPath (Join-Path $out 'axioms.txt') -Encoding utf8NoBOM
    $actual=@($lines | Where-Object { $_ -match "^'SignBridge\." })
    if($actual.Length -ne 56){ throw 'Missing audit statements' }
    foreach($line in $actual){
      if($line -match 'does not depend on any axioms$'){ continue }
      if($line -notmatch 'depends on axioms: \[(.*)\]$'){throw "Unknown audit output $line"}
      foreach($a in ($Matches[1] -split ', ')){
        if($a -notin @('propext','Classical.choice','Quot.sound')){throw "Unexpected axiom $a"}
      }
    }
    Write-Output "Checked $($actual.Length) theorem dependencies."
  }
} finally { Pop-Location }
