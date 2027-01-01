param(
    [string]$PackageRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$StartMenuDir = (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\PB64Basic"),
    [string]$DesktopDir = [Environment]::GetFolderPath("Desktop")
)

$ErrorActionPreference = "Stop"
$PackageRoot = [IO.Path]::GetFullPath($PackageRoot)
$IdeDir = Join-Path $PackageRoot "pb64basic_ide"
$Exe = Join-Path $IdeDir "PB64BasicIDE.exe"
$Readme = Join-Path $IdeDir "README.md"
$UsefulLinks = Join-Path $IdeDir "USEFUL-LINKS.md"
$Compatibility = Join-Path $IdeDir "JKIDE-COMPATIBILITY.md"

# A source checkout keeps the frozen binary under dist; a release package keeps
# it directly in pb64basic_ide. Supporting both makes the same helper testable before
# packaging without changing the installed layout.
if (-not (Test-Path -LiteralPath $Exe -PathType Leaf)) {
    $BuiltExe = Join-Path $PackageRoot "dist\PB64BasicIDE.exe"
    if (Test-Path -LiteralPath $BuiltExe -PathType Leaf) {
        Copy-Item -LiteralPath $BuiltExe -Destination $Exe -Force
    }
}
if (-not (Test-Path -LiteralPath $Exe -PathType Leaf)) {
    throw "PB64BasicIDE.exe is missing: $Exe"
}
if (-not (Test-Path -LiteralPath $Readme -PathType Leaf)) {
    throw "PB64Basic IDE README.md is missing: $Readme"
}
if (-not (Test-Path -LiteralPath $UsefulLinks -PathType Leaf)) {
    throw "PB64Basic IDE USEFUL-LINKS.md is missing: $UsefulLinks"
}
if (-not (Test-Path -LiteralPath $Compatibility -PathType Leaf)) {
    throw "PB64Basic IDE compatibility matrix is missing: $Compatibility"
}

# The frozen executable performs a real Tk startup and closes itself. This also
# verifies Tcl/Tk and optional drag and drop without touching the user's session.
$smokeData = Join-Path $env:TEMP ("pb64basic_ide-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $smokeData -Force | Out-Null
$previousDataDir = $env:PB64BasicIDE_DATA_DIR
try {
    $env:PB64BasicIDE_DATA_DIR = $smokeData
    # Windows PowerShell 5.1 does not reliably wait for a GUI-subsystem EXE
    # invoked with '&'; $LASTEXITCODE can remain unset even when the program
    # starts correctly. Start-Process -Wait makes setup.bat deterministic on
    # both Windows PowerShell 5.1 and PowerShell 7.
    $smokeProcess = Start-Process -FilePath $Exe -ArgumentList @('--smoke-test') -WindowStyle Hidden -Wait -PassThru
    $smokeRC = $smokeProcess.ExitCode
} finally {
    $env:PB64BasicIDE_DATA_DIR = $previousDataDir
    Remove-Item -LiteralPath $smokeData -Recurse -Force -ErrorAction SilentlyContinue
}
if ($smokeRC -ne 0) {
    throw "PB64BasicIDE failed its installed GUI smoke test (exit $smokeRC)."
}

$shell = New-Object -ComObject WScript.Shell
$links = @(
    @{ Dir = $StartMenuDir; Name = "PB64Basic IDE.lnk" },
    @{ Dir = $DesktopDir; Name = "PB64Basic IDE.lnk" },
    @{ Dir = $StartMenuDir; Name = "PB64Basic IDE Guide.lnk"; Readme = $true }
)
foreach ($item in $links) {
    New-Item -ItemType Directory -Path $item.Dir -Force | Out-Null
    $path = Join-Path $item.Dir $item.Name
    $link = $shell.CreateShortcut($path)
    if ($item.Readme) {
        $link.TargetPath = $Readme
        $link.WorkingDirectory = $IdeDir
        $link.Description = "PB64Basic IDE guide, feature matrix and useful links"
    } else {
        $link.TargetPath = $Exe
        $link.WorkingDirectory = $PackageRoot
        $link.IconLocation = "$Exe,0"
        $link.Description = "PB64Basic IDE for Windows and Android targets"
    }
    $link.Save()
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Shortcut was not created: $path"
    }
    Write-Host "[OK] $path"
}
Write-Host "[OK] PB64Basic IDE installed from $PackageRoot"
