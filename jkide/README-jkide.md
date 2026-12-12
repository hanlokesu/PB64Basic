# JK-IDE integration for PB64Basic

PB64Basic Enhanced ships with a ready-made JK-IDE addon that adds a
**Compilers** menu to the JK-IDE menu bar. From that menu you can compile
the active file with **PBWin 10**, **PB64Basic (64bit)**, **PB64Basic (32bit)**,
**PBXB64**, or build an **Android APK** without leaving the IDE.

![JK-IDE editing Powerbasic Pong.bas with the PB64Basic Compilers menu](../assets/jkide-editor.png)

*JK-IDE editing `Powerbasic Pong.bas`. The PB64Basic addon puts the **Compilers** menu between **Options** and **Tools**; the highlighted `GRAPHIC ATTACH` line is ordinary PowerBASIC source, built without source changes.*

The screenshot above is a real JK-IDE 2.5 window, not a mock-up or a generated illustration. The **Compilers** menu is installed by this addon; the editor, project panel and output tabs are the stock JK-IDE UI.

## What is in this folder

| file | purpose |
|---|---|
| `Setup.bat` (zip root) | one-shot installer: finds JK-IDE (auto-downloads it if missing), copies the addon, writes `JKIDE.ini`, enables the addon |
| `User_Setup.bas` | addon source - installs the Compilers menu at IDE startup |
| `User_Code.bas` | addon source - reads `JKIDE.ini` and runs the requested compiler |
| `User_Command.bas` | addon source - dispatches the Compilers menu command IDs |
| `User_Menu.bas` / `Userdll.bas` | addon build files (keep the stock menu template; `Userdll.bas` is the build entry) |
| `userdll.dll` | pre-built addon (PBWin 10 compiled, 131072 bytes; includes full-path resolver, PB64 port integration and session restore) |
| `JKIDE.ini` | configuration template - all compiler paths live here |
| `find_jkide.ps1` / `find_android.ps1` | setup helpers: locate JK-IDE and the Android toolchain |
| `enable_userdll.ps1` | helper used by Setup.bat to set `Userdll=1` in the IDE's own `JK-IDE.ini` |
| `Start-JKIDE.ps1` | desktop-shortcut launcher; forces plain typing (`ConstructAutocompletion=0`, `ShowSepLines=0`) before starting JK-IDE and `JK_Restore.exe ERRWATCH` |

## How to install

1. Unpack the PB64Basic zip anywhere on the target machine.
2. Double-click `Setup.bat` (in the zip root).
3. Answer `Y` to the "JK-IDE integration" question.

Then one of two things happens:

* **JK-IDE already installed** (typical `C:\PBWin10\JK-IDE` or
  `%ProgramFiles(x86)%\JK-IDE`): it is detected automatically and the addon
  is installed into it.
* **Several JK-IDE installs found**: setup lists every folder that contains
  `jk-ide.exe`, best first, and asks which one to use. Enter a number to add
  the Compilers menu to that existing install. Enter `0` (or `N`) to leave all
  existing installs untouched and download a separate copy instead.
* **JK-IDE not found**: the setup asks *"Download a new JK-IDE copy from the
  author official site (~43 MB)? (Y/N)"*.
  * `Y` - downloads `jkb.zip` from the author's official Dropbox, asks where
    to unpack it (Enter = `C:\JK-IDE`), extracts and installs the addon.
    An existing folder that already contains `jk-ide.exe` is refused; enter a
    new empty folder for the second copy.
  * `N` - you are asked for the folder that contains `jk-ide.exe`
    (Enter alone = skip the integration).

4. Restart JK-IDE.

### Typing mode and launcher (2026-12-08)

The desktop shortcut points at `Start-JKIDE.ps1`. It sets the editor to
**plain typing** before launching:

* `ConstructAutocompletion=0` - no automatic `END IF / END SUB / END FUNCTION`
* `ShowSepLines=0` - no `'***` separator banners

It writes only those two keys, keeps the original INI encoding/line endings,
then starts `JK-IDE.exe` and `JK_Restore.exe ERRWATCH`. JK-IDE may write `1`
back when it exits; the next launch resets both keys, so the setting is stable
without editing the INI by hand. `body.txt` is still a single template for
every procedure type (SUB / FUNCTION / METHOD); JK-IDE cannot use different
text per type.

`Setup.bat` also writes `Pb64PortEnabled=1` and `Pb64PortTool=<package>\tools\pbabi64.exe`. The addon runs `pbabi64 port` before every PB64Basic x64 build and compiles the generated copy in `%TEMP%\pb64_port\<stem>`; the original source is not modified. This is required because PB/Win headers declare GDI+ handles and tokens as `DWORD`; without the port step an x64 build can succeed and crash at run time. If `tools\pbabi64.exe` is absent, Setup writes `tools\pbabi64.py` and the addon uses Python.

The `Compilers` menu appears between `Options` and `Tools`. Its items:

* **PBWin 10** - PowerBASIC for Windows 10 (`/IC:\PBWin10\WINAPI /L /Q`)
* **PB64Basic (64bit)** - this project's x86_64 compiler through the `CHK_CONSOLE.EXE` wrapper (target `x86_64-pc-windows-msvc`, runtime `pb_runtime_x64.obj`). The wrapper adds `--console` when the source contains `PRINT` but no `#CONSOLE ON`/`#CONSOLE OFF`, and runs the `pbabi64` port first. The default output is `<source>_x64.exe`.
* **PB64Basic (32bit)** - this project's i686 compiler through the same `CHK_CONSOLE.EXE` wrapper (target `i686-pc-windows-msvc`, runtime `pb_runtime_x86.obj`; the wrapper skips the port for this target). The output is `<source>_x86.exe`, so neither target overwrites the other or a PBWin-built `<source>.exe`.
* **PBXB64** - PowerBASIC 64-bit fork (optional, detected if installed)
* **Compile (default)** - JK-IDE's own default compile action
* **Android APK** - builds an APK from the active `.bas` with
  `PB64Basic-Android\tools\build_apk.ps1`. Its submenu has three build
  targets and one install/run action:
  * `Compile (arm64-v8a / phone)` - 64-bit ARM, for a real phone.
  * `Compile (x86_64 / emulator)` - 64-bit x86, for the Windows emulator.
  * `Compile (both)` - one APK containing both `arm64-v8a` and `x86_64`
    native libraries. `both` is not a third ABI; it is the two ABIs in one
    APK.
  * `Build + Install (x86_64)` - builds x86_64, runs `adb install -r`, then
    starts the activity. An emulator or device must already be running.

  32-bit Android ABIs (`armeabi-v7a`, `x86`) are **not** supported by the
  current builder or runtime baseline, so the menu does not offer them.

  The Windows release now carries a minimal `PB64Basic-Android` builder that
  provides `tools\build_apk.ps1`, the `PBApp` template and the Android
  support sources. `setup.bat` fills `AndroidBuildScript` with the packaged
  builder and `AndroidPb64Exe` with the release `PB64Basic.exe`, so a fresh
  install can build an APK without a separate checkout. Set
  `AndroidBuildScript` manually if a different checkout should be used.

### Updating an existing JK-IDE install (important)

`Setup.bat` **always overwrites the addon files** whenever you answer `Y` to
the JK-IDE question - the five `User_*.bas` sources go into the `Addon\`
folder and the prebuilt `userdll.dll` is written to **both** `Addon\` and the
folder next to `jk-ide.exe`. JK-IDE 2.5 loads the DLL from `Addon\`, so a DLL
in the root alone is not enough: the `Compilers` menu only appears once
`Addon\userdll.dll` exists (fix landed after v0.2.270).
So if you already have JK-IDE (installed by an earlier PB64Basic release, by
the author's package, or manually):

* **Re-run `Setup.bat` from the new zip and answer `Y`** - it detects the
  existing JK-IDE and copies the new addon over the old one. This is the
  supported upgrade path; do not copy individual files by hand.
* Close JK-IDE before re-running `Setup.bat` (the running IDE locks
  `userdll.dll` and the copy would fail), then start it again. The menu and
  all fixes from the new version are then active.

### Session restore (JK-IDE 2.5 addon)

The addon saves the full path of every open editor tab to
`%LOCALAPPDATA%\JK-IDE\session.txt` when the main window closes. On the next
start it launches `JK_Restore.exe` next to `userdll.dll`; the helper waits for
the IDE main window, reopens every saved file through `WM_COPYDATA`, and
answers the IDE's `File modified externally` / startup error dialogs while
the files load. No manual **OK** is needed, and the original `.bas` files are
not changed. The helper stays alive while JK-IDE runs, answers the IDE's
`Error #53 ... SETFOLDE` / `JKB_LICE` dialog on exit with **Cancel** within
50 ms so the process can close, then rewrites the garbage values JK-IDE
writes into `LastError`, `Recovery`, `Sync`, `XOffset` and `YOffset`; the
next start does not hit `Error #70 (Permission denied)`.

`JK_Restore.exe` is a native 32-bit PowerBASIC program (39,936 B, built with
PBWin10 from `JK_Restore.bas`). It needs no .NET Framework, no Python and no
external runtime; 64-bit Windows runs it through WOW64.

`Setup.bat` copies the complete source set (including `User_Exit.bas` and
`JK_Restore.exe`) and sets `ReloadFilesAtStartup=0` in `JK-IDE.ini`, so a fresh
package install behaves the same.

If a hand-edited `JK-IDE.ini` contains invalid values (for example
`LastError=4183388205`), JK-IDE 2.5 can show `Error #70 (Permission denied)`
before the addon loads. Setup runs `JK_Restore.exe` once with a dummy PID to
reset `LastError`, `Recovery`, `Sync`, `XOffset` and `YOffset`; if the dialog
still appears, move that INI aside and let setup recreate it.

Closing JK-IDE can also show the stock `Error #53 (File not found) ... JKB_LICE`
dialog; the helper clicks **Cancel** automatically, so no user interaction is
needed. This dialog is present with the addon removed as well.

### Help integration

`Setup.bat` also deploys the bundled `PB64Basic.chm` / `PB64Basic.chw` /
`PB64Basic.map` help set when `jkide\PB64Basic.chm` is present in the package:

* `PB64Basic.chm` is the fork help. F1 reads `Pb64HelpFile` and opens this
  file (`%JKCOMP_PBHELP`, command 55019). The addon reads `PB64Basic.map`
  next to the CHM, case-insensitively matches the word under the caret, and
  opens the exact topic through `hh.exe "PB64Basic.chm::/topics/xxx.htm"`.
  If the word has no map entry, F1 opens the CHM home page.
* `PB64Basic.map` is required for exact-topic F1. It is a CRLF text file with
  `KEYWORD=topic.htm` lines; the installer copies it beside the CHM.
* `PBWin.chm` is the original PBWin 10 help, opened by the addon
  `Open PB Help` entry (`JKIDE.ini` key `PbHelpFile`, command 55034 /
  `%JKCOMP_OPENPBHELP`). `PB64BASIC.CHM` (command 55027 / `%JKCOMP_PB64CHM`)
  opens the fork CHM home page.
* `PB.chm` / `PB.chw` are legacy aliases of the original PBWin 10 help.
  They no longer hold the fork CHM, so any old configuration that still points
  at `PB.chm` opens the original help rather than the fork.
* `jkide\install_help.ps1` performs a lock preflight on all target names
  before copying. If JK-IDE is running, setup aborts without copying or
  rewriting the ini files. The original PBWin files are backed up once as
  `*.pbwin-bak` and republished as `PBWin.chm` / `PBWin.chw`.
  If neither the backup nor `PBWin.chm` exists, the installer copies the
  official help from `C:\PBWin10\bin\PBWin.chm` (or `%PBWIN_BIN%\PBWin.chm`).
  A file byte-identical to the current bundled fork, or the known older
  1,563,021-byte fork, is rejected; an unknown help file smaller than 2 MB is
  also rejected. This prevents an old fork `PB.chm` from being accepted as the
  original, which would make `Open PB Help` reopen the fork.
* `PbHelpFile` always points at `PBWin.chm`; the installer never falls back to
  `PB.chm`. If no original help can be found, `Open PB Help` reports the
  missing file instead of silently opening the fork CHM.

Verified in a running JK-IDE 2.5 window: F1 on `FUNCTION` opens
`FUNCTION / END FUNCTION`, F1 on `CALLBACK` opens `CALLBACK`, and F1 on `SUB`
opens `SUB / END SUB`. `Open PB Help` opens `PBWin.chm`; `PB64BASIC.CHM`
opens `PB64Basic.chm` at its home page.

### Compile-error reporting

The menu reports compile errors the way JK-IDE itself does:

* **PBWin 10** runs JK-IDE's own compile command (the same as F9): the error
  line is highlighted in the editor, marked with a red dot in the gutter,
  annotated with a tooltip, and the caret jumps to it.
* **PB64Basic (64bit) / PB64Basic (32bit) / PBXB64** are external compilers the IDE does not know, so the
  addon fakes the native behaviour: the compile log is streamed to the
  Output Window (lines containing "Error " turn red automatically) and the
  editor jumps to the first error line with a red marker.
* Success shows the compiler output and `EXITCODE=0` in the Output Window.

### Run: which EXE gets started (fix after v0.2.270)

`Compilers -> <compiler> -> Run` compiles first, then launches the product.
The name comes from `#COMPILE EXE "name"` when present, otherwise
`<stem>_x64.exe` / `<stem>_x86.exe` / `<stem>.exe`. A name without `=` is a
relative name, so PB64Basic and PBWin write the EXE into the compiler working
directory (`Pb64Cwd` / `PbwinCwd`), not next to the source. Run therefore
probes the source folder first and then the matching compiler cwd before it
reports "executable not found". Before v0.2.271 Run always looked for
`<stem>_x64.exe` in the source folder and failed on any `#COMPILE EXE "name"`
project.

## If the auto-download fails

The download URL is the author's own Dropbox link (Juergen Kuehlwein, thread
"Download and setup" at http://pump.richheimer.de/showthread.php?tid=120).
If the link ever changes or the download is blocked (a proxy, firewall or
corporate policy), open that page in a browser, download `jkb.zip` manually,
unpack it anywhere, then re-run `Setup.bat` and enter that folder when
asked.

Notes about the package:

* It is portable ("path independent"): no registry writes, no install step.
* It is **not digitally signed**; Windows SmartScreen and some antivirus
  tools may show a warning - this is normal for this project, allow it.
* The first launch of JK-IDE asks you to accept its license; afterwards the
  `Compilers` menu is already present because the addon is enabled.

## Configuration (`JKIDE.ini`)

`JKIDE.ini` sits in the JK-IDE folder, next to `userdll.dll`. Keys:

| key | meaning |
|---|---|
| `PbwinExe` / `PbwinCwd` / `PbwinInc` | PBWin executable, its working dir, its WINAPI include dir (no trailing space; `/I` path must be space-free) |
| `Pb64Inc` | PB include folder passed to PB64Basic builds as `--include-dir`; empty falls back to `PbwinInc` |
| `Pb64Exe` / `Pb64Cwd` / `Pb64Runtime` / `Pb64RuntimeX86` | `CHK_CONSOLE.EXE` (console-aware wrapper shared by both targets), working dir, 64-bit runtime object, 32-bit runtime object |
| `Pbxb64Exe` / `Pbxb64Cwd` | PBXB64 executable and working dir |
| `AndroidRoot` / `AndroidBuildScript` | Android toolchain root and the `build_apk.ps1` used by the Android menu |
| `AndroidSdk` / `AndroidNdk` / `AndroidJdk` / `AndroidGradle` | SDK, NDK, JDK and `gradle.bat`; each is passed only when non-empty |
| `AndroidBaseline` / `AndroidPb64Exe` | runtime-object cache and the PB64Basic executable used for Android builds |

`Setup.bat` runs `jkide\find_android.ps1` before it writes `JKIDE.ini`. The
finder checks an explicit value, `PB64_ANDROID_HOME`, the per-user fallback,
and `AndroidToolchain` / `Android` / `Software\AndroidToolchain` /
`Software\Android` / `Tools\AndroidToolchain` / `Tools\Android` under each
local drive. A candidate must contain `Sdk` and `Ndk` and match at least
three of JDK, Gradle, SDK and NDK. When a re-run cannot find a toolchain, the
finder keeps the previous keys whose paths still exist, so a transient miss
does not blank the menu.

Leave a key empty if that compiler is not installed - the menu then shows a
clear message instead of running. Paths with spaces are allowed in the
executable and working-dir keys; the PBWin include dir must stay space-free
(PBWin itself rejects quoted `/I` paths).

## Requirements

* JK-IDE 2.4.x / 2.5.x (free, closed source) - installed automatically by
  `Setup.bat` if missing, or get it from the PowerBASIC forums
  (http://pump.richheimer.de/showthread.php?tid=120).
* At least one of the compilers above. PBWin 10 and PBXB64 are commercial
  PowerBASIC products; PB64Basic is free and included in this zip.
* The first PBWin compile needs `C:\PBWin10\WINAPI` (the stock install
  layout). If PBWin lives elsewhere, edit `PbwinExe` / `PbwinCwd` /
  `PbwinInc` in `JKIDE.ini`.

## Rebuilding the addon yourself

Install PBWin 10, open `Addon\Userdll.bas` in JK-IDE and compile
(`#utility compile10` builds `Userdll.dll` into the Addon folder). Copy it
over the one in the JK-IDE root while JK-IDE is closed. Source files must be
kept CRLF and ASCII-only (PBWin rejects other encodings).

Note: compiling the addon needs `Visualdesigner\controls\*.inc` (e.g.
`link.inc`) inside the JK-IDE folder. The official `jkb.zip` (as of
2026-04-16) ships that folder empty, so a freshly auto-downloaded JK-IDE
cannot recompile the addon and fails with Error 493; the prebuilt
`userdll.dll` included in this zip does not need it. If you hit 493, copy
`Visualdesigner\controls` from a complete JK-IDE 2.4 install (e.g.
`C:\PBWin10\JK-IDE`).
