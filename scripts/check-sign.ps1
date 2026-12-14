param([string]$CompilerRoot=$env:REL_TOOLCHAINS)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
if(-not $CompilerRoot){$CompilerRoot=Join-Path $root 'tools'}
$gcc=Join-Path $CompilerRoot 'w64devkit/bin/gcc.exe'
$dest=Join-Path $root 'scratch'
[void][IO.Directory]::CreateDirectory($dest)
$beforeTemp=$env:TEMP
$beforeTmp=$env:TMP
try {
    $env:TEMP=$dest
    $env:TMP=$dest
    $exe=Join-Path $dest 'check-sign.exe'
    & $gcc '-O1' '-DPJA_V7_PLAIN' '-DREL_MODE=9' '-fsanitize=undefined' '-fsanitize-undefined-trap-on-error' "-I$root/tools/condition" "$PSScriptRoot/check-sign.c" '-o' $exe
    if($LASTEXITCODE){throw 'Arithmetic test compilation failed'}
    & $exe
    if($LASTEXITCODE){throw 'Arithmetic or range test failed'}
} finally {
    $env:TEMP=$beforeTemp
    $env:TMP=$beforeTmp
}
