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

# Preserve the original PBWin 10 help under its own name.  The first run backs
# PB.chm / PB.chw up as *.pbwin-bak; every run then republishes those backups as
# PBWin.chm / PBWin.chw so the "Open PB Help" entry always has the native help.
# If no backup exists (fresh target with no PB.chm at all) PBWin.chm stays absent
# and PbHelpFile falls back to PB.chm below.
$origChm = Join-Path $JkIdeDir 'PB.chm.pbwin-bak'
$origChw = Join-Path $JkIdeDir 'PB.chw.pbwin-bak'
if (Test-Path -LiteralPath $origChm) {
    Copy-Item -LiteralPath $origChm -Destination (Join-Path $JkIdeDir 'PBWin.chm') -Force
}
if (Test-Path -LiteralPath $origChw) {
    Copy-Item -LiteralPath $origChw -Destination (Join-Path $JkIdeDir 'PBWin.chw') -Force
}

# PB.chm / PB.chw are the names JK-IDE expects for its native help entry.  The
# addon F1 entry uses Pb64HelpFile / PB64Basic.chm instead, and reads the
# PB64Basic.map topic index next to it.  PB64Basic.chw is the real companion
# index emitted by the help build, not a renamed copy of the CHM.
Copy-Item -LiteralPath $srcChm -Destination (Join-Path $JkIdeDir 'PB.chm') -Force
Copy-Item -LiteralPath $srcChw -Destination (Join-Path $JkIdeDir 'PB.chw') -Force
Copy-Item -LiteralPath $srcChm -Destination (Join-Path $JkIdeDir 'PB64Basic.chm') -Force
Copy-Item -LiteralPath $srcChw -Destination (Join-Path $JkIdeDir 'PB64Basic.chw') -Force
Copy-Item -LiteralPath $srcMap -Destination (Join-Path $JkIdeDir 'PB64Basic.map') -Force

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
$pbHelp = if (Test-Path -LiteralPath $pbWin) { $pbWin } else { Join-Path $JkIdeDir 'PB.chm' }
Set-IniValue (Join-Path $JkIdeDir 'JKIDE.ini') 'Compilers' 'PbHelpFile' $pbHelp
Set-IniValue (Join-Path $JkIdeDir 'JKIDE.ini') 'Compilers' 'Pb64HelpFile' (Join-Path $JkIdeDir 'PB64Basic.chm')
Set-IniValue (Join-Path $JkIdeDir 'JK-IDE.ini') 'Compiler options' 'PBWinHelpPath' (Join-Path $JkIdeDir 'PB.chm')

Write-Host "[OK] installed PB64Basic help in $JkIdeDir"
Write-Host "     PB.chm / PB.chw             = legacy native help target"
Write-Host "     PBWin.chm / PBWin.chw       = original PBWin help; Open PB Help"
Write-Host "     PB64Basic.chm / .chw        = fork help; F1 + PB64BASIC.CHM"
Write-Host "     PB64Basic.map               = F1 word-to-topic index"
Write-Host "     original PBWin help backup  = *.pbwin-bak"
