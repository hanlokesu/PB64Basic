# CHK_CONSOLE.EXE

`CHK_CONSOLE.EXE` is a small, dependency-free wrapper that sits next to
`PB64Basic.exe` in the release package.

## What it does

1. Finds the real compiler:
   - `PB64BASIC_REAL_EXE` if set, otherwise
   - `PB64Basic.exe` in the same folder as the wrapper.
2. Reads the source named on the `build` command line (comments and string
   literals are ignored) and looks for:
   - `#CONSOLE ON`
   - `#CONSOLE OFF`
   - a real console `PRINT` / `PRINT AT`: it must start a statement or follow
     `THEN` / `ELSE`. `GRAPHIC PRINT` and `TXT PRINT` are GUI drawing methods,
     not console output, and are ignored. `PRINT #file` is also ignored.
3. If `PRINT` is present and no `#CONSOLE` directive is present, appends
   `--console` so the linked EXE uses the console subsystem.
4. Chooses the runtime object next to the wrapper first (the release package
   root), then next to the real compiler, and passes `--runtime-lib`. This
   prevents a compiler in `target\release` from auto-selecting a stale
   `pb_runtime_x64.obj` that lacks current `PRINT` symbols. An explicit
   `--runtime-lib` from the caller is never overridden.
5. For x64 Windows targets, runs `tools\pbabi64.exe port` first and compiles
   the generated `.pb64.bas` copy. The original source is never modified.
   - If `examples\win32api.inc` is the empty compatibility stub, its ported
     `Win32Api.pb64.inc` copy is removed and the ported source is pointed back
     at `Win32Api.inc`, so the real PB/Win header is not shadowed.
   - Relative `#LINK` / `OBJEXTERN` / file-backed `#RESOURCE` paths in the
     ported copy are rewritten to absolute paths beside the original source.
     The original source directory is canonicalized first, so a relative
     invocation such as `.\examples\foo.bas` still resolves
     `#RESOURCE ICON, 100, "foo.ico"` against the real `examples` folder, not
     against the temp port directory.
     `#RESOURCE STRING, id, "text"` is literal text, not a file path, and is
     left unchanged; rewriting it broke `RESOURCE$(STRING, 1)` in
     `batch329_test`.
6. Adds the installed PB/Win include directory (`PBWIN_INC`,
   `C:\PBWin10\WINAPI`, then `WINAPI` beside the compiler or wrapper) ahead of
   the source directory, unless the caller already supplied `--include-dir`.
   This keeps a local two-line `win32api.inc` stub from hiding the full SDK
   header.
7. For i686 targets, skips the port and forwards the original source straight
   to `PB64Basic.exe`, because the i686 path does not use the x64 ABI port.
8. Forwards every other argument unchanged and returns the compiler's exit
   code.

Explicit `#CONSOLE ON` or `#CONSOLE OFF` always wins over the `PRINT` heuristic.
If both directives are present, the wrapper warns and does not add `--console`
(`OFF` wins).

## Orphan console handling (v0.2.255)

`CHK_CONSOLE.EXE` stays a console-subsystem program because it uses
`println!` / `eprintln!` and must keep a valid stdout handle. When a GUI parent
(Explorer, JK-IDE, a desktop shortcut) starts it directly, Windows may create a
console window that no one can read; closing that window can also look like it
kills the build.

At startup the wrapper checks `GetConsoleProcessList`. If this wrapper is the
only process attached to the console:

- classic `conhost` (`ConsoleWindowClass`): hides the window through
  `GetConsoleWindow()` + `ShowWindow(SW_HIDE)`;
- Windows Terminal (`PseudoConsoleWindow`): hides the separate
  `CASCADIA_HOSTING_WINDOW_CLASS` top-level window only when its process was
  created within 30 seconds of the wrapper. That guard avoids hiding an
  already-running terminal that may have other tabs. The hide is repeated for
  about 1.6 seconds because Windows Terminal can re-show its host once during
  startup.

If the wrapper is started from an existing shell (`cmd.exe`, PowerShell,
Windows Terminal), `GetConsoleProcessList` returns more than one process and
nothing is hidden. A short flash of the Windows Terminal host is still possible
before the first hide; it is not a steady black window.

Set `CHK_CONSOLE_TRACE=<path>` to append a one-line diagnostic record
(`count`, PIDs, HWND, class, host PID, host freshness). The variable is unset in
normal use and the trace code has no effect.

## Build

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\chk_console\build.ps1
```

The build uses Rust's static CRT (`+crt-static`) so the wrapper has no VC
redistributable dependency.

## Known boundaries

- Only the source file named on the command line is scanned; `#INCLUDE` files
  are not followed.
- A `PRINT` token is treated as console output only when it starts a statement
  or follows `THEN` / `ELSE`. `GRAPHIC PRINT` and `TXT PRINT` are excluded;
  `PRINT #file` is excluded.
- `DDT` is not given a separate MessageBox path. A source that contains both a
  real console `PRINT` and `DDT` follows the same `#CONSOLE` rule as any other
  source.
- `--dll`, `--obj-only`, `--parse-only` and `--emit-llvm` builds never receive
  an automatic `--console`.
- The wrapper does not change compiler semantics; it only chooses the
  subsystem flag, the runtime object and the port path.
- Orphan-console hiding is best effort: it only acts when the wrapper owns the
  console, and it deliberately leaves an older Windows Terminal process alone
  to protect other tabs.
