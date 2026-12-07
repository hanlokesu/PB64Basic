param(
  [Parameter(Mandatory=$true)][string]$IniPath,
  [string]$PbwinExe = '',
  [string]$PbwinInc = ''
)
$ErrorActionPreference = 'Stop'

# JK-IDE writes its ini in the system ANSI codepage (WritePrivateProfileStringA),
# so a Chinese folder such as D:\工具\JK must stay in that codepage.  Reading
# with Get-Content / writing with UTF8 silently converts it and the path turns
# into mojibake the next time JK-IDE reads it (HAN 2026-12-07).  Keep the file's
# original encoding: honour a UTF-8 BOM if present, otherwise use ANSI.
$iniEnc = [System.Text.Encoding]::Default
if (Test-Path -LiteralPath $IniPath) {
  $probe = [System.IO.File]::ReadAllBytes($IniPath)
  if ($probe.Length -ge 3 -and $probe[0] -eq 0xEF -and $probe[1] -eq 0xBB -and $probe[2] -eq 0xBF) {
    $iniEnc = New-Object System.Text.UTF8Encoding($true)
  }
}
function Read-IniLines {
  param([string]$Path)
  $list = [System.Collections.Generic.List[string]]([System.IO.File]::ReadAllLines($Path, $iniEnc))
  return ,$list   # comma keeps the List intact; without it PowerShell unrolls it into Object[]
}
function Write-IniLines {
  param([string]$Path, [System.Collections.Generic.List[string]]$Lines)
  [System.IO.File]::WriteAllLines($Path, $Lines, $iniEnc)
}

function Get-IniValue {
  param([string[]]$Lines, [string]$Section, [string]$Key)
  $sec = ''
  foreach ($ln in $Lines) {
    if ($ln -match '^\s*\[(.+)\]\s*$') { $sec = $matches[1]; continue }
    if ($sec -ieq $Section -and $ln -match ('^\s*' + [regex]::Escape($Key) + '\s*=\s*(.*)$')) {
      return $matches[1].Trim()
    }
  }
  return ''
}

function Set-IniValue {
  param([System.Collections.Generic.List[string]]$Lines, [string]$Section, [string]$Key, [string]$Value)
  $sec = ''
  $lastInSection = -1
  for ($i = 0; $i -lt $Lines.Count; $i++) {
    if ($Lines[$i] -match '^\s*\[(.+)\]\s*$') {
      $sec = $matches[1]
      continue
    }
    if ($sec -ieq $Section) {
      $lastInSection = $i
      if ($Lines[$i] -match ('^\s*' + [regex]::Escape($Key) + '\s*=')) {
        $Lines[$i] = $Key + '=' + $Value
        return $true
      }
    }
  }
  if ($lastInSection -ge 0) {
    $Lines.Insert($lastInSection + 1, $Key + '=' + $Value)
    return $true
  }
  if ($Lines.Count -gt 0 -and $Lines[$Lines.Count - 1].Trim() -ne '') { $Lines.Add('') }
  $Lines.Add('[' + $Section + ']')
  $Lines.Add($Key + '=' + $Value)
  return $true
}

# ---- JK-IDE.ini: editor behaviour -------------------------------------------------
# ConstructAutocompletion inserts END IF / END SUB / END FUNCTION (and, with
# ShowSepLines, the '*** separator banners) while typing.  Both rewrite the
# buffer, which looks like "the editor changed my code".  Force plain typing.
$changed = $false
if (Test-Path -LiteralPath $IniPath) {
  $lines = Read-IniLines $IniPath
  # ReloadFilesAtStartup=1 lets JK-IDE reopen the last file set natively.
  # The old external JK_Restore helper re-opened the same files during startup
  # and killed the process with 0xC000041D / 0xC00000FD (HAN 2026-12-07).
  Set-IniValue $lines 'Editor options' 'ReloadFilesAtStartup' '1' | Out-Null
  Set-IniValue $lines 'Editor options' 'ConstructAutocompletion' '0' | Out-Null
  Set-IniValue $lines 'Editor options' 'ShowSepLines' '0' | Out-Null
  # Repair values JK-IDE leaves behind after a forced kill (HAN 2026-12-07).
  # Absurd numbers in these keys made the JK-IDE 2.5 license check fail with
  # "Untrapped Error #70 (Permission denied) ... JKB_LICE" on every start.
  foreach ($kv in @(
      @('Update','Recovery','1'),
      @('Editor options','LastError','0'),
      @('Editor options','Sync','0'),
      @('Windows','XOffset','0'),
      @('Windows','Output','0'),
      @('Windows','Find','0'),
      @('Windows','ToDo','0'))) {
    Set-IniValue $lines $kv[0] $kv[1] $kv[2] | Out-Null
  }
  # Drop session entries whose stored stamp is 0.  JK-IDE treats those as
  # "changed by another application" and asks on every single start.
  $inFileSet = $false
  $fileNo = 0
  $rebuilt = New-Object System.Collections.Generic.List[string]
  foreach ($ln in $lines) {
    if ($ln -match '^\s*\[(.+)\]\s*$') { $inFileSet = ($matches[1] -ieq 'File set') }
    if ($inFileSet -and $ln -match '^File \d+=') {
      if ($ln -match '\|0+\|\s*0+\s*$') { continue }
      $fileNo++
      $rebuilt.Add(('File ' + $fileNo + '=' + ($ln -replace '^File \d+=', '')))
      continue
    }
    $rebuilt.Add($ln)
  }
  $lines = $rebuilt
  Write-IniLines $IniPath $lines
  $changed = $true
}

# ---- JK-IDE.ini: bridge the empty PBWin 9 slot -------------------------------------
# Sources that start with "#Compiler PBWin 9, PBWin 10" fail with
# "No PBWIN 9 Compiler specified" when that slot is empty, even though the
# source accepts PBWin 10.  Fill the slot only when the user left it empty.
# PBWINPath9 and PBIncPath2 live in JK-IDE.ini ([Compiler options]); JKIDE.ini
# only holds the addon's Compilers-menu paths and is not touched here.
if ((Test-Path -LiteralPath $IniPath) -and $PbwinExe -ne '') {
  $jlines = Read-IniLines $IniPath
  $p9 = Get-IniValue $jlines 'Compiler options' 'PBWINPath9'
  if ($p9 -eq '') {
    Set-IniValue $jlines 'Compiler options' 'PBWINPath9' $PbwinExe | Out-Null
    Write-Output ('[OK] JK-IDE.ini: PBWINPath9 bridged to ' + $PbwinExe)
  }
  if ($PbwinInc -ne '') {
    $i9 = Get-IniValue $jlines 'Compiler options' 'PBIncPath2'
    if ($i9 -eq '') {
      Set-IniValue $jlines 'Compiler options' 'PBIncPath2' $PbwinInc | Out-Null
      Write-Output ('[OK] JK-IDE.ini: PBIncPath2 bridged to ' + $PbwinInc)
    }
  }
  Write-IniLines $IniPath $jlines
}

if (-not $changed) { exit 2 }
exit 0
