# PB/CC (PowerBASIC Console Compiler) support

PB64Basic can compile PowerBASIC console-style source with the normal
`PB64Basic.exe`. This is compatibility with the PB/CC language surface, not a
separate PB/CC compiler product.

## What is supported

- `#CONSOLE ON` and the `--console` command-line override.
- `PRINT`, `?`, and the console `CON` / `CONSOLE` pseudo-object family
  (`CON.PRINT`, `CON.STDOUT`, `CON.STDERR`, `CON.INPUT`, `CON.LINE.INPUT`,
  cursor, colour, page, screen and size operations).
- The PB/CC-specific console subset audited against the official documentation:
  **381 rows — 379 Implemented, 2 Established, 0 Not implemented**. The two
  Established rows are `INTERFACE / END INTERFACE (DIRECT)` and
  `INTERFACE/END INTERFACE (IDBIND)`.
- The project's PB/CC sample matrix builds **56/56 on x86_64 and 56/56 on
  i686**.

## Build a console program

```bash
PB64Basic build program.bas --exe --console \
  --target x86_64-pc-windows-msvc \
  --runtime-lib pb_runtime_x64.obj
```

Swap the target triple and runtime object for 32-bit:

```bash
PB64Basic build program.bas --exe --console \
  --target i686-pc-windows-msvc \
  --runtime-lib pb_runtime_x86.obj
```

## What is not claimed

No official PB/CC compiler is installed on the validation host, so the PB/CC
results are project build/runtime results and CHW/source review, **not** a
differential run against the official compiler. Real mouse-event timing and
exact ConPTY pixel geometry remain environment boundaries.
