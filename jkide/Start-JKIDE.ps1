param(
    [switch]$SetOnly
)
$ErrorActionPreference = 'Stop'

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ini = Join-Path $dir 'JK-IDE.ini'

# JK-IDE writes this ini through the ANSI Win32 API.  Keep its existing
# encoding: honour a UTF-8 BOM if present, otherwise use the system ANSI
# codepage.  Get-Content/Set-Content would silently rewrite non-ASCII paths.
$enc = [System.Text.Encoding]::Default
if (Test-Path -LiteralPath $ini) {
    $probe = [System.IO.File]::ReadAllBytes($ini)
    if ($probe.Length -ge 3 -and $probe[0] -eq 0xEF -and $probe[1] -eq 0xBB -and $probe[2] -eq 0xBF) {
        $enc = New-Object System.Text.UTF8Encoding($true)
    }
}

function Set-IniValue {
    param(
        [System.Collections.Generic.List[string]]$Lines,
        [string]$Section,
        [string]$Key,
        [string]$Value
    )
    $inSection = $false
    $lastInSection = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        $ln = $Lines[$i]
        if ($ln -match '^\s*\[(.+)\]\s*$') {
            $inSection = ($matches[1] -ieq $Section)
        } elseif ($inSection -and $ln -match ('^\s*' + [regex]::Escape($Key) + '\s*=')) {
            $Lines[$i] = $Key + '=' + $Value
            return
        }
        if ($inSection) { $lastInSection = $i }
    }
    if ($lastInSection -ge 0) {
        $Lines.Insert($lastInSection + 1, $Key + '=' + $Value)
        return
    }
    if ($Lines.Count -gt 0 -and $Lines[$Lines.Count - 1].Trim() -ne '') { $Lines.Add('') }
    $Lines.Add('[' + $Section + ']')
    $Lines.Add($Key + '=' + $Value)
}

if (Test-Path -LiteralPath $ini) {
    $lines = [System.Collections.Generic.List[string]]([System.IO.File]::ReadAllLines($ini, $enc))
    Set-IniValue $lines 'Editor options' 'ConstructAutocompletion' '0'
    Set-IniValue $lines 'Editor options' 'ShowSepLines' '0'
    [System.IO.File]::WriteAllLines($ini, $lines, $enc)
}

if ($SetOnly) { exit 0 }

$running = Get-Process JK-IDE -ErrorAction SilentlyContinue
if ($running) { exit 0 }

$ide = Join-Path $dir 'JK-IDE.exe'
if (-not (Test-Path -LiteralPath $ide)) { throw "JK-IDE.exe not found: $ide" }
$proc = Start-Process -FilePath $ide -WorkingDirectory $dir -PassThru
Start-Sleep -Milliseconds 800
if ($proc.HasExited) { exit 1 }

$restore = Join-Path $dir 'JK_Restore.exe'
if (Test-Path -LiteralPath $restore) {
    Start-Process -FilePath $restore -ArgumentList 'ERRWATCH' -WorkingDirectory $dir
}
