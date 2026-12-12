# PB64Basic Enhanced - JK-IDE help installer (batch 455)
# Copies the bundled PB64Basic CHM/CHW/MAP into JK-IDE, keeps a one-time backup
# of the original PBWin help, points PbHelpFile at PBWin.chm (Open PB Help) and
# Pb64HelpFile at PB64Basic.chm (F1 + PB64BASIC.CHM).  PB64Basic.map must sit
# next to the CHM: the addon reads it to turn the word under the caret into an
# exact help topic.
param(
    [Parameter(Mandatory=$true)][string]$JkIdeDir,
    [Parameter(Mandatory=$true)][string]$SourceDir
)
$ErrorActionPreference = 'Stop'

# A caller whose PSModulePath points at PowerShell 7 modules (an agent harness, a
# patched PATH, a portable pwsh) leaves Windows PowerShell 5.1 unable to resolve
# Get-FileHash, and then every hash check below throws and the whole help install
# is skipped with only a WARN in setup's log.  Put the system module folder first
# and keep a .NET fallback so the script works with any module path.
$sysMods = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\Modules'
if ($env:PSModulePath -notlike "*$sysMods*") { $env:PSModulePath = "$sysMods;$env:PSModulePath" }
function Get-Sha256([string]$Path) {
    if (Get-Command Get-FileHash -ErrorAction SilentlyContinue) {
        return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
    }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $fs = [System.IO.File]::OpenRead($Path)
    try { return ([BitConverter]::ToString($sha.ComputeHash($fs)) -replace '-', '') }
    finally { $fs.Dispose(); $sha.Dispose() }
}

$JkIdeDir = (Resolve-Path -LiteralPath $JkIdeDir).Path.TrimEnd('\')
$SourceDir = (Resolve-Path -LiteralPath $SourceDir).Path.TrimEnd('\')

function Assert-NotLocked([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return }
    try {
        $stream = [IO.File]::Open($Path, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
        $stream.Close()
    } catch {
        throw "JK-IDE is using $Path. Close JK-IDE completely, then run setup again."
    }
}

foreach ($name in @('PB.chm', 'PB.chw', 'PB64Basic.chm', 'PB64Basic.chw', 'PB64Basic.map', 'PBWin.chm', 'PBWin.chw')) {
    Assert-NotLocked (Join-Path $JkIdeDir $name)
}
$srcChm = Join-Path $SourceDir 'PB64Basic.chm'
$srcChw = Join-Path $SourceDir 'PB64Basic.chw'
$srcMap = Join-Path $SourceDir 'PB64Basic.map'
foreach ($p in @($srcChm, $srcChw, $srcMap)) {
    if (-not (Test-Path -LiteralPath $p)) { throw "missing bundled help file: $p" }
}

function Backup-Once([string]$Path, [string]$Backup) {
    if ((Test-Path -LiteralPath $Path) -and -not (Test-Path -LiteralPath $Backup)) {
        Copy-Item -LiteralPath $Path -Destination $Backup -Force
        Write-Host "  [backup] $Path -> $Backup"
    }
}

# Keep the pre-integration PBWin help for rollback.  The backup is created once;
# re-running setup must not replace it with the already-installed PB64Basic copy.
Backup-Once (Join-Path $JkIdeDir 'PB.chm') (Join-Path $JkIdeDir 'PB.chm.pbwin-bak')
Backup-Once (Join-Path $JkIdeDir 'PB.chw') (Join-Path $JkIdeDir 'PB.chw.pbwin-bak')

# Locate the genuine PBWin 10 help.  Preference order:
#   1. PB.chm.pbwin-bak (pre-integration backup)
#   2. an existing PBWin.chm
#   3. the installed PBWin 10 compiler folder (C:\PBWin10\bin by default)
# A file byte-identical to the bundled PB64Basic.chm is never accepted as the
# original: older installs of this script copied the fork CHM over PB.chm, and a
# second run would otherwise "restore" that copy as PBWin help.
$srcChmHash = (Get-Sha256 $srcChm)
# The current bundled fork and the older 1,563,021-byte fork are both NOT
# original PBWin help.  The genuine PBWin 10 CHM is 3,266,724 bytes.  Accept
# only a known official hash, the installed PBWin 10 copy, or an unknown file
# large enough to be the real PBWin 10 help (old forks are ~1.5 MB).
$oldForkChmHash = '11A9ABAFFF1BA58DD4893850B80E7C372E85607550F98EAB542AC4CAA156F709'
$officialHashes = @('91B8E319704CC5AE9E98F1602DF8D45A9639CE84BD5DBD3F931B46AA9B8A148B')
$installedOfficial = 'C:\PBWin10\bin\PBWin.chm'
if (Test-Path -LiteralPath $installedOfficial) {
    $officialHashes += (Get-Sha256 $installedOfficial)
}
function Test-OriginalPbChm([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $h = (Get-Sha256 $Path)
    if ($h -eq $srcChmHash -or $h -eq $oldForkChmHash) { return $false }
    if ($h -in $officialHashes) { return $true }
    return ((Get-Item -LiteralPath $Path).Length -ge 2000000)
}
$origCandidates = @(
    (Join-Path $JkIdeDir 'PB.chm.pbwin-bak'),
    (Join-Path $JkIdeDir 'PBWin.chm'),
    'C:\PBWin10\bin\PBWin.chm'
)
$origChm = ''
foreach ($c in $origCandidates) {
    if (Test-OriginalPbChm $c) { $origChm = $c; break }
}
if (-not $origChm -and $env:PBWIN_BIN) {
    $c = Join-Path $env:PBWIN_BIN 'PBWin.chm'
    if (Test-OriginalPbChm $c) { $origChm = $c }
}

if ($origChm) {
    Copy-Item -LiteralPath $origChm -Destination (Join-Path $JkIdeDir 'PBWin.chm') -Force
    Copy-Item -LiteralPath $origChm -Destination (Join-Path $JkIdeDir 'PB.chm') -Force
    $origChw = $origChm -replace '\.chm\.pbwin-bak$', '.chw.pbwin-bak'
    if ($origChw -eq $origChm) { $origChw = [IO.Path]::ChangeExtension($origChm, '.chw') }
    if (Test-Path -LiteralPath $origChw) {
        Copy-Item -LiteralPath $origChw -Destination (Join-Path $JkIdeDir 'PBWin.chw') -Force
        Copy-Item -LiteralPath $origChw -Destination (Join-Path $JkIdeDir 'PB.chw') -Force
    }
    Write-Host "  [OK] original PBWin help: $origChm"
} else {
    Write-Host "  [WARN] original PBWin help not found; Open PB Help will report the missing file instead of opening PB64Basic.chm"
}

# PB64Basic.chm / .chw are the fork help used by F1 and the PB64BASIC.CHM menu
# entry.  PB64Basic.map must sit next to the CHM: the addon reads it to turn the
# word under the caret into an exact help topic.
$destChm = Join-Path $JkIdeDir 'PB64Basic.chm'
$chmChanged = (-not (Test-Path -LiteralPath $destChm)) -or `
    ((Get-Sha256 $destChm) -ne $srcChmHash)
Copy-Item -LiteralPath $srcChm -Destination $destChm -Force
Copy-Item -LiteralPath $srcChw -Destination (Join-Path $JkIdeDir 'PB64Basic.chw') -Force
Copy-Item -LiteralPath $srcMap -Destination (Join-Path $JkIdeDir 'PB64Basic.map') -Force

# HTML Help keeps viewer state in %APPDATA%\Microsoft\HTML Help\hh.dat.  A stale
# cache can make the Index search box freeze while typing (the runtime bug behind
# https://bugs.python.org/issue35228).  Reset it only when the CHM itself changes,
# and keep a backup so window positions/favourites are recoverable.
if ($chmChanged) {
    $hhDat = Join-Path $env:APPDATA 'Microsoft\HTML Help\hh.dat'
    if (Test-Path -LiteralPath $hhDat) {
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $backup = "$hhDat.bak-$stamp"
        try {
            Move-Item -LiteralPath $hhDat -Destination $backup -Force
            Write-Host "  [OK] reset HTML Help cache: $hhDat -> $backup"
        } catch {
            Write-Warning "could not reset $hhDat (close all CHM viewers and retry): $_"
        }
    }
}

function Set-IniValue([string]$Path, [string]$Section, [string]$Key, [string]$Value) {
    # A fresh JK-IDE install has no JK-IDE.ini yet: setup.bat calls this script
    # before enable_userdll.ps1 creates the file, so the old throw made every
    # fresh install skip the help wiring (v0.2.237 fix).  Create the file, and
    # create a missing section instead of aborting.
    if (-not (Test-Path -LiteralPath $Path)) {
        [IO.File]::WriteAllText($Path, "", (New-Object System.Text.UTF8Encoding($false)))
    }
    $text = [IO.File]::ReadAllText($Path)
    $nl = if ($text.Contains("`r`n") -or $text.Length -eq 0) { "`r`n" } else { "`n" }
    $pattern = "(?m)^[ \t]*" + [regex]::Escape($Key) + "[ \t]*=[^\r\n]*"
    $line = "$Key=$Value"
    $rx = [regex]::new($pattern)
    if ($rx.IsMatch($text)) {
        $text = $rx.Replace($text, $line, 1)
    } else {
        # The lookahead keeps the section's CR/LF out of the match.  A direct
        # `[ \t]*$` fails on CRLF files because `$` sits before `\n` but after
        # `\r`, which `[ \t]*` does not consume (v0.2.175 setup bug).
        $sectionPattern = "(?m)^[ \t]*\[" + [regex]::Escape($Section) + "\][ \t]*(?=\r?$)"
        $srx = [regex]::new($sectionPattern)
        $m = $srx.Match($text)
        if ($m.Success) {
            $idx = $m.Index + $m.Length
            $text = $text.Substring(0, $idx) + $nl + $line + $text.Substring($idx)
        } else {
            if ($text.Length -gt 0 -and -not $text.EndsWith($nl)) { $text += $nl }
            $text += "[$Section]" + $nl + $line + $nl
        }
    }
    if ($nl -eq "`r`n") {
        # Keep one line-ending convention even if the source file was mixed.
        $text = [regex]::Replace($text, "(?<!\r)\n", "`r`n")
    }
    [IO.File]::WriteAllText($Path, $text, (New-Object System.Text.UTF8Encoding($false)))
}

$pbWin = Join-Path $JkIdeDir 'PBWin.chm'
Set-IniValue (Join-Path $JkIdeDir 'JKIDE.ini') 'Compilers' 'PbHelpFile' $pbWin
Set-IniValue (Join-Path $JkIdeDir 'JKIDE.ini') 'Compilers' 'Pb64HelpFile' (Join-Path $JkIdeDir 'PB64Basic.chm')
Set-IniValue (Join-Path $JkIdeDir 'JK-IDE.ini') 'Compiler options' 'PBWinHelpPath' $pbWin

Write-Host "[OK] installed PB64Basic help in $JkIdeDir"
Write-Host "     PBWin.chm / PBWin.chw       = original PBWin help; Open PB Help"
Write-Host "     PB.chm / PB.chw             = same original help (legacy name)"
Write-Host "     PB64Basic.chm / .chw        = fork help; F1 + PB64BASIC.CHM"
Write-Host "     PB64Basic.map               = F1 word-to-topic index"
Write-Host "     original PBWin help backup  = *.pbwin-bak"
