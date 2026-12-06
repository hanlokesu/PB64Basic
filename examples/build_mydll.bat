@echo off
rem batch276: one-click build of the official MyDLL sample pair.
rem Every x64 source is ported first (bundled tools\pbabi64.exe, or the Python
rem helper as a source-checkout fallback); the original .bas is never modified.
rem Builds batch276_MyDLL.dll + batch276_MyDLL.lib (names match
rem DECLARE ... LIB "batch276_MyDLL.DLL" in batch276_testDLL.bas), then links
rem batch276_testDLL_x64.exe.
rem Usage: run inside the examples folder, or from the repo root.
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"
set "FC=..\target\release\PB64Basic.exe"
if not exist "%FC%" set "FC=target\release\PB64Basic.exe"
if not exist "%FC%" (
    echo [ERROR] PB64Basic.exe not found. Build it first: cargo build --release -p pbcompiler
    exit /b 1
)

set "PORT_EXE=..\tools\pbabi64.exe"
set "PORT_CMD="
if exist "%PORT_EXE%" (
    set "PORT_CMD="%PORT_EXE%""
) else (
    set "PY="
    where py >nul 2>nul && set "PY=py -3"
    if not defined PY where python >nul 2>nul && set "PY=python"
    if not defined PY (
        echo [ERROR] pbabi64.exe not found and Python 3 is unavailable.
        echo         Rebuild tools\pbabi64.exe or install Python 3.
        exit /b 2
    )
    set "PORT_CMD=!PY! "..\tools\pbabi64.py""
)

echo [1/2] Porting and building batch276_MyDLL.dll + batch276_MyDLL.lib ...
set "PDIR=%TEMP%\pb64_port\batch276_MyDLL"
if exist "%PDIR%" rd /s /q "%PDIR%"
%PORT_CMD% port batch276_MyDLL.bas --out-dir "%PDIR%"
if errorlevel 1 (
    echo [ERROR] ABI port failed for batch276_MyDLL.bas.
    exit /b 1
)
"%FC%" build "%PDIR%\batch276_MyDLL.pb64.bas" -o batch276_MyDLL.dll --target x86_64-pc-windows-msvc --runtime-lib ..\pb_runtime_x64.obj --include-dir "%PDIR%" --include-dir "%CD%"
if errorlevel 1 (
    echo [ERROR] DLL build failed.
    exit /b 1
)

echo [2/2] Porting and linking batch276_testDLL_x64.exe ...
set "PDIR=%TEMP%\pb64_port\batch276_testDLL"
if exist "%PDIR%" rd /s /q "%PDIR%"
%PORT_CMD% port batch276_testDLL.bas --out-dir "%PDIR%"
if errorlevel 1 (
    echo [ERROR] ABI port failed for batch276_testDLL.bas.
    exit /b 1
)
"%FC%" build "%PDIR%\batch276_testDLL.pb64.bas" -o batch276_testDLL_x64.exe --exe --target x86_64-pc-windows-msvc --runtime-lib ..\pb_runtime_x64.obj --include-dir "%PDIR%" --include-dir "%CD%"
if errorlevel 1 (
    echo [ERROR] TestDLL build failed.
    exit /b 1
)
echo OK - batch276_MyDLL.dll, batch276_MyDLL.lib, batch276_testDLL_x64.exe written.
echo Run:  batch276_testDLL_x64.exe (loads batch276_MyDLL.dll from its folder; MSGBOX pops up).
