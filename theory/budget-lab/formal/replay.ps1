# PowerShell 7.4 or later. Check the Lean NDJSON export file in serial
# to limit peak memory. Only use this with your own trusted proof files.
param([Parameter(Mandatory)][string]$ExportFile, [Parameter(Mandatory)][string]$OutputDir,
      [string]$Bin=(Split-Path (Get-Command lean.exe).Source))
$ErrorActionPreference='Stop'
$env:LEAN_NUM_THREADS='3'
$env:RAYON_NUM_THREADS='3'
$env:LEAN_ABORT_ON_PANIC='1'
$inputProof=(Resolve-Path -LiteralPath $ExportFile).Path
$dest=(New-Item -ItemType Directory -Path $OutputDir).FullName
$cfg=Join-Path $dest 'checker.json'
@{use_stdin=$false;export_file_path=$inputProof;permitted_axioms=@('propext','Classical.choice','Quot.sound');
  unpermitted_axiom_hard_error=$true;num_threads=3;nat_extension=$true;string_extension=$true} |
  ConvertTo-Json -Compress|Set-Content -LiteralPath $cfg -Encoding utf8NoBOM
$checks=@(
  @{name="leanchecker";arguments=@('--from-export',$inputProof)}
  @{name="leanchecker-paranoid";arguments=@('--from-export',$inputProof)}
  @{name="nanoda_bin";arguments=@($cfg)}
  @{name="con-leche";arguments=@($inputProof)}
  @{name="con-ron";arguments=@($inputProof)}
  @{name="lean4lean";arguments=@('--import',$inputProof)}
)
$ledger=@()
$h=(Get-FileHash -LiteralPath $inputProof).Hash
foreach($check in $checks) {
  $name=$check.name
  $program=Join-Path $Bin "$name.exe"
  $arguments=$check.arguments
  $start=Get-Date
  $log=Join-Path $dest "$name.log"
  & $program @arguments *> $log
  $code=$LASTEXITCODE
  $ledger+=[ordered]@{program=$name;binarySHA256=(Get-FileHash -LiteralPath $program).Hash;code=$code;
      seconds=[Math]::Round(((Get-Date)-$start).TotalSeconds,2);message=(Get-Content -LiteralPath $log -Tail 4) -join ' '}
  Write-Output "$name exit $code"
  [ordered]@{exportSHA256=$h;checks=$ledger} |ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $dest 'status.json') -Encoding utf8NoBOM
}
if(($ledger|Where-Object code -ne 0) -or ($h -ne (Get-FileHash -LiteralPath $inputProof).Hash)){throw 'Check the replay ledger'}
