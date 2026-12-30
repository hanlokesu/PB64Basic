# PBUtils 64-bit clean-room SLL for PB64Basic

Independent clean-room x64 implementation of the two functions exported by the
GSFSoftware tutorial helper `PBUtils.sll`:

| Export | Signature |
| --- | --- |
| `PBMsgbox` | `DECLARE FUNCTION PBMsgbox LIB "PBUtils.sll" ALIAS "PBMsgbox" (hApp AS LONG, strTitle AS STRING, strMessage AS STRING, strButtons AS STRING, lngIcon AS LONG, lngDefaultButton AS LONG, OPTIONAL strURL AS STRING) AS STRING` |
| `PBRemoveString` | `DECLARE FUNCTION PBRemoveString LIB "PBUtils.sll" ALIAS "PBRemoveString" (strString AS STRING, strCharacter AS STRING) AS STRING` |

The SLL embeds the same prototypes between `PB64_LINK_PROTO_BEGIN` and
`PB64_LINK_PROTO_END` in `PBUtils_SLL.bas`, so a bare `#LINK "PBUtils.SLL"`
supplies both declarations without any `DECLARE` in the caller.

## Files

- `PBUtils.sll` - 1,413,736 bytes, x86-64 static-link archive,
  SHA256 `8447C0C20E2E9E75FF44A10112A1107AB083ADA19C46A4560AA29EDDB6807BF9`.
- `PBUtils_body.bas` - 6,583 bytes, clean-room implementation,
  SHA256 `073367B7A2BA1283EF35990BCEC3AF402439BCA042C6810810398211DCE281A5`.
- `PBUtils_SLL.bas` - 505 bytes, SLL wrapper and `PB64_LINK_PROTO` block,
  SHA256 `5671D4B359A19E8B96100986F271D755DBD8765C88DF2AC596560E68B5A87B52`.

Rebuild (from the repository root, x64 runtime object beside the compiler):

```bat
PB64Basic.exe build pbutils\PBUtils_SLL.bas --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj
```

## Usage

On PB64Basic x64, existing source that uses the static-link route compiles
unchanged. A bare `#LINK "PBUtils.SLL"` (for example through the original
`PBUtils.inc`, which also supplies the four `#RESOURCE ICON` items) resolves to
this bundled `pbutils\PBUtils.SLL`. The original 32-bit `PBUtils.sll` can stay
beside the source; the redirect does not read it. Explicit paths with a drive
or slash are never redirected, and i686 builds do not use this file.

The SLL is linked into the output EXE, so the generated EXE needs no
`PBUtils.sll` at run time. The host EXE supplies the icon resources named
`PBCritical`, `PBInformation`, `PBQuestion` and `PBExclamation` (as the
original `PBUtils.inc` does); without them the icon image is blank or a
placeholder, but the dialog still works.

`PBMsgbox` behaviour:

- `strButtons` is a pipe-delimited list. Each caption is shown as written
  (`&` marks an accelerator) and the return value is the clicked caption with
  `&` removed. Empty `strButtons`, or a default index outside `0..count`,
  returns an empty string without showing a dialog.
- Empty title/message defaults to `No Title` / `No Message`.
- `lngIcon` 1..4 selects `PBCritical`, `PBInformation`, `PBQuestion`,
  `PBExclamation`; any other value falls back to `PBInformation`.
- Button controls are numbered 1001, 1002, ...; the label is 2000, the icon
  image 2010, and the optional link edit 2001. Dialog class is
  `PBWIN_DLG_CLASS`.
- A non-empty optional `strURL` adds a read-only `RichEdit20A` control
  (`riched20.dll`) with URL detection; clicking the link opens it with
  `ShellExecute`. Only the URL string is placed in the control.
- With default index 0 and no clicked button (for example Enter on the
  dialog), the dialog is shown again.

`PBRemoveString(strString, strCharacter)` returns `REMOVE$(strString, strCharacter)`:
every character that appears in `strCharacter` is removed.

## Original tutorials (original links, not redistributed)

GSFSoftware's `Tutorials` repository has no licence file, so the original
`PBUtils.bas`, `PBUtils.inc`, `PBUtils.dll`, `PBUtils.sll` and tutorial icon
files are not included here. Obtain them from the original repository:

- Repository: https://github.com/gsfsoftware/Tutorials
- `Projects_MsgBox_part3` (SLL route): https://github.com/gsfsoftware/Tutorials/tree/master/Projects_MsgBox_part3
- `Projects_MsgBox_part1` (DLL route): https://github.com/gsfsoftware/Tutorials/tree/master/Projects_MsgBox_part1
- `Projects_MsgBox_part2` (DLL route): https://github.com/gsfsoftware/Tutorials/tree/master/Projects_MsgBox_part2
- `WindowsCompiler_Part29` (DLL route): https://github.com/gsfsoftware/Tutorials/tree/master/WindowsCompiler_Part29

`Projects_MsgBox_part3` uses `#INCLUDE "PBUtils.inc"` (four icons plus
`#LINK "PBUtils.SLL"`) and is the tutorial verified unchanged through the x64
redirect. `Projects_MsgBox_part1`, `part2` and `WindowsCompiler_Part29` call
`IMPORT "PBUtils.DLL"` directly; this bundle covers the `PBUtils.SLL` route
only. To compile those DLL-import projects unchanged, use the original 32-bit
`PBUtils.DLL` with a 32-bit compiler; for PB64Basic x64 use the SLL route
shown by `part3`.

## Verification

- The original GSF `Projects_MsgBox_part3\Code\PB_MsgBox.bas` was copied
  without `PBUtils.sll`, compiled on x64 through the bare `#LINK "PBUtils.SLL"`
  redirect, and run. The PB64Basic dialog (class `PBWIN_DLG_CLASS`; the
  PB/Win 10 original uses the standard dialog class `#32770`) matched the
  original: title `Delete the Record?`, size 315x168 (original 315x167), label
  `What do you want to do with this record?`, buttons
  `Delete` / `Keep` / `Archive` at IDs 1001 / 1002 / 1003, RichEdit20A text
  `Click link below for more info` + `https://gsfsoftware.co.uk/PBTutorials/Recent.htm`;
  clicking each button returned `Delete`, `Keep` and `Archive`, the same three
  strings as the PB/Win 10 original.
- `examples\batch528_pbutils_test.bas` is the self-check: `PBRemoveString`
  edge cases, two real `PBMsgbox` dialogs (one plain, one with URL edit)
  closed from a worker thread with `BM_CLICK`, default-button handling, and
  invalid-argument returns. It prints `BATCH528=ok FAILURES:0` on x64 and a
  skip line on i686.

## Scope and notice

This is an API-compatible clean-room reimplementation, not a byte copy and not
pixel-identical. The original `PBUtils.sll` is a 32-bit ZE-format SLL; PB64Basic
i686 does not parse its prototype block. Use PB/Win 10 for the original 32-bit
SLL, or PB64Basic x64 with this clean-room SLL. Never mix 32-bit and 64-bit
files.

PBUtils / GSFSoftware Tutorials are by GSFSoftware / PowerBasic for Beginners.
No licence file was found in the GSFSoftware `Tutorials` repository. The files
in this folder are independent clean-room files and contain no code, data or
artwork from the original `PBUtils.bas`, `PBUtils.inc`, `PBUtils.sll`,
`PBUtils.dll` or tutorial icon files.
