# Build locally from the upstream 0.9.16 sources. Run after restore-tools.ps1 -Compiler.
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$dest=Join-Path (Split-Path -Parent $PSScriptRoot) 'tools'
function Get-CheckedSource([string]$Name,[string]$URL,[string]$Sha){
   $file=Join-Path $dest $Name
   if (!(Test-Path -LiteralPath $file)){Invoke-WebRequest -Uri $URL -OutFile $file -TimeoutSec 450}
   if ((Get-FileHash -LiteralPath $file).Hash -ne $Sha) {throw "Hash mismatch in $Name"}
}
Get-CheckedSource 'pja-src.zip' 'https://codeload.github.com/YadeWira/PJA/zip/f73091dd138ad446ab3b0b1d9b14e93975505d6e' 'E8067C89E73AA040397BA0DE3B9D04F40B76512CFCCCD67C42E0314EB71A9826'
Get-CheckedSource 'fpc.tar' 'https://downloads.freepascal.org/fpc/dist/3.2.2/x86_64-win64/fpc-3.2.2.x86_64-win64.tar' '10D776CF6E86DCCAB482B81285DA58A9CC8E0AA9C0558B78D3BF08D3981B4924'
Get-CheckedSource 'w64.7z.exe' 'https://github.com/skeeto/w64devkit/releases/download/v2.12.0/w64devkit-x64-2.12.0.7z.exe' '1d4842404cc394b15e49978707e8995c8ba29da366bcd2c34561381ddd556d5e'
if (!(Test-Path "$dest/w64devkit/bin/gcc.exe")) {
    & "$dest/unpack/x64/7za.exe" x "$dest/w64.7z.exe" "-o$dest" -aos
    if($LASTEXITCODE -gt 1){throw "GCC extraction error"}
}
$fpc="$dest/fpc"
[void][IO.Directory]::CreateDirectory($fpc)
[void][IO.Directory]::CreateDirectory("$dest/pja")
tar.exe -xf "$dest/pja-src.zip" -C "$dest/pja" --strip-components 1
if($LASTEXITCODE){throw 'PJA sources failed'}
tar.exe -xf "$dest/fpc.tar" -C $fpc --strip-components 1 'fpc-3.2.2.x86_64-win64/binary.x86_64-win64.tar'
if($LASTEXITCODE){throw 'FPC extraction failed'}
tar.exe -xf "$fpc/binary.x86_64-win64.tar" -C $fpc
if($LASTEXITCODE){throw 'FPC binary extraction failed'}
foreach($pkg in 'x86_64-win64-base.x86_64-linux','units-rtl-objpas.x86_64-win64','units-rtl-extra.x86_64-win64','units-rtl-generics.x86_64-win64','units-rtl-unicode.x86_64-win64','units-fcl-base.x86_64-win64','units-winunits-base.x86_64-win64','units-hash.x86_64-win64','units-paszlib.x86_64-win64'){
    if(Test-Path "$fpc/$pkg.tar.gz"){
        tar.exe -xf "$fpc/$pkg.tar.gz" -C $fpc
        if($LASTEXITCODE){throw 'FPC package extraction failed'}
    }
}
Push-Location "$dest/pja/pas"
try{
    [void][IO.Directory]::CreateDirectory("$dest/pja/pas/build")
    foreach($c in 'pjav7c','pjasysc','b3chunks','pjaj2kt1','pjaj2kmc','pjaj2kpm','pjaj2kht','pjaj2khm'){
        & "$dest/w64devkit/bin/gcc.exe" -O3 -fwrapv -ffp-contract=off -fno-stack-protector -fno-tree-loop-distribute-patterns -c "$c.c" -o "build/$c.o"
        if($LASTEXITCODE){throw "GCC compilation failed for $c"}
    }
    & "$fpc/bin/x86_64-win64/ppcx64.exe" -n -B "-Fu$fpc/units/x86_64-win64/*" -O3 -dPJA_FAST -Fobuild -FUbuild -viwe pjacli.pas "-o$dest/pja.exe"
    if($LASTEXITCODE){throw 'FPC compilation failed'}
    Get-FileHash "$dest/pja.exe"
}finally{Pop-Location}
