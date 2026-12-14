# PB64Basic - One-click dependency setup and build
#
# What this script does, in order:
#   STEP 0. Finds winget (the Windows package-installer helper).
#   STEP 1. Installs Visual C++ Build Tools (MSVC) if missing.
#           MSVC provides link.exe, the C++ headers and the Windows libraries
#           that both clang and Rust need in order to link an EXE.
#   STEP 2. Installs the Rust toolchain if missing (source builds only).
#   STEP 3. Installs LLVM / Clang if missing.
#   STEP 4. Installs the Windows SDK if missing.
#   STEP 5. Detects a licensed PowerBASIC WinAPI include folder (optional).
#   STEP 6. Builds the runtime objects and PB64Basic.exe, unless the release
#           ZIP already contains PB64Basic.exe and both runtime objects.
#   STEP 7. Optionally installs the Android build toolchain.
#
# Run from setup.bat (double-click), or:
#   powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -IncludeDir "C:\PBWin10\WINAPI"
#   powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -IncludeDir "C:\PBWin10"
#   powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -Android
#   powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -Rebuild
#   powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -NonInteractive
#
# -NonInteractive uses the first detected PowerBASIC include folder without
# asking.  By default, when more than one PowerBASIC installation is found,
# setup prints a numbered list and lets the user choose.
#
# -Rebuild forces a source rebuild even when the release ZIP already contains
# PB64Basic.exe and pb_runtime_x64.obj / pb_runtime_x86.obj.

param(
    [string]$IncludeDir = "",
    [switch]$Android,
    [string]$AndroidRoot = "",
    [switch]$Rebuild,
    [switch]$NonInteractive
)

$ErrorActionPreference = 'Continue'
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

$setupFailed = $false

function Write-Step($msg)  { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)    { Write-Host "   [OK] $msg" -ForegroundColor Green }
function Write-Warn($msg)  { Write-Host "   [!] $msg" -ForegroundColor Yellow }
function Write-Fail($msg)  { Write-Host "   [X] $msg" -ForegroundColor Red }
function Write-Hint($msg)  { Write-Host "   $msg" -ForegroundColor Gray }

# Locate a PowerBASIC WinAPI directory. PB64Basic never copies or
# redistributes these headers; this only tells the user what is available.
#
# PowerBASIC has several product lines and install layouts:
#   PB/DLL 6.x, PB/Win 7.x-10.x, PB/CC, and portable copies on any local drive.
# Newer installers commonly use "Program Files (x86)\PBWin10"; older installers
# often used C:\PBDLL61 / C:\PBWin70 / C:\PBWin90. The registry records the
# active compiler path under HKCU\Software\PowerBASIC\PB/Win\<version>\Compiler.
# Probe one candidate root for Win32Api.inc.  PB/Win keeps the headers in
# <root>\WINAPI, but portable copies and older products are not consistent, so
# the usual layouts are tried.  Returns the directory holding the file.
function Test-PBIncludeRoot {
    param([string]$Root)
    if (-not $Root) { return $null }
    foreach ($sub in @('', 'WINAPI', 'WinApi', 'WINAPI\INC', 'WinApi\INC', 'INC')) {
        $dir = if ($sub) { $Root.TrimEnd('\') + '\' + $sub } else { $Root }
        $file = [System.IO.Path]::Combine($dir, 'Win32Api.inc')
        if (Test-Path -LiteralPath $file -PathType Leaf) { return $dir }
    }
    return $null
}

# PB/Win records its include search list in PBWin.ini [Paths] Include0..Include7.
# That is the authoritative answer for an installation whose headers are not in
# <root>\WINAPI (moved or portable copy), so it is consulted before any folder
# guessing.  PB/CC writes PBCC.ini instead and does not ship the same header
# set as PB/Win, so it is never mixed in as a substitute.
function Get-PBWinIniIncludeDirs {
    param([string]$InstallRoot)
    if (-not $InstallRoot) { return @() }
    $ini = Join-Path $InstallRoot 'bin\PBWin.ini'
    if (-not (Test-Path -LiteralPath $ini -PathType Leaf)) { return @() }
    $dirs = @()
    foreach ($line in (Get-Content -LiteralPath $ini -ErrorAction SilentlyContinue)) {
        if ($line -match '^\s*Include[0-7]\s*=\s*(.*?)\s*$') {
            $value = $Matches[1].Trim().Trim('"').Trim()
            if ($value) { $dirs += $value }
        }
    }
    return $dirs
}

function Get-UniquePBIncludeCandidate {
    param($Candidates)
    $seen = @{}
    foreach ($c in $Candidates) {
        if (-not $c.Dir) { continue }
        try { $full = [System.IO.Path]::GetFullPath($c.Dir) } catch { continue }
        if ($seen.ContainsKey($full)) { continue }
        $seen[$full] = $true
        [PSCustomObject]@{ Dir = $full; Explicit = $c.Explicit; Source = $c.Source }
    }
}

# Product / version labels used by the include picker.
function Get-PBProductRank {
    param([string]$Product)
    switch ($Product) {
        'PBWin' { return 0 }
        'PBDLL' { return 1 }
        'PBCC'  { return 2 }
        default { return 3 }
    }
}

function Get-PBProductLabel {
    param($Candidate)
    $ver = Get-PBVersionNumber $Candidate.Dir
    $name = switch ($Candidate.Product) {
        'PBWin' { 'PB/Win' }
        'PBDLL' { 'PB/DLL' }
        'PBCC'  { 'PB/CC' }
        default { 'PowerBASIC' }
    }
    if ($ver) { return "$name $ver" }
    return $name
}

function Get-PBVersionNumber {
    param([string]$Dir)
    foreach ($seg in ($Dir -split '[\\/]')) {
        if ($seg -match '^PB(?:Win|DLL|CC)(\d+)$') { return [int]$Matches[1] }
    }
    return 0
}

# Several installations can be present (PB/Win 10, PB/DLL 6, PB/CC 5/6, portable
# copies on other drives).  The user picks; the ranking below only decides the
# menu order and the default.  PB/CC is last because its header set differs and
# a new PowerBASIC user has no PB/CC at all.
function Select-PowerBasicInclude {
    param($Candidates, [switch]$NonInteractive)

    $list = @($Candidates | Where-Object { $_ -and $_.Dir })
    if ($list.Count -eq 0) { return $null }

    $ranked = @($list | Sort-Object `
        @{ Expression = { Get-PBProductRank $_.Product } }, `
        @{ Expression = { -(Get-PBVersionNumber $_.Dir) } }, `
        @{ Expression = { $_.Dir } })
    if ($ranked.Count -eq 1) { return $ranked[0] }

    $auto = $NonInteractive -or [Console]::IsInputRedirected
    Write-Host ''
    Write-Host '   Several PowerBASIC include folders were found:' -ForegroundColor Cyan
    for ($i = 0; $i -lt $ranked.Count; $i++) {
        $note = if ($ranked[$i].Product -eq 'PBCC') { '  (console headers differ from PB/Win)' } else { '' }
        Write-Host ("   [{0}] {1}  - {2}{3}" -f ($i + 1), $ranked[$i].Dir, (Get-PBProductLabel $ranked[$i]), $note)
    }
    if ($auto) {
        Write-Hint ("No interactive console: using [1] {0}" -f $ranked[0].Dir)
        return $ranked[0]
    }
    while ($true) {
        $answer = ''
        try { $answer = Read-Host ("   Select the folder to use [1-{0}, Enter = 1]" -f $ranked.Count) }
        catch { Write-Hint 'No console input available; using [1].'; return $ranked[0] }
        if (-not $answer) { return $ranked[0] }
        if ($answer -match '^\s*(\d+)\s*$') {
            $n = [int]$Matches[1]
            if ($n -ge 1 -and $n -le $ranked.Count) { return $ranked[$n - 1] }
        }
        Write-Warn ("Enter a number between 1 and {0}." -f $ranked.Count)
    }
}

function Find-PowerBasicIncludes {
    param([string]$Explicit)

    $found = @()

    # An explicit -IncludeDir is the user's own answer and always wins.
    if ($Explicit) {
        $hit = Test-PBIncludeRoot $Explicit
        if ($hit) {
            return @([PSCustomObject]@{
                Dir      = $hit
                Explicit = $true
                Source   = '-IncludeDir'
                Product  = 'PBWin'
            })
        }
    }

    # PB/Win (and PB/DLL) headers are the ones PB64Basic targets.  PB/CC is
    # collected separately and only offered when no PB/Win installation exists:
    # its header set differs, and a new PowerBASIC user has no PB/CC at all.
    $winCands = @()
    $ccCands = @()

    # Registry-recorded compiler paths.  The product is taken from the
    # registered executable first: HKCU\Software\PowerBASIC holds both a
    # PB/Win and a PB/CC subkey, and enumerating them alphabetically puts
    # "PB/CC" first.  That used to make the installer report PBCC50\WINAPI on
    # a machine whose only PB/Win install was C:\PBWin10.
    foreach ($regRoot in @(
        'HKCU:\SOFTWARE\PowerBASIC',
        'HKLM:\SOFTWARE\PowerBASIC',
        'HKLM:\SOFTWARE\WOW6432Node\PowerBASIC'
    )) {
        if (-not (Test-Path -LiteralPath $regRoot)) { continue }
        $keys = Get-ChildItem -LiteralPath $regRoot -Recurse -ErrorAction SilentlyContinue
        foreach ($key in $keys) {
            $props = Get-ItemProperty -LiteralPath $key.PSPath -ErrorAction SilentlyContinue
            if (-not $props -or -not $props.Compiler) { continue }
            $compiler = ([string]$props.Compiler).Trim('"')
            if (-not (Test-Path -LiteralPath $compiler)) { continue }
            $exeName = Split-Path -Leaf $compiler
            $isCc = if ($exeName -match '^PBCC') { $true }
                    elseif ($exeName -match '^(PBWin|PBDLL)') { $false }
                    else { $key.Name -match 'PB[/\\]CC' }
            $product = if ($isCc) { 'PBCC' } else { 'PBWin' }
            $binDir = Split-Path -Parent $compiler
            $installRoot = Split-Path -Parent $binDir
            foreach ($dir in @($binDir, $installRoot)) {
                if (-not $dir) { continue }
                if ($dir -match '^[A-Za-z]:\\$') { continue }
                $cand = [PSCustomObject]@{ Dir = $dir; Explicit = $false; Source = 'registry'; Product = $product }
                if ($isCc) { $ccCands += $cand } else { $winCands += $cand }
            }
        }
    }

    # Local fixed drives and their Program Files trees.
    $driveRoots = @()
    foreach ($drive in Get-PSDrive -PSProvider FileSystem) {
        if ($drive.Root -notmatch '^[A-Za-z]:\\$') { continue }
        if ($drive.DisplayRoot) { continue }
        if (-not (Test-Path -LiteralPath $drive.Root)) { continue }
        $driveRoots += $drive.Root.TrimEnd('\')
    }

    $programRoots = @()
    foreach ($root in $driveRoots) {
        foreach ($pf in @("$root\Program Files", "$root\Program Files (x86)")) {
            if (Test-Path -LiteralPath $pf) { $programRoots += $pf }
        }
    }

    # Known name patterns. The file check below is the real gate, so a version
    # that is not listed here is still found by the directory scan.  PB/Win
    # names are tried before PB/CC ones, and the two lists are probed in
    # separate passes.
    $versionNames = @(
        'PBWin10', 'PBWin9', 'PBWin8', 'PBWin7', 'PBWin6',
        'PBDLL61', 'PBDLL60', 'PBWin90', 'PBWin80', 'PBWin70'
    )
    $ccNames = @('PBCC60', 'PBCC50')

    foreach ($pf in $programRoots) {
        foreach ($name in $versionNames) {
            $winCands += [PSCustomObject]@{ Dir = "$pf\$name"; Explicit = $false; Source = 'Program Files'; Product = 'PBWin' }
            $winCands += [PSCustomObject]@{ Dir = "$pf\PowerBASIC\$name"; Explicit = $false; Source = 'Program Files'; Product = 'PBWin' }
        }
        foreach ($name in $ccNames) {
            $ccCands += [PSCustomObject]@{ Dir = "$pf\$name"; Explicit = $false; Source = 'Program Files'; Product = 'PBCC' }
            $ccCands += [PSCustomObject]@{ Dir = "$pf\PowerBASIC\$name"; Explicit = $false; Source = 'Program Files'; Product = 'PBCC' }
        }
        $level1 = Get-ChildItem -LiteralPath $pf -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^(PBWin|PBDLL|PBCC|PowerBASIC|Programming Languages)' }
        foreach ($d1 in $level1) {
            $cand = [PSCustomObject]@{
                Dir = $d1.FullName; Explicit = $false; Source = 'Program Files'
                Product = $(if ($d1.Name -match '^PBCC') { 'PBCC' } else { 'PBWin' })
            }
            if ($cand.Product -eq 'PBCC') { $ccCands += $cand } else { $winCands += $cand }
            $level2 = Get-ChildItem -LiteralPath $d1.FullName -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match '^(PBWin|PBDLL|PBCC|PowerBASIC)' }
            foreach ($d2 in $level2) {
                $cand2 = [PSCustomObject]@{
                    Dir = $d2.FullName; Explicit = $false; Source = 'Program Files'
                    Product = $(if ($d2.Name -match '^PBCC') { 'PBCC' } else { 'PBWin' })
                }
                if ($cand2.Product -eq 'PBCC') { $ccCands += $cand2 } else { $winCands += $cand2 }
            }
        }
    }

    foreach ($root in $driveRoots) {
        foreach ($name in $versionNames) {
            $winCands += [PSCustomObject]@{ Dir = "$root\$name"; Explicit = $false; Source = 'drive scan'; Product = 'PBWin' }
        }
        foreach ($name in $ccNames) {
            $ccCands += [PSCustomObject]@{ Dir = "$root\$name"; Explicit = $false; Source = 'drive scan'; Product = 'PBCC' }
        }
        $level1 = Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^(PBWin|PBDLL|PBCC|PowerBASIC)' }
        foreach ($d1 in $level1) {
            $cand = [PSCustomObject]@{
                Dir = $d1.FullName; Explicit = $false; Source = 'drive scan'
                Product = $(if ($d1.Name -match '^PBCC') { 'PBCC' } else { 'PBWin' })
            }
            if ($cand.Product -eq 'PBCC') { $ccCands += $cand } else { $winCands += $cand }
        }
    }

    # Pass 1: PB/Win and PB/DLL.  For each install root PBWin.ini is the
    # authoritative include list; the conventional \WINAPI folder is the
    # fallback for older installations that never wrote the ini.
    foreach ($candidate in (Get-UniquePBIncludeCandidate $winCands)) {
        if (-not (Test-Path -LiteralPath $candidate.Dir -PathType Container)) { continue }
        $hit = $null
        $source = $candidate.Source
        foreach ($iniDir in (Get-PBWinIniIncludeDirs $candidate.Dir)) {
            $hit = Test-PBIncludeRoot $iniDir
            if ($hit) { $source = "$($candidate.Source) (PBWin.ini)"; break }
        }
        if (-not $hit) { $hit = Test-PBIncludeRoot $candidate.Dir }
        if ($hit) {
            $found += [PSCustomObject]@{ Dir = $hit; Explicit = $false; Source = $source; Product = 'PBWin' }
        }
    }

    # Pass 2: PB/CC, offered only when no PB/Win installation exists.
    if ($found.Count -eq 0) {
        foreach ($candidate in (Get-UniquePBIncludeCandidate $ccCands)) {
            if (-not (Test-Path -LiteralPath $candidate.Dir -PathType Container)) { continue }
            $hit = Test-PBIncludeRoot $candidate.Dir
            if ($hit) {
                $found += [PSCustomObject]@{ Dir = $hit; Explicit = $false; Source = $candidate.Source; Product = 'PBCC' }
            }
        }
    }

    # One entry per directory (the same folder can be reached from the registry
    # and from a drive scan).
    $unique = @()
    $seen = @{}
    foreach ($c in $found) {
        $key = $c.Dir.ToLowerInvariant()
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        $unique += $c
    }
    return $unique
}

# Find winget even when the App Execution Alias is not on PATH.  This matters
# on machines where setup.bat is started from Explorer: the alias usually is
# on PATH there, but a non-interactive PowerShell or a stripped PATH is not.
function Find-Winget {
    $cmd = Get-Command winget -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $alias = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\winget.exe'
    if (Test-Path -LiteralPath $alias) { return $alias }

    $packageRoot = Join-Path $env:ProgramFiles 'WindowsApps'
    if (Test-Path -LiteralPath $packageRoot) {
        $dirs = Get-ChildItem -LiteralPath $packageRoot -Directory -Filter 'Microsoft.DesktopAppInstaller_*_x64__8wekyb3d8bbwe' -ErrorAction SilentlyContinue
        foreach ($d in $dirs) {
            $exe = Join-Path $d.FullName 'winget.exe'
            if (Test-Path -LiteralPath $exe) { return $exe }
        }
    }
    return $null
}

function Get-VsWherePath {
    $candidates = @()
    if (${env:ProgramFiles(x86)}) {
        $candidates += Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    }
    if ($env:ProgramFiles) {
        $candidates += Join-Path $env:ProgramFiles 'Microsoft Visual Studio\Installer\vswhere.exe'
    }
    foreach ($p in $candidates) {
        if (Test-Path -LiteralPath $p) { return $p }
    }
    return $null
}

function Test-MsvcToolset {
    param([string]$Path)
    if (-not $Path) { return $false }
    $vcvars = Join-Path $Path 'VC\Auxiliary\Build\vcvarsall.bat'
    if (-not (Test-Path -LiteralPath $vcvars)) { return $false }
    $toolsRoot = Join-Path $Path 'VC\Tools\MSVC'
    if (-not (Test-Path -LiteralPath $toolsRoot)) { return $false }
    $toolset = Get-ChildItem -LiteralPath $toolsRoot -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $toolset) { return $false }
    $link = Join-Path $toolset.FullName 'bin\Hostx64\x64\link.exe'
    $linkX86 = Join-Path $toolset.FullName 'bin\Hostx64\x86\link.exe'
    return ((Test-Path -LiteralPath $link) -and (Test-Path -LiteralPath $linkX86))
}

function Get-MsvcInstallPath {
    param([string]$VsWhere)

    $candidates = @()
    if ($VsWhere -and (Test-Path -LiteralPath $VsWhere)) {
        $out = & $VsWhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
        if ($out) {
            $first = @($out)[0]
            if ($first) { $candidates += ([string]$first).Trim() }
        }
    }

    # Fixed fallbacks for layouts where vswhere is missing or cannot see the
    # Build Tools installation (a standalone Build Tools install is common).
    $candidates += @(
        'C:\BuildTools',
        (Join-Path $env:ProgramFiles 'Microsoft Visual Studio\2022\BuildTools'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\2022\BuildTools'),
        (Join-Path $env:ProgramFiles 'Microsoft Visual Studio\2022\Community'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\2022\Community'),
        (Join-Path $env:ProgramFiles 'Microsoft Visual Studio\2022\Professional'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\2022\Professional')
    )

    foreach ($c in $candidates) {
        if (-not $c) { continue }
        if (Test-MsvcToolset -Path $c) { return $c }
    }
    return $null
}

function Get-FreeSpaceGB {
    param([string]$Drive = 'C:')
    try {
        $letter = $Drive.TrimEnd('\').TrimEnd(':')
        $d = Get-PSDrive -Name $letter -ErrorAction Stop
        if ($null -eq $d.Free) { return $null }
        return [math]::Round($d.Free / 1GB, 1)
    } catch {
        return $null
    }
}

function Write-ManualWingetHelp {
    Write-Warn 'winget is missing, so the automatic installer cannot run.'
    Write-Hint 'Do this:'
    Write-Hint '  1. Open Microsoft Store: https://apps.microsoft.com/detail/9nblggh4nns1'
    Write-Hint "  2. Search for 'App Installer' and click Install."
    Write-Hint '  3. Close this window, open a new one, and run setup.bat again.'
    Write-Hint 'If Microsoft Store is not available, update Windows first.'
    Write-Hint 'You can still install the tools manually:'
    Write-Hint '  Rust:        https://rustup.rs'
    Write-Hint '  LLVM:        https://releases.llvm.org'
    Write-Hint '  Windows SDK: https://developer.microsoft.com/windows/downloads/windows-sdk/'
}

function Write-ManualMsvcHelp {
    Write-Host ''
    Write-Warn 'Visual C++ Build Tools could not be installed automatically.'
    Write-Hint 'Do this manually, one step at a time:'
    Write-Hint '  1. Open this link in your browser:'
    Write-Hint '     https://aka.ms/vs/17/release/vs_buildtools.exe'
    Write-Hint '  2. Double-click the downloaded file.'
    Write-Hint '  3. If Windows asks for permission, click YES.'
    Write-Hint "  4. In the installer window, tick 'Desktop development with C++'."
    Write-Hint '     This is the only workload you need.'
    Write-Hint '  5. On the right side, confirm these two items are ticked:'
    Write-Hint '     - MSVC v143 - VS 2022 C++ x64/x86 build tools'
    Write-Hint '     - Windows 10 SDK or Windows 11 SDK'
    Write-Hint '  6. Click Install and wait. It can take 5-20 minutes.'
    Write-Hint '  7. If Windows asks to restart, restart the computer.'
    Write-Hint '  8. Double-click setup.bat again.'
    Write-Hint ''
    Write-Hint 'Do NOT install Visual Studio Code for this. VS Code is an editor,'
    Write-Hint 'not the C++ compiler. You need the Build Tools above.'
}

function Install-MsvcBuildTools {
    param([string]$WingetPath, [string]$VsWhere)

    $free = Get-FreeSpaceGB 'C:'
    if ($null -ne $free -and $free -lt 6.0) {
        Write-Fail "Only $free GB is free on C:. Visual C++ Build Tools needs about 6 GB free."
        Write-Hint 'Free some space (Disk Cleanup, or move large files), then run setup.bat again.'
        return $null
    }

    if (-not $WingetPath) {
        Write-ManualMsvcHelp
        return $null
    }

    Write-Hint 'Download size: about 2-4 GB. Time: 5-20 minutes.'
    Write-Hint 'If Windows asks for permission, click YES. Do not close this window.'
    Write-Hint 'The screen may look frozen while the installer works. Wait for it.'
    Write-Hint 'Running: winget install Microsoft.VisualStudio.2022.BuildTools'
    & $WingetPath install --id Microsoft.VisualStudio.2022.BuildTools -e --source winget `
        --accept-source-agreements --accept-package-agreements --silent --disable-interactivity `
        --override '--wait --quiet --norestart --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --includeRecommended'
    $rc = $LASTEXITCODE
    Write-Host "   winget exit code: $rc"

    $path = Get-MsvcInstallPath -VsWhere $VsWhere
    if ($path) { return $path }

    Write-Fail 'The installer finished, but MSVC was not detected.'
    Write-ManualMsvcHelp
    return $null
}

function Get-WindowsSdkInfo {
    # Prefer the registered install root: a standalone SDK or a Visual Studio
    # SDK component can live outside the two legacy hard-coded paths (Walt
    # Decker's machine reported "failed to find the win sdk files").  Read
    # both registry views because Windows Kits writes the key under WOW64 on
    # 64-bit Windows, and honour an inherited WindowsSdkDir.
    $roots = New-Object System.Collections.Generic.List[string]
    foreach ($regPath in @(
        'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Kits\Installed Roots'
    )) {
        try {
            $key = Get-ItemProperty -LiteralPath $regPath -ErrorAction Stop
            if ($key.KitsRoot10) { $roots.Add(([string]$key.KitsRoot10).TrimEnd('\')) }
        } catch { }
    }
    if ($env:WindowsSdkDir) { $roots.Add(([string]$env:WindowsSdkDir).TrimEnd('\')) }
    foreach ($root in @(
        'C:\Program Files (x86)\Windows Kits\10',
        'C:\Program Files\Windows Kits\10'
    )) { $roots.Add($root) }

    foreach ($root in ($roots | Select-Object -Unique)) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        $libRoot = Join-Path $root 'Lib'
        if (-not (Test-Path -LiteralPath $libRoot)) { continue }
        $versions = Get-ChildItem -LiteralPath $libRoot -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^10\.' } | Sort-Object Name -Descending
        foreach ($v in $versions) {
            $ucrt64 = Join-Path $v.FullName 'ucrt\x64'
            $um64 = Join-Path $v.FullName 'um\x64'
            $incRoot = Join-Path (Join-Path $root 'Include') $v.Name
            $stdio = Join-Path (Join-Path $incRoot 'ucrt') 'stdio.h'
            if ((Test-Path -LiteralPath $ucrt64) -and (Test-Path -LiteralPath $um64) -and (Test-Path -LiteralPath $stdio)) {
                return [PSCustomObject]@{
                    Root        = $root
                    Version     = $v.Name
                    LibRoot     = $v.FullName
                    IncludeRoot = $incRoot
                }
            }
        }
    }
    return $null
}

function Add-EnvironmentPaths {
    param([string]$Name, [string[]]$Items)
    $current = [Environment]::GetEnvironmentVariable($Name)
    $parts = @()
    if ($current) { $parts = @($current -split ';' | Where-Object { $_ -and $_.Trim() }) }
    $new = @()
    foreach ($item in @($Items + $parts)) {
        if (-not $item) { continue }
        $trim = ([string]$item).Trim()
        if ($trim -and ($new -notcontains $trim)) { $new += $trim }
    }
    [Environment]::SetEnvironmentVariable($Name, ($new -join ';'))
}

function Add-WindowsSdkEnvironment {
    param([ValidateSet('x64', 'x86')][string]$Arch = 'x64')

    $sdk = Get-WindowsSdkInfo
    if (-not $sdk) { return $false }

    $env:WindowsSdkDir = $sdk.Root.TrimEnd('\') + '\'
    $env:WindowsSDKVersion = $sdk.Version + '\'
    $env:UCRTVersion = $sdk.Version
    $env:UniversalCRTSdkDir = $sdk.Root.TrimEnd('\') + '\'

    $include = @(
        (Join-Path $sdk.IncludeRoot 'ucrt'),
        (Join-Path $sdk.IncludeRoot 'shared'),
        (Join-Path $sdk.IncludeRoot 'um'),
        (Join-Path $sdk.IncludeRoot 'winrt')
    ) | Where-Object { Test-Path -LiteralPath $_ }
    $lib = @(
        (Join-Path $sdk.LibRoot "ucrt\$Arch"),
        (Join-Path $sdk.LibRoot "um\$Arch")
    ) | Where-Object { Test-Path -LiteralPath $_ }

    Add-EnvironmentPaths 'INCLUDE' $include
    Add-EnvironmentPaths 'LIB' $lib

    $bin = Join-Path $sdk.Root "bin\$($sdk.Version)\$Arch"
    if (Test-Path -LiteralPath $bin) { Add-EnvironmentPaths 'PATH' @($bin) }
    return $true
}

function Import-MsvcEnvironment {
    param([string]$VsInstall, [ValidateSet('x64', 'x86')][string]$Arch = 'x64')

    $loaded = $false
    if ($VsInstall) {
        $vcvars = Join-Path $VsInstall 'VC\Auxiliary\Build\vcvarsall.bat'
        if (Test-Path -LiteralPath $vcvars) {
            $cmdExe = Join-Path $env:SystemRoot 'System32\cmd.exe'
            $text = & $cmdExe /c "call `"$vcvars`" $Arch >nul 2>&1 && set" 2>$null
            if ($LASTEXITCODE -eq 0) {
                foreach ($line in $text) {
                    if ($line -match '^([^=]+)=(.*)$') {
                        $name = $matches[1]
                        $value = $matches[2]
                        if ($name -match '^(PATH|INCLUDE|LIB|LIBPATH|VCINSTALLDIR|VCToolsInstallDir|VSINSTALLDIR|WindowsSdkDir|WindowsSDKVersion|UCRTVersion|UniversalCRTSdkDir|WindowsSdkBinPath)$') {
                            [Environment]::SetEnvironmentVariable($name, $value)
                        }
                    }
                }
                $loaded = $true
            }
        }
    }

    # vcvarsall sometimes does not see a standalone Windows SDK, so add the
    # SDK include/lib folders explicitly.  This is what makes <stdio.h> and
    # kernel32.lib visible to clang and to Rust's link.exe step.
    Add-WindowsSdkEnvironment -Arch $Arch | Out-Null
    return $loaded
}

function Test-CppToolchain {
    param([string]$ClangExe)
    if (-not $ClangExe -or -not (Test-Path -LiteralPath $ClangExe)) { return $false }

    $src = Join-Path $env:TEMP 'pb64_setup_smoke.c'
    $exe = Join-Path $env:TEMP 'pb64_setup_smoke.exe'
    @'
#include <stdio.h>
int main(void) { printf("PB64Basic setup smoke test\n"); return 0; }
'@ | Set-Content -LiteralPath $src -Encoding ASCII
    if (Test-Path -LiteralPath $exe) { Remove-Item -LiteralPath $exe -Force -ErrorAction SilentlyContinue }

    $out = & $ClangExe $src -o $exe --target=x86_64-pc-windows-msvc 2>&1
    $rc = $LASTEXITCODE
    if ($rc -eq 0 -and (Test-Path -LiteralPath $exe)) {
        Write-Ok 'C compiler + linker smoke test passed (stdio.h found, link.exe found).'
        Remove-Item -LiteralPath $src, $exe -Force -ErrorAction SilentlyContinue
        return $true
    }

    Write-Fail "C compiler + linker smoke test failed (clang exit code $rc)."
    foreach ($line in ($out | Select-Object -First 12)) {
        Write-Host "     $line" -ForegroundColor Red
    }
    Write-Hint 'This usually means MSVC or the Windows SDK is still incomplete.'
    Write-Hint 'Read the [X] lines above, install the missing item, then run setup.bat again.'
    Remove-Item -LiteralPath $src, $exe -Force -ErrorAction SilentlyContinue
    return $false
}

function Get-CargoPath {
    $cmd = Get-Command cargo -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $p = Join-Path $env:USERPROFILE '.cargo\bin\cargo.exe'
    if (Test-Path -LiteralPath $p) { return $p }
    return $null
}

function Get-ClangPath {
    $cmd = Get-Command clang -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        'C:\Program Files\LLVM\bin\clang.exe',
        'C:\Program Files (x86)\LLVM\bin\clang.exe',
        (Join-Path $env:LOCALAPPDATA 'LLVM\bin\clang.exe'),
        (Join-Path $env:USERPROFILE 'AppData\Local\LLVM\bin\clang.exe')
    )
    foreach ($p in $candidates) {
        if (Test-Path -LiteralPath $p) { return $p }
    }
    return $null
}

function Invoke-WingetInstall {
    param([string]$WingetPath, [string]$Id)
    if (-not $WingetPath) { return $false }
    Write-Hint "Running: winget install $Id"
    & $WingetPath install --id $Id -e --source winget `
        --accept-source-agreements --accept-package-agreements --silent --disable-interactivity
    return ($LASTEXITCODE -eq 0)
}

# ---------------------------------------------------------------------------
# Print the plan before touching the machine.  A first-time user should know
# what is about to happen, how long it takes, and that closing the window is
# the one thing that must not be done.
# ---------------------------------------------------------------------------
Write-Host '==================================================' -ForegroundColor Cyan
Write-Host '  PB64Basic - One-click Setup' -ForegroundColor Cyan
Write-Host '==================================================' -ForegroundColor Cyan
Write-Host ''
Write-Host 'This script will do these steps, one at a time:'
Write-Host '  STEP 0. Check the automatic installer helper (winget).'
Write-Host '  STEP 1. Install Visual C++ Build Tools (MSVC).  REQUIRED for linking.'
Write-Host '  STEP 2. Install Rust.                           (source builds only)'
Write-Host '  STEP 3. Install LLVM / Clang.                   REQUIRED for compiling.'
Write-Host '  STEP 4. Install the Windows SDK.                REQUIRED for Windows headers.'
Write-Host '  STEP 5. Find PowerBASIC WinAPI headers.         (optional, licensed)'
Write-Host '  STEP 6. Build PB64Basic, or use the prebuilt files in this ZIP.'
Write-Host '  STEP 7. Install the Android toolchain.          (optional)'
Write-Host ''
Write-Host 'You do not need to understand these steps. Just read each prompt.'
Write-Host 'When Windows asks for permission, click YES.'
Write-Host 'Do not close this window until you see "Setup finished".'
Write-Host 'On a brand-new machine this can take 10-30 minutes.'
Write-Host ''

# ---------- 0. winget ----------
Write-Step 'STEP 0: Checking winget (the automatic installer helper)...'
$wingetPath = Find-Winget
if ($wingetPath) {
    Write-Ok "winget found: $wingetPath"
} else {
    Write-Warn 'winget was not found.'
    Write-ManualWingetHelp
}

# ---------- 1. MSVC ----------
Write-Step 'STEP 1: Visual C++ Build Tools (MSVC) - required for linking'
$vsWhere = Get-VsWherePath
$msvcPath = Get-MsvcInstallPath -VsWhere $vsWhere
$msvcOk = $false
if ($msvcPath) {
    Write-Ok "MSVC found: $msvcPath"
    $msvcOk = $true
} elseif (Get-Command link.exe -ErrorAction SilentlyContinue) {
    Write-Ok 'MSVC link.exe found on PATH.'
    $msvcOk = $true
} else {
    Write-Warn 'MSVC was not found.'
    Write-Hint 'MSVC is the tool that turns .obj files into .exe files.'
    Write-Hint 'Without it, clang cannot find stdio.h and Rust cannot find link.exe.'
    $msvcPath = Install-MsvcBuildTools -WingetPath $wingetPath -VsWhere $vsWhere
    if ($msvcPath) {
        Write-Ok "MSVC installed: $msvcPath"
        $msvcOk = $true
    } else {
        Write-Fail 'MSVC is still missing. Setup cannot build or link programs until it is installed.'
        $setupFailed = $true
    }
}

if ($msvcOk) {
    $envLoaded = Import-MsvcEnvironment -VsInstall $msvcPath -Arch x64
    if ($envLoaded) {
        Write-Ok 'MSVC environment loaded for x64.'
    } else {
        Write-Warn 'The MSVC environment could not be loaded automatically.'
        Write-Hint 'The smoke test in STEP 6 will show whether clang and link.exe work.'
    }
}

# ---------- Prebuilt detection ----------
$prebuiltExe = Join-Path $ScriptDir 'PB64Basic.exe'
$rtX64Path = Join-Path $ScriptDir 'pb_runtime_x64.obj'
$rtX86Path = Join-Path $ScriptDir 'pb_runtime_x86.obj'
$prebuiltReady = (Test-Path -LiteralPath $prebuiltExe) -and (Test-Path -LiteralPath $rtX64Path) -and (Test-Path -LiteralPath $rtX86Path)
$skipBuild = $prebuiltReady -and (-not $Rebuild)

Write-Step 'Checking whether this folder already contains the prebuilt compiler...'
if ($skipBuild) {
    Write-Ok 'Prebuilt PB64Basic.exe and both runtime objects found.'
    Write-Hint 'Rust and the source build will be skipped. Use -Rebuild to force a rebuild.'
} elseif ($prebuiltReady -and $Rebuild) {
    Write-Warn '-Rebuild was requested; the source tree will be rebuilt even though prebuilt files exist.'
} elseif (Test-Path -LiteralPath $prebuiltExe) {
    Write-Warn 'PB64Basic.exe is present, but one or both runtime objects are missing.'
    Write-Hint 'A source rebuild is required so the compiler has matching runtime files.'
} else {
    Write-Hint 'No prebuilt compiler in this folder; this is a source-tree setup.'
}

# ---------- 2. Rust ----------
Write-Step 'STEP 2: Checking the Rust toolchain...'
$cargoExe = Get-CargoPath
if ($skipBuild) {
    if ($cargoExe) {
        $ver = & $cargoExe --version 2>$null
        Write-Ok "Rust found: $ver (not needed because prebuilt files are present)"
    } else {
        Write-Ok 'Rust is not installed, but it is not needed for the prebuilt package.'
    }
} elseif ($cargoExe) {
    $ver = & $cargoExe --version 2>$null
    Write-Ok "Rust found: $ver"
} else {
    Write-Warn 'Rust was not found. Installing Rustlang.Rustup via winget...'
    if ($wingetPath) {
        Invoke-WingetInstall -WingetPath $wingetPath -Id 'Rustlang.Rustup' | Out-Null
        $cargoExe = Get-CargoPath
        if (-not $cargoExe) {
            $rustup = Join-Path $env:USERPROFILE '.cargo\bin\rustup.exe'
            if (Test-Path -LiteralPath $rustup) {
                Write-Hint 'Rustup is present but no default toolchain was selected; installing stable...'
                & $rustup toolchain install stable --profile default
                & $rustup default stable
                $cargoExe = Get-CargoPath
            }
        }
        if ($cargoExe) {
            Write-Ok "Rust installed: $cargoExe"
            $cargoBin = Split-Path -Parent $cargoExe
            Add-EnvironmentPaths 'PATH' @($cargoBin)
        } else {
            Write-Fail 'Rust install failed.'
            Write-Hint 'Install rustup manually from https://rustup.rs, then run setup.bat again.'
            $setupFailed = $true
        }
    } else {
        Write-Fail 'Rust is missing and winget is unavailable.'
        Write-Hint 'Install rustup manually from https://rustup.rs, then run setup.bat again.'
        $setupFailed = $true
    }
}

# ---------- 3. LLVM / Clang ----------
Write-Step 'STEP 3: Checking LLVM / Clang...'
$clangExe = Get-ClangPath
if ($clangExe) {
    $ver = & $clangExe --version 2>$null | Select-Object -First 1
    Write-Ok "Clang found: $ver"
} else {
    Write-Warn 'LLVM / Clang was not found. Installing LLVM.LLVM via winget (~500 MB)...'
    Write-Hint 'If a UAC prompt appears, click YES.'
    if ($wingetPath) {
        Invoke-WingetInstall -WingetPath $wingetPath -Id 'LLVM.LLVM' | Out-Null
        $clangExe = Get-ClangPath
        if ($clangExe) {
            Write-Ok "LLVM installed: $clangExe"
        } else {
            Write-Fail 'LLVM install failed.'
            Write-Hint 'Install LLVM manually from https://releases.llvm.org, then run setup.bat again.'
            $setupFailed = $true
        }
    } else {
        Write-Fail 'LLVM is missing and winget is unavailable.'
        Write-Hint 'Install LLVM manually from https://releases.llvm.org, then run setup.bat again.'
        $setupFailed = $true
    }
}
if ($clangExe) {
    $clangBin = Split-Path -Parent $clangExe
    Add-EnvironmentPaths 'PATH' @($clangBin)
}

# ---------- 4. Windows SDK ----------
Write-Step 'STEP 4: Checking the Windows SDK...'
$sdk = Get-WindowsSdkInfo
if ($sdk) {
    Write-Ok "Windows SDK found: $($sdk.Version)"
    Write-Hint "Include: $($sdk.IncludeRoot)"
    Write-Hint "Lib:     $($sdk.LibRoot)"
} else {
    Write-Warn 'Windows SDK was not found. Installing Microsoft.WindowsSDK.10.0.26100...'
    Write-Hint 'If a UAC prompt appears, click YES.'
    if ($wingetPath) {
        Invoke-WingetInstall -WingetPath $wingetPath -Id 'Microsoft.WindowsSDK.10.0.26100' | Out-Null
        $sdk = Get-WindowsSdkInfo
        if ($sdk) {
            Write-Ok "Windows SDK installed: $($sdk.Version)"
        } else {
            Write-Fail 'Windows SDK install failed.'
            Write-Hint 'Install it manually from https://developer.microsoft.com/windows/downloads/windows-sdk/'
            $setupFailed = $true
        }
    } else {
        Write-Fail 'Windows SDK is missing and winget is unavailable.'
        Write-Hint 'Install it manually from https://developer.microsoft.com/windows/downloads/windows-sdk/'
        $setupFailed = $true
    }
}
if ($sdk) {
    Import-MsvcEnvironment -VsInstall $msvcPath -Arch x64 | Out-Null
}

# ---------- 5. PowerBASIC WinAPI includes ----------
Write-Step 'STEP 5: Checking for PowerBASIC WinAPI includes (optional)...'
$pbCandidates = @(Find-PowerBasicIncludes -Explicit $IncludeDir)
$pbInc = Select-PowerBasicInclude -Candidates $pbCandidates -NonInteractive:$NonInteractive
if ($IncludeDir -and (-not $pbInc -or $pbInc.Source -ne '-IncludeDir')) {
    Write-Warn "-IncludeDir does not contain Win32Api.inc: $IncludeDir (install root or WinAPI folder both accepted)"
}
if ($pbInc) {
    if ($pbInc.Product -eq 'PBCC') {
        Write-Warn "Only PB/CC headers found: $($pbInc.Dir)"
        Write-Hint 'These are the console product''s headers; the set differs from PB/Win''s, so some Windows API declarations can be missing.'
        Write-Hint 'If PB/Win is installed elsewhere, re-run with -IncludeDir <...\WINAPI>.'
        Write-Hint 'A new PowerBASIC user normally has PB/Win only, so PB/CC is not required.'
    } else {
        Write-Ok "PowerBASIC WinAPI include directory found: $($pbInc.Dir)"
        Write-Hint "Source: $($pbInc.Source)"
    }
    Write-Hint 'PB64Basic does not redistribute these headers; use them only from your licensed PowerBASIC installation.'
    if ($pbInc.Explicit) {
        Write-Hint "For manual builds, pass: --include-dir `"$($pbInc.Dir)`""
    }
} else {
    Write-Warn 'Win32API.inc was not found.'
    Write-Hint 'It is part of a licensed PowerBASIC installation and is not shipped or downloaded by PB64Basic.'
    Write-Hint 'Examples that call the Windows API will not compile without it.'
    Write-Hint 'If your licensed PBWin is in a non-default folder, re-run with -IncludeDir <path>.'
}

# ---------- 6. Build or use prebuilt ----------
Write-Step 'STEP 6: Preparing PB64Basic (prebuilt files or source build)...'
$rtSrc = Join-Path $ScriptDir 'pbcompiler\runtime\pb_runtime.c'
$buildOk = $false
$smokeOk = $false

if (-not $msvcOk) {
    Write-Fail 'Build skipped: MSVC is missing (STEP 1).'
    $setupFailed = $true
} elseif (-not $clangExe) {
    Write-Fail 'Build skipped: clang is missing (STEP 3).'
    $setupFailed = $true
} elseif (-not $sdk) {
    Write-Fail 'Build skipped: Windows SDK is missing (STEP 4).'
    $setupFailed = $true
} else {
    # Verify the exact failure from the PUMP #14 report: stdio.h not found
    # and link.exe not found.  This catches a half-installed MSVC before the
    # real build prints a wall of confusing errors.
    Import-MsvcEnvironment -VsInstall $msvcPath -Arch x64 | Out-Null
    $smokeOk = Test-CppToolchain -ClangExe $clangExe
    if (-not $smokeOk) {
        Write-Fail 'Build skipped: the C compiler + linker smoke test failed.'
        $setupFailed = $true
    } elseif ($skipBuild) {
        Write-Ok 'Prebuilt compiler is ready; source build skipped.'
        $buildOk = $true
    } else {
        if (-not (Test-Path -LiteralPath $rtSrc)) {
            Write-Fail "pb_runtime.c not found: $rtSrc"
            $setupFailed = $true
        } else {
            foreach ($rtTarget in @(
                @{ Obj = 'pb_runtime_x64.obj'; Triple = 'x86_64-pc-windows-msvc'; Arch = 'x64' },
                @{ Obj = 'pb_runtime_x86.obj'; Triple = 'i686-pc-windows-msvc'; Arch = 'x86' }
            )) {
                $objName = $rtTarget.Obj
                $triple = $rtTarget.Triple
                $arch = $rtTarget.Arch
                $rtObj = Join-Path $ScriptDir $objName
                Write-Step "Building $objName..."
                Import-MsvcEnvironment -VsInstall $msvcPath -Arch $arch | Out-Null
                $rtOut = & $clangExe -c $rtSrc -o $rtObj --target=$triple -O2 -ffunction-sections -fdata-sections 2>&1
                $rtCode = $LASTEXITCODE
                if ($rtCode -eq 0 -and (Test-Path -LiteralPath $rtObj)) {
                    Write-Ok "Runtime object built: $rtObj"
                } else {
                    Write-Fail "Runtime build failed ($triple): clang exited with code $rtCode."
                    foreach ($e in ($rtOut | Where-Object { $_ -match 'error:|fatal error|No such file|not found' } | Select-Object -First 12)) {
                        Write-Host "     $e" -ForegroundColor Red
                    }
                    Write-Hint 'If clang reported stdio.h not found: MSVC or the Windows SDK is incomplete.'
                    Write-Hint 'If clang could not start: LLVM/Clang is missing or not on PATH.'
                    $setupFailed = $true
                }
            }

            # Re-select x64 before cargo.  The last compile above used x86
            # libraries; Rust's link.exe step must see the x64 LIB/PATH again.
            Import-MsvcEnvironment -VsInstall $msvcPath -Arch x64 | Out-Null
            $cargoExe = Get-CargoPath
            if (-not $cargoExe) {
                Write-Fail 'cargo is missing, so PB64Basic.exe cannot be built.'
                Write-Hint 'Install Rust from https://rustup.rs, then run setup.bat again.'
                $setupFailed = $true
            } else {
                Write-Step 'Building pbcompiler (release)...'
                & $cargoExe build --release -p pbcompiler
                if ($LASTEXITCODE -eq 0) {
                    Write-Ok 'pbcompiler built.'
                    $buildOk = $true
                } else {
                    Write-Fail 'PB64Basic build failed.'
                    Write-Hint 'The Rust compiler needs link.exe from MSVC. Check STEP 1 and the errors above.'
                    $setupFailed = $true
                }
            }
        }
    }
}

# ---------- 7. Android build toolchain (optional) ----------
$AndroidSetupOk = $false
if ($Android) {
    Write-Step 'STEP 7: Android build toolchain (JDK 17 / Gradle 8.14.3 / SDK / NDK r27c)'
    $androidScript = Join-Path $ScriptDir 'setup-android.ps1'
    if (Test-Path -LiteralPath $androidScript) {
        $psExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $androidArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $androidScript)
        if (-not [string]::IsNullOrWhiteSpace($AndroidRoot)) {
            $androidArgs += @('-Root', $AndroidRoot)
        }
        & $psExe @androidArgs
        if ($LASTEXITCODE -ne 0) {
            Write-Warn "Android toolchain setup failed (exit $LASTEXITCODE). APK builds will not work until it is fixed."
        } else {
            Write-Ok 'Android build toolchain is ready.'
            $AndroidSetupOk = $true
        }
    } else {
        Write-Warn "setup-android.ps1 not found: $androidScript"
    }
}

# ---------- 8. Summary ----------
Write-Step 'FINAL SUMMARY: Setup summary'
$pb = $null
if ($buildOk -and (Test-Path -LiteralPath (Join-Path $ScriptDir 'target\release\PB64Basic.exe'))) {
    $pb = Join-Path $ScriptDir 'target\release\PB64Basic.exe'
} elseif (Test-Path -LiteralPath $prebuiltExe) {
    $pb = $prebuiltExe
} elseif (Test-Path -LiteralPath (Join-Path $ScriptDir 'target\release\PB64Basic.exe')) {
    $pb = Join-Path $ScriptDir 'target\release\PB64Basic.exe'
}

$runtimeOk = (Test-Path -LiteralPath $rtX64Path) -and (Test-Path -LiteralPath $rtX86Path)

if ($msvcOk) {
    Write-Ok 'Visual C++ Build Tools / MSVC: ready'
    if ($msvcPath) { Write-Hint "  $msvcPath" }
} else {
    Write-Fail 'Visual C++ Build Tools / MSVC: MISSING'
}

if ($clangExe) {
    Write-Ok "LLVM / Clang: ready ($clangExe)"
} else {
    Write-Fail 'LLVM / Clang: MISSING'
}

if ($sdk) {
    Write-Ok "Windows SDK: ready ($($sdk.Version))"
} else {
    Write-Fail 'Windows SDK: MISSING'
}

if ($pb) {
    Write-Ok "Compiler ready: $pb"
} else {
    Write-Fail 'PB64Basic.exe: NOT FOUND'
}

if ($runtimeOk) {
    Write-Ok 'Runtime objects: pb_runtime_x64.obj and pb_runtime_x86.obj are present'
} else {
    Write-Fail 'Runtime objects: MISSING (one or both .obj files)'
}

if ($pbInc) {
    $pbIncTag = if ($pbInc.Product) { " [$($pbInc.Product)]" } else { '' }
    Write-Hint "WinAPI includes: $($pbInc.Dir)$pbIncTag (not redistributed)"
} else {
    Write-Warn 'WinAPI includes: not found (Windows API examples will not compile)'
}

if ($Android) {
    if ($AndroidSetupOk) {
        Write-Ok 'Android build toolchain: ready (open a new terminal before building APKs)'
    } else {
        Write-Warn 'Android build toolchain: not ready (see STEP 7 above)'
    }
}

$requiredOk = $msvcOk -and ($null -ne $clangExe) -and ($null -ne $sdk) -and $pb -and $runtimeOk
if ($requiredOk -and -not $setupFailed) {
    Write-Host ''
    Write-Host 'SETUP SUCCEEDED.' -ForegroundColor Green
    Write-Host ''
    Write-Host 'Try it now (from this folder):' -ForegroundColor White
    Write-Host '   compile.bat                     (runs the ABI port step, then builds; recommended)' -ForegroundColor Gray
    Write-Host 'or, for sources that need no ABI port:' -ForegroundColor Gray
    Write-Host '   PB64Basic build examples\hello.bas --exe --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj' -ForegroundColor Gray
    Write-Host '   (default output: examples\hello_x64.exe; use -o to choose another name)' -ForegroundColor Gray
    Write-Host '   (--lib-dir is optional: the compiler auto-detects the Windows SDK)' -ForegroundColor Gray
    Write-Host '   (this direct command does NOT run tools\pbabi64; use compile.bat for real PBWin sources)' -ForegroundColor Yellow
} else {
    Write-Host ''
    Write-Host 'SETUP FINISHED WITH ERRORS.' -ForegroundColor Red
    Write-Host 'Read the [X] lines above, fix the missing item, then run setup.bat again.' -ForegroundColor Yellow
    Write-Host 'If you need help, copy the whole text of this window into your support message.' -ForegroundColor Yellow
}

if ($Android -and -not $AndroidSetupOk) {
    $setupFailed = $true
}

Write-Host ''
Write-Host 'Setup finished.' -ForegroundColor Cyan

if ($setupFailed -or -not $requiredOk) {
    exit 1
}
exit 0
