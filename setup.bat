@echo off
setlocal
set "PB64_REPO=%~dp0"
if "%PB64_REPO:~-1%"=="\" set "PB64_REPO=%PB64_REPO:~0,-1%"
set "PB64_INCLUDE=%~1"
"%SystemRoot%\System32\chcp.com" 65001 >nul
title PB64Basic Setup
echo ==================================================
echo   PB64Basic - One-click Setup
echo ==================================================
echo.
echo This script checks and installs, in this order:
echo   1. Visual C++ Build Tools (MSVC)  REQUIRED for linking, ~2-4 GB download
echo   2. Rust toolchain                 (source builds only)
echo   3. LLVM / Clang                   REQUIRED for compiling, ~500 MB download
echo   4. Windows SDK                    REQUIRED for Windows headers
echo   5. Lets you choose the Windows API include folder (licensed PB, bundled or skip)
echo   6. Builds PB64Basic, or uses the prebuilt files already in this ZIP
echo   7. Android build toolchain        (optional, ~1.3 GB download)
echo   8. PB64Basic IDE                  (optional editor and shortcuts)
echo.
echo WHAT WILL HAPPEN:
echo   - Windows may ask for permission. Click YES.
echo   - The script downloads and installs only what is missing.
echo   - If PB64Basic.exe and both runtime .obj files are already here,
echo     the Rust/source build is skipped. MSVC is still installed because
echo     every program you compile later needs link.exe.
echo   - Do not close this window until you see "Setup finished".
echo   - On a brand-new machine this can take 10-30 minutes.
echo.
echo Optional: pass a PowerBASIC install root or WinAPI folder as the first argument,
echo for example: setup.bat "C:\PBWin10" or setup.bat "C:\PBWin10\WINAPI"
echo Licensed PowerBASIC headers are never copied or redistributed by PB64Basic.
echo This package also includes Windows API Headers III v. 1.07 (Jose Roca,
echo unmodified, with the author's permission). Setup shows a numbered list of
echo every detected PowerBASIC copy plus the bundled headers; you choose freely
echo ([1]..[n], [0] = skip, or type a folder path), and the choice is saved to
echo PB64Basic.ini so PB64Basic.exe uses that folder on every build.
echo.
echo NOTE: If a Windows UAC prompt appears, click YES to
echo allow the installers to run.
echo.
pause
set "ANDROIDDO=N"
set "SETUP_RC=0"
echo.
echo ==================================================
echo   Optional: Android build toolchain
echo ==================================================
echo This installs JDK 17, Gradle 8.14.3, Android command-line tools,
echo platform-tools, platforms/build-tools 34/35 and NDK r27c.
echo It downloads about 1.3 GB and needs at least 4.6 GB free
echo (about 3 GB installed plus download and working space).
echo Android Studio, the emulator and system images are NOT installed.
echo.
echo Android is NOT needed to compile normal Windows programs.
echo If you do not need to build Android APK files, answer N.
echo Type Y to install, anything else to skip.
set /p "ANDROIDDO=Install Android build toolchain? (Y/N): "
if defined PB64_INCLUDE (
  if /I "%ANDROIDDO%"=="Y" (
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1" -IncludeDir "%PB64_INCLUDE%" -Android
  ) else (
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1" -IncludeDir "%PB64_INCLUDE%"
  )
) else (
  if /I "%ANDROIDDO%"=="Y" (
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1" -Android
  ) else (
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
  )
)
if errorlevel 1 set "SETUP_RC=1"
echo.
echo ==================================================
echo   Carrying user overlay files from a previous install
echo ==================================================
rem A previous PB64Basic install (found through JK-IDE's old Pb64Exe/Pb64Cwd,
rem the cached JK-IDE folder, or the closest older sibling PB64Basic-* folder)
rem may contain user edits such as custom definitions in
rem include\PB64Basic\WinExtra.inc. Copy/merge them into this new folder. If
rem no previous install exists (first-time user), keep bundled files untouched.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\migrate_user_overlay.ps1" -NewRoot "%PB64_REPO%"
if errorlevel 1 (
    echo [WARN] Could not migrate user overlay files from a previous install.
    set "SETUP_RC=1"
)
echo.
echo ==================================================
echo   Optional: JK-IDE integration (Compilers menu)
echo ==================================================
echo This installs the PB64Basic Compilers menu into JK-IDE so you can
echo compile the active file with PBWin 10 / PB64Basic / PBXB64 / Android APK.
echo Type Y to install, anything else to skip.
set /p "JKDO=Install JK-IDE integration? (Y/N): "
if /I not "%JKDO%"=="Y" goto :skip_jk
rem Look for JK-IDE on every local drive. The old check only looked at
rem "%ProgramFiles(x86)%\JK-IDE" and "C:\PBWin10\JK-IDE", so a normal install
rem such as D:\JK-IDE was reported as "JK-IDE not found".
echo Searching for JK-IDE on all local drives...
set "JKIDE_DIR="
set "JKIDE_COUNT=0"
set "JK_TMP=%TEMP%\pb64_jkide_dir.txt"
if exist "%JK_TMP%" del "%JK_TMP%" >nul 2>nul
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\find_jkide.ps1" > "%JK_TMP%" 2>nul
if not exist "%JK_TMP%" goto :jk_ask_dir
for /f %%C in ('type "%JK_TMP%" ^| "%SystemRoot%\System32\find.exe" /c /v ""') do set "JKIDE_COUNT=%%C"
if "%JKIDE_COUNT%"=="0" goto :jk_not_found
if "%JKIDE_COUNT%"=="1" goto :jk_pick_one

rem Several installs: list them, best first, and let the user choose.
rem Option 0 installs a separate JK-IDE copy instead of modifying an
rem existing one. This is deliberate: an existing working IDE must never be
rem overwritten just because setup was re-run.
echo Multiple JK-IDE installations were found:
"%SystemRoot%\System32\findstr.exe" /n "^" "%JK_TMP%"
echo   0 = install a NEW JK-IDE copy (leave the installs above untouched)
set "JK_PICK="
set /p "JK_PICK=Which one should be used? [1], 0 = new install: "
if not defined JK_PICK set "JK_PICK=1"
if "%JK_PICK%"=="0" goto :jk_new_install
if /I "%JK_PICK%"=="N" goto :jk_new_install
for /f "delims=0123456789" %%A in ("%JK_PICK%") do set "JK_PICK=1"
set /a JK_SKIP=JK_PICK-1
if %JK_SKIP% LSS 1 set "JK_SKIP=0"
if %JK_SKIP% GEQ %JKIDE_COUNT% set "JK_SKIP=0"
if "%JK_SKIP%"=="0" goto :jk_pick_first
set "JKIDE_DIR="
for /f "usebackq skip=%JK_SKIP% delims=" %%L in ("%JK_TMP%") do if not defined JKIDE_DIR set "JKIDE_DIR=%%L"
goto :jk_pick_after

:jk_pick_first
set /p "JKIDE_DIR=" < "%JK_TMP%"

:jk_pick_after
if not defined JKIDE_DIR goto :jk_not_found
if not exist "%JKIDE_DIR%\jk-ide.exe" goto :jk_not_found
del "%JK_TMP%" >nul 2>nul
if not exist "%LOCALAPPDATA%\PB64Basic" md "%LOCALAPPDATA%\PB64Basic" >nul 2>nul
> "%LOCALAPPDATA%\PB64Basic\jkide_dir.txt" echo %JKIDE_DIR%
goto :jkdir_ok

:jk_pick_one
set /p "JKIDE_DIR=" < "%JK_TMP%"
echo Found: %JKIDE_DIR%
set "JK_ONE="
set /p "JK_ONE=Use this JK-IDE? [Y], N = install a new copy: "
if /I "%JK_ONE%"=="N" goto :jk_new_install
del "%JK_TMP%" >nul 2>nul
if not defined JKIDE_DIR goto :jk_ask_dir
if not exist "%JKIDE_DIR%\jk-ide.exe" goto :jk_ask_dir
goto :jkdir_ok

:jk_not_found
del "%JK_TMP%" >nul 2>nul

:jk_ask_dir
echo JK-IDE was not found in the usual folders or on any local drive.
set /p "JKIDE_DIR=Enter the folder that contains jk-ide.exe (Enter = download / skip): "
if not defined JKIDE_DIR goto :jk_dl
if exist "%JKIDE_DIR%\jk-ide.exe" goto :jkdir_ok
echo [WARN] jk-ide.exe not found in "%JKIDE_DIR%".
set "JKIDE_DIR="
goto :jk_dl
:jk_new_install
del "%JK_TMP%" >nul 2>nul
:jk_dl
set /p "JKDO2=Download a new JK-IDE copy from the author official site (~43 MB)? (Y/N): "
if /I not "%JKDO2%"=="Y" goto :jkdir_manual
echo Downloading jkb.zip from the author official Dropbox (Juergen Kuehlwein)...
set "JKDL=%TEMP%\jkb_download.zip"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $ua='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36'; try { Invoke-WebRequest -Uri 'https://www.dropbox.com/scl/fi/tc6syg81rcd42u9spefdf/jkb.zip?rlkey=sfsfvic3tm0nim75unuj1ux5y&st=cg1pbwwe&dl=1' -OutFile $env:JKDL -UseBasicParsing -Headers @{'User-Agent'=$ua} } catch { exit 1 }"
if not exist "%JKDL%" (
    echo [ERROR] Download failed. Get JK-IDE manually from the author thread:
    echo http://pump.richheimer.de/showthread.php?tid=120
    echo then re-run this setup.bat and enter its folder.
    goto :skip_jk
)
set /p "JKIDE_DIR=Extract JK-IDE to which folder? (Enter = C:\JK-IDE): "
if "%JKIDE_DIR%"=="" set "JKIDE_DIR=C:\JK-IDE"
if not exist "%JKIDE_DIR%\jk-ide.exe" goto :jk_extract_ok
echo [WARN] "%JKIDE_DIR%" already contains jk-ide.exe.
echo [WARN] Refusing to overwrite an existing install. Choose a new folder.
set /p "JKIDE_DIR=New folder for the second copy (Enter = skip): "
if "%JKIDE_DIR%"=="" goto :skip_jk
if exist "%JKIDE_DIR%\jk-ide.exe" (
    echo [ERROR] That folder also contains jk-ide.exe - skipping.
    goto :skip_jk
)
:jk_extract_ok
if not exist "%JKIDE_DIR%" mkdir "%JKIDE_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; try { Expand-Archive -LiteralPath $env:JKDL -DestinationPath $env:JKIDE_DIR -Force } catch { exit 1 }"
set "JKFOUND="
for /f "delims=" %%F in ('dir /s /b "%JKIDE_DIR%\jk-ide.exe" 2^>nul') do set "JKFOUND=%%F"
if not defined JKFOUND (
    echo [ERROR] jk-ide.exe not found under %JKIDE_DIR% after extraction.
    echo Check the folder manually, then re-run setup.bat and enter the JK-IDE folder.
    goto :skip_jk
)
for %%F in ("%JKFOUND%") do set "JKIDE_DIR=%%~dpF"
if "%JKIDE_DIR:~-1%"=="\" set "JKIDE_DIR=%JKIDE_DIR:~0,-1%"
goto :jkdir_ok
:jkdir_manual
set /p "JKIDE_DIR=Enter the folder that contains jk-ide.exe (Enter = skip): "
if "%JKIDE_DIR%"=="" goto :skip_jk
if not exist "%JKIDE_DIR%\jk-ide.exe" (
    echo [WARN] jk-ide.exe not found in %JKIDE_DIR% - skipping JK-IDE integration.
    goto :skip_jk
)
:jkdir_ok
echo [OK] JK-IDE found: %JKIDE_DIR%
rem Paths that worked before must survive a re-run even when detection fails.
rem The old setup.bat rewrote JKIDE.ini from scratch, so answering "skip" to
rem an undetected compiler blanked Pbxb64Exe/Pbxb64Cwd and broke the
rem Compilers > PBXB64 menu. Read the previous values first and reuse them.
set "OLD_PBWIN="
set "OLD_PB64="
set "OLD_PB64CWD="
set "OLD_PBX="
set "OLD_PB64HELP="
if not exist "%JKIDE_DIR%\JKIDE.ini" goto :old_ini_done
"%SystemRoot%\System32\findstr.exe" /b /i "PbwinExe= Pb64Exe= Pb64Cwd= Pbxb64Exe= Pb64HelpFile=" "%JKIDE_DIR%\JKIDE.ini" > "%TEMP%\pb64_old_ini.txt" 2>nul
if not exist "%TEMP%\pb64_old_ini.txt" goto :old_ini_done
for /f "usebackq tokens=1,* delims==" %%A in ("%TEMP%\pb64_old_ini.txt") do (
    if /i "%%A"=="PbwinExe" set "OLD_PBWIN=%%B"
    if /i "%%A"=="Pb64Exe" set "OLD_PB64=%%B"
    if /i "%%A"=="Pb64Cwd" set "OLD_PB64CWD=%%B"
    if /i "%%A"=="Pbxb64Exe" set "OLD_PBX=%%B"
    if /i "%%A"=="Pb64HelpFile" set "OLD_PB64HELP=%%B"
)
del "%TEMP%\pb64_old_ini.txt" >nul 2>nul
:old_ini_done
rem The first migration pass above ran before JK-IDE was located, so it could
rem only use the cached JK-IDE folder or a sibling install. Use the old path
rem just read from JKIDE.ini as a second chance; the helper is idempotent and
rem stays quiet when no changes are needed.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\migrate_user_overlay.ps1" -NewRoot "%PB64_REPO%" -JkIdeDir "%JKIDE_DIR%" -OldExe "%OLD_PB64%" -OldCwd "%OLD_PB64CWD%" -QuietIfMissing
if errorlevel 1 (
    echo [WARN] Could not migrate user overlay files from a previous install.
    set "SETUP_RC=1"
)
set "ADDON=%JKIDE_DIR%\Addon"
if not exist "%ADDON%" mkdir "%ADDON%"
set "ADDON_FAILED="
rem Replace the loaded DLL first: if JK-IDE is still running Windows locks it,
rem and a failed copy must stop setup instead of reporting success.
copy /Y "%~dp0jkide\userdll.dll" "%JKIDE_DIR%\userdll.dll" >nul
if errorlevel 1 set "ADDON_FAILED=1"
rem JK-IDE 2.5 loads the addon from %JKIDE_DIR%\Addon\, not from the root, so
rem the DLL has to exist in both places or the Compilers menu never appears.
copy /Y "%~dp0jkide\userdll.dll" "%ADDON%\userdll.dll" >nul
if errorlevel 1 set "ADDON_FAILED=1"
if defined ADDON_FAILED goto :jk_addon_failed
copy /Y "%~dp0jkide\User_Setup.bas" "%ADDON%\User_Setup.bas" >nul
if errorlevel 1 set "ADDON_FAILED=1"
copy /Y "%~dp0jkide\User_Code.bas" "%ADDON%\User_Code.bas" >nul
if errorlevel 1 set "ADDON_FAILED=1"
copy /Y "%~dp0jkide\User_Command.bas" "%ADDON%\User_Command.bas" >nul
if errorlevel 1 set "ADDON_FAILED=1"
copy /Y "%~dp0jkide\User_Menu.bas" "%ADDON%\User_Menu.bas" >nul
if errorlevel 1 set "ADDON_FAILED=1"
copy /Y "%~dp0jkide\User_Exit.bas" "%ADDON%\User_Exit.bas" >nul
if errorlevel 1 set "ADDON_FAILED=1"
copy /Y "%~dp0jkide\Userdll.bas" "%ADDON%\Userdll.bas" >nul
if errorlevel 1 set "ADDON_FAILED=1"
copy /Y "%~dp0jkide\JK_Restore.exe" "%JKIDE_DIR%\JK_Restore.exe" >nul
if errorlevel 1 set "ADDON_FAILED=1"
if defined ADDON_FAILED goto :jk_addon_failed
rem A package downloaded from the internet keeps the Mark-of-the-Web on every
rem file.  Windows then shows "Open File - Security Warning" each time
rem JK_Restore.exe is started.  Clear the zone marker for the whole install.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%JKIDE_DIR%' -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue"
if errorlevel 1 echo [WARN] Could not clear the downloaded-file mark on %JKIDE_DIR%.
rem Reset INI values that JK-IDE writes as garbage on exit (Error #70 guard).
if exist "%JKIDE_DIR%\JK_Restore.exe" start "" /wait "%JKIDE_DIR%\JK_Restore.exe" 0 0 "%TEMP%\pb64_no_session.txt" >nul 2>nul
echo [OK] addon sources copied to %ADDON%
echo [OK] addon files updated to the latest version (userdll.dll replaced)
goto :jk_addon_ok
:jk_addon_failed
echo [ERROR] Could not update the JK-IDE addon files in: %JKIDE_DIR%
echo [ERROR] Close JK-IDE completely, then run setup.bat again.
set "SETUP_RC=1"
goto :skip_jk
:jk_addon_ok
rem The addon owns session save/restore. Disable JK-IDE native reload so
rem the old "File modified externally" prompt is never reached. This is
rem done by setup, not by hand, so a fresh install behaves the same.
if exist "%JKIDE_DIR%\JK-IDE.ini" (
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\set_editor_session.ps1" -IniPath "%JKIDE_DIR%\JK-IDE.ini"
    if errorlevel 1 echo [WARN] Could not set ReloadFilesAtStartup=1 in JK-IDE.ini.
    if not errorlevel 1 echo [OK] JK-IDE.ini: ReloadFilesAtStartup=1, ConstructAutocompletion=0, ShowSepLines=0
)
set "PBWIN="
if exist "C:\PBWin10\bin\PBWin.exe" set "PBWIN=C:\PBWin10\bin\PBWin.exe"
if defined PBWIN goto :pbwin_set
if defined OLD_PBWIN if exist "%OLD_PBWIN%" set "PBWIN=%OLD_PBWIN%"
if defined PBWIN goto :pbwin_set
echo.
echo PBWin was not found at the default path C:\PBWin10\bin\PBWin.exe
echo It may be installed in another folder.
set /p "PBWIN_INPUT=Enter the full path to PBWin.exe, or press Enter to skip: "
if not defined PBWIN_INPUT goto :pbwin_skip
if exist "%PBWIN_INPUT%" set "PBWIN=%PBWIN_INPUT%"
if defined PBWIN goto :pbwin_set
echo [WARN] The file "%PBWIN_INPUT%" does not exist - skipping PBWin.
:pbwin_skip
echo [WARN] PBWin not configured - PB.chm/PB.chw will not be copied.
:pbwin_set
set "PB64="
rem Prefer the console-aware wrapper when the release package ships it.  It
rem forwards to the real PB64Basic.exe after adding --console for PRINT sources
rem that have no #CONSOLE directive.  Older packages without the wrapper still
rem fall back to the compiler itself.
if exist "%~dp0CHK_CONSOLE.EXE" set "PB64=%~dp0CHK_CONSOLE.EXE"
if not defined PB64 if exist "%~dp0PB64Basic.exe" set "PB64=%~dp0PB64Basic.exe"
if not defined PB64 if exist "%~dp0target\release\PB64Basic.exe" set "PB64=%~dp0target\release\PB64Basic.exe"
if not defined PB64 if defined OLD_PB64 if exist "%OLD_PB64%" set "PB64=%OLD_PB64%"
set "PBXB64="
set "PBXB64DIR="
set "PBX_INPUT="
if exist "%ProgramFiles(x86)%\PBXB64\PBX-Editor\PBXB64\PBXB64.exe" set "PBXB64=%ProgramFiles(x86)%\PBXB64\PBX-Editor\PBXB64\PBXB64.exe"
if exist "C:\PBWin10\PBXB64\PBX-Editor\PBXB64\PBXB64.exe" set "PBXB64=C:\PBWin10\PBXB64\PBX-Editor\PBXB64\PBXB64.exe"
if not defined PBXB64 for /d %%V in ("%~dp0PBXB64\V*") do if not defined PBXB64 if exist "%%~fV\PBX-Editor\PBXB64\PBXB64.exe" set "PBXB64=%%~fV\PBX-Editor\PBXB64\PBXB64.exe"
if not defined PBXB64 for /d %%V in ("%~dp0..\..\PBXB64\V*") do if not defined PBXB64 if exist "%%~fV\PBX-Editor\PBXB64\PBXB64.exe" set "PBXB64=%%~fV\PBX-Editor\PBXB64\PBXB64.exe"
if not defined PBXB64 if exist "%~dp0PBXB64\PBX-Editor\PBXB64\PBXB64.exe" set "PBXB64=%~dp0PBXB64\PBX-Editor\PBXB64\PBXB64.exe"
if not defined PBXB64 if exist "%~dp0..\..\PBXB64\PBX-Editor\PBXB64\PBXB64.exe" set "PBXB64=%~dp0..\..\PBXB64\PBX-Editor\PBXB64\PBXB64.exe"
if not defined PBXB64 if defined OLD_PBX if exist "%OLD_PBX%" set "PBXB64=%OLD_PBX%"
if defined PBXB64 goto :pbx_set
rem Personal installs often live under C:\Users\<name> (this machine:
rem C:\Users\HANLO\Doubao\...\PBXB64\V6\PBX-Editor\PBXB64).  The fixed paths
rem above cannot see those, so ask the locator to search the user profile.
set "PBX_TMP=%TEMP%\pb64_pbxb64_exe.txt"
if exist "%PBX_TMP%" del "%PBX_TMP%" >nul 2>nul
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\find_pbxb64.ps1" -RepoRoot "%PB64_REPO%" > "%PBX_TMP%" 2>nul
if exist "%PBX_TMP%" set /p "PBXB64=" < "%PBX_TMP%"
if exist "%PBX_TMP%" del "%PBX_TMP%" >nul 2>nul
if defined PBXB64 goto :pbx_set
echo.
echo PBXB64 was not found in the standard locations.
set /p "PBX_INPUT=Enter the full path to PBXB64.exe, or press Enter to skip: "
if not defined PBX_INPUT goto :pbx_set
if exist "%PBX_INPUT%\PBXB64.exe" set "PBX_INPUT=%PBX_INPUT%\PBXB64.exe"
if exist "%PBX_INPUT%" set "PBXB64=%PBX_INPUT%"
if defined PBXB64 goto :pbx_set
echo [WARN] The file "%PBX_INPUT%" does not exist - skipping PBXB64.
:pbx_set
if defined PBXB64 for %%F in ("%PBXB64%") do set "PBXB64DIR=%%~dpF"
set "PB64DIR="
if defined PB64 for %%F in ("%PB64%") do set "PB64DIR=%%~dpF"
rem The compiler may live in target\release while the current runtime objects
rem are in the repo root.  Pb64Cwd is the working directory JK-IDE uses before
rem invoking the compiler, so point it at whichever directory actually has BOTH
rem runtimes; otherwise a source checkout can pick up a stale target\release
rem runtime or fail the 32-bit menu because pb_runtime_x86.obj is missing.
set "PB64_WD=%PB64DIR%"
if not exist "%PB64DIR%pb_runtime_x64.obj" if exist "%PB64_REPO%\pb_runtime_x64.obj" set "PB64_WD=%PB64_REPO%"
if not exist "%PB64DIR%pb_runtime_x86.obj" if exist "%PB64_REPO%\pb_runtime_x86.obj" if exist "%PB64_REPO%\pb_runtime_x64.obj" set "PB64_WD=%PB64_REPO%"
set "PBWIN_BIN="
if defined PBWIN for %%F in ("%PBWIN%") do set "PBWIN_BIN=%%~dpF"
set "PBWIN_CWD="
set "PBWIN_ROOT="
set "PBWIN_INC="
if not defined PBWIN_BIN goto :pbwin_paths_done
set "PBWIN_CWD=%PBWIN_BIN:~0,-1%"
for %%F in ("%PBWIN_CWD%") do set "PBWIN_ROOT=%%~dpF"
set "PBWIN_INC=%PBWIN_ROOT%WINAPI"
:pbwin_paths_done
if exist "%~dp0jkide\PB64Basic.chm" (
  echo [OK] bundled PB64Basic help found - install_help.ps1 will deploy it
) else if defined PBWIN_BIN (
  if exist "%PBWIN_BIN%PBWin.chm" copy /Y "%PBWIN_BIN%PBWin.chm" "%JKIDE_DIR%\PBWin.chm" >nul
  if exist "%PBWIN_BIN%PBWin.chw" copy /Y "%PBWIN_BIN%PBWin.chw" "%JKIDE_DIR%\PBWin.chw" >nul
  if exist "%PBWIN_BIN%PBWin.chm" copy /Y "%PBWIN_BIN%PBWin.chm" "%JKIDE_DIR%\PB.chm" >nul
  if exist "%PBWIN_BIN%PBWin.chw" copy /Y "%PBWIN_BIN%PBWin.chw" "%JKIDE_DIR%\PB.chw" >nul
  echo [OK] PBWin.chm/.chw and PB.chm/.chw copied to %JKIDE_DIR%
)
if not exist "%~dp0jkide\PB64Basic.chm" if not defined PBWIN_BIN echo [WARN] PBWin not found - skipped copying help files
rem Android toolchain: probe D:\AndroidToolchain, the per-user fallback and
rem every drive's software folders, then append the discovered paths to
rem JKIDE.ini.  find_android.ps1 also keeps the previous values when a re-run
rem cannot find the toolchain, so a transient miss never blanks the menu.
set "ANDROID_TMP=%TEMP%\pb64_android_ini.txt"
if exist "%ANDROID_TMP%" del "%ANDROID_TMP%" >nul 2>nul
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\find_android.ps1" -RepoRoot "%PB64_REPO%" -ExistingIni "%JKIDE_DIR%\JKIDE.ini" > "%ANDROID_TMP%" 2>nul
set "ANDROID_SIZE=0"
if exist "%ANDROID_TMP%" for %%A in ("%ANDROID_TMP%") do set "ANDROID_SIZE=%%~zA"
if "%ANDROID_SIZE%"=="0" (
    echo AndroidRoot=> "%ANDROID_TMP%"
    echo AndroidBuildScript=>> "%ANDROID_TMP%"
    echo AndroidSdk=>> "%ANDROID_TMP%"
    echo AndroidNdk=>> "%ANDROID_TMP%"
    echo AndroidJdk=>> "%ANDROID_TMP%"
    echo AndroidGradle=>> "%ANDROID_TMP%"
    echo AndroidBaseline=>> "%ANDROID_TMP%"
    echo AndroidPb64Exe=>> "%ANDROID_TMP%"
)
set "ANDROID_ROOT="
set "ANDROID_BUILD="
for /f "usebackq tokens=1,* delims==" %%A in ("%ANDROID_TMP%") do (
    if /i "%%A"=="AndroidRoot" set "ANDROID_ROOT=%%B"
    if /i "%%A"=="AndroidBuildScript" set "ANDROID_BUILD=%%B"
)
if defined ANDROID_ROOT (
    echo [OK] Android toolchain: %ANDROID_ROOT%
) else (
    echo [WARN] Android toolchain not found - Android APK menu will need JKIDE.ini paths.
)
if defined ANDROID_BUILD (
    echo [OK] Android APK builder: %ANDROID_BUILD%
) else (
    echo [WARN] Android APK builder not found - install PB64Basic-Android or set AndroidBuildScript in JKIDE.ini.
)
rem JK-IDE must run the ABI port step before every x64 build: PB/Win
rem headers type GDI+ handles and tokens as DWORD, and a direct x64 build
rem truncates them at run time. setup writes the tool path so the addon
rem enables port automatically; if the file is missing the addon falls
rem back to a direct build and prints [PORT] disabled.
set "PB64_PORT_TOOL="
if exist "%~dp0tools\pbabi64.exe" set "PB64_PORT_TOOL=%~dp0tools\pbabi64.exe"
if not defined PB64_PORT_TOOL if exist "%~dp0tools\pbabi64.py" set "PB64_PORT_TOOL=%~dp0tools\pbabi64.py"
if not defined PB64 echo [WARN] Pb64Exe was not found - JKIDE.ini Pb64Exe will be empty.
rem Carry the include folder chosen in STEP 5 (PB64Basic.ini IncludeDir) into
rem JKIDE.ini as Pb64Inc, so JK-IDE PB64Basic builds use the same headers.
rem Skip the relative overlay line (include\PB64Basic, WinExtra.inc): the
rem compiler reads PB64Basic.ini itself, and Pb64Inc must stay the main headers.
set "PB64_INC_DIR="
if exist "%PB64_REPO%\PB64Basic.ini" for /f "usebackq tokens=1,* delims==" %%A in ("%PB64_REPO%\PB64Basic.ini") do (
    if /i "%%A"=="IncludeDir" if not "%%B"=="" if /i not "%%B"=="include\PB64Basic" if not defined PB64_INC_DIR set "PB64_INC_DIR=%%B"
)
> "%JKIDE_DIR%\JKIDE.ini" (
    echo [Compilers]
    echo ; JK-IDE Compilers menu configuration.
    echo ; Paths are machine specific. Edit this file, then restart JK-IDE.
    echo JkIdeDir=%JKIDE_DIR%
    echo PbwinExe=%PBWIN%
    if defined PBWIN echo PbwinCwd=%PBWIN_CWD%
    if defined PBWIN echo PbwinInc=%PBWIN_INC%
    echo Pb64Exe=%PB64%
    echo Pb64Cwd=%PB64_WD%
    echo ; Pb64Runtime: 64-bit runtime; Pb64RuntimeX86: 32-bit runtime for PB64Basic 32bit.
    echo Pb64Runtime=pb_runtime_x64.obj
    echo Pb64RuntimeX86=pb_runtime_x86.obj
    echo Pb64PortEnabled=1
    if defined PB64_PORT_TOOL echo Pb64PortTool=%PB64_PORT_TOOL%
    echo ; Pb64Inc: include folder for PB64Basic builds - from PB64Basic.ini.
    if defined PB64_INC_DIR echo Pb64Inc=%PB64_INC_DIR%
    if exist "%JKIDE_DIR%\PB64Basic.chm" echo Pb64HelpFile=%JKIDE_DIR%\PB64Basic.chm
    if not exist "%JKIDE_DIR%\PB64Basic.chm" if defined OLD_PB64HELP echo Pb64HelpFile=%OLD_PB64HELP%
    echo Pbxb64Exe=%PBXB64%
    if defined PBXB64 echo Pbxb64Cwd=%PBXB64DIR%
    if not defined PBXB64 echo Pbxb64Cwd=
    type "%ANDROID_TMP%"
    rem PBWin.chm is the native PBWin 10 help and the safe target. install_help
    rem rewrites PbHelpFile only after a successful copy; if a locked file blocks
    rem the copy, the previous usable value stays instead of pointing at a file
    rem that was never created.
    if exist "%JKIDE_DIR%\PBWin.chm" echo PbHelpFile=%JKIDE_DIR%\PBWin.chm
    if not exist "%JKIDE_DIR%\PBWin.chm" echo PbHelpFile=%JKIDE_DIR%\PB.chm
)
"%SystemRoot%\System32\findstr.exe" /b /i /c:"Pb64Exe=%PB64%" "%JKIDE_DIR%\JKIDE.ini" >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Could not write "%JKIDE_DIR%\JKIDE.ini".
    echo [ERROR] Close JK-IDE completely, then run setup.bat again.
    set "SETUP_RC=1"
    goto :skip_jk
)
echo [OK] wrote JKIDE.ini
rem Create JK-IDE.ini before anything reads it.  enable_userdll.ps1 owns the
rem creation, and both the PBWin 9 bridge below and install_help.ps1 used to
rem run first on a fresh install (the file did not exist yet, so the bridge was
rem skipped and help installation warned out).  v0.2.237 fix.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\enable_userdll.ps1" -JkIdeDir "%JKIDE_DIR%"
rem Sources that start with "#Compiler PBWin 9, PBWin 10" abort with
rem "No PBWIN 9 Compiler specified" when the PBWin 9 slot is empty, even
rem though the source also accepts PBWin 10.  Fill that empty slot with the
rem configured PBWin 10 compiler/headers; an existing PBWin 9 path is kept.
if exist "%JKIDE_DIR%\JK-IDE.ini" if defined PBWIN (
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\set_editor_session.ps1" -IniPath "%JKIDE_DIR%\JK-IDE.ini" -PbwinExe "%PBWIN%" -PbwinInc "%PBWIN_INC%"
)
if exist "%~dp0jkide\PB64Basic.chm" (
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0jkide\install_help.ps1" -JkIdeDir "%JKIDE_DIR%" -SourceDir "%~dp0jkide"
    if errorlevel 1 echo [WARN] PB64Basic help installation failed; PbHelpFile stays on the native PBWin help. JK-IDE does not need closing: close only the window named above, then run jkide\install_help.ps1 again - no full setup.
)
echo [OK] JK-IDE integration installed. Restart JK-IDE to see the Compilers menu.
:skip_jk
echo.
echo ==================================================
echo   Optional: PB64Basic IDE
echo ==================================================
echo This installs the independent PB64Basic editor, DDT visual designer,
echo interactive Output pane, and Windows/Android build menus.
echo Start-menu, desktop and IDE Guide shortcuts are created for this user.
echo Python is not required. JK-IDE is not modified or replaced.
echo Type Y to install, anything else to skip.
set /p "PB64BASICIDE_DO=Install PB64Basic IDE? (Y/N): "
if /I not "%PB64BASICIDE_DO%"=="Y" goto :skip_pb64basic_ide
if not exist "%~dp0pb64basic_ide\PB64BasicIDE.exe" (
    echo [WARN] pb64basic_ide\PB64BasicIDE.exe is missing from this package.
    echo [WARN] The IDE was not installed; the compiler setup is unchanged.
    set "SETUP_RC=1"
    goto :skip_pb64basic_ide
)
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0pb64basic_ide\install_ide.ps1" -PackageRoot "%PB64_REPO%"
if errorlevel 1 (
    echo [ERROR] PB64Basic IDE installation or GUI smoke test failed.
    set "SETUP_RC=1"
) else (
    echo [OK] PB64Basic IDE installed. Use the Start-menu or desktop shortcut.
)
:skip_pb64basic_ide
if "%SETUP_RC%"=="1" (
    echo [WARN] Setup completed with errors; review the messages above.
    call :waitkey
    exit /b 1
)
call :waitkey
exit /b %SETUP_RC%

:waitkey
echo.
echo Press any key to close this window . . .
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -Command "if ([Console]::IsInputRedirected) { Start-Sleep -Milliseconds 300 } else { $null = [Console]::ReadKey($true) }"
exit /b 0
