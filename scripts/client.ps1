# Compile the Windows 10+ client from the repository root. No Cargo packages.
param([switch]$GNU)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
 $flags=@('--edition=2024','-C','opt-level=3','-C','strip=symbols','--remap-path-prefix',"$root=/rpja")
 if ($GNU){ $flags+=@('-C','link-self-contained=yes') }
 $test=Join-Path ([IO.Path]::GetTempPath()) ("rpja-tests-"+[guid]::NewGuid()+".exe")
 try{
   rustc @flags --test cli/main.rs -o $test
   if($LASTEXITCODE){throw 'Test compilation failed'}
   & $test
   if($LASTEXITCODE){throw 'Client tests failed'}
 } finally {
   if(Test-Path -LiteralPath $test){Remove-Item -LiteralPath $test}
 }
 rustc @flags cli/main.rs -o rpja.exe
 if($LASTEXITCODE){throw 'Client compilation failed'}
 Get-FileHash rpja.exe
} finally { Pop-Location }
