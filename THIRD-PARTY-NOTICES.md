# Third-party notices

PB64Basic Enhanced bundles the following third-party work in the release ZIP.

## Windows API Headers III v. 1.07 (Jose Roca)

Folder in the release package: `include\WINAPI-III-3.1.07\`
The original header files are byte-identical to the author's distribution:
1,201 files, 78,555,444 bytes. One extra file, `README-PB64Basic.txt`, was
added by PB64Basic and is not part of the author's archive.

- Author: Jose Roca
- Download page: https://forum.it-berater.org/index.php/topic,5061.0.html
  (title: "Windows API Headers III v. 1.07"; the headers themselves carry
  `$JRS_HEADERS_VERSION = "3.1.07"` in `Windows.inc`)
- Copyright (c) 2011-2014 Jose Roca. Portions Copyright (c) Microsoft
  Corporation. All Rights Reserved. Individual files keep their own
  copyright lines.
- Source archive: `WINAPI_III_107.rar`, SHA256
  `17B1D359BC78EBDCF913CFE224F7577ACF5270C178D85193D0A1533704B9AAC7`.

### License terms (from the author's download page)

> These headers are freeware, not public domain. This means that you can use
> them for your own purposes, even in commercial applications, without paying
> a fee, but not to make derivative works from, sell or redistribute without
> permission. Also you must assume the entire risk of using them. Downloading
> the software indicates that you accept these terms.

> ... not extensions ... a full replacement. Therefore, you must not mix them
> with the PowerBASIC include files in any way, neither directly (via
> #INCLUDE), nor indirectly (via the include path in the IDE).

### Permission to bundle (written permission from the author)

PUMP forum, thread 142, post 1350,
https://pump.richheimer.de/showthread.php?tid=142

> You have my permission to include and redistribute my Windows headers as
> part of the PB64Basic package, provided they are kept unmodified and proper
> attribution is included. The "no derivative works" clause was never intended
> to prevent people from using the headers. ... Including the complete set of
> headers, unchanged and with attribution, is perfectly fine with me. ... If
> there are missing definitions, mistakes, or support needed for newer APIs,
> you are welcome to modify them as required for PB64Basic. I have no
> objection to that.

### What PB64Basic does with these headers

- They ship unmodified, in their own include root
  (`include\WINAPI-III-3.1.07\`), never merged with a PowerBASIC `WINAPI`
  folder and never copied into a PowerBASIC installation.
- `setup.bat` / `setup.ps1` offer this folder as one of the numbered choices
  for the default include folder (saved to `PB64Basic.ini`); a licensed
  PowerBASIC folder can be chosen instead, or `0` to skip.
- Corrections and additions needed by PB64Basic are kept outside the bundled
  files (a separate PB64Basic overlay include folder), never edited inside
  this copy.
- No WinFBX files are included.

## SQLite 3.55.0 (public domain)

Folder in the release package: `third_party\sqlite\`

- `third_party\sqlite\3.55.0\sqlite3.c` - official amalgamation source.
- `third_party\sqlite\3.55.0-x64\` - x64 `sqlite3.dll`, `sqlite3.lib`,
  `sqlite3.obj`, `sqlite3.def`.
- `third_party\sqlite\3.55.0-x86\` - matching i686 (32-bit) files.

The DLLs and `.def` files come from the official SQLite 3.55.0 Windows DLL
packages. The `.obj` files were compiled from `sqlite3.c` with clang 22.1.8
using `-DSQLITE_OMIT_LOAD_EXTENSION -DSQLITE_THREADSAFE=1`, and the `.lib` files
were generated from `sqlite3.def` with `llvm-dlltool`. `SHA256SUMS.txt` records
the exact packaged bytes.

SQLite is in the public domain. The official copyright page
(https://www.sqlite.org/copyright.html) states that anyone is free to copy,
modify, publish, use, compile, sell, or distribute the original SQLite code in
source or compiled binary form for any purpose, commercial or non-commercial.
No license is required.

## RMChart 4.12 (Rainer Morgen) - clean-room 64-bit compatibility DLL

Folder in the release package: `rmchart\`

- `rmchart\rmchart.inc` - original RMChart 4.12 include file, unmodified.
- `rmchart\RMCHART.dll` - independent clean-room 64-bit implementation built
  from the public `rmchart.inc` API declarations with Windows GDI+ / GDI.
- `rmchart\RMCHART.bas` - clean-room source for that DLL.

RMChart is Copyright (C) 2004-2005 Rainer Morgen (rmchart.com, now offline).
The original licence allows royalty-free use and distribution of `rmchart.dll`
and `rmchart.ocx` with an application provided the application mentions that
it uses RMChart; it prohibits decompiling, modifying or creating derivative
works from the original binary. No original RMChart binary code or data is
included in `RMCHART.dll` or `RMCHART.bas`. The original 32-bit `rmchart.dll`
is not included in the PB64Basic release zip; a GitHub-hosted copy of the
original `RMCHART.zip` package is provided as a separate release asset.
## MyLittleGrid / MLG (James E. Klutho) - clean-room 64-bit compatibility control

Folder in the release package: `mlg\`

- `mlg\MLG.dll` - independent clean-room 64-bit implementation built from the
  public `MLG.INC` declarations and its documented message set, using Windows
  GDI / common controls.
- `mlg\MLG.SLL` - the same implementation built as a static link library.
- `mlg\MLG.lib`, `mlg\MLG.bas`, `mlg\MLG_SLL.bas`, `mlg\MLG_body.bas` - import
  library and clean-room source for both builds.
- `mlg\README.md` - file list, coverage, scope and notice.

MyLittleGrid is Copyright (C) 2006 James E. Klutho (`MLG.INC` header:
"MyLittleGrid.inc by James E. Klutho Copyright May,2006"). The original
package did not ship a licence text that this project could locate, and its
author site (`planetsquires.com/mylittlegrid.html`, `mylittlegrid.com`) is
offline. `MLG.dll`, `MLG.SLL`, `MLG.lib` and the three `.bas` files contain no
code, data or documentation from the original `MLG.DLL` / `MLG.SLL` /
`MLG.INC`, and the original binaries were not disassembled. The author's
`MLG.INC` is not included in the release zip; users keep their own copy.
Applications that ship this control should credit MyLittleGrid and its author,
as the original package asks.

## zSpinPB10 (GSF Software / PowerBasic for Beginners) - clean-room 64-bit compatibility SLL

Folder in the release package: `zspin\`

- `zspin\zSpinPB10.sll` - independent clean-room 64-bit static-link SLL
  exporting `ZSPINNERINIT` and `ZSPINNERCLOSE`.
- `zspin\zSpinPB10_body.bas`, `zspin\zSpinPB10_SLL.bas` - clean-room source
  and SLL wrapper.
- `zspin\demo.ski` - synthetic four-frame 32x32 spinner sheet created for
  this package; it contains no artwork from the original tutorial files.
- `zspin\README.md` - file list, `.ski` format, usage, scope and notice.

zSpinPB10 and the GSFSoftware `Tutorials` repository
(https://github.com/gsfsoftware/Tutorials) are by GSFSoftware / PowerBasic for
Beginners. No licence file was found in the GSFSoftware `Tutorials`
repository. The original 32-bit `zSpinPB10.sll` (ZE SLL container), the
tutorial `.bas` files and the original `.ski` artwork are not included in the
PB64Basic release zip; users can obtain them from the original repository.
`zSpinPB10.sll`, the two `.bas` files and `demo.ski` contain no code, data or
artwork from the original `zSpinPB10.sll`, tutorial `.bas` files or original
`.ski` files. Applications that use zSpinPB10 should credit GSFSoftware /
PowerBasic for Beginners.

## PBUtils (GSF Software / PowerBasic for Beginners) - clean-room 64-bit compatibility SLL

Folder in the release package: `pbutils\`

- `pbutils\PBUtils.sll` - independent clean-room 64-bit static-link SLL
  exporting `PBMsgbox` and `PBRemoveString`.
- `pbutils\PBUtils_body.bas`, `pbutils\PBUtils_SLL.bas` - clean-room source
  and SLL wrapper.
- `pbutils\README.md` - file list, API, usage, scope and notice.

PBUtils and the GSFSoftware `Tutorials` repository
(https://github.com/gsfsoftware/Tutorials) are by GSFSoftware / PowerBasic for
Beginners. No licence file was found in the GSFSoftware `Tutorials`
repository. The original 32-bit `PBUtils.sll` (ZE SLL container), `PBUtils.dll`,
`PBUtils.bas`, `PBUtils.inc` and tutorial icon files are not included in the
PB64Basic release zip; users can obtain them from the original repository.
`PBUtils.sll`, `PBUtils_body.bas` and `PBUtils_SLL.bas` contain no code, data
or artwork from the original `PBUtils` files or tutorial icon files.
Applications that use PBUtils should credit GSFSoftware / PowerBasic for
Beginners.
