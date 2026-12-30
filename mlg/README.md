# MLG (MyLittleGrid) for PB64Basic — 64-bit clean-room replacement

PB64Basic ships a 64-bit replacement for the MyLittleGrid custom control
(`MYLITTLEGRID`, by James E. Klutho). Two build forms are provided, because
existing PowerBASIC code uses both:

| File | Size | SHA256 |
| --- | --- | --- |
| `MLG.dll` | 582,144 B | `1A6E5A73E931C3794E73507FAC99B8DFF2E80982952FF5B75E246C5FF7F3BF8C` |
| `MLG.SLL` | 747,718 B | `04A68DAADCD58D257FA1572745EEE99FDC76804D644C9213C63DF37660B3D88E` |
| `MLG.lib` | 3,738 B | `73CEF4C90D73EB160C39C0B9E45B70A1763734F79E6BEEC31FA59D7631C529D2` |

- `MLG.dll` — run-time loaded DLL. Keep it beside the output EXE.
- `MLG.SLL` — static link library (COFF archive). `#LINK "MLG.SLL"` copies the
  control into the EXE; no file is needed at run time. The archive also carries
  a `PB64_LINK_PROTO` block, so a source that sets `%MLGSLL = 1` and only links
  the SLL compiles without any hand-written `DECLARE` — the same deal the
  original PowerBASIC SLL offers.
- `MLG.lib` — import library for the DLL route when a tool chain wants one.

With PB64Basic x64, a bare `LIB "MLG.DLL"` resolves to the shipped `mlg\MLG.dll`,
and a bare `#LINK "MLG.SLL"` resolves to `mlg\MLG.SLL` with its prototype block.
Explicit paths are left unchanged; i686 builds use the user's 32-bit files. Keep
`MLG.dll` beside the output EXE for distribution — if the packaged path is
missing, the runtime retries the bare DLL name.

## Source

- `MLG.bas` — DLL entry (`#COMPILE DLL`, 15 exports, includes the body).
- `MLG_SLL.bas` — SLL entry (`#COMPILE SLL "MLG.SLL"`, same 15 exports).
- `MLG_body.bas` — the whole implementation (`MYLITTLEGRID` window class,
  messages, notifications, painting, editing, sheets, printing).

Rebuild (from the repository root):

```
target\release\PB64Basic.exe build mlg\MLG.bas     --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj
target\release\PB64Basic.exe build mlg\MLG_SLL.bas --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj
```

The SLL build writes `MLG.SLL` and, from the `PB64_LINK_PROTO_BEGIN/END`
comment block in `MLG_SLL.bas`, the prototype member that `#LINK` consumers
read.

## Exports (15)

The original 32-bit `MLG.DLL` (the copy shipped with the GSFSoftware tutorial
packages, `%MLG_INCLUDE = 2013819`) exports exactly 14 names, checked with
`llvm-readobj --coff-exports`:

`MLGHSIZERPROC`, `MLGTABPROC`, `MLGVSIZERPROC`, `MLG_ARRAYREDIM`,
`MLG_ARRAYREDIMZ`, `MLG_CREATE`, `MLG_GET`, `MLG_GETEX`, `MLG_GETZ`,
`MLG_INIT`, `MLG_INITEX`, `MLG_PUT`, `MLG_PUTEX`, `MLG_PUTZ`

`MLG.dll` here exports those 14 plus `MLG_SETPROPERTY` (declared in `MLG.INC`)
= 15 names, so every symbol that linked against the vendor DLL also links
against this one.

Note on the two `MLG.INC` declarations that the vendor DLL does not implement:
`DECLARE FUNCTION MLG ... ALIAS "MLG"` (the generic `MLG(hGrid, op, PB)`
dispatcher built around `ParamBlock`) and `MLG_SetProperty`. The generic entry
is **not exported by the vendor 32-bit DLL either**, so a program that calls
`MLG(...)` could not have loaded against the shipped 32-bit control in the
first place, and none of the 117 collected MLG sample sources calls it. This
package therefore does not invent behaviour for it; `MLG_SETPROPERTY` is
provided (returns 0, no state change) because `MLG.INC` declares it.

`MLG_GETZ` / `MLG_PUTZ` / `MLG_ARRAYREDIMZ` are the ASCIIZ-string variants of
the same three operations; `MLG_CREATE` answers 0 without side effects, as the
control is created through `CONTROL ADD`.

## Coverage

- All 201 command-message and notification constants defined in `MLG.INC`
  (`%MLG_REFRESH` … `%MLGN_*`) are referenced by the implementation; 122
  distinct message handlers are dispatched.
- Implemented and exercised: cell get/put (single cell, bulk array, ASCIIZ),
  row/column totals and resizing, column formats (text, checkbox, static and
  editable combo, user button, date, number, bitmap), header text and colours,
  grid lines, row/column headers, information bar, splitters
  (single pane until a split is made; drag the corner grip to create a
  vertical and/or horizontal split, up to four panes, and drag a divider to
  move it; `%MLGN_SPLITTERCHANGE`), mouse wheel, block selection,
  multi-selection, edit-in-place with undo, sort ascending/descending (text and
  numeric), save/load of the whole grid, printing (margins, orientation,
  headers, preview) and work sheets (add, delete, rename, swap, select, sheet
  info, workbook properties) with `%MLGN_*` notifications for cell, row and
  column changes.
- Callbacks wired through `%MLG_SETCALLBACK`: draw, formula, number, date,
  list box, sheet type and information bar.

## What is *not* claimed

- This is an API-compatible implementation, not a byte-identical copy. Pixel
  details (exact grid colours, fonts, splitter grip drawing) can differ from
  the original 32-bit control.
- `MLG_CREATE` and `MLG_SETPROPERTY` return 0 without doing anything; grid
  creation goes through the `MYLITTLEGRID` window class as the original
  documentation describes. Freeze panes (`%MLG_FREEZE` / `%MLG_FREEZEPANES`)
  are not implemented — the author's own help marks `%MLG_FREEZE` deprecated —
  and `%MLG_OUTLINE` is accepted but not drawn.
- `MLG.INC` from the author's original package is **not** redistributed here.
  Keep your own copy: existing source compiles unchanged when it sits next to
  `MLG.dll` (x64) or is linked through `MLG.SLL`. Nothing in this folder
  replaces that include file.

## Notice

MyLittleGrid is Copyright (C) 2006 James E. Klutho (`MLG.INC` header:
"MyLittleGrid.inc by James E. Klutho Copyright May,2006"). `MLG.dll`,
`MLG.SLL`, `MLG.lib` and the three `.bas` files here are an independent
clean-room implementation written for PB64Basic: they contain no code, data
or documentation from the original `MLG.DLL` / `MLG.SLL` / `MLG.INC`, and the
original binaries were not disassembled. Applications that ship this control
should credit MyLittleGrid and its author, as the original package asks.
