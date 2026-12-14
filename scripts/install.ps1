# Install only the checked executables from the local distribution into a fresh tree.
[CmdletBinding()]
param([switch]$Experiments)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$kind=if($Experiments){'experiments'}else{'client'}
$name="rpja-0.9.1-$kind-win64"
$file=Join-Path $root "downloads/$name.zip"
$line=Get-Content -LiteralPath "$root/downloads/SHA256SUMS" | Where-Object { $_.EndsWith("  $name.zip") }
if(!$line -or (Get-FileHash -LiteralPath $file).Hash -ne $line.Split(' ')[0]){throw 'ZIP checksum did not match'}
$dir=Join-Path ([IO.Path]::GetTempPath()) ("rpja-install-"+[guid]::NewGuid())
[void][IO.Directory]::CreateDirectory($dir)
try{
    Expand-Archive -LiteralPath $file -DestinationPath $dir
    $bundle=Join-Path $dir $name
    $items=@()
    foreach($r in Get-Content -LiteralPath (Join-Path $bundle 'SHA256SUMS')){
        if($r -notmatch '^([a-f0-9]{64})  (rpja\.exe|tools/(?:projector|pja|model\d+)\.exe)$'){continue}
        $hash=$Matches[1]
        $src=Join-Path $bundle $Matches[2]
        $dst=Join-Path $root $Matches[2]
        if((Get-FileHash -LiteralPath $src).Hash -ne $hash){throw 'Executable checksum did not match'}
        if(Test-Path -LiteralPath $dst){
            if((Get-FileHash -LiteralPath $dst).Hash -ne $hash){throw "Existing file differs. Use a clean checkout. $dst"}
        }else{$items+=@(@{src=$src;dst=$dst})}
    }
    [void][IO.Directory]::CreateDirectory("$root/tools")
    foreach($i in $items){[IO.File]::Copy($i.src,$i.dst,$false)}
    Write-Output "Verified $kind package. Installed $($items.Count) executables."
}finally{
    $resolved=[IO.Path]::GetFullPath($dir)
    if(([IO.Path]::GetDirectoryName($resolved) -eq [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetTempPath())) -and
       ([IO.Path]::GetFileName($resolved) -match '^rpja-install-[a-f0-9-]{36}$')){
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
