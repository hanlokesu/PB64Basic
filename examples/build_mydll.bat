@echo off
rem batch276: one-click build of the official MyDLL sample pair.
rem Every x64 source is ported first (tools\pbabi64.py port); the original .bas
rem is never modified.  Builds batch276_MyDLL.dll + batch276_MyDLL.lib (names
rem match DECLARE ... LIB "batch276_MyDLL.DLL" in batch276_testDLL.bas), then
rem links batch276_testDLL_x64.exe.
rem Usage: run inside the examples folder, or from the repo root.
setlocal EnableExtensions
cd /d "%~dp0"
set "FC=..\target\release\PB64Basic.exe"
if not exist "%FC%" set "FC=target\release\PB64Basic.exe"
if not exist "%FC%" (
    echo [ERROR] PB64Basic.exe not found. Build it first: cargo build --release -p pbcompiler
    exit /b 1
)

set "PY="
where py >nul 2>nul && set "PY=py -3"
if not defined PY where python >nul 2>nul && set "PY=python"
if not defined PY (
    echo [ERROR] Python 3 is required for the x64 ABI port step.
    echo         Install Python 3, or run ..\tools\pbabi64.py manually.
    exit /b 2
)

echo [1/2] Porting and building batch276_MyDLL.dll + batch276_MyDLL.lib ...
set "PDIR=%TEMP%\pb64_port\batch276_MyDLL"
if exist "%PDIR%" rd /s /q "%PDIR%"
%PY% "..\tools\pbabi64.py" port batch276_MyDLL.bas --out-dir "%PDIR%"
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
%PY% "..\tools\pbabi64.py" port batch276_testDLL.bas --out-dir "%PDIR%"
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
