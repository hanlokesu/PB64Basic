# PB64Basic build targets: x64 and x86

PB64Basic is one compiler executable with two Windows targets. The target is
chosen at compile time with `--target`; it is not a separate compiler download.
Both runtime objects ship in the release ZIP.

| Target | `--target` | Runtime object | Default output |
|---|---|---|---|
| 64-bit | `x86_64-pc-windows-msvc` | `pb_runtime_x64.obj` | `<source>_x64.exe` |
| 32-bit | `i686-pc-windows-msvc` | `pb_runtime_x86.obj` | `<source>.exe` (JK-IDE uses `<source>_x86.exe`) |

## x64 target

```bash
PB64Basic build program.bas --exe \
  --target x86_64-pc-windows-msvc \
  --runtime-lib pb_runtime_x64.obj \
  --lib-dir "<Windows SDK>\Lib\<ver>\um\x64"
```

The x64 build produces a 64-bit Windows executable and uses the x64 runtime
object. The default output name is `<source>_x64.exe`, so a PBWin-built
`<source>.exe` can stay next to it for comparison.

## x86 target

```bash
PB64Basic build program.bas --exe \
  --target i686-pc-windows-msvc \
  --runtime-lib pb_runtime_x86.obj \
  --lib-dir "<Windows SDK>\Lib\<ver>\um\x86"
```

The x86 build produces a 32-bit Windows executable and uses the x86 runtime
object. The command-line default output name is `<source>.exe`; the JK-IDE
32-bit menu entry names its output `<source>_x86.exe` so the two targets do not
overwrite each other.

## Shared settings

`--lib-dir` is optional when the Windows SDK is installed in a standard
location: the compiler scans the usual SDK roots and picks the newest installed
version that contains the requested architecture. If the Win32API headers live
elsewhere, pass `--include-dir` (repeatable) or the PB-style `/I` alias.

For a source-built compiler, see the **Build** section in the main
[README](../README.md#build). For the packaged compiler, see
[Getting Started](../README.md#getting-started-new-users).
