param(
    [string]$Python = "python"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Spec = Join-Path $PSScriptRoot "PB64BasicIDE.spec"
$Exe = Join-Path $Root "dist\PB64BasicIDE.exe"

# The sandbox Python can have a broken Tk installation. Prefer the known
# standalone build environment when the caller did not select a Python.
if ($Python -eq "python") {
    $Workspace = Split-Path -Parent (Split-Path -Parent $Root)
    $BundledPython = Join-Path $Workspace "pb64basic_ide_build_env\Scripts\python.exe"
    if (Test-Path -LiteralPath $BundledPython) {
        $Python = $BundledPython
    }
}

& $Python -c "import PyInstaller, tkinterdnd2, tkinter; root = tkinter.Tk(); root.withdraw(); root.destroy(); print('PyInstaller', PyInstaller.__version__); print('Tk', tkinter.TkVersion)"
if ($LASTEXITCODE -ne 0) {
    throw "Select a Python with working PyInstaller, tkinterdnd2, and Tk support."
}

Push-Location $Root
try {
    & $Python -m PyInstaller --noconfirm --clean $Spec
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $Exe)) {
        throw "PB64BasicIDE executable build failed."
    }
    $SmokeProcess = Start-Process -FilePath $Exe -ArgumentList @('--smoke-test') -WindowStyle Hidden -Wait -PassThru
    if ($SmokeProcess.ExitCode -ne 0) {
        throw "The frozen PB64BasicIDE executable did not pass its GUI smoke test (exit $($SmokeProcess.ExitCode))."
    }
    Get-Item -LiteralPath $Exe | Select-Object FullName, Length, LastWriteTime
    Get-FileHash -LiteralPath $Exe -Algorithm SHA256
} finally {
    Pop-Location
}
