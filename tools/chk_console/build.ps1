# Build the console-aware PB64Basic wrapper.
# Run from the repository root or from this folder:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\chk_console\build.ps1
param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
)
$ErrorActionPreference = "Stop"
$env:PATH = "$env:USERPROFILE\.cargo\bin;C:\Program Files\LLVM\bin;" + $env:PATH
$src = Join-Path $PSScriptRoot "chk_console.rs"
$out = Join-Path $RepoRoot "CHK_CONSOLE.EXE"
& rustc -O -C panic=abort -C strip=symbols -C target-feature=+crt-static `
    --edition 2021 $src -o $out
if ($LASTEXITCODE -ne 0) { throw "rustc failed with exit code $LASTEXITCODE" }
Write-Host "Built: $out"
