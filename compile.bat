@echo off
rem compile.bat - one-click x64 build with the required ABI port step.
rem Usage: compile.bat [source.bas] [extra include dir]
rem
rem Every build runs tools\pbabi64.py port first.  The tool writes a .pb64.bas
rem copy plus a .abi64-report.txt; the original .bas is never modified.
setlocal EnableExtensions
set "BAS=%~1"
if "%BAS%"=="" set "BAS=examples\hello.bas"
if not exist "%BAS%" (
    echo [ERROR] Source not found: %BAS%
    call :maybe_pause
    exit /b 2
)

set "SRCDIR=%~dp1"
if "%SRCDIR:~-1%"=="\" set "SRCDIR=%SRCDIR:~0,-1%"
set "STEM=%~n1"
set "PORTDIR=%TEMP%\pb64_port\%STEM%"
set "PORTED=%PORTDIR%\%STEM%.pb64.bas"
set "OUTEXE=%SRCDIR%\%STEM%_x64.exe"

rem Locate Python 3.  The py launcher is preferred; python.exe is the fallback.
set "PY="
where py >nul 2>nul && set "PY=py -3"
if not defined PY where python >nul 2>nul && set "PY=python"
if not defined PY (
    echo [ERROR] Python 3 is required for the x64 ABI port step.
    echo         Install Python 3, or run tools\pbabi64.py manually.
    call :maybe_pause
    exit /b 2
)

set "PB64=%~dp0PB64Basic.exe"
if not exist "%PB64%" set "PB64=%~dp0target\release\PB64Basic.exe"
if not exist "%PB64%" set "PB64=PB64Basic.exe"
set "RUNTIME=%~dp0pb_runtime_x64.obj"
if not exist "%RUNTIME%" set "RUNTIME=pb_runtime_x64.obj"

if exist "%PORTDIR%" rd /s /q "%PORTDIR%"
%PY% "%~dp0tools\pbabi64.py" port "%BAS%" --out-dir "%PORTDIR%"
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
rem or a command-line user.  Set PB64_NO_PAUSE=1 to force no pause.
if defined PB64_NO_PAUSE exit /b 0
echo "%cmdcmdline%" | find /i "%~nx0" >nul
if not errorlevel 1 pause
exit /b 0
