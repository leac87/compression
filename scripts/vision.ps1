$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$dest = Join-Path (Split-Path -Parent $PSScriptRoot) 'tools'
[void][IO.Directory]::CreateDirectory("$dest/py")
function Install-VisionArchive([string]$Url,[string]$Hash,[string]$Name) {
    $file = Join-Path $dest $Name
    if (!(Test-Path -LiteralPath $file)){Invoke-WebRequest -Uri $Url -OutFile $file -TimeoutSec 300}
    if ((Get-FileHash -LiteralPath $file).Hash -ne $Hash) {throw "$Name hash mismatch"}
    tar.exe -xf $file -C "$dest/py"
    if($LASTEXITCODE){throw "Failed to extract $Name"}
}
Install-VisionArchive 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip' '4acbed6dd1c744b0376e3b1cf57ce906f9dc9e95e68824584c8099a63025a3c3' 'python.zip'
Install-VisionArchive 'https://files.pythonhosted.org/packages/36/fa/8c9210162ca1b88529ab76b41ba02d433fd54fecaf6feb70ef9f124683f1/numpy-2.2.6-cp312-cp312-win_amd64.whl' 'c1f9540be57940698ed329904db803cf7a402f3fc200bfe599334c9bd84a40b2' 'np.whl'
Install-VisionArchive 'https://files.pythonhosted.org/packages/f2/35/0858e9e71b36948eafbc5e835874b63e515179dc3b742cbe3d76bc683439/opencv_python_headless-4.12.0.88-cp37-abi3-win_amd64.whl' '86b413bdd6c6bf497832e346cd5371995de148e579b9774f8eba686dee3f5528' 'cv.whl'
& "$dest/py/python.exe" -c "import cv2, numpy; print(cv2.__version__,numpy.__version__)"
if($LASTEXITCODE){throw 'Python environment incomplete'}
