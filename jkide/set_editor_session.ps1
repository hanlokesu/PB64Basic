param([Parameter(Mandatory=$true)][string]$IniPath)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $IniPath)) { exit 0 }

$lines = [System.Collections.Generic.List[string]](Get-Content -LiteralPath $IniPath)
$section = ''
$found = $false
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^\s*\[(.+)\]\s*$') {
        $section = $matches[1]
        continue
    }
    if ($section -ieq 'Editor options' -and $lines[$i] -match '^\s*ReloadFilesAtStartup\s*=') {
        $lines[$i] = 'ReloadFilesAtStartup=0'
        $found = $true
        break
    }
}
if (-not $found) {
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[Editor options\]\s*$') {
            $lines.Insert($i + 1, 'ReloadFilesAtStartup=0')
            $found = $true
            break
        }
    }
}
if (-not $found) { exit 2 }
[System.IO.File]::WriteAllLines($IniPath, $lines, (New-Object System.Text.UTF8Encoding($false)))
exit 0