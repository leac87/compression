# Use rustc and Cargo (tested with 1.100.1). Run from a Windows x64 toolchain shell.
param([switch]$GNU)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
Push-Location (Join-Path $root 'projector')
$oldFlags=$env:RUSTFLAGS
$oldRoot=$env:WORKSPACE_ROOT
try{
  $env:WORKSPACE_ROOT=(Resolve-Path third_party/lepton).Path
  if($GNU){$env:RUSTFLAGS='-C link-self-contained=yes'}
  $src=(Get-Location).Path
  $homeDir=if($env:CARGO_HOME){$env:CARGO_HOME}else{Join-Path $HOME '.cargo'}
  cargo rustc --locked --release --bin album-test -- -C strip=symbols --remap-path-prefix "$src=/projector" --remap-path-prefix "$homeDir=/crates"
  if($LASTEXITCODE){throw 'Projection build failed'}
  [void][IO.Directory]::CreateDirectory("$root/tools")
  Copy-Item -LiteralPath target/release/album-test.exe -Destination "$root/tools/projector.exe"
  Get-FileHash "$root/tools/projector.exe"
} finally {
  $env:RUSTFLAGS=$oldFlags
  $env:WORKSPACE_ROOT=$oldRoot
  Pop-Location
}
