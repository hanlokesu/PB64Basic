<#
  migrate_user_overlay.ps1 - carry the user's PB64Basic overlay between versions.

  A PB64Basic release ships include\PB64Basic\WinExtra.inc as a user-editable
  overlay. Users add their own constants there. On upgrade, setup must carry
  those additions into the new install directory, but only when a previous
  PB64Basic install can actually be found:

    1. the old Pb64Exe / Pb64Cwd recorded in JK-IDE's JKIDE.ini;
    2. the cached JK-IDE folder in %LOCALAPPDATA%\PB64Basic\jkide_dir.txt;
    3. the closest older sibling PB64Basic install next to the new folder.

  No previous install -> first-time user: leave the bundled overlay untouched.
  Only user overlay files (include\PB64Basic\*) are copied. Old compiler
  binaries and old config files are never copied over the new release.
  WinExtra.inc is treated as the user's file: the old file is kept whole and
  any definitions added by the new release are inserted into it before the
  final #ENDIF. Existing old definitions are never dropped.
#>
param(
    [Parameter(Mandatory = $true)][string]$NewRoot,
    [string]$OldExe = '',
    [string]$OldCwd = '',
    [string]$JkIdeDir = '',
    [switch]$QuietIfMissing
)

$ErrorActionPreference = 'Stop'

function Normalize-Dir {
    param([string]$Dir)
    if ([string]::IsNullOrWhiteSpace($Dir)) { return '' }
    $d = $Dir.Trim().Trim('"')
    try { $d = [IO.Path]::GetFullPath($d) } catch { return '' }
    return $d.TrimEnd('\')
}

$newRootFull = Normalize-Dir $NewRoot
if ([string]::IsNullOrWhiteSpace($newRootFull) -or -not (Test-Path -LiteralPath $newRootFull -PathType Container)) {
    Write-Output "[WARN] migrate_user_overlay: new root not found: $NewRoot"
    exit 1
}

function Test-OldInstallRoot {
    param([string]$Dir)
    $d = Normalize-Dir $Dir
    if ([string]::IsNullOrWhiteSpace($d)) { return '' }
    if ($d -ieq $newRootFull) { return '' }
    if (-not (Test-Path -LiteralPath $d -PathType Container)) { return '' }
    $hasExe = (Test-Path -LiteralPath (Join-Path $d 'PB64Basic.exe') -PathType Leaf) -or
              (Test-Path -LiteralPath (Join-Path $d 'CHK_CONSOLE.EXE') -PathType Leaf)
    if (-not $hasExe) { return '' }
    if (-not (Test-Path -LiteralPath (Join-Path $d 'include\PB64Basic') -PathType Container)) { return '' }
    return $d
}

function Parse-VersionFromName {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { return $null }
    $m = [regex]::Match($Name, '(?i)(?<!\d)v?(\d+)\.(\d+)\.(\d+)(?!\d)')
    if (-not $m.Success) { return $null }
    try {
        return [version]::Parse("$($m.Groups[1].Value).$($m.Groups[2].Value).$($m.Groups[3].Value)")
    } catch { return $null }
}

function Get-InstallVersion {
    param([string]$Root)
    $vf = Join-Path $Root 'VERSION'
    if (Test-Path -LiteralPath $vf -PathType Leaf) {
        try {
            $raw = Get-Content -LiteralPath $vf -TotalCount 1 -ErrorAction Stop
            $v = Parse-VersionFromName $raw
            if ($v) { return $v }
        } catch { }
    }
    return Parse-VersionFromName (Split-Path -Leaf $Root)
}

function Root-FromExePath {
    param([string]$ExePath)
    if ([string]::IsNullOrWhiteSpace($ExePath)) { return '' }
    $p = $ExePath.Trim().Trim('"')
    try { $p = [IO.Path]::GetFullPath($p) } catch { return '' }
    $dir = Split-Path -Parent $p
    $leaf = Split-Path -Leaf $p
    if ($leaf -ine 'PB64Basic.exe' -and $leaf -ine 'CHK_CONSOLE.EXE') {
        # Pb64Exe should be an executable; accept its folder anyway when it
        # looks like an install root (some custom wrappers point elsewhere).
        return (Test-OldInstallRoot $dir)
    }
    $cand = Test-OldInstallRoot $dir
    if ($cand) { return $cand }
    # Source checkout: target\release\PB64Basic.exe -> repository root.
    if ((Split-Path -Leaf $dir) -ieq 'release') {
        $up1 = Split-Path -Parent $dir
        if ((Split-Path -Leaf $up1) -ieq 'target') {
            return (Test-OldInstallRoot (Split-Path -Parent $up1))
        }
    }
    return ''
}

function Read-JkIdePaths {
    param([string]$JkDir)
    $result = @()
    if ([string]::IsNullOrWhiteSpace($JkDir)) { return $result }
    $ini = Join-Path (Normalize-Dir $JkDir) 'JKIDE.ini'
    if (-not (Test-Path -LiteralPath $ini -PathType Leaf)) { return $result }
    try {
        $lines = Get-Content -LiteralPath $ini -ErrorAction Stop
    } catch { return $result }
    foreach ($ln in $lines) {
        if ($ln -match '^\s*Pb64Exe\s*=\s*(.+?)\s*$') { $result += @{ Kind = 'exe'; Value = $Matches[1] } }
        if ($ln -match '^\s*Pb64Cwd\s*=\s*(.+?)\s*$') { $result += @{ Kind = 'cwd'; Value = $Matches[1] } }
    }
    return $result
}

$oldRoot = ''
$sameFolder = $false
$notes = New-Object System.Collections.ArrayList

# 1. explicit old path from setup.bat (already read from JKIDE.ini before setup
#    rewrites that file).
if (-not $oldRoot -and -not [string]::IsNullOrWhiteSpace($OldExe)) {
    $r = Root-FromExePath $OldExe
    if ($r) { $oldRoot = $r }
}
if (-not $oldRoot -and -not [string]::IsNullOrWhiteSpace($OldCwd)) {
    $r = Test-OldInstallRoot $OldCwd
    if ($r) { $oldRoot = $r }
}

# 2. cached / detected JK-IDE folder -> old JKIDE.ini Pb64Exe / Pb64Cwd.
$jkCandidates = New-Object System.Collections.ArrayList
if (-not [string]::IsNullOrWhiteSpace($JkIdeDir)) { [void]$jkCandidates.Add($JkIdeDir) }
$cache = Join-Path $env:LOCALAPPDATA 'PB64Basic\jkide_dir.txt'
if (Test-Path -LiteralPath $cache -PathType Leaf) {
    $cached = (Get-Content -LiteralPath $cache -TotalCount 1)
    if (-not [string]::IsNullOrWhiteSpace($cached)) {
        $cached = $cached.Trim().Trim('"').TrimEnd('\')
        if (-not ($jkCandidates | Where-Object { $_ -ieq $cached })) { [void]$jkCandidates.Add($cached) }
    }
}
foreach ($jk in $jkCandidates) {
    if ($oldRoot) { break }
    foreach ($entry in @(Read-JkIdePaths $jk)) {
        if ($entry.Kind -eq 'exe') { $r = Root-FromExePath $entry.Value }
        else { $r = Test-OldInstallRoot $entry.Value }
        if ($r) { $oldRoot = $r; break }
    }
}

# 3. closest older sibling PB64Basic install next to the new folder (covers a
#    first run where JK-IDE has not been configured yet). When several old
#    version folders exist, choose the highest version that is still older
#    than this new install. Never migrate from a newer sibling.
if (-not $oldRoot) {
    $parent = Split-Path -Parent $newRootFull
    if ($parent -and (Test-Path -LiteralPath $parent -PathType Container)) {
        $newVer = Get-InstallVersion $newRootFull
        $candidates = New-Object System.Collections.ArrayList
        $siblings = @(Get-ChildItem -LiteralPath $parent -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -like 'PB64Basic*' -and $_.FullName.TrimEnd('\') -ine $newRootFull })
        foreach ($s in $siblings) {
            $r = Test-OldInstallRoot $s.FullName
            if ($r) {
                [void]$candidates.Add(@{
                    Root = $r
                    Version = (Parse-VersionFromName $s.Name)
                    Time = $s.LastWriteTime
                })
            }
        }
        if ($candidates.Count -gt 0) {
            if ($newVer) {
                $older = @($candidates | Where-Object { $_.Version -and $_.Version -lt $newVer } |
                    Sort-Object @{ Expression = { $_.Version }; Descending = $true },
                                @{ Expression = { $_.Time }; Descending = $true })
                if ($older.Count -gt 0) { $oldRoot = $older[0].Root }
                if (-not $oldRoot) {
                    # Unversioned sibling names remain a last resort; never take a newer versioned one.
                    $unversioned = @($candidates | Where-Object { -not $_.Version } |
                        Sort-Object @{ Expression = { $_.Time }; Descending = $true })
                    if ($unversioned.Count -gt 0) { $oldRoot = $unversioned[0].Root }
                }
            } else {
                $fallback = @($candidates | Sort-Object @{ Expression = { $_.Time }; Descending = $true })
                if ($fallback.Count -gt 0) { $oldRoot = $fallback[0].Root }
            }
        }
    }
}

if (-not $oldRoot) {
    # Same folder re-run? Report it plainly instead of claiming first-time setup.
    $sameCandidates = New-Object System.Collections.ArrayList
    if ($OldCwd) { [void]$sameCandidates.Add($OldCwd) }
    if ($OldExe) { [void]$sameCandidates.Add((Split-Path -Parent ($OldExe.Trim().Trim('"')))) }
    foreach ($cand in $sameCandidates) {
        $d = Normalize-Dir $cand
        if ($d -and $d -ieq $newRootFull) { $sameFolder = $true; break }
    }
    if ($sameFolder) {
        Write-Output '[INFO] Setup is running in the existing PB64Basic folder - no overlay migration needed.'
    } elseif (-not $QuietIfMissing) {
        Write-Output '[INFO] No previous PB64Basic install found - keeping bundled overlay files (first-time setup).'
    }
    exit 0
}

if ($oldRoot -ieq $newRootFull) {
    Write-Output '[INFO] Setup is running in the existing PB64Basic folder - no overlay migration needed.'
    exit 0
}

$oldOverlay = Join-Path $oldRoot 'include\PB64Basic'
$newOverlay = Join-Path $newRootFull 'include\PB64Basic'
if (-not (Test-Path -LiteralPath $oldOverlay -PathType Container)) {
    if (-not $QuietIfMissing) {
        Write-Output "[INFO] Previous PB64Basic install found at $oldRoot but it has no include\PB64Basic overlay - keeping bundled overlay files."
    }
    exit 0
}

function Get-BodyLines {
    param([string]$Text)
    $lines = $Text -split "`r?`n"
    $start = -1
    $end = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($start -lt 0 -and $lines[$i] -match '^\s*#IF\s+NOT\s+%DEF\(%WINEXTRA_INC\)') { $start = $i; continue }
        if ($start -ge 0 -and $lines[$i] -match '^\s*#ENDIF\b') { $end = $i; break }
    }
    $body = New-Object System.Collections.ArrayList
    if ($start -lt 0 -or $end -le $start) {
        # No recognised guard: compare all non-empty lines.
        foreach ($ln in $lines) {
            if (-not [string]::IsNullOrWhiteSpace($ln)) { [void]$body.Add($ln) }
        }
        return $body
    }
    for ($i = $start + 1; $i -lt $end; $i++) {
        $ln = $lines[$i]
        if ([string]::IsNullOrWhiteSpace($ln)) { continue }
        if ($ln -match '^\s*%WINEXTRA_INC\s*=') { continue }
        [void]$body.Add($ln)
    }
    return $body
}

function Merge-WinExtraFile {
    param([string]$OldFile, [string]$NewFile)
    $oldText = [IO.File]::ReadAllText($OldFile)
    $newText = [IO.File]::ReadAllText($NewFile)
    if ($oldText -ceq $newText) {
        return [pscustomobject]@{ Status = 'unchanged'; Detail = ''; Note = '' }
    }

    # Old file is the base. Collect old definitions and add only definitions
    # that the new bundle introduces and the old file does not define yet.
    $oldDefs = @{}
    foreach ($ln in ($oldText -split "`r?`n")) {
        if ($ln -match '^\s*(%[A-Za-z0-9_]+)\s*=(.*)$') {
            $name = $Matches[1]
            $val = ($Matches[2] -replace "\s*'.*$", '').Trim()
            $oldDefs[$name.ToUpperInvariant()] = @{ Name = $name; Value = $val }
        }
    }

    $newBody = @(Get-BodyLines $newText)
    $addLines = New-Object System.Collections.ArrayList
    $addedNames = New-Object System.Collections.ArrayList
    $differentNames = New-Object System.Collections.ArrayList
    $seenNew = @{}
    foreach ($ln in $newBody) {
        if ($ln -notmatch '^\s*(%[A-Za-z0-9_]+)\s*=(.*)$') { continue }
        $name = $Matches[1]
        if ($name -ieq '%WINEXTRA_INC') { continue }
        $key = $name.ToUpperInvariant()
        if ($seenNew.ContainsKey($key)) { continue }
        $seenNew[$key] = $true
        $newVal = ($Matches[2] -replace "\s*'.*$", '').Trim()
        if ($oldDefs.ContainsKey($key)) {
            if ($oldDefs[$key].Value -ine $newVal) {
                if (-not ($differentNames -contains $oldDefs[$key].Name)) {
                    [void]$differentNames.Add($oldDefs[$key].Name)
                }
            }
            continue
        }
        [void]$addLines.Add($ln.TrimEnd())
        [void]$addedNames.Add($name)
    }

    $oldEol = if ($oldText.Contains("`r`n")) { "`r`n" } else { "`n" }
    $outText = $oldText
    $noEndif = $false
    if ($addLines.Count -gt 0) {
        $lines = New-Object System.Collections.ArrayList
        foreach ($ln in ($oldText -split "`r?`n")) { [void]$lines.Add($ln) }
        $endifIdx = -1
        for ($i = $lines.Count - 1; $i -ge 0; $i--) {
            if ($lines[$i] -match '^\s*#ENDIF\b') { $endifIdx = $i; break }
        }
        if ($endifIdx -lt 0) {
            $noEndif = $true
        } else {
            $insert = New-Object System.Collections.ArrayList
            if ($endifIdx -gt 0 -and -not [string]::IsNullOrWhiteSpace($lines[$endifIdx - 1])) {
                [void]$insert.Add('')
            }
            foreach ($ln in $addLines) { [void]$insert.Add($ln) }
            [void]$insert.Add('')
            $lines.InsertRange($endifIdx, $insert)
            $outText = ($lines -join $oldEol)
        }
    }

    if ($outText -ceq $newText) {
        return [pscustomobject]@{ Status = 'unchanged'; Detail = ''; Note = '' }
    }

    if ($outText -ceq $oldText) {
        # Preserve the old file byte-for-byte when no bundled lines were added.
        Copy-Item -LiteralPath $OldFile -Destination $NewFile -Force
    } else {
        $bytes = [IO.File]::ReadAllBytes($OldFile)
        $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
        $enc = New-Object System.Text.UTF8Encoding($hasBom)
        [IO.File]::WriteAllText($NewFile, $outText, $enc)
    }

    $note = ''
    if ($noEndif) {
        $detail = 'WinExtra.inc (copied; no #ENDIF guard)'
        $note = 'WinExtra.inc has no #ENDIF guard; copied old file without bundled definitions: ' + ($addedNames -join ', ')
    } else {
        if ($addedNames.Count -gt 0) {
            $detail = 'migrated WinExtra.inc; added bundled definitions: ' + ($addedNames -join ', ')
        } else {
            $detail = 'migrated WinExtra.inc (kept existing file)'
        }
        if ($differentNames.Count -gt 0) {
            $note = 'WinExtra.inc kept existing definition values that differ from the bundle: ' + ($differentNames -join ', ')
        }
    }
    return [pscustomobject]@{ Status = 'changed'; Detail = $detail; Note = $note }
}

if (-not (Test-Path -LiteralPath $newOverlay -PathType Container)) {
    New-Item -ItemType Directory -Path $newOverlay -Force | Out-Null
}

$changed = New-Object System.Collections.ArrayList
$notes = New-Object System.Collections.ArrayList

# WinExtra.inc keeps the old user file as its base so every user edit survives;
# definitions newly added by this release are inserted before #ENDIF.
$oldWinExtra = Join-Path $oldOverlay 'WinExtra.inc'
$newWinExtra = Join-Path $newOverlay 'WinExtra.inc'
if (Test-Path -LiteralPath $oldWinExtra -PathType Leaf) {
    if (-not (Test-Path -LiteralPath $newWinExtra -PathType Leaf)) {
        Copy-Item -LiteralPath $oldWinExtra -Destination $newWinExtra -Force
        [void]$changed.Add('WinExtra.inc (copied)')
    } else {
        $merged = Merge-WinExtraFile -OldFile $oldWinExtra -NewFile $newWinExtra
        if ($merged.Status -eq 'changed') {
            [void]$changed.Add($merged.Detail)
            if ($merged.Note) { [void]$notes.Add($merged.Note) }
        }
    }
}

# Any other files under include\PB64Basic are user files: carry them over.
$oldFiles = @(Get-ChildItem -LiteralPath $oldOverlay -Recurse -File -ErrorAction SilentlyContinue)
foreach ($f in $oldFiles) {
    $rel = $f.FullName.Substring($oldOverlay.Length).TrimStart('\')
    if ($rel -ieq 'WinExtra.inc') { continue }
    $dest = Join-Path $newOverlay $rel
    $destParent = Split-Path -Parent $dest
    if ($destParent -and -not (Test-Path -LiteralPath $destParent -PathType Container)) {
        New-Item -ItemType Directory -Path $destParent -Force | Out-Null
    }
    $same = $false
    if (Test-Path -LiteralPath $dest -PathType Leaf) {
        try {
            $h1 = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
            $h2 = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
            $same = ($h1 -eq $h2)
        } catch { $same = $false }
    }
    if (-not $same) {
        Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
        [void]$changed.Add($rel)
    }
}

if ($changed.Count -gt 0) {
    Write-Output "[OK] previous PB64Basic install found: $oldRoot"
    Write-Output ("[OK] copied user overlay files from previous install: " + ($changed -join '; '))
    foreach ($n in $notes) { Write-Output "[WARN] $n" }
    exit 0
}

if ($notes.Count -gt 0) {
    Write-Output "[OK] previous PB64Basic install found: $oldRoot"
    foreach ($n in $notes) { Write-Output "[WARN] $n" }
    exit 0
}

if (-not $QuietIfMissing) {
    Write-Output "[OK] previous PB64Basic install found: $oldRoot"
    Write-Output '[OK] user overlay files are already up to date - nothing to copy.'
}
exit 0