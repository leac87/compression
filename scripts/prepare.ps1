# Optional clean build of the pinned PJA-derived engines. Run on a copy.
$ErrorActionPreference='Stop'
$dest=Join-Path (Split-Path -Parent $PSScriptRoot) 'tools'
[void][IO.Directory]::CreateDirectory($dest)
$file="$dest/7z.7z"
if(!(Test-Path -LiteralPath $file)){Invoke-WebRequest -Uri 'https://github.com/ip7z/7zip/releases/download/26.06/7z2606-extra.7z' -OutFile $file -TimeoutSec 240}
if ((Get-FileHash $file).Hash -ne '396c180f12d2247c24b0b1fcd482c6fc2a2700f61211ffede1061dd971f5e104'){throw 'Unpacker hash'}
[void][IO.Directory]::CreateDirectory("$dest/unpack")
tar.exe -xf $file -C "$dest/unpack" x64/7za.exe
if ($LASTEXITCODE){throw 'Unpacker extraction'}
& "$PSScriptRoot/pja.ps1"
& "$PSScriptRoot/build.ps1" -Modes 0,1,2,3,4,5,6,8,9,25,28,29,30,31,32,34,35,36,37,38,39,40,33
