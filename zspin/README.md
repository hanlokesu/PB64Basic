# zSpinPB10 with PB64Basic - clean-room 64-bit SLL

Folder in the release package: `zspin\`

`zSpinPB10.sll` is an independent clean-room 64-bit (x86-64) static-link SLL
for PB64Basic. It implements the two exports of the original GSFSoftware
PowerBASIC `zSpinPB10.sll`: `ZSPINNERINIT` and `ZSPINNERCLOSE`. Existing
PowerBASIC source that does `#LINK "zSpinPB10.sll"` compiles unchanged for x64:
PB64Basic resolves the bare file name to `zspin\zSpinPB10.sll` automatically.

## Files

| File | Bytes | SHA256 |
|---|---:|---|
| `zSpinPB10.sll` | 24,436 | `3267702B45E0B784DBB7FECCDF1B1EE52C2652460BD2321270A101D0D9466D14` |
| `zSpinPB10_body.bas` | 13,917 | `4FF5ADACA2756477F39C2E0DC5D72B14ABCF17819D4C7607AABA91B61864EA00` |
| `zSpinPB10_SLL.bas` | 383 | `E770A7CBB809E39903888F42C0C1918EA0357676B771BAD5A5CBB349507B9779` |
| `demo.ski` | 3,151 | `6696AAA5127B5327FA9A822A4984839098BB9B8DBF658559414F48320118FDFD` |
| `README.md` | this file | - |

- `zSpinPB10.sll` - x64 static library. It carries a `PB64_LINK_PROTO` block,
  so `#LINK "zSpinPB10.sll"` alone supplies the two prototypes; no hand-written
  `DECLARE` is needed.
- `zSpinPB10_body.bas` / `zSpinPB10_SLL.bas` - clean-room source and the
  `#COMPILE SLL` wrapper. Rebuild from the repository root with:
  `PB64Basic.exe build zspin\zSpinPB10_SLL.bas --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj`
- `demo.ski` - a synthetic 4-frame 32x32 spinner sheet (128x32, header version
  1, LZNT1 format 2, straight-alpha BGRA) created for this package so the
  library can be tested without any third-party artwork.

## How to use

### x64 (no source changes)

1. Use a source that calls `zSpinnerInit` and `zSpinnerClose` and contains
   `#LINK "zSpinPB10.sll"` (the original GSFSoftware tutorial sample does).
2. Compile with PB64Basic x64 (command line or JK-IDE **PB64Basic (64bit)**).
   The bare `#LINK "zSpinPB10.sll"` resolves to the bundled
   `zspin\zSpinPB10.sll`; no copy is needed beside the source.
3. Call `zSpinnerInit(hParent, pathToSki, flags)` to show the animation and
   `zSpinnerClose` to stop it. The SLL is linked into the EXE, so the output
   EXE needs no `zSpinPB10.sll` at run time.

Minimal call sequence (the caller's `SLEEP`, dialog loop or message loop must
keep pumping messages while the spinner is visible):

```powerbasic
#LINK "zSpinPB10.sll"

CALL zSpinnerInit(0, "zspin\demo.ski", 0)
SLEEP 1500
CALL zSpinnerClose()
```

`hParent = 0` centers the spinner on the primary screen; a valid parent window
handle centers it on that window's rectangle.
`flags` is accepted for compatibility with the original signature; pass `0`
as the GSFSoftware tutorial does (the current implementation ignores it).

### i686 / 32-bit

The original 32-bit `zSpinPB10.sll` is a ZE-format SLL whose prototype block
PB64Basic i686 does not parse, so the unchanged GSFSoftware tutorial sample
fails there with an unknown `ZSPINNERINIT` error. For a 32-bit build, use
PB/Win 10 with the original 32-bit SLL as the tutorial expects (verified for
the part1 v030 sample), or rebuild the source for the PB64Basic x64 target
with the bundled clean-room SLL. PB64Basic i686 is not redirected, and the
original 32-bit file is not included in the PB64Basic release zip. Never mix
the 32-bit and 64-bit SLLs.

### Explicit library paths

Only a bare `#LINK "zSpinPB10.sll"` is redirected on x64. A path containing a
drive letter, slash or backslash (for example
`#LINK "D:\Work\zSpinPB10.sll"`) is used exactly as written: it succeeds if it
points to the 64-bit `zspin\zSpinPB10.sll`, and fails for a 64-bit build if it
points to the original 32-bit SLL. Use the bare name in portable x64 source.

## Behavior and `.ski` format

- `.ski` file: 8-byte little-endian header `width` (WORD), `height` (WORD),
  `version` (DWORD), followed by an LZNT1-compressed (format 2, Windows
  `RtlDecompressBuffer`) BGRA image. The sheet is a horizontal strip of square
  frames: frame size is `height x height`, frame count is `width / height`.
- The SLL converts straight alpha to premultiplied alpha, creates a topmost
  layered popup window (class and title `ZSPINNER`) and advances one frame
  every 75 ms on `WM_TIMER` using the caller's message pump.
- Positioning matches the original SLL: `x = parentLeft + parentWidth \ 2 -
  frameSize \ 2`, `y = parentTop + parentHeight \ 2 - frameSize \ 2`, using
  `GetWindowRect` of the parent (or the primary screen metrics when
  `hParent = 0`).
- `zSpinnerInit` returns `1` on success and `0` on failure. Call
  `zSpinnerClose` to remove the window and release GDI resources; it is safe
  to call when nothing is showing. Calling `zSpinnerInit` while a spinner is
  already showing closes the previous one first. Only one spinner window is
  active at a time.
- `.ski` header version 1 was the only format available and tested. The
  current implementation reads the version field but does not reject other
  values.

## Verification

- The original GSFSoftware `Windows_Splash_Screens_part1` (v030) sample was
  compiled unchanged with PB64Basic x64 through the bare-name redirect
  (its original 32-bit SLL left untouched beside it) and ran the complete UI
  flow: `gear01.ski` 209x209 spinner, `First Dialog`, Next button,
  `loading.ski` 150x150 spinner, close, and the "Finished" message box.
- The same tutorial compiled with PB/Win 10 using the original 32-bit SLL and
  ran the same flow for comparison. Parent-window spinner positions agreed
  with the original formula across the tutorial dialog and a standalone
  parent-window probe.
- Rendered frames were captured from the screen and compared with the
  original `.ski` sprite frames: `gear01.ski` 3/3 frames, `wait.ski` 8/8
  frames and `loading.ski` 10/10 frames were observed with 0.0 mean pixel
  error (the 10-frame `loading` set was collected across sampling runs
  because screen capture is slower than the 75 ms frame interval).
- `examples\batch527_zspin_test.bas` is the headless self-check: x64 gives
  `BATCH527=ok FAILURES:0` (window appears with 32x32 `demo.ski`, closes, and
  reopens/closes cleanly); i686 compiles the same source and prints the skip
  line because the 64-bit SLL is not linked for x86.
- Full gate results: `--compile-all` x64/i686 includes batch527;
  `--all-headless` includes batch527; `release.py --package` runs the
  self-check through `run_examples.py --only batch527_zspin_test`.

## Scope and limits

This is a clean-room implementation of the two documented exports, not a copy
of the original binary. Only the GSFSoftware `.ski` version-1 layout was
tested; compressed payloads must decompress to exactly `width * height * 4`
bytes. This implementation returns `1` on success and `0` on failure. The
window is shown with `WS_EX_LAYERED` and `WS_EX_TOPMOST` as a topmost layered
popup and installs no mouse handlers.

## Original GSFSoftware tutorials (not mirrored here)

The GSFSoftware `Tutorials` repository publishes the original PowerBASIC
tutorial sources, including the splash-screen tutorials. The repository has no
licence file, so its `.bas`, `.ski` and 32-bit `zSpinPB10.sll` files are not
redistributed in the PB64Basic release zip. Download them from the original
repository:

- Repository: https://github.com/gsfsoftware/Tutorials
- `Windows_Splash_Screens_part1`: https://github.com/gsfsoftware/Tutorials/tree/master/Windows_Splash_Screens_part1
- `Windows_Splash_Screens_part2`: https://github.com/gsfsoftware/Tutorials/tree/master/Windows_Splash_Screens_part2
- `Both_Libraries_Splash_Progress_Screens_part_1`: https://github.com/gsfsoftware/Tutorials/tree/master/Both_Libraries_Splash_Progress_Screens_part_1
- Channel README: https://github.com/gsfsoftware/Tutorials/blob/master/README.md

## Notice

zSpinPB10 / GSFSoftware Tutorials are by GSFSoftware / PowerBasic for
Beginners. No licence text was found in the GSFSoftware `Tutorials`
repository. `zSpinPB10.sll`, `zSpinPB10_body.bas`, `zSpinPB10_SLL.bas` and
`demo.ski` are independent clean-room files and contain no code, data or
artwork from the original `zSpinPB10.sll`, GSF tutorial `.bas` files or
original `.ski` files. Applications that use zSpinPB10 should credit
GSFSoftware / PowerBasic for Beginners.
