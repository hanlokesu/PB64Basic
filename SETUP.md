# PB64Basic Setup Guide

This guide is for a first-time Windows user. Follow it one step at a time.
You do not need to know what a compiler, a linker, Rust, LLVM or MSVC is.
The setup script does the technical work for you.

---

## Before you start

You need:

- Windows 10 or Windows 11, 64-bit.
- An internet connection.
- At least **6 GB free on C:** for the Visual C++ Build Tools + Windows SDK.
  8 GB or more is more comfortable.
- Permission to install software. If you use a company computer and an
  administrator blocks installations, ask your administrator to run
  `setup.bat` once.

**Python is not required for the normal prebuilt package.** The ZIP contains
`tools\pbabi64.exe`, a stand-alone x64 ABI port helper. Source checkouts without
that EXE fall back to the Python helper `tools\pbabi64.py`.

The first setup can take **10-30 minutes**. Most of that is the Microsoft
installer downloading and unpacking Visual C++ Build Tools.

---

## Step 1 - Unzip the package

1. Download `PB64Basic-Enhanced-vX.Y.Z-x64.zip` from the GitHub Releases page.
2. Right-click the ZIP file and choose **Extract All...**.
3. Choose a simple folder, for example `C:\PB64Basic`.
4. Open the new folder. You should see `setup.bat`, `compile.bat`,
   `PB64Basic.exe`, `CHK_CONSOLE.EXE`, `pb_runtime_x64.obj` and
   `pb_runtime_x86.obj`.

**Important:** do not double-click files while they are still inside the ZIP.
Windows may open a temporary copy, and the setup will install into the wrong
place. Always extract first.

---

## Step 2 - Run setup.bat

1. Double-click **`setup.bat`**.
2. A black window opens with white text. This is normal.
3. Read the short list of steps. It tells you what will be installed.
4. Press any key when the window asks you to continue.

If Windows shows a **User Account Control** window ("Do you want to allow this
app to make changes to your device?"):

1. Click **Yes**.
2. If you must type an administrator password, type it.
3. The black setup window will continue by itself.

If you click **No**, the installation cannot finish. Run `setup.bat` again and
click **Yes**.

## Upgrading from an older version

1. Extract the new ZIP into its own folder. Do not extract it on top of the
   old folder.
2. Double-click `setup.bat` in the new folder. During the
   **Carrying user overlay files from a previous install** step, setup looks
   for an earlier PB64Basic installation in three places:
   - the old `Pb64Exe` and `Pb64Cwd` paths recorded in JK-IDE's `JKIDE.ini`;
   - the closest older sibling `PB64Basic-*` folder next to the new folder.
     Setup reads the version from the folder name (`vX.Y.Z`) and picks the
     highest version that is still older than the new folder. Newer sibling
     versions are ignored.
3. If a previous installation is found, setup copies the user files under
   `include\PB64Basic\` into the new folder. `WinExtra.inc` is treated as
   your file: the old file is copied whole (comments, spacing, ordering,
   line endings and BOM preserved), then definitions present in the new
   bundled file but missing from your old file are inserted before the final
   `#ENDIF`. Existing old definitions are never replaced; if your value
   differs from the new bundle, your value is kept and a `[WARN]` is printed.
   A file without `#ENDIF` is copied byte-for-byte with a warning.
4. If no previous installation is found, setup treats it as a first-time
   install and keeps the bundled overlay files unchanged.

Only the user overlay folder `include\PB64Basic\` is carried over. Old
compiler binaries, runtime objects and `.ini` files are never copied over the
new release.

---

## Step 3 - Answer the Android question

The script asks:

```text
Install Android build toolchain? (Y/N):
```

- If you only want to compile normal Windows programs, type **`N`** and press
  Enter. This is the usual answer.
- If you want to build Android APK files, type **`Y`** and press Enter.
  This downloads about 1.3 GB and needs at least 4.6 GB free.

Android is optional. It is not needed for Windows EXE files.

---

## Step 4 - Wait while the tools install

The script installs only the items that are missing. You may see some of these:

- **Visual C++ Build Tools (MSVC)** - about 2-4 GB. This is the most important
  item. It provides `link.exe`, which turns your compiled code into an `.exe`.
- **Rust** - only needed when the package has no prebuilt `PB64Basic.exe`.
- **LLVM / Clang** - compiles the program.
- **Windows SDK** - provides Windows headers such as `stdio.h` and `windows.h`.

What to do while it runs:

- **Do not close the black window.**
- The screen may look frozen for several minutes. This is normal.
- Do not start another copy of `setup.bat`.
- If a second UAC window appears, click **Yes**.
- If Windows asks to restart, finish the setup first, then restart.

If you see red `[X]` lines, the setup found a problem. Do not panic. Read the
next section.

---

## Step 5 - Read the summary

At the end the script prints a summary. A successful run looks like this:

```text
SETUP SUCCEEDED.

[OK] Visual C++ Build Tools / MSVC: ready
[OK] LLVM / Clang: ready
[OK] Windows SDK: ready
[OK] Compiler ready: ...\PB64Basic.exe
[OK] Runtime objects: pb_runtime_x64.obj and pb_runtime_x86.obj are present
```

If you see **`SETUP FINISHED WITH ERRORS`**, one item is still missing. The red
`[X]` line names it. Use the matching section below.

---

## Step 6 - Test that it works

1. In the same folder, double-click **`compile.bat`**. It calls
   **`CHK_CONSOLE.EXE`**, which adds `--console` automatically when the source
   has `PRINT` but no `#CONSOLE ON`/`#CONSOLE OFF` directive, then forwards the
   build to `PB64Basic.exe`.
2. A black window runs the x64 ABI port step on `examples\hello.bas` and
   builds `examples\hello_x64.exe`. The original `.bas` is not modified;
   the ported copy and its report are under `%TEMP%\pb64_port\hello`.
3. When the window says **COMPILE OK**, close it, then double-click
   `examples\hello_x64.exe`.
4. You should see a small **PB64Basic** message box with
   `Hello from PB64Basic 64-bit!`, and console text in the black window.
   Press a key to close it.

The port step uses the bundled `tools\pbabi64.exe`; you do not need Python for
the prebuilt package. If `compile.bat` says `tools\pbabi64.exe` is missing,
re-extract the ZIP (do not run from inside it).

If this works, the compiler and linker are installed correctly.

---

## If setup says MSVC is missing

This is the most common failure. It means Visual C++ Build Tools is not
installed, or the installation was cancelled.

### Automatic fix

1. Close the setup window.
2. Double-click `setup.bat` again.
3. Click **Yes** on the UAC prompt.
4. Let it run. Do not close the window.

### Manual fix

Use this only if the automatic install fails.

1. Open this link in your browser:

   <https://aka.ms/vs/17/release/vs_buildtools.exe>

2. Double-click the downloaded `vs_buildtools.exe`.
3. Click **Continue**, then click **Yes** on the UAC prompt.
4. In the Visual Studio Installer window, tick:

   **Desktop development with C++**

   This is the only workload you need.
5. Look at the right-hand **Installation details** panel. Confirm these are
   ticked:

   - **MSVC v143 - VS 2022 C++ x64/x86 build tools**
   - **Windows 10 SDK** or **Windows 11 SDK**

6. Click **Install** and wait. It can take 5-20 minutes.
7. If Windows asks to restart, restart the computer.
8. Open the PB64Basic folder again and double-click `setup.bat`.
9. Click **Yes** on UAC and let it finish.

**Do not install Visual Studio Code for this.** VS Code is a text editor, not
the C++ compiler. You need the **Build Tools** package above.

---

## If setup says LLVM / Clang is missing

1. Open <https://releases.llvm.org>.
2. Download the latest **Windows (64-bit)** installer.
3. Double-click it, click **Next**, accept the defaults, and click **Install**.
4. When it finishes, double-click `setup.bat` again.

The default install path is `C:\Program Files\LLVM`. The setup script checks
that path even when `clang` is not on your PATH. In v0.2.322 and later, setup
also saves the detected Clang `bin` directory in your per-user PATH, avoids
duplicates, and broadcasts the environment change. Close and reopen any old
terminal; if an already-running app still has the old environment, sign out of
Windows and back in once.

---

## If setup says Windows SDK is missing

1. Open
   <https://developer.microsoft.com/windows/downloads/windows-sdk/>.
2. Click **Download the installer**.
3. Run `winsdksetup.exe`, click **Next**, accept the defaults, and click
   **Install**.
4. When it finishes, double-click `setup.bat` again.

The setup script needs the SDK's `stdio.h` and `kernel32.lib`. Without them,
clang cannot compile and link a Windows program.

---

## If setup says winget is missing

`winget` is the Windows package installer helper. Windows 10 version 2004 and
Windows 11 usually include it.

1. Open Microsoft Store:
   <https://apps.microsoft.com/detail/9nblggh4nns1>
2. Search for **App Installer**.
3. Click **Install** or **Update**.
4. Close the setup window, open a new one, and run `setup.bat` again.

If Microsoft Store is blocked, install MSVC, LLVM and the Windows SDK manually
using the sections above.

---

## If the window closes immediately

1. Open the PB64Basic folder.
2. Right-click `setup.bat` and choose **Run as administrator**.
3. Click **Yes** on the UAC prompt.

If it still closes, open PowerShell in that folder and run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

The error text will stay on screen.

---

## If you need to rebuild PB64Basic from source

The normal release package already contains `PB64Basic.exe` and both runtime
objects. You only need this when you change the compiler source.

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -Rebuild
```

`-Rebuild` forces Rust and the source build even when prebuilt files exist.

---

## What setup installs, and why

| Item | Required? | Why |
|---|---|---|
| Visual C++ Build Tools (MSVC) | Yes | Provides `link.exe`, C/C++ headers and Windows libraries. Without it you get `stdio.h` not found and `link.exe` not found. |
| LLVM / Clang | Yes | Compiles the generated code into object files. |
| Windows SDK | Yes | Provides `stdio.h`, `windows.h`, `kernel32.lib` and other Windows files. |
| Rust | Only for source builds | Builds `PB64Basic.exe` from the Rust source. The release ZIP already contains it. |
| Windows API headers | Optional | Needed only for examples that call the Windows API directly. Setup shows a numbered list: your licensed PowerBASIC WinAPI folders (if any), the bundled Windows API Headers III v. 1.07 by Jose Roca (included unmodified with the author's permission), `0` = skip, or a folder path you type. The licensed PowerBASIC headers are never redistributed; the choice is saved to `PB64Basic.ini`. |
| Android toolchain | Optional | Needed only to build Android APK files. |

---

## Still stuck?

Copy the **whole text** of the setup window into your support message. The
`[X]` lines and the last 20 lines usually identify the missing item. Do not
send only a screenshot of the title bar; the useful error is in the text.
