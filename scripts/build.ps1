param([int[]]$Modes=@(0,1,2,3))
$ErrorActionPreference='Stop'
$dest=Join-Path (Split-Path -Parent $PSScriptRoot) 'tools'
$up="$dest/pja/pas"
$cwd="$dest/condition"
[void][IO.Directory]::CreateDirectory("$cwd/build")
Get-ChildItem -LiteralPath $up -File | Where-Object Extension -in '.pas','.inc' | Copy-Item -Destination $cwd
node "$PSScriptRoot/upstream.mjs"
if($LASTEXITCODE){throw 'Could not patch original'}
node "$PSScriptRoot/adapt.mjs"
if($LASTEXITCODE){throw 'Could not patch experiment'}
node "$PSScriptRoot/basis.mjs"
if($LASTEXITCODE){throw "Basis"}
Copy-Item "$PSScriptRoot/../src/signal.h","$PSScriptRoot/../src/rectangle.h","$PSScriptRoot/../src/basis.h","$PSScriptRoot/../src/spatial.h" -Destination $cwd
Push-Location $cwd
try {
    Get-ChildItem -LiteralPath "$up/build" -File -Filter *.o |Where-Object Name -ne 'pjav7c.o' | Copy-Item -Destination build
    $fpc="$dest/fpc"
    foreach($mode in $Modes){
      $variant=if($mode -eq 33){1}else{$mode}
      node "$PSScriptRoot/match.mjs" $variant
      if($LASTEXITCODE){throw "mode selection failed"}
      if($mode -eq 33){
        if($mode -ne $Modes[-1]){throw 'The optional counter must be built last'}
        node "$PSScriptRoot/probe.mjs"
        if($LASTEXITCODE){throw 'counter instrumentation failed'}
      }
      $define=if($mode -in 8,30,31,32,34,35){2}else{$variant}
      & "$dest/w64devkit/bin/gcc.exe" -O3 "-DREL_MODE=$define" -fwrapv -ffp-contract=off -fno-stack-protector -fno-tree-loop-distribute-patterns -c pjav7c.c -o build/pjav7c.o
      if($LASTEXITCODE){throw "C compilation failed"}
      & "$fpc/bin/x86_64-win64/ppcx64.exe" -n -B "-Fu$fpc/units/x86_64-win64/*" -O3 -dPJA_FAST -Fobuild -FUbuild -viwe pjacli.pas "-o$dest/model$mode.exe"
      if($LASTEXITCODE){throw "Link failed"}
      Get-FileHash "$dest/model$mode.exe"
    }
} finally {Pop-Location}
