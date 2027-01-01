@echo off
set "PB64_FIRST_ARG=%~1"
rem compile.bat - one-click x64 build with the required ABI port step.
rem Usage: compile.bat [source.bas] [extra include dir]
rem
rem Every build runs the ABI port step first.  The released package ships
rem tools\pbabi64.exe so users do not need Python; source checkouts without the
rem exe fall back to tools\pbabi64.py plus Python 3.  The tool writes a
rem .pb64.bas copy plus a .abi64-report.txt; the original .bas is never modified.
setlocal EnableExtensions EnableDelayedExpansion
set "BAS=%~1"
if "%BAS%"=="" set "BAS=%~dp0examples\hello.bas"
if not exist "%BAS%" (
    echo [ERROR] Source not found: %BAS%
    call :maybe_pause
    exit /b 2
)

rem Derive output names from the effective source, not from argument 1.
rem With no argument BAS defaults to the script's examples\hello.bas, while
rem %~dp1/%~n1 would be empty and the old script tried to build \.pb64.bas.
rem The script-relative default also works when called from another directory.
for %%F in ("%BAS%") do (
    set "SRCDIR=%%~dpF"
    set "STEM=%%~nF"
)
if "%SRCDIR:~-1%"=="\" set "SRCDIR=%SRCDIR:~0,-1%"
set "PORTDIR=%TEMP%\pb64_port\%STEM%"
set "PORTED=%PORTDIR%\%STEM%.pb64.bas"
set "OUTEXE=%SRCDIR%\%STEM%_x64.exe"

rem Prefer the bundled pbabi64.exe so command-line users do not need Python.
rem Source checkouts without the exe fall back to Python 3.
set "PORT_EXE=%~dp0tools\pbabi64.exe"
if not exist "%PORT_EXE%" set "PORT_EXE=%~dp0pbabi64.exe"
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
        call :maybe_pause
        exit /b 2
    )
    set "PORT_CMD=!PY! "%~dp0tools\pbabi64.py""
)

rem The released package ships CHK_CONSOLE.EXE.  It scans the source for PRINT
rem and adds --console when no #CONSOLE ON/OFF directive is present, then
rem forwards every other argument to the real PB64Basic.exe.
set "PB64=%~dp0CHK_CONSOLE.EXE"
if not exist "%PB64%" set "PB64=%~dp0PB64Basic.exe"
if not exist "%PB64%" set "PB64=%~dp0target\release\PB64Basic.exe"
if not exist "%PB64%" set "PB64=PB64Basic.exe"
rem A source checkout keeps the real compiler in target\release while the
rem wrapper sits in the repo root.  The package has PB64Basic.exe next to the
rem wrapper, so this override is only needed for source checkouts.
if exist "%~dp0CHK_CONSOLE.EXE" if not exist "%~dp0PB64Basic.exe" if exist "%~dp0target\release\PB64Basic.exe" set "PB64BASIC_REAL_EXE=%~dp0target\release\PB64Basic.exe"
set "RUNTIME=%~dp0pb_runtime_x64.obj"
if not exist "%RUNTIME%" set "RUNTIME=pb_runtime_x64.obj"

if exist "%PORTDIR%" rd /s /q "%PORTDIR%"
%PORT_CMD% port "%BAS%" --out-dir "%PORTDIR%"
if errorlevel 1 (
    echo.
    echo [ERROR] ABI port failed; the original source was not changed.
    call :maybe_pause
    exit /b 1
)

set "INCDIR="
if not "%~2"=="" set "INCDIR=--include-dir "%~2""
"%PB64%" build "%PORTED%" -o "%OUTEXE%" --exe --target x86_64-pc-windows-msvc --runtime-lib "%RUNTIME%" --include-dir "%PORTDIR%" --include-dir "%SRCDIR%" %INCDIR%
if errorlevel 1 (
    echo.
    echo COMPILE FAILED - see "%OUTEXE%.unimplemented.log" if present
    call :maybe_pause
    exit /b 1
)
echo.
echo COMPILE OK - x64 .exe: "%OUTEXE%"
echo Port report: "%PORTDIR%\%STEM%.abi64-report.txt"
echo Original source unchanged: "%BAS%"
call :maybe_pause
exit /b 0

:maybe_pause
rem Keep the window open for a double-click launch, but never block a script
rem or a command-line user with arguments.  Set PB64_NO_PAUSE=1 to force no pause.
if defined PB64_NO_PAUSE exit /b 0
if defined PB64_FIRST_ARG exit /b 0
pause
exit /b 0
