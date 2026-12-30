# RMChart for PB64Basic (64-bit)

`RMCHART.dll` is a clean-room 64-bit replacement for RMChart 4.12's
`rmchart.dll`, built from the public `rmchart.inc` API declarations. It
exports all 186 `RMC_*` functions declared in `rmchart.inc`.

Existing PowerBASIC source that does `#INCLUDE "rmchart.inc"` and links
`LIB "RMCHART.DLL"` compiles unchanged with PB64Basic x64: a bare file name
resolves to the copies shipped in `rmchart\`. Explicit paths are left unchanged.

## Files

- `RMCHART.dll` - 64-bit (x86-64) clean-room build, 186 exports.
- `rmchart.inc` - original RMChart 4.12 include file, unmodified.
- `RMCHART.bas` - clean-room source. Rebuild with:

  `PB64Basic.exe build RMCHART.bas --dll --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj`

## How to use

1. Compile for x64 with PB64Basic (command line or JK-IDE `PB64Basic (64bit)`).
   A bare `#INCLUDE "rmchart.inc"` and `LIB "RMCHART.DLL"` resolve to the
   bundled `rmchart\` files automatically, so no copy is needed.
2. Keep `RMCHART.dll` beside the output EXE for distribution. If the compiler's
   own path is missing on the target machine, the runtime retries the bare DLL
   name beside the EXE.
3. No source changes are needed.

For a 32-bit (i686) build, use the original 32-bit `rmchart.dll` with the same
`rmchart.inc`; i686 builds are not redirected. Never mix 32-bit and 64-bit
DLLs.

## Scope and limits

- All 186 `rmchart.inc` APIs are implemented, exported and callable; the 10
  collected original RMChart samples compile unchanged and run on both sides.
- This is an API-compatible implementation, not a pixel-identical copy. Many
  newer setters store state that the renderer does not yet consume; tooltips
  return 0; zoom and magnifier only store state; one chart control is tracked
  at a time.
- `RMC_Draw2Printer` was verified with a DC, not real printer hardware.

## Notices

RMChart is Copyright (C) 2004-2005 Rainer Morgen (rmchart.com, now offline).
`rmchart.inc` is the original unmodified include file from the RMChart 4.12
package. `RMCHART.dll` and `RMCHART.bas` are an independent clean-room
implementation and contain no code or data from the original `rmchart.dll`.
Applications that ship RMChart must mention that they use RMChart, as stated
in the original RMChart licence.