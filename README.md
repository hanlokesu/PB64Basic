# PB64Basic

[**Latest changes**](https://github.com/hanlokesu/PB64Basic/releases) · [**Download latest**](https://github.com/hanlokesu/PB64Basic/releases/latest)  
[**How to use**](#getting-started-new-users) · [**Documentation map**](docs/INDEX.md) · [**JK-IDE integration**](jkide/README-jkide.md) · [**PB/CC**](docs/PBCC.md) · [**PB64Basic Android**](PB64Basic-Android/README.md) · [**PB64Basic x64**](docs/TARGETS.md#x64-target) · [**PB64Basic x86**](docs/TARGETS.md#x86-target) · [**PB64Basic CHM**](jkide/README.md#pb64basic-chm) · [**RMChart**](#rmchart-with-pb64basic) · [**MLG**](#mlg-with-pb64basic) · [**SQLite**](#sqlite-with-pb64basic) · [**zSpinPB10**](#zspinpb10-with-pb64basic) · [**PBUtils**](#pbutils-with-pb64basic) · [**PB64Basic IDE**](#pb64basic-ide) · [**Comparison videos**](#comparison-videos)

[![CI](https://github.com/hanlokesu/PB64Basic/actions/workflows/ci.yml/badge.svg)](https://github.com/hanlokesu/PB64Basic/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/hanlokesu/PB64Basic)](https://github.com/hanlokesu/PB64Basic/releases)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)


![demo](assets/pb64basic-demo.gif)

**No source changes required.** PB64Basic compiles existing PowerBASIC source code as-is. The official PowerBASIC compilers are 32-bit only. PB64Basic is the open-source path to build the same source as a native 64-bit Windows application, and it publishes a per-keyword coverage matrix you can check line by line.

PB64Basic is an open-source PowerBASIC-to-LLVM compiler for 64-bit and 32-bit Windows. It is written in Rust with zero external crate dependencies.

**Current coverage:** 922 official PowerBASIC keywords available — 920 implemented by this project, 2 established in the official documentation, and **0 official keywords not implemented**. The full matrix is maintained in [`docs/statement-coverage.md`](docs/statement-coverage.md).

Prebuilt Windows binaries are on the [Releases page](https://github.com/hanlokesu/PB64Basic/releases). New users can start with [Getting Started](#getting-started-new-users); JK-IDE integration, the PB64Basic help file, and the Android build path are documented below.

PB64Basic began as a fork of [benstopics/powerbasilisk](https://github.com/benstopics/powerbasilisk). Early releases fixed an upstream linker-flag bug and added statements that upstream silently dropped; the current tree has since moved far beyond that initial scope. The changelog below is the authoritative history.

> The old `hanlokesu/powerbasilisk` URL resolves to this repository.

## RMChart with PB64Basic

PB64Basic ships a clean-room 64-bit replacement for RMChart 4.12 (`RMCHART.dll`), built from the public `rmchart.inc` API declarations. It exports all 186 `RMC_*` functions declared there, so existing PowerBASIC code that does `#INCLUDE "rmchart.inc"` and links `LIB "RMCHART.DLL"` compiles unchanged for x64: the compiler resolves those bare file names to the bundled `rmchart\` files.

- **Bundled 64-bit files (`rmchart\`)**:
  - `RMCHART.dll` — 64-bit (x86-64) clean-room DLL, 186 `RMC_*` exports.
  - `rmchart.inc` — original RMChart 4.12 include file, unmodified.
  - `RMCHART.bas` — clean-room source; rebuild with `PB64Basic.exe build RMCHART.bas --dll --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj`.
  - `README.md` — file list, usage and scope.
- **How to use (x64)**:
  1. Compile with PB64Basic x64 (command line or JK-IDE **PB64Basic (64bit)**). A bare `#INCLUDE "rmchart.inc"` and `LIB "RMCHART.DLL"` resolve to the bundled `rmchart\` files automatically, so no copy is needed; an explicit path is left unchanged.
  2. Keep `RMCHART.dll` beside the output EXE when you distribute the program. If the compiler's own path is not present on the target machine, the runtime retries the DLL by bare file name beside the EXE.
  3. No source changes are needed.
- **How to use (i686 / 32-bit)**: use the original 32-bit `rmchart.dll` with the same `rmchart.inc` beside your source. Never mix the 32-bit and 64-bit DLLs. The PB64Basic release zip does not contain the original 32-bit `rmchart.dll`; get the original RMChart package from the GitHub-hosted copy of `RMCHART.zip` under the [v0.2.318 release assets](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.318/RMCHART.zip) if the old `rmchart.com` download is unavailable.
- **Original RMChart examples (optional, original publisher links, not mirrored here)**: the RMChart 4.12 package includes `PieChart.bas` and `Test.bas`; the GSFSoftware PowerBASIC tutorial site publishes further RMChart examples. These third-party files are not redistributed with PB64Basic - download them from the original site:
  - Tutorial index: https://gsfsoftware.co.uk/PBTutorials/Keywords/CHARTS.html
  - RMChart introduction: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart.zip
  - Generic Pie chart generator: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart_PieChart.zip
  - Generic Bar chart generator: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart_BarChart.zip
  - Active chart application: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart_ActiveChart.zip
  - Dashboards Part 1: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/RMCHART.zip
  - Dashboards Part 2-5: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/Projects_Dashboards_part2.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/Projects_Dashboards_part3.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/Projects_Dashboards_part4.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/Projects_Dashboards_part5.zip
  - Unzip a tutorial and compile its `.bas` unchanged. For an x64 build the bare include and DLL names resolve to the bundled `rmchart\` files automatically; for an i686 build keep the tutorial's original 32-bit `rmchart.dll` and `rmchart.inc`.
- **Verified**: all 186 `rmchart.inc` functions are implemented and exported. Ten collected original RMChart samples (official `PieChart.bas` and `Test.bas`, plus the GSFSoftware ActiveChart, GenericBarChartGenerator, GenericPieChartGenerator and Dashboards Part 1-5 sources) compile unchanged and run with both the 32-bit original DLL and the 64-bit replacement; `examples\batch523_test.bas` is the headless self-check (`BATCH523=ok FAILURES:0`), and an all-API compile/run probe calls all 186 functions.
- **Scope and limits**: this is an API-compatible implementation, not a pixel-identical copy. Many newer setters store state that the renderer does not yet consume; tooltips return 0; zoom and magnifier only store state; one chart control is tracked at a time; `RMC_Draw2Printer` was verified with a DC rather than printer hardware.
- **Notice**: RMChart is Copyright (C) 2004-2005 Rainer Morgen (rmchart.com, now offline). `rmchart.inc` is the original unmodified include file; `RMCHART.dll` and `RMCHART.bas` are an independent clean-room implementation and contain no code or data from the original `rmchart.dll`. As the original licence requires, applications that ship RMChart must mention that they use RMChart.

## SQLite with PB64Basic

PB64Basic ships a self-contained SQLite 3.55.0 bundle for both the x64 and i686 targets, so no separate SQLite download or 32-bit DLL conversion is needed. SQLite is in the public domain.

- **Bundled files (`third_party\sqlite\`)**: `3.55.0\sqlite3.c` (official amalgamation source), `3.55.0-x64\` (`sqlite3.dll`, `sqlite3.lib`, `sqlite3.obj`, `sqlite3.def`), `3.55.0-x86\` (matching 32-bit files), plus `README.md` and `SHA256SUMS.txt`.
- **Declaration files (`include\PB64Basic\`)**:
  - `sqlite3.pb64.inc` — dynamic route (`LIB "sqlite3.dll"`). Copy `sqlite3.dll` and `sqlite3.lib` from the matching architecture folder beside your source, and keep `sqlite3.dll` beside the output EXE.
  - `sqlite3.static.pb64.inc` — static route (`#LINK "sqlite3.obj"`). Copy `sqlite3.obj` from the matching architecture folder beside your source; the output EXE is self-contained and does not need `sqlite3.dll` at run time.
- **How to use**:
  1. Pick the folder matching your target: `3.55.0-x64` for x64, `3.55.0-x86` for i686. Never mix the two architectures.
  2. Copy the files from that folder beside your source, then include `include\PB64Basic\sqlite3.pb64.inc` (dynamic) or `include\PB64Basic\sqlite3.static.pb64.inc` (static).
  3. Build for the matching target.
- **API subset**: 20 SQLite C functions are declared: `sqlite3_libversion`, `sqlite3_libversion_number`, `sqlite3_open`, `sqlite3_close`, `sqlite3_exec`, `sqlite3_prepare_v2`, `sqlite3_step`, `sqlite3_reset`, `sqlite3_finalize`, `sqlite3_bind_int`, `sqlite3_bind_text`, `sqlite3_column_count`, `sqlite3_column_int`, `sqlite3_column_int64`, `sqlite3_column_text`, `sqlite3_column_bytes`, `sqlite3_column_type`, `sqlite3_changes`, `sqlite3_last_insert_rowid`, `sqlite3_errmsg`. Handles are `QUAD` on x64 and `DWORD` on i686 through `#IF %TARGET_64`.
- **Original PowerBASIC SQLite examples (optional, original publisher links, not mirrored here)**: the GSFSoftware PowerBASIC tutorial site publishes two SQLite tutorial packages with full source (`ccSQLite_starter.bas`, and in part 2 the `SQLite_lib.inc` wrapper library), and PowerBASIC community forums carry SQLite code threads. These third-party files are not redistributed with PB64Basic - download them from the original sites:
  - Tutorial index (SQL category): https://www.gsfsoftware.co.uk/PBTutorials/Keywords/SQL.html
  - SQLite database engine - part 1 (adds SQLite access to a PowerBASIC application): https://github.com/gsfsoftware/Tutorials/tree/master/ThirdParty_SQLlite_part1 , zip https://www.gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_SQLlite_part1.zip , source view https://www.gsfsoftware.co.uk/PBTutorials/HTML_files/32638_ccSQLite_starter_bas.html , video https://youtu.be/28odRbKc7Ps
  - SQLite database engine - part 2 (generic `SQLite_lib.inc` library): https://github.com/gsfsoftware/Tutorials/tree/master/ThirdParty_SQLlite_part2 , zip https://www.gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_SQLlite_part2.zip , source view https://www.gsfsoftware.co.uk/PBTutorials/HTML_files/32642_ccSQLite_starter_bas.html , video https://youtu.be/d-DgNhXXqVg
  - PowerBASIC Peer Support Community threads with SQLite code: Sqlite query with callback https://forum.powerbasic.com/forum/user-to-user-discussions/powerbasic-for-windows/37810-sqlite-query-with-callback , Run-time Pseudo-variables and cursors for PB/SQLite https://forum.powerbasic.com/forum/user-to-user-discussions/third-party-addons/56694-run-time-pseudo-variables-and-cursors-for-pb-sqlite , SQLite/SQLitening Query - Three Tables https://forum.powerbasic.com/forum/user-to-user-discussions/third-party-addons/60686-sqlite-sqlitening-query-three-tables , in-memory SQLite database vs UDT https://forum.powerbasic.com/forum/user-to-user-discussions/programming/43920-in-memory-sqlite-database-vs-udt
  - Stack Overflow question with PowerBASIC sqlite3 wrapper code: https://stackoverflow.com/questions/65300501/create-bstr-from-asciiz-ptr-in-powerbasic-sqlite3-wrapper
  - SQLitening, a separate third-party SQLite client/server library written in 32-bit PowerBASIC (not part of PB64Basic): https://www.planetsquires.com/protect/forum/index.php?board=46.0 , SQLite Client Server Source thread https://www.planetsquires.com/protect/forum/index.php?topic=4036.0 , SQLite3 client/server https://forum.it-berater.org/index.php/topic,1318.0.html
  - The GSFSoftware tutorials target 32-bit PowerBASIC and bring their own 32-bit `LONG` handle declarations for `sqlite3.dll` (the 32-bit `sqlite3.dll` stays beside the `.bas`), so they are not x64 drop-ins. For an x64 build use the bundled `include\PB64Basic\sqlite3.pb64.inc` declarations (QUAD handles) with `third_party\sqlite\3.55.0-x64\sqlite3.dll`, as in the **How to use** steps above.
- **Verified matrix**: SQLite 3.55.0 passed the 11-step probe with PB64Basic in all four combinations — x64 dynamic, x64 static, i686 dynamic, and i686 static. Each static EXE ran alone in an empty directory with no `sqlite3.dll`.
- **Help**: the "SQLite with PB64Basic" page in `jkide\PB64Basic.chm` documents both routes, the function table, and a complete `Ada 36` example.

## MLG with PB64Basic

PB64Basic ships a clean-room 64-bit replacement for MyLittleGrid (`MYLITTLEGRID`), the grid control from James E. Klutho's `MLG.INC` / `MLG.DLL` package, built from the public declarations in that include file. It comes in the same two forms as the original — a DLL loaded at run time and a static-link SLL — so existing source compiles unchanged with its own `MLG.INC`. On x64, a bare `LIB "MLG.DLL"` or `#LINK "MLG.SLL"` resolves to the bundled `mlg\` files automatically.

- **Bundled 64-bit files (`mlg\`)**:
  - `MLG.dll` — 64-bit (x86-64) clean-room DLL with 15 exports: the 14 names the vendor `MLG.DLL` exports (`MLG_INIT`, `MLG_INITEX`, `MLG_GET`, `MLG_GETZ`, `MLG_GETEX`, `MLG_PUT`, `MLG_PUTZ`, `MLG_PUTEX`, `MLG_ARRAYREDIM`, `MLG_ARRAYREDIMZ`, `MLG_CREATE`, `MLGHSIZERPROC`, `MLGVSIZERPROC`, `MLGTABPROC`) plus `MLG_SETPROPERTY`, which `MLG.INC` declares.
  - `MLG.SLL` — static link library with the same 15 exports; it also carries the prototype block, so `#LINK "MLG.SLL"` alone is enough and no file is needed at run time.
  - `MLG.lib` — import library for the DLL route.
  - `MLG.bas` / `MLG_SLL.bas` / `MLG_body.bas` — clean-room source; rebuild with `PB64Basic.exe build mlg\MLG.bas --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj` (use `MLG_SLL.bas` for the SLL).
  - `README.md` — file list, coverage, scope and notice.
- **How to use (x64, DLL route)**:
  1. Keep your copy of `MLG.INC` beside your `.bas` source or on an include path - the author's include file is not redistributed with PB64Basic.
  2. Compile with PB64Basic x64 (command line or JK-IDE **PB64Basic (64bit)**). A bare `LIB "MLG.DLL"` resolves to the bundled `mlg\MLG.dll`, so no copy is needed; an explicit path is left unchanged.
  3. Keep `MLG.dll` beside the output EXE when you distribute the program. If the compiler's own path is not present on the target machine, the runtime retries the DLL by bare file name beside the EXE. No source changes are needed.
- **How to use (x64, SLL route)**: set `%MLGSLL = 1` before `#INCLUDE "MLG.INC"` and use `#LINK "MLG.SLL"`. On x64 the bare name resolves to the bundled `mlg\MLG.SLL`. With that flag the include file supplies no declarations; the prototypes come from the SLL, exactly as the original PowerBASIC SLL does it. The output EXE is self-contained.
- **How to use (i686 / 32-bit)**: use the original 32-bit `MLG.DLL` (or `MLG.SLL`) with the same `MLG.INC`; i686 builds are not redirected. Never mix the 32-bit and 64-bit files.
- **Original MLG examples (optional, original publisher links, not mirrored here)**: the author's `mylittlegrid` page is gone, so the largest surviving collection is Mike G. Green's GSFSoftware PowerBASIC tutorial site plus the PowerBASIC support forum. These third-party files are not redistributed with PB64Basic - download them from the original sites:
  - Tutorial index (MLG category, 26 entries): https://gsfsoftware.co.uk/PBTutorials/Keywords/GRID.html
  - Third-party controls with MLG, Parts 1-7: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Part1.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Part2.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Part3.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Part4.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Part5.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Part6.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Part7.zip
  - SQL-backed grids with MLG, Parts 1-4: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_SQL_MLG_Part1.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_SQL_MLG_Part2.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_SQL_MLG_Part3.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_SQL_MLG_Part4.zip
  - Custom data entry forms (CDEF) with MLG, Parts 1-6: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_CDEF_MLG_part1.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_CDEF_MLG_part2.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_CDEF_MLG_part3.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_CDEF_MLG_part4.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_CDEF_MLG_part5.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_CDEF_MLG_part6.zip
  - MLG Lite (compact grid), Parts 1-8: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_Part1.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_part2.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_part3.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_part4.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_part5.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_part6.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_part7.zip , https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_MLG_Lite_part8.zip
  - CSV viewer built on MLG Lite: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/Windows_Snippets_CSV_viewer.zip
  - All third-party tutorial packages in one page: https://www.gsfsoftware.co.uk/PBTutorials/Win%203rd%20Party.htm
  - Read the source in the browser instead of unzipping: https://gsfsoftware.co.uk/PBTutorials/HTML_files/16023_MLG_demo_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/16024_MLG_demo_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/17031_MLG_grid_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/23130_MLG_Demo_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/23188_MLG_Lite_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/23206_MLG_CodeLibrary_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/23208_MLG_CodeLibrary_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/23226_MLG_Lite_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/27351_MLG_grid_bas.html , https://gsfsoftware.co.uk/PBTutorials/HTML_files/31559_AutoForm_bas.html
  - Forum threads that show MLG in use (FireFly, custom controls): https://www.planetsquires.com/protect/forum/index.php?topic=3375.0 , https://www.planetsquires.com/protect/forum/index.php?topic=3687.0 , https://www.planetsquires.com/protect/forum/index.php?topic=3957.0
  - Unzip a tutorial, keep its `MLG.INC` beside the `.bas`, and compile the `.bas` unchanged. For an x64 build the bare `LIB "MLG.DLL"` or `#LINK "MLG.SLL"` resolves to the bundled `mlg\` files; for an i686 build keep the tutorial's original 32-bit files.
- **Verified**: all 201 command-message and notification constants of `MLG.INC` are handled (122 distinct message cases); the 54 remaining names in the author's help are parameter selectors passed in `wParam`/`lParam`, not messages. 46 demo programs built from the 26 GSFSoftware tutorial packages compile unchanged and start on x64: 31 show their grid window, 2 are CSV viewers that first open their own "Select CSV file to load" dialog, 7 AutoForm demos stop on their own configuration-file check and 6 CDEF demos stop on their own grid-definition database check. `examples\batch524_mlg_test.bas` is the DLL-route self-check (`BATCH524=ok FAILURES:0`) and `examples\batch525_mlg_sll_test.bas` is the SLL-route self-check (`BATCH525=ok FAILURES:0`, runs in an empty folder with no `MLG.dll`).
- **Scope and limits**: this is an API-compatible implementation, not a pixel-identical copy; exact colours and splitter grip drawing can differ. `MLG_CREATE` and `MLG_SETPROPERTY` return 0 without doing anything - grids are created through the `MYLITTLEGRID` window class as the original documentation describes. Freeze panes (`%MLG_FREEZE`, marked deprecated in the author's help) and the outline gutter are not drawn. The generic `MLG(hGrid, op, PB)` entry that `MLG.INC` declares is not exported by the vendor 32-bit `MLG.DLL` either - a program calling it cannot load against the original control - so no behaviour is invented for it. The author's `MLG.INC` is not shipped: keep your own copy.
- **Notice**: MyLittleGrid is Copyright (C) 2006 James E. Klutho (`MLG.INC`: "MyLittleGrid.inc by James E. Klutho Copyright May,2006"). `MLG.dll`, `MLG.SLL`, `MLG.lib` and the three `.bas` files are an independent clean-room implementation, contain no code or data from the original `MLG.DLL` / `MLG.SLL` / `MLG.INC`, and the original binaries were not disassembled. Applications that ship this control should credit MyLittleGrid and its author, as the original package asks.

## zSpinPB10 with PB64Basic

PB64Basic ships a clean-room 64-bit replacement for GSFSoftware's `zSpinPB10.sll`, the spinner helper used by the "Windows Splash Screens" PowerBASIC tutorials. The original exports only `ZSPINNERINIT` and `ZSPINNERCLOSE`; both are implemented. Existing source that does `#LINK "zSpinPB10.sll"` compiles unchanged for x64: the bare file name resolves to the bundled `zspin\zSpinPB10.sll`.

- **Bundled 64-bit files (`zspin\`)**:
  - `zSpinPB10.sll` — 64-bit (x86-64) clean-room static-link SLL exporting `ZSPINNERINIT` and `ZSPINNERCLOSE`, with a `PB64_LINK_PROTO` block so `#LINK` alone supplies the prototypes.
  - `zSpinPB10_body.bas` / `zSpinPB10_SLL.bas` — clean-room source and SLL wrapper; rebuild with `PB64Basic.exe build zspin\zSpinPB10_SLL.bas --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj`.
  - `demo.ski` — synthetic 4-frame 32x32 spinner sheet created for this package, so the SLL can be tried without third-party artwork.
  - `README.md` — file list, `.ski` format, usage, scope and notice.
- **How to use (x64)**: compile the existing source (or your own `.bas` containing `#LINK "zSpinPB10.sll"`) with PB64Basic x64. A bare `#LINK "zSpinPB10.sll"` resolves to the bundled `zspin\zSpinPB10.sll`; an explicit path is left unchanged. Call `zSpinnerInit(hParent, pathToSki, 0)` and `zSpinnerClose`; the window is centered on the parent window's rectangle (or the primary screen when `hParent = 0`) and advances one frame every 75 ms on the caller's message pump. The SLL is linked into the EXE, so the output EXE needs no file at run time.
- **How to use (i686 / 32-bit)**: keep the original 32-bit `zSpinPB10.sll` with the original GSFSoftware tutorial under PB/Win 10. PB64Basic i686 does not redirect the SLL and does not parse the original ZE-format SLL prototype block (the unchanged tutorial fails there with an unknown `ZSPINNERINIT` error), so use PB/Win 10 for a 32-bit build or the PB64Basic x64 target with the bundled clean-room SLL. Never mix the 32-bit and 64-bit SLLs.
- **Original GSFSoftware splash-screen tutorials (optional, original links, not mirrored here)**: GSFSoftware's `Tutorials` repository publishes the original `.bas`, `.ski` and 32-bit SLL files, and has no licence file, so they are not redistributed with PB64Basic - download them from the original repository:
  - Repository: https://github.com/gsfsoftware/Tutorials
  - `Windows_Splash_Screens_part1`: https://github.com/gsfsoftware/Tutorials/tree/master/Windows_Splash_Screens_part1
  - `Windows_Splash_Screens_part2`: https://github.com/gsfsoftware/Tutorials/tree/master/Windows_Splash_Screens_part2
  - `Both_Libraries_Splash_Progress_Screens_part_1`: https://github.com/gsfsoftware/Tutorials/tree/master/Both_Libraries_Splash_Progress_Screens_part_1
  - Unzip a tutorial and compile its `.bas` unchanged: for x64 the bare `#LINK "zSpinPB10.sll"` resolves to the bundled `zspin\zSpinPB10.sll` and the original 32-bit SLL can stay beside the source untouched; for i686 use the tutorial's original 32-bit SLL.
- **Verified**: the original `Windows_Splash_Screens_part1` (v030) tutorial compiles unchanged on x64 through the redirect and ran its complete flow (gear01 209x209 spinner, First Dialog, loading 150x150 spinner, close, Finished message box), matching the PB/Win 10 32-bit run. Captured frames matched the original `.ski` sprites with 0.0 mean error: gear01 3/3 frames, wait 8/8, loading 10/10 (collected across sampling runs because screen capture is slower than the 75 ms frame interval). `examples\batch527_zspin_test.bas` is the headless self-check (`BATCH527=ok FAILURES:0` on x64; i686 prints a skip line).
- **Scope and limits**: this is a clean-room implementation of the two exports (the original has only these two), verified against the original tutorial behavior on the tested `.ski` version-1 assets, not a copy of the binary. `flags` is accepted for signature compatibility and ignored (pass `0`); the `.ski` header version field is read but not rejected for other values; one spinner is active at a time; the caller must keep pumping messages while it is shown.
- **Notice**: zSpinPB10 / GSFSoftware Tutorials are by GSFSoftware / PowerBasic for Beginners. No licence file was found in the GSFSoftware `Tutorials` repository. `zSpinPB10.sll`, the two `.bas` files and `demo.ski` are independent clean-room files and contain no code, data or artwork from the original `zSpinPB10.sll`, tutorial `.bas` files or original `.ski` files. Applications that use zSpinPB10 should credit GSFSoftware / PowerBasic for Beginners.

## PBUtils with PB64Basic

PB64Basic ships a clean-room 64-bit replacement for GSFSoftware's `PBUtils.sll`, the message-box helper used by the GSF "Message Box" PowerBASIC tutorials. The original exports only `PBMsgbox` and `PBRemoveString`; both are implemented. Existing source that does `#INCLUDE "PBUtils.inc"` and `#LINK "PBUtils.SLL"` compiles unchanged for x64: the bare `PBUtils.SLL` name resolves to the bundled `pbutils\PBUtils.SLL`.

- **Bundled 64-bit files (`pbutils\`)**:
  - `PBUtils.sll` — 64-bit (x86-64) clean-room static-link SLL exporting `PBMsgbox` and `PBRemoveString`, with a `PB64_LINK_PROTO` block so `#LINK` alone supplies both prototypes.
  - `PBUtils_body.bas` / `PBUtils_SLL.bas` — clean-room source and SLL wrapper; rebuild with `PB64Basic.exe build pbutils\PBUtils_SLL.bas --target x86_64-pc-windows-msvc --runtime-lib pb_runtime_x64.obj`.
  - `README.md` — API, file sizes, SHA256, behavior, tutorial links, scope and notice.
- **How to use (x64)**: compile the existing source (or your own `.bas` with `#LINK "PBUtils.SLL"`) with PB64Basic x64. A bare `#LINK "PBUtils.SLL"` resolves to the bundled `pbutils\PBUtils.SLL`; an explicit path is left unchanged. Keep `PBUtils.inc` and the four icon files from the tutorial beside your source: `PBUtils.inc` supplies the `PBCritical` / `PBInformation` / `PBQuestion` / `PBExclamation` resources and the `#LINK` line. The original 32-bit `PBUtils.sll` can stay in the same folder untouched; the redirect ignores it on x64. The clean-room SLL is linked into the output EXE, so the EXE needs no `PBUtils.sll` at run time.
- **How to use (i686 / 32-bit)**: keep the original 32-bit `PBUtils.sll` with the original GSF tutorial under PB/Win 10. PB64Basic i686 does not redirect the SLL and does not parse the original ZE-format SLL prototype block, so use PB/Win 10 for a 32-bit build or the PB64Basic x64 target with the bundled clean-room SLL. Never mix the 32-bit and 64-bit SLLs.
- **API behavior**: `PBMsgbox` takes a pipe-delimited button list, optional `lngDefaultButton` (0 means no default), icon index 1..4, and an optional URL; the clicked caption is returned with `&` removed. A non-empty URL adds a read-only `RichEdit20A` hyperlink control opened with `ShellExecute`. `PBRemoveString` returns `REMOVE$(strString, strCharacter)`. Empty buttons or an out-of-range default return an empty string without a dialog. Full details are in `pbutils\README.md`.
- **Original GSFSoftware tutorials (optional, original links, not mirrored here)**: GSFSoftware's `Tutorials` repository has no licence file, so the original `PBUtils.bas`, `PBUtils.inc`, `PBUtils.dll`, `PBUtils.sll` and icon files are not redistributed with PB64Basic - download them from the original repository:
  - Repository: https://github.com/gsfsoftware/Tutorials
  - `Projects_MsgBox_part3` (SLL route used by the x64 redirect): https://github.com/gsfsoftware/Tutorials/tree/master/Projects_MsgBox_part3
  - `Projects_MsgBox_part1` (DLL route): https://github.com/gsfsoftware/Tutorials/tree/master/Projects_MsgBox_part1
  - `Projects_MsgBox_part2` (DLL route): https://github.com/gsfsoftware/Tutorials/tree/master/Projects_MsgBox_part2
  - `WindowsCompiler_Part29` (DLL route): https://github.com/gsfsoftware/Tutorials/tree/master/WindowsCompiler_Part29
- **Verified**: the original `Projects_MsgBox_part3\Code\PB_MsgBox.bas` was copied without `PBUtils.sll`, compiled unchanged on x64 through the bare `#LINK "PBUtils.SLL"` redirect, and run. Dialog class `PBWIN_DLG_CLASS` (the PB/Win 10 original uses `#32770`), title `Delete the Record?`, size 315x168 (PB/Win 10 original 315x167), label text, buttons `Delete` / `Keep` / `Archive` (IDs 1001..1003), RichEdit20A URL text and all three click return values matched the original. `examples\batch528_pbutils_test.bas` is the headless self-check (`BATCH528=ok FAILURES:0` on x64; i686 prints a skip line).
- **Scope and limits**: API-compatible clean-room implementation, not pixel-identical. This bundle covers the `PBUtils.SLL` route used by `Projects_MsgBox_part3`; the original `Projects_MsgBox_part1`, `part2` and `WindowsCompiler_Part29` call `IMPORT "PBUtils.DLL"` directly and are not changed by this redirect - use the original 32-bit DLL with a 32-bit compiler for those, or the SLL route on x64. Without the tutorial icon resources the icon image is blank/placeholder, but the dialog still works.
- **Notice**: PBUtils / GSFSoftware Tutorials are by GSFSoftware / PowerBasic for Beginners. No licence file was found in the GSFSoftware `Tutorials` repository. `PBUtils.sll`, `PBUtils_body.bas` and `PBUtils_SLL.bas` are independent clean-room files and contain no code, data or artwork from the original `PBUtils.bas`, `PBUtils.inc`, `PBUtils.dll`, `PBUtils.sll` or tutorial icon files. Applications that use PBUtils should credit GSFSoftware / PowerBasic for Beginners.

## PB64Basic IDE

PB64Basic now includes an independent Windows IDE, installed as `pb64basic_ide\PB64BasicIDE.exe`. It is a frozen application: customers do not need Python, and setup does not modify or replace JK-IDE. Compiler, runtime, help and tool paths are discovered relative to the current release folder, so a version-numbered installation directory can change without breaking the IDE.

Renamed in v0.2.323 to avoid a name collision with the separate PBasic64 project.

- **Editing workflow**: multi-tab GBK/UTF-8 BOM source editing with CRLF preservation, syntax highlighting, line numbers, folding, zoom, auto-indent, bracket highlighting, whitespace/EOL display, split views, templates and printing.
- **Smart editing**: typing two identifier characters opens a completion popup for 586 keywords and directives, 514 multi-word statements, 13 structured snippets, procedure symbols and document identifiers; Ctrl+Space opens it manually, and snippets such as `FOR ... NEXT` expand with indentation and caret placement.
- **Navigation and files**: find/replace, asynchronous Find in Files, Codefinder, TODOs, bookmarks, jump history, recent files, session restore, disk-change checks, drag/drop, path/name/file-object copy, Explorer, Open With, rename, compare and file properties.
- **Projects**: create, import, open and save `.pbproj` projects; create from a folder; add/remove/open project files; and build every project source for x64, i686 and original PBWin.
- **Build targets**: PB64Basic x64, PB64Basic i686, original PowerBASIC, optional PBXB64, all Windows targets for the current source, Android ARM64, Android x86_64, dual-ABI APK and configured Android install/run.
- **Visible Output**: build logs, clickable diagnostics, streaming program output, interactive Send input, Stop, and a DBWIN/OutputDebugString message viewer. A prompt without a trailing newline is visible before input is sent.
- **Independent visual DDT designer**: 11 control types, property editing, move/resize, delete, undo/redo, unsaved-change protection, `.pbdesign` save/open and editable PowerBASIC DDT source generation. A 56-second demo is available as [PB64Basic-IDE-DDT-Designer-demo.mp4](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.325/PB64Basic-IDE-DDT-Designer-demo.mp4); the generated `customer_entry.bas` was compiled and launched on x64 and i686.
- **Tools and integration**: external tools, snippets, Guides, configurable compiler paths, hotkeys, file association registration/restore and bundled offline help.

Run `setup.bat` and answer **Y** to the PB64Basic IDE option to create Desktop and Start Menu shortcuts. See [`pb64basic_ide/README.md`](pb64basic_ide/README.md) for the JK-IDE-style guide, [`pb64basic_ide/JKIDE-COMPATIBILITY.md`](pb64basic_ide/JKIDE-COMPATIBILITY.md) for the detailed workflow matrix, and [`pb64basic_ide/USEFUL-LINKS.md`](pb64basic_ide/USEFUL-LINKS.md) for downloads and reference URLs.

**Boundary**: PB64Basic source-level step debugging is not implemented. Breakpoint markers are editor aids, and the original PBWin debugger can be opened externally. Proprietary JK-BASIC/JKB compilation, JK-IDE plugin binary compatibility and proprietary JK_VD behavior are not reproduced. Android build success is not a claim that every APK has run on a device.

## JK-IDE Integration and PB64Basic Help

JK-IDE can compile a source file with this compiler in **PB64Basic (64bit)** or **PB64Basic (32bit)** mode, or with the separate **PBXB64.exe** compiler. The **Compilers** menu lists `PBWin 10`, `PB64Basic (64bit)`, `PB64Basic (32bit)`, `PBXB64` and `Compile (default)`, followed by an **Android APK** submenu, `Open PB Help`, `PB64BASIC.CHM` and `JKIDE.INI`. Both PB64Basic entries drive the same `CHK_CONSOLE.EXE` wrapper, which forwards to `PB64Basic.exe`: it scans the source for a real console `PRINT` (not `GRAPHIC PRINT` or `TXT PRINT`) and adds `--console` when no `#CONSOLE ON`/`#CONSOLE OFF` directive is present, and it skips the `pbabi64` port for i686 targets. The 64-bit entry builds `<source>_x64.exe` with the x86_64 runtime, while the 32-bit entry builds `<source>_x86.exe` with the i686 runtime, so one target never overwrites the other and the 64-bit output never collides with a PBWin-built `<source>.exe`. The Android submenu builds `arm64-v8a`, `x86_64`, or both ABIs in one APK from the active source; it requires the separate `PB64Basic-Android` build project.

This branch also integrates PB64Basic Help. The complete help set is bundled in the repository as `jkide/PB64Basic.chm` (986 topic pages plus an index); when JK-IDE integration is selected, `setup.bat` installs it as `PB.chm`/`PB.chw` for native F1 and `PB64Basic.chm`/`PB64Basic.chw` for the add-on's **PB64BASIC.CHM** menu. The original PBWin 10 help is preserved once as `PB.chm.pbwin-bak` / `PB.chw.pbwin-bak` and republished as `PBWin.chm`/`PBWin.chw` for the add-on's **Open PB Help** menu. Put the mouse pointer over any word or keyword in your source and press **F1** to open that word's topic directly. If you prefer to browse, open the fork help from **PB64BASIC.CHM**, the original help from **Open PB Help**, or either file by double-clicking it, and use its contents and keyword index. This CHM is built with `Full-text search=No`, so it has no full-text search tab; the `HHC6003 Itircl.dll` line in the build log is expected for that setting.

### Right-click context menu (editor tabs and editor area)

The add-on adds a context menu that you can open in two places, both listing the same seven commands:

- **Tab context menu** — right-click a document tab along the top of the editor. It lets you act on that file without first switching to it: copy its path or name, copy the whole file, open its folder, rename it, or close the tab.
- **Editor context menu** — right-click anywhere in the editor's text area. It offers the same commands for the file you are currently editing, so you do not need to move the pointer up to the tab.

The seven commands are grouped by purpose:

*Clipboard*

- **Copy Path** — copy the full absolute path of the active file.
- **Copy File Name** — copy just the file name, without the folder.
- **Copy File** — copy the file itself as a real file object (CF_HDROP), so you can paste it directly into an Explorer folder; the source folder is also opened for you automatically.

*Open*

- **Open with** — choose an installed application to open the file, through the system "Open with" dialog.
- **Open in Explorer** — open the folder that contains the file.

*File management*

- **Rename...** — rename the file on disk and update the editor tab title to match.
- **Close Tab** — close the active document.

These commands keep the everyday file operations — copying, opening, renaming, and closing — a single right-click away, entirely inside the editor, so you spend less time switching between JK-IDE and Explorer. As described above, any source can still be compiled from the JK-IDE menu with either **PB64Basic (64bit)** / **PB64Basic (32bit)** or the separate **PBXB64.exe** PowerBASIC compiler.

---

## What's New vs. Upstream

### Fixed
- **`-lui` link flag bug** — removed a stale `-lui` from the exe linker
  arguments. Modern Windows SDKs no longer ship `ui.lib`, so the upstream
  linker command failed whenever `--lib-dir` was used. This branch links
  correctly against current Windows SDKs.
- **Auto-detect the Windows SDK** — `--lib-dir` is now optional. When it is
  omitted, the compiler scans the standard install roots
  (`C:\Program Files (x86)\Windows Kits\10\Lib` and the 64-bit sibling) and
  picks the **newest installed SDK version** whose `um\x64` folder exists, so
  each user does not need to know their SDK version number. If no SDK is
  found, a warning is printed and linking will fail with a clear message.

### New Built-ins (previously silently discarded)
> - **Early snapshot** — the first implementations from the initial releases of
> this project (derived from [benstopics/powerbasilisk](https://github.com/benstopics/powerbasilisk)).
> Later batches were added after this table was written; the complete,
> current list of every statement/function this project implements is in the
> [Newly implemented by this project](#newly-implemented-by-this-project)
> table below.
>
> - **Why this matters:** upstream `pbcompiler` would report "compiled
> successfully" while silently dropping these calls at codegen time — > `Unknown sub — skip` for bare statements and `Unknown function — 0` for
> expressions. Programs built this way ran but did nothing. This branch wires
> them to real Win32 / CRT calls and is verified against running executables.

### `?` shorthand (batch 129)

The `?` symbol at the start of a line is a shorthand for `PRINT` in console
programs and `MSGBOX` in GUI programs, matching PBCC / PBWin behavior:

| Source directive | `? "text"` compiles to |
|------------------|------------------------|
| **default (no directive)** | `MSGBOX "text"` (GUI subsystem, same as PB/Win 10) |
| `#CONSOLE ON` | `CON.PRINT "text"` |
| `#CONSOLE OFF` | `MSGBOX "text"` |
| `#INCLUDE "win32api.inc"` or `"windows.inc"` | `MSGBOX "text"` (auto-detected) |
| `#COMPILER PBCC` | `CON.PRINT "text"` |
| `#COMPILER PBWIN` | `MSGBOX "text"` |
| `#COMPILE EXE` / `DLL` / `SLL` | not used to decide (present in both PBCC and PBWin) |

> **The default is the Windows GUI subsystem**, matching PowerBASIC 10 for
> Windows: a `#COMPILE EXE` program with no console directive links PE
> subsystem 2 (GUI), measured with PBWin 10 on this machine. `?` is therefore
> `MSGBOX` by default.
>
> **Subsystem behavior:**
> - `#CONSOLE ON` (PB64Basic / PB/CC extension — PBWin 10 itself rejects it
>   with `Error 418`): the exe is linked as a **console** subsystem app
>   (subsystem 3), so a CMD window appears at startup and `PRINT`/`?` output
>   goes there.
> - `#CONSOLE OFF`, or no directive at all: the exe is linked as a **Windows
>   GUI** subsystem app (subsystem 2, no CMD window). `MSGBOX`/`?` pop up
>   dialogs. `PRINT` needs a console to write to; when the program has none
>   (started from Explorer, or from a CMD window without an attached console),
>   its output is discarded. Add `#CONSOLE ON` when you need console output.
> - `--console` on the command line forces the console subsystem and overrides
>   the source directive.
>
> The compiler now emits a warning at build time when a program contains
> `PRINT` statements but is linked as a GUI EXE, so this is never silent.

```basic
? "Hello"           ' default -> MSGBOX popup (GUI subsystem)
#CONSOLE ON
? "Hello"           ' -> CON.PRINT to the console
```

### Diagnostics: know when your code is silently dropped
Upstream would compile a `.bas` that uses an unimplemented statement, produce
a working `.exe`, and never tell you that whole lines of your code did
nothing. This branch adds an **unimplemented-statement report**:

- Every statement that is parsed but produces **no code** is recorded.
- After each build, the compiler prints a summary to stderr:
  `[PB64Basic] WARNING: N statement(s) not implemented (silently dropped)`.
- A full report is written next to your output, e.g.
  `program.unimplemented.log`, listing **the source line and the statement
  name** for every silent drop, so you can tell exactly what will not run.

Example report from a program using DDT GUI statements:

```text
PB64Basic - unimplemented / silently-dropped statement report
3 statement(s) parsed but produced NO code. These make the .exe run but do nothing.
Check each line below against your source:
  line 5: statement `DIALOG` parsed but NOT implemented (NOOP) - no code generated
  line 6: statement `XPRINT` parsed but NOT implemented (NOOP) - no code generated
  line 7: statement `GARBAGE_STMT` has no codegen implementation - skipped
```

This covers all three silent-drop paths: parser-level `NOOP`s (known but
unimplemented statements), bare statements with no codegen (`Unknown sub`),
and expression functions with no implementation (`Unknown function — 0`).

### Implementation notes (gotchas fixed)
- **LSET / RSET memory model.** A PowerBASIC fixed-length string
  (`STRING * N`) is a **direct char buffer**, not a `BSTR` pointer variable.
  The first attempt used `pb_lset(char**, ...)` (pointer-to-pointer) and
  produced garbage. The fix is a buffer variant (`pb_lset_buf` / `pb_rset_buf`)
  that writes straight into the fixed buffer, selected automatically based on
  the target variable's type.

---

## Getting Started (new users)

**Option A — prebuilt package (recommended for new users): download the
latest `PB64Basic-Enhanced-vX.Y.Z-x64.zip` from
[Releases](https://github.com/hanlokesu/PB64Basic/releases).**
Replace `X.Y.Z` with the version you downloaded. The ZIP already contains the
compiled `PB64Basic.exe`, the `CHK_CONSOLE.EXE` console-aware wrapper, the 64-bit and 32-bit runtime objects
(`pb_runtime_x64.obj`, `pb_runtime_x86.obj`), sample programs, the
`tools\pbabi64.exe` x64 ABI port helper (no Python needed), and a one-click
`compile.bat`. The source helper `tools\pbabi64.py` is included too for JK-IDE.

It also bundles **Windows API Headers III v. 1.07** by Jose Roca
(`include\WINAPI-III-3.1.07\`, 1,201 files, unmodified, included with the
author's written permission; see `THIRD-PARTY-NOTICES.md`). This is a
separate include root - never mixed with a PowerBASIC WINAPI folder - and
`setup.bat` offers it as one of the numbered choices, so a user without a
licensed PowerBASIC installation can compile Windows API programs too.

1. **Unzip the package to a normal folder**, for example
   `C:\PB64Basic`. Do not run it from inside the ZIP file.
2. **Double-click `setup.bat` once.** It installs the compiler toolchain that
   every PB64Basic program needs:
   - **Visual C++ Build Tools (MSVC)** — required, because it provides
     `link.exe` and the C/C++ headers. Without it, clang reports
     `stdio.h` not found and Rust reports `link.exe` not found.
   - **LLVM / Clang** — required to compile the generated code.
   - **Windows SDK** — required for Windows headers and import libraries.
   The ZIP already contains `PB64Basic.exe` and both runtime objects, so
   Rust and a source rebuild are **not** needed for Option A. `setup.bat`
   still installs MSVC because every program you compile later must be linked
   into an EXE. The first run can take 10-30 minutes; click **YES** on any
   Windows UAC prompt and do not close the window. Near the end setup shows a
   numbered list of Windows API include folders (every detected licensed
   PowerBASIC copy, the bundled headers, `0` = skip, or type a folder path).
   Pick one; the choice is saved to `PB64Basic.ini` and `PB64Basic.exe` uses
   that folder on every build (a command-line `--include-dir` / `/I` still
   comes first).

   **Upgrading from an older version?** Extract the new ZIP into its own
   folder and run `setup.bat`. Setup finds the previous PB64Basic
   installation from the old `JKIDE.ini` `Pb64Exe`/`Pb64Cwd` paths, the
   remembered JK-IDE folder, or the closest older sibling `PB64Basic-*`
   folder (newer sibling versions are ignored). It carries your user files
   under `include\PB64Basic\` into the new folder. `WinExtra.inc` is kept
   as your file: comments and existing definitions are preserved, and only
   definitions introduced by the new release are inserted before `#ENDIF`
   (if an old value differs from the new bundle, the old value is kept with
   a warning). If no previous install is found, setup treats this as a
   first-time install and keeps the bundled files; old compiler binaries and
   `.ini` files are never copied over the new release.
3. **Double-click `compile.bat`.** It runs the x64 ABI port step on
   `examples\hello.bas` and builds `examples\hello_x64.exe`. `compile.bat`
   calls `CHK_CONSOLE.EXE`, which adds `--console` automatically when the
   source contains `PRINT` but no `#CONSOLE ON`/`#CONSOLE OFF` directive. The
   demo is interactive (it shows a message box and waits for a key), so run
   `examples\hello_x64.exe` yourself when you want to see it. The package
   contains `tools\pbabi64.exe`; **you do not need to install Python.**

> **Which download should I use?** The green **Code → Download ZIP** button
> (named `PB64Basic-main.zip` by GitHub) is the **raw source tree only** —
> no executable inside; it is meant for developers building from source. New
> users who just want to compile PB programs should use the **Releases**
> package instead. (GitHub also auto-attaches "Source code (zip)" archives to
> every Release — those are source-only as well, ignore them.)
>
> **Step-by-step help:** every prompt and every manual fallback is written in
> [`SETUP.md`](SETUP.md). Read that file if `setup.bat` reports a missing item.

**Option B — build from source:** the quickest path on a brand-new machine:

1. **Double-click `setup.bat`** (or run
   `powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1`).
   It checks for and installs (via `winget`, if missing):
   - **Visual C++ Build Tools (MSVC)** (`Microsoft.VisualStudio.2022.BuildTools`,
     the **Desktop development with C++** workload; ~2-4 GB download)
   - Rust toolchain (`Rustlang.Rustup`)
   - LLVM / Clang (`LLVM.LLVM`, ~500 MB download; a UAC prompt may appear
     - click YES)
   - Windows SDK (`Microsoft.WindowsSDK.10.0.26100`)
   Then it builds `pb_runtime_x64.obj` and `pb_runtime_x86.obj` plus the release
   `PB64Basic.exe` for you. It also searches local drives and the PowerBASIC
   registry for licensed `WinAPI` directories and always prints a numbered
   list: every detected PowerBASIC copy, the bundled Windows API Headers III
   v. 1.07, `0` = skip, or type another folder path. The choice goes into
   `PB64Basic.ini`, which `PB64Basic.exe` reads on every build; the licensed
   PowerBASIC headers stay on your machine and are not redistributed in the
   release package. For a custom copy, pass the PowerBASIC root or WinAPI
   folder as the first argument, for example `setup.bat "C:\PBWin10"`.
   **Android build toolchain (optional).** Answer `Y` to the Android prompt in
   `setup.bat`, or run
   `powershell -NoProfile -ExecutionPolicy Bypass -File setup-android.ps1`.
   This installs four top-level components, not three: Eclipse Temurin JDK
   `17.0.21+9`, Gradle `8.14.3`, the Android SDK (command-line tools `15859902`
   plus `platform-tools`, platforms `android-34`/`android-35` and build-tools
   `34.0.0`/`35.0.0`), and Android NDK `r27c` (`27.2.12479018`). The download is
   about 1.3 GB and the installed tree is about 3 GB. Android Studio, the
   emulator and system images are deliberately not installed: `adb` and a
   physical device or a separately installed emulator are enough to build and
   install APKs.
2. **Compile your first program:** the supported x64 command-line path is
   two steps - port a copy, then build the copy. `compile.bat your_program.bas`
   does both for you.

   ```bat
   tools\pbabi64.exe port your_program.bas --out-dir "%TEMP%\pb64_port\your_program"
   PB64Basic build "%TEMP%\pb64_port\your_program\your_program.pb64.bas" ^
     -o your_program_x64.exe --exe --target x86_64-pc-windows-msvc ^
     --runtime-lib pb_runtime_x64.obj ^
     --include-dir "%TEMP%\pb64_port\your_program" --include-dir .
   ```

   The original `your_program.bas` is not modified. `port` writes the
   `.pb64.bas` copy and a `.abi64-report.txt` listing every declaration it
   changed. `compile.bat` prefers `tools\pbabi64.exe` when present; a source
   checkout without the EXE falls back to `python tools\pbabi64.py`.
   `compile.bat` also routes through `CHK_CONSOLE.EXE`, which adds `--console`
   when it finds `PRINT` without a `#CONSOLE ON`/`#CONSOLE OFF` directive. If
   you invoke `PB64Basic.exe` directly, pass `--console` yourself for console
   output; the compiler does not infer it.

> **Command-line workflow changed in v0.2.225 and v0.2.226.** The old one-step
> `PB64Basic build your_program.bas` is no longer the supported x64 path for
> GDI+ or handle-heavy code. It still compiles, but PB/Win 10 headers spell
> many x64 handles as `DWORD`; the resulting EXE can truncate them at run time.
> Run the ABI `port` step first, or use `compile.bat`, which does it
> automatically. **As of v0.2.226 the released package ships
> `tools\pbabi64.exe`, so command-line users do not need Python.** `audit` is
> read-only; `port` writes only the `.pb64.bas` copy and report. The port step
> is x64-only: do not feed a `.pb64.bas` to the i686 target.

That is all a new user needs to know. The sections below explain the build
in detail for contributors.

---

## Build

Prerequisites: a Rust toolchain (`rustup`) and, for linking, LLVM/Clang.
The released package already contains `tools/pbabi64.exe`, so command-line users
do not need Python. Source contributors can either build the EXE with
PyInstaller or run the Python helper directly; it has no third-party
dependencies.

```bash
# inside the workspace root (pbsrc/)
cargo build --release -p pbcompiler
# binary: target/release/PB64Basic.exe
```

Optional: rebuild the stand-alone port tool for the release package on Windows.

```bat
python -m PyInstaller --onefile --console --name pbabi64 ^
  --distpath tools --workpath "%TEMP%\pb64-pyi-build" ^
  --specpath "%TEMP%\pb64-pyi-build" tools\pbabi64.py
```

## Usage

Compile a PB program to a 64-bit exe. The supported path ports a copy first;
`compile.bat` wraps both commands:

```bat
tools\pbabi64.exe port program.bas --out-dir "%TEMP%\pb64_port\program"
PB64Basic build "%TEMP%\pb64_port\program\program.pb64.bas" ^
  -o program_x64.exe --exe --target x86_64-pc-windows-msvc ^
  --runtime-lib pb_runtime_x64.obj ^
  --include-dir "%TEMP%\pb64_port\program" --include-dir .
```

The original `program.bas` is never modified. The port step is x64-only:
do **not** feed the `.pb64.bas` copy to the i686 target.

Compile a 32-bit (i686) exe — build the original source and use the matching
`pb_runtime_x86.obj`:

```bash
PB64Basic build program.bas --exe \
  --target i686-pc-windows-msvc \
  --runtime-lib pb_runtime_x86.obj \
  --lib-dir "<Windows SDK>\Lib\<ver>\um\x86"
```

If your Win32API headers live in a non-default directory (for example
`C:\WinAPI`), pass it with `--include-dir` (repeatable), or the PB-style
`/I` alias:

```bash
PB64Basic build program.bas --exe \
  --target x86_64-pc-windows-msvc \
  --runtime-lib pb_runtime_x64.obj \
  --include-dir C:\WinAPI
# equivalent: /IC:\WinAPI  or  /I C:\WinAPI
```

- `--runtime-lib` — points to the precompiled `pb_runtime.c` object.
- `--lib-dir`  — optional. Directory containing `user32.lib`,
  `shell32.lib`, etc. Required for `MSGBOX` / `SHELL` / Win32 API usage.
  If omitted, the compiler auto-detects the newest installed Windows SDK.
- `--include-dir <dir>` (repeatable) - optional. Adds a directory that a bare `#INCLUDE "header.inc"` name searches in, before the built-in PBWin install candidates and the source file's own directory. The PB-style alias `/I` accepts the attached `/I<dir>` or separate `/I <dir>` form, case-insensitive. A separator-bearing relative `#INCLUDE` path still resolves against the source file's parent only; absolute paths are used as-is.


---

## Embedding Binary Data with OBJEXTERN

This section explains the `OBJEXTERN` keyword in depth because it is easy to
misunderstand what an object file is doing here. Read it end to end before your
first use.

### What it is for

`OBJEXTERN` binds a PB64Basic variable directly to a symbol that lives inside a
COFF object file (`.obj`). The most common use is **embedding arbitrary binary
resources** - text, images, lookup tables, compressed blobs, certificate data -
into the final executable, so the program reads those bytes at run time without
shipping or locating separate files.

### Why a raw file cannot be linked directly

The linker only understands the COFF format (`.obj`, `.lib`/`.SLL` archives and
`.dll`). A raw `.bin`, `.dat` or `.png` is just a stream of bytes with no COFF
structure, so feeding one to the linker fails with `unknown file type`. That is a
linker requirement, not an `OBJEXTERN` restriction.

A helper tool such as [bin2coff](https://github.com/arklumpus/bin2coff) converts
any binary file into a COFF object that exposes two public symbols:

- `label` - the data bytes themselves (from C: `extern uint8_t label[]`).
- `label_size` - a 4-byte unsigned integer holding the byte count (from C:
  `extern uint32_t label_size`).

### Syntax

```
OBJEXTERN ["file.obj"] [32|64] name [ALIAS "sym"] AS type
```

The square brackets above only mark optional parts in this notation - you do not
type them. The width, when present, is a bare number, not a bracketed token.

The three practical forms are:

```powerbasic
' 1. Pure symbol declaration; the object is supplied separately with #LINK.
OBJEXTERN gdata AS BYTE PTR

' 2. The object is named in the declaration; it is auto-linked (no #LINK).
OBJEXTERN "payload.obj" gdata AS BYTE PTR

' 3. Object + bare target width + explicit symbol name.
OBJEXTERN "payload_x64.obj" 64 gdata ALIAS "demo_block" AS BYTE PTR
```

### How the type is interpreted

- A **pointer type** (for example `BYTE PTR`) binds the data block. The variable
  expression evaluates to the address of the embedded bytes rather than loading
  a value, so it is the form you pass to `PEEK$` to read the data.
- A **scalar type** (for example `DWORD`) binds an external variable and loads
  its value normally. This is how the `label_size` length symbol is read.

### Target width, validation and auto-skip

- A bare `64` marks a 64-bit object. It is linked when building a 64-bit target
  and is **automatically skipped** - not linked, no error, no symbol registered -
  when building a 32-bit target.
- A bare `32` is the symmetric case: linked on the 32-bit target, skipped on the
  64-bit target.
- With **no width marker**, the compiler reads the COFF machine header itself.
  It links the object when the object width matches the current target and
  reports a clear error on a mismatch.
- The compiler always reads the COFF header to verify a marked object. A wrong
  marker (for example `64` on an object that is actually 32-bit) is an immediate
  compile-time error rather than a confusing link failure.
- When a file is named, it is added to the link set automatically and
  de-duplicated. The same object referenced by several `OBJEXTERN` lines (the
  data block and its size) is linked only once, so a separate `#LINK` is not
  needed.
- The file-less form (form 1) is still supported for workflows that prefer to
  pull objects in with `#LINK`.

### End-to-end workflow

1. Convert the binary to a COFF object for each target you ship:

```bash
bin2coff payload.txt payload_x64.obj pblock 64bit
bin2coff payload.txt payload_x86.obj pblock Win32
```

2. Declare the data block and its length. Giving both widths lets the same source
   compile for either target; the compiler selects the matching object and
   skips the other declarations:

```powerbasic
#COMPILE EXE

OBJEXTERN "payload_x64.obj" 64 gdata ALIAS "pblock" AS BYTE PTR
OBJEXTERN "payload_x64.obj" 64 gsize ALIAS "pblock_size" AS DWORD
OBJEXTERN "payload_x86.obj" 32 gdata ALIAS "pblock" AS BYTE PTR
OBJEXTERN "payload_x86.obj" 32 gsize ALIAS "pblock_size" AS DWORD

FUNCTION PBMAIN() AS LONG
    LOCAL n AS DWORD
    LOCAL txt AS STRING
    n = gsize                       ' scalar: loads the embedded length
    txt = PEEK$(gdata, gsize)       ' pointer: reads the embedded bytes
    ' ...use n and txt...
END FUNCTION
```

### Symbol naming and the leading underscore

On the Win32 (i686) target clang adds a leading underscore to global symbols
automatically; on x64 it does not. Therefore always write an `ALIAS` **without**
a leading underscore, and the same declaration resolves correctly on both
targets. Writing the underscore yourself produces a double-underscore symbol on
Win32 that the linker cannot find.

---

## Verified

All added built-ins are tested by compiling and **running** the generated
64-bit executables:

- `ISFILE` — returns correct result for existing and missing files.
- `CURDIR$` — returns the real current working directory.
- `MSGBOX` — a modal dialog is shown with the correct title.
- `SHELL` — launching `calc.exe` starts the Calculator application.

Tier 2 additions are verified by compiling and running a combined test
program (`test_enhance2.bas`, exit code 0):

- `REPLACE` — `"the cat sat on the cat mat"` — `"the dog sat on the dog mat"`.
- `ERASE` — a `LONG` array's summed elements return 0; a `STRING` array's
  first element length returns 0.
- `LSET` / `RSET` — a `STRING * 10` variable shows left/right-justified text
  padded to exactly 10 characters.

The upstream official test suite (14 programs) continues to build, run, and
pass with exit code 0, and the user's real-world `.bas` files now emit real
`MessageBoxA` / `ShellExecuteA` / `GetCurrentDirectoryA` / `_access` calls
instead of being silently dropped.

**SDK auto-detection verified** - every build listed above (the 14 official
tests, the Tier 2A and Tier 2B tests, the file I/O round trip, and the
user's real-world `.bas` program) was compiled and linked **without
`--lib-dir`**. The compiler auto-detected the newest installed Windows SDK
(`C:\Program Files (x86)\Windows Kits\10\Lib\10.0.26100.0\um\x64` on the
test machine, which also has the older `10.0.19041.0` installed) and
linked every program successfully.

**Tier 2B file-statement test** (`test_tier2b.bas`, exit code 0) covers the
remaining Tier-2 file statements end to end:

- `WRITE #` — writes CSV-style records; reading them back with `LINE INPUT #`
  yields `"hello",42,3.5` and `"world",7` exactly.
- `SEEK #` — repositions to byte 1 and re-reads the first record correctly.
- `LOCK` / `UNLOCK #` — a byte range is locked and released without error.
- `FLUSH #` — buffers are flushed mid-program.
- `NAME ... AS ...` — renames the test file on disk.
- `RESET` — closes every open file handle; the renamed file is then deleted
  with `KILL` and no temporary files remain.

**File I/O round trip** — a full write→read→verify→cleanup cycle passes with
exit code 0:

- `fileio_writer.bas` opens `testdata.txt` `FOR OUTPUT` and writes 9 lines via
  `PRINT #` (text, numbers, a float, loop-built rows, and a line produced by
  the new `REPLACE` statement).
- `fileio_reader.bas` opens it `FOR INPUT`, reads all 9 lines back with
  `LINE INPUT #` inside `WHILE NOT EOF(f)`, verifies the count, then deletes
  the file with `KILL`.
- Every line read back matches what was written, byte for byte. This confirms
  the file pipeline (`FREEFILE`, `OPEN`, `PRINT #`, `LINE INPUT #`, `EOF`,
  `CLOSE`, `KILL`) executes real I/O — not empty shells.

---


## Statement / Function Support Matrix

> **Official coverage audit** — every keyword below has been checked against the PowerBASIC official documentation (MIT-licensed keyword index, 735 keywords / 1282 topic pages, PB/Win 10+11 / PB/CC 6+7).
> Full details: [statement-coverage.md](docs/statement-coverage.md) · raw data: [statement-coverage.csv](docs/statement-coverage.csv).

> Summary:
> - **922** official PowerBASIC statement/function keywords currently available for use
>   - **920** implemented or completed by this project
>   - **2** official keywords that are long established in the PB documentation, listed in the established-keywords table below. The CSV label "Established" means *mature in the official PB docs* - it is **not** a claim about what upstream shipped.
> - **0** DDT/GUI-class keywords deferred (Tier 3)
> - **0** documented keywords not yet implemented
>
> Counts are computed directly from [statement-coverage.csv](docs/statement-coverage.csv) (954 rows, deduplicated). **0** official keywords are not implemented yet; **32** entry is a fork extension, implemented here but not an official PB keyword (ACOS, ACOSH, ARRAY SELECT, ASIN, ASINH, ATANH, ATN2, CBRT, COSH, COT, COTH, CSC, CSCH, DIALOG CENTER, ERF, EXPM1, FLOOR, GRAPHIC BITMAP CAPTURE, HYPOT, ISEVEN, ISODD, LOG1P, NUL, OBJEXTERN, PRINT AT, RESOURCE SAVE FILE, SEC, SECH, SINH, TANH, TRUNC, VERSION$). Rows whose internal codegen name uses an underscore are shown here in their spaced form - `GRAPHIC_CIRCLE` appears as `GRAPHIC CIRCLE`; the raw names are in [statement-coverage.md](docs/statement-coverage.md).
> Updated through batch 534 (v0.2.327). **No official keyword remains unimplemented - every non-Tier-3 official keyword is implemented.**
> batch 534 (v0.2.327) - WinExtra.inc overlay completed for BBS topic 37: MF_/MFS_ menu constants matching WinUser.h; batch534_test self-check; no compiler or runtime change.
> batch 533 (v0.2.326): gsfsoftware/Tutorials batch 38 - 50 fresh samples (45 gsfsoftware + 5 Jose Roca forum Petzold); 16 identical, 17 near, 5 MLG look-and-feel residual, 3 nondeterministic (RANDOMIZE TIMER), 5 semantic-equivalent no-window cluster samples, 3 DLL-only, 1 upstream missing-DLL typo; compiler resource-base/project-dir and #LINK override fixes; expanded 64-bit clean-room MLG paint parity (centering, row numbers, info bar, tabs, checkboxes, active-cell border); evidence MP4.
> batch 532 (v0.2.325) - DDT Visual Designer demo video (56 s, 11 control types); Video Gallery updated to 44 videos with descriptions; IDE-generated customer_entry.bas compiled and launched on x64 and i686; batch532_test self-check; no compiler, runtime or IDE change.
> batch 531 (v0.2.324) - PB64Basic IDE intelligent completion: 586 keywords/directives, 514 multi-word statements, 13 snippets, document symbols and identifiers; typing popup, Ctrl+Space, indentation-aware snippet expansion, comment/string/REM/ASM suppression; frozen EXE rebuilt and smoke-tested; batch531_test self-check; no compiler or runtime change.
> batch 530 (v0.2.323) - PB64Basic IDE rename: executable PB64BasicIDE.exe, package folder pb64basic_ide\, setup/shortcuts/config/offline CHM/README updated; no old-name alias; no compiler or runtime behavior change; batch530_test self-check.
> batch 529 (v0.2.322) - Independent PB64Basic IDE: frozen Windows editor and project workflow, interactive Output, visual DDT designer, PB64Basic x64/i686, original PBWin, optional PBXB64 and Android build integration; setup.bat, release zip, offline CHM guide and compatibility matrix included. Native PB64Basic source-level step debugging remains an explicit boundary, not a completed feature.
> batch 528 (v0.2.321) - PBUtils clean-room 64-bit SLL (PBMsgbox, PBRemoveString), x64 bare #LINK redirect, original Projects_MsgBox_part3 verified unchanged; batch528_pbutils_test self-check.
> batch 527 (v0.2.321) - zSpinPB10 clean-room 64-bit SLL (ZSPINNERINIT, ZSPINNERCLOSE), synthetic demo.ski, x64 bare #LINK redirect; batch527_zspin_test self-check; original GSF splash tutorials verified unchanged.
> batch 526 (v0.2.320) - BBS topic 23 varargs fix (bare ANY, BYVAL scalar slots, omitted optional ANY zero slots) and x64 auto-redirect for bundled RMChart/MLG bare filenames; batch526_vararg_any_test self-check.
> batch 524 (v0.2.319) - MLG 64-bit clean-room control (DLL + SLL) bundled in mlg\; 14 vendor export names plus MLG_SETPROPERTY, 201 MLG.INC message constants handled, 46 GSFSoftware demos start on x64 (31 grid, 2 CSV dialog, 7 config-check, 6 CDEF-check), SLL prototype block; runtime string-assign probe switched from IsBadWritePtr to VirtualQuery (no false CRASH log).
> batch 523 (v0.2.318) - RMChart 64-bit clean-room DLL (186/186 APIs) bundled in rmchart\; x64 replacement DLL, original rmchart.inc, 10 original samples verified; batch523_test self-check.
> batch 522 (v0.2.317): gsfsoftware/Tutorials batch 37 - 50 fresh samples; 11 identical, 14 near, 5 nondeterministic, 3 environment_diff, 2 PB/DLL array and string-ABI, 1 no-window, 1 source_oob, 2 DLL-only, 11 compile_failed; 0 unexplained diff; compile layer PB64 x64 39/50, i686 39/50, PB/Win 10 50/50; no compiler or runtime source change; evidence MP4.
> batch 521 (v0.2.316): gsfsoftware/Tutorials batch 36 - 50 fresh samples; 13 identical, 8 near, 8 nondeterministic, 3 environment_diff, 2 PB/DLL string-ABI, 2 no-window, 1 source_oob, 8 DLL-only, 5 compile_failed; 0 unexplained diff; compile layer PB64 x64 45/50, i686 45/50, PB/Win 10 50/50; root-cause fixes in preprocessor, parser, codegen, runtime and builtin equates; evidence MP4.
> batch 520 (v0.2.315): gsfsoftware/Tutorials batch 35 - 50 fresh samples; 20 identical, 6 environment_diff, 5 near, 2 nondeterministic, 2 pb64_extra, 2 PB/DLL string-ABI, 3 no-window, 5 DLL-only, 5 compile_failed; 0 unexplained diff; compile layer PB64 x64 45/50, i686 45/50, PB/Win 10 50/50; root-cause fixes in preprocessor, parser, codegen and runtime; evidence MP4.
> batch 519 (v0.2.314): issue #14 fix - HIINT and LOINT builtins matching PB/Win 10, plus PB/Win 10 builtin equates %SC_MONITORPOWER and %SC_SCREENSAVE; batch519_test self-check; coverage +2 rows (954 rows, 920 implemented, 922 available).
> batch 518 (v0.2.313): batch34 follow-up fixes - CONTROL ADD scalar i32, SUB REDIM prescan and bare REDIM type inheritance, SHELL message-pump wait; 32 identical, 10 nondeterministic, 1 environment_diff, 2 semantic_equivalent_no_window, 2 dll_no_run, 1 near, 1 source_defect, 1 source_oob; 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained.
> batch 517 (v0.2.312): gsfsoftware/Tutorials batch 34 - 50 fresh samples; 32 identical, 9 nondeterministic, 2 environment_diff, 2 semantic_equivalent_no_window, 2 dll_no_run, 1 near, 1 source_defect, 1 source_oob; 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained; evidence MP4 and details in README.
> batch 516 (v0.2.311): gsfsoftware/Tutorials batch 33 - 50 fresh samples; 39 identical, 3 nondeterministic, 2 pb64_extra, 1 environment_diff, 3 near, 2 source_oob; 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained; evidence MP4 and details in README.
> batch 515 (v0.2.310): gsfsoftware/Tutorials batch 32 - 50 fresh samples; 35 identical, 8 nondeterministic, 3 pb64_extra, 1 environment_diff, 2 near, 1 source_oob; 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained; evidence MP4 and details in README.
> batch 514 (v0.2.309): SQLite 3.55.0 dual-architecture bundle - source sqlite3.c plus verified x64 and x86 sqlite3.obj, sqlite3.lib, sqlite3.dll and sqlite3.def shipped under third_party\sqlite (SHA256SUMS.txt, README, public-domain notice); all four x64/i686 x dynamic/static SQLite probes PASS from a clean release ZIP extraction; CHM SQLite guide updated to use the bundled files; 64-bit hh.exe F1 help fix (32-bit JK-IDE no longer launches the WOW64 help viewer). Packaging and docs only; no statement coverage change (952 rows, 918 implemented).
> batch 514 (v0.2.308): SQLite 3 support package - two include files under include\PB64Basic (dynamic sqlite3.dll and static sqlite3.obj) for a 20-function SQLite C API subset; handles are QUAD on x64 and DWORD on i686 via #IF %TARGET_64; verified matrix x64/i686 x dynamic/static with SQLite 3.55.0 (all PASS, 11-step probe each); new CHM page "SQLite with PB64Basic" (985 topic pages + index); examples/batch514_test.bas passes x64 and i686. No compiler/runtime change; no statement coverage change (952 rows, 918 implemented).
> batch 513 (v0.2.307): gsfsoftware/Tutorials batch 31 - 50 fresh samples from gsfsoftware/Tutorials (658 .bas, 395 PB/Win 10-compilable); 37 identical, 10 nondeterministic, 3 near, 0 diff / size_mismatch / no_pair / unexplained. Fixes EXT 80-bit literal precision, BINARY GET, INSTR ANY, CLASS event ABI thunks, FOR EACH collections, PowerTime, CSV PARSE, GRAPHIC SLEEP/scale, BS_* equates, DM_SETDEFID 0x0401, PBR x64 manifest; compile layer PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. No statement coverage change (952 rows, 918 implemented).
> batch 512 (v0.2.306): Gary Beene batch 29 plus local C:\pbwt probes - 50 fresh samples (31 official IDs + 19 local probes); 27 identical, 13 environment_diff, 5 semantic_equivalent_no_window, 5 nondeterministic, 0 diff / near / size_mismatch / no_pair / unexplained. Fixes edit margins (0012/1518), dialog min track size (1605), #RESOURCE $equate path expansion + resource pointer returns (1198), LOCAL entry-only initialization and thread-local GRAPHIC font/colour state (1119). Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. No statement coverage change (952 rows, 918 implemented).
> batch 511 (v0.2.305): Gary Beene batch 28 - 36 fresh PB/Win 10-compilable samples; 22 identical, 1 near, 11 environment_diff, 1 semantic_equivalent_no_window, 1 pb64_compile_failed, 0 diff / size_mismatch / no_pair / unexplained. Fixes 0291 (FOR EACH over late-bound COM collections via Count + Item) and 1479 (implicit suffix variable in DIALOG DOEVENTS TO) plus the PB-Maze root causes (GetAsyncKeyState i16 sign extension; DLU to pixel GRAPHIC mapping). Compile layer: PB64 x64 32/36, PB64 i686 35/36, PB/Win 10 x64 36/36. No statement coverage change (952 rows, 918 implemented).
> batch 510 (v0.2.304): Gary Beene batch 27 - 42 identical, 5 environment_diff, 2 semantic_equivalent_no_window, 1 nondeterministic, 0 diff / size_mismatch / no_pair / unexplained. Fixes 1491 (COM BYVAL numeric ABI), 1633 (captionless WS_BORDER PIXELS dialog frame), 1101 (GRAPHIC GET CLIENT on a memory bitmap reports 0x0; zero-size render paints 1x1) and initial focus preservation for 0570/0571/0579/0580. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. No statement coverage change (952 rows, 918 implemented).
> batch 509 (v0.2.303): Gary Beene batch 26 follow-up - 46 identical, 2 nondeterministic, 1 environment_diff, 1 semantic_equivalent_no_window, 0 diff / size_mismatch / no_pair / unexplained. Fixes 1635 (toolbar separator divider width, %SBARS_SIZEGRIP equate, dashed GRAPHIC pen background sync -> pixel-identical) and 0114 (COM invoke failure clears result slot and raises PB/Win-style Untrapped Error #99 dialog -> pixel-identical). Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. No statement coverage change (952 rows, 918 implemented).
> batch 508 (v0.2.302): Gary Beene batch 26 finalization - 50/50 outcomes accounted for: 43 identical, 1 near, 2 nondeterministic, 3 environment_diff, 1 semantic_equivalent_no_window, 0 diff / size_mismatch / no_pair / unexplained. Fixes BYREF Dword handle temp-slot width and SHBrowseForFolder PIDL return, BROWSEINFO union alignment, 11 %CCS_* common-control style equates, GRAPHIC colour sync across re-attach, raw HIMAGELIST fallback, and WM_PAINT graphic redraw (no WM_SETCURSOR storm). Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. No statement coverage change (952 rows, 918 implemented).
> batch 507 (v0.2.301): installer overlay migration refinement - sibling lookup picks the closest older PB64Basic version and never a newer one; WinExtra.inc keeps the old user file wholesale and inserts only definitions added by the new bundle before #ENDIF (old values win on conflict with a warning; no #ENDIF copies old file byte-for-byte). No compiler/runtime change; no statement coverage change (952 rows, 918 implemented).
> batch 506 (v0.2.300): setup.bat carries user overlay files from the previous PB64Basic install (old JKIDE.ini Pb64Exe/Pb64Cwd, cached JK-IDE folder, or sibling folder): include\PB64Basic\WinExtra.inc is merged by definition and other user overlay files are copied; no previous install keeps bundled files. No compiler/runtime change; no statement coverage change (952 rows, 918 implemented).
> batch 505 (v0.2.299): setup.bat fixes JKIDE.ini writing (an unescaped parenthesis in the redirected block aborted the script before the file was written and before the final pause) and adds a waitkey helper. No compiler/runtime change; no statement coverage change (952 rows, 918 implemented).
> batch 504 (v0.2.298): Gary Beene batch 25 finalization - 50/50 outcomes accounted for: 34 identical, 1 near, 3 nondeterministic, 3 environment_diff, 3 pb64_extra, 6 semantic_equivalent_no_window, 0 diff / size_mismatch / no_pair / unexplained. Fixes COM connection-point event advise and AS EVENT sink IID, bare COM property get (DISPATCH_PROPERTYGET), GRAPHIC SET BITS in place, 24-bit GRAPHIC SAVE, fixed-dialog max-track clamp, f80 division context, single RHS evaluation, WSTRINGZ arguments. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. No statement coverage change (952 rows, 918 implemented).
> batch 503 (v0.2.297): Gary Beene batch 25 - 50 new samples. Fixes COM INTERFACE blocks and early-bound vtable dispatch, CLASS AS EVENT/AS COMMON vtables, interface QueryInterface assignment, x64 COM pointer widths (raw_name pointer fields, PSI, BYREF ppv*, cbWndExtra, sub-4GB class instances), x64 IUnknown trio for PB objects, WHILE...LOOP, XPRINT TAB/SPC, and the i686 DefWindowProcW import. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 26 identical, 6 diff, 1 near, 1 size_mismatch, 16 no_pair, 0 unexplained. No statement coverage change (952 rows, 918 implemented).
> batch 502 (v0.2.296): Gary Beene batch 24 - 50 new samples. Fixes RichEdit1 scroll guard, RichEdit default fonts, GRAPHIC client sizing, OPTIONAL BYVAL zeroing, pointer-local/DWORD COM width, inline multi-line MACRO expansion, and builtin LVM/HRESULT/COM equates. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 45 identical, 4 reviewed pb64_extra, 1 reviewed environment_diff, 0 near/diff/no_pair/unexplained. No statement coverage change (952 rows, 918 implemented).
> batch 501 (v0.2.295): setup.bat now detects a failed userdll.dll copy into JK-IDE (for example while JK-IDE is running), prints [ERROR], skips the remaining JK-IDE steps, and exits 1 instead of claiming the addon files were updated. No compiler/runtime change; no statement coverage change (952 rows, 918 implemented).
> batch 500 (v0.2.294): Gary Beene batch 23 - 50 new samples. Fixes ASCIIZ PTR dereference to BSTR (pb_cstr_to_bstr), docked status bars/toolbars via WM_SIZE/TB_AUTOSIZE, FOR float STEP ties-to-even rounding, GRAPHIC POLYGON/POLYLINE UDT SINGLE coordinate ties-to-even rounding, CLASS/INTERFACE parsing and Class Method Create / INCR implicit field, MSGBOX WString ANSI conversion, DWORD FORMAT$ unsigned, and FRAME/LISTVIEW/GRAPHIC/modal-focus defaults. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 42 identical, 6 nondeterministic, 1 pb64_extra, 1 both_error, 0 near/diff/no_pair. No statement coverage change (952 rows, 918 implemented).
> batch 499 (v0.2.293): Gary Beene batch 22 - 50 new samples. Fixes re-entrant dialog callbacks (pb_invoke_dialog_cb context save/restore), GRAPHIC control scalar parameters normalized to 32-bit in codegen, and same-size GRAPHIC BITMAP LOAD keeping original 24-bit pixels instead of 565 quantization; sample pDoc widened to Quad. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 47 identical, 2 reviewed pb64_extra, 1 nondeterministic, 0 near/diff/no-pair. No statement coverage change (952 rows, 918 implemented).
> batch 498 (v0.2.292): PB64Basic overlay include\PB64Basic\WinExtra.inc adds %MF_UNCHECKED and %TPM_RIGHTBUTTON missing from WINAPI III 3.1.07 (Discussion #13); setup.ps1 appends the overlay to PB64Basic.ini IncludeDir and setup.bat keeps Pb64Inc on the main headers; release zip verify requires the overlay. No statement coverage change (952 rows, 918 implemented).
> batch 497 (v0.2.291): Gary Beene batch 21 - 50 new samples. Fixes FONT NEW 8pt default, GRAPHIC control client-area sizing, Graphic Get DC across resize, %MIX_* ROP3, column-major 2D arrays/MAT algebra, XPRINT COPY/newline, CODEPTR end labels, default WinInet/etc imports, i686 asm register pressure. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 48 identical, 2 environment_diff (live HTTP Date header; no print spooler), 0 unexplained diff. No statement coverage change (952 rows, 918 implemented).
> batch 496 (v0.2.290): Gary Beene batch 20 follow-up - GRAPHIC GET/SET BITS on controls, fresh-process RND seed, bilinear GRAPHIC RENDER ICON, string equates kept inside literals, REDIM AT global arrays, column-major array overlays, and numeric GRAPHIC PRINT spacing. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 44 identical, 2 near (max 0.028%), 4 reviewed differences (1 no-window, 1 nondeterministic, 1 PB64 extra, 1 environment), 0 unexplained diff. No statement coverage change (952 rows, 918 implemented).
> batch 495 (v0.2.289): Gary Beene corpus batch 20 - 50 new samples. Fixes GRAPHIC PRINT numeric arguments, BYREF UDT field addresses, Graphic Set Size on controls, world-transform presentation, Graphic Attach id 0 to a GRAPHIC WINDOW, per-thread graphic targets, same-length string buffer reuse, and pointer-wide LONG variables ending in START/BASE/OFFSET. Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 40 identical, 2 near, 6 diff, 2 no-window. No statement coverage change (952 rows, 918 implemented).
> batch 494 (v0.2.288): `FOR` loop variables declared as `Integer`, `Word` or `Byte` now keep their declared slot width instead of being loaded/stored as 32-bit values (fixes a stuck loop and out-of-bounds array setup in Gary Beene 1534; that sample is now near 0.991 % instead of no_pair). `ARRAY SCAN` now rebases an explicit start subscript by the array's `LBOUND`, fixing 0-based arrays. `examples/batch494_test.bas` covers both. No statement coverage change (952 rows, 918 implemented).
> batch 493 (v0.2.287): the ZIP now bundles José Roca's Windows API Headers III v. 1.07 unmodified (1,201 files, 78,555,444 bytes, written permission from the author, see THIRD-PARTY-NOTICES.md at the package root). setup.ps1 always prints a numbered include-folder menu (detected PowerBASIC folders, the bundled set, 0 skip or type a path) and writes the choice to PB64Basic.ini; PB64Basic.exe now reads IncludeDir from that ini; setup.bat copies it into JKIDE.ini as Pb64Inc. No statement coverage change (952 rows, 918 implemented).
> batch 492 (v0.2.286): Gary Beene corpus batch 19 - 50 new samples in 24 categories, compiled by both compilers and compared against PB/Win 10 pixel by pixel (41 identical, 1 near at 0.05 %, 3 diff, 1 size mismatch, 4 without a pair).
> Fixes: `DIM w(1) AS WORD AT STRPTR(s$)` no longer emits `inttoptr ptr to ptr` (clang rejected the module); a dialog that answers `WM_CTLCOLORDLG` with a brush now has that brush used for its client background instead of staying flat grey.
> The remaining deltas are sample-side: 1617 tests `gShowGrid AND ghBrush` bitwise, so the grid shows only when the GDI brush handle has bit 0 set; 0664/1534 index past their own array bounds (PB64 always bounds-checks, PB/Win does not); 0638 is a PB/Win code-page problem; 1372 draws on a layered overlay the two harnesses capture differently.
> No statement coverage change (952 rows, 918 implemented).
> batch 491 (v0.2.285): José Roca's WINAPI III 3.1.07 headers now compile end to end - a probe EXE per header builds for **1186 of 1186** `.inc` files on x64 and i686 (43.6 / 48.3 min, `compile_all_headers.py`). Fixes: reserved words accepted in every name position (`METHOD Sub`, `DECLARE FUNCTION remove`, `m_pDescriptors.Remove`, `empty AS BYTE`, `BYVAL remove AS LONG`); a repeated pass mode (`BYVAL BYVAL startAngle`, `BYVAL BYREF AS LONG`); `MACRO` matched only as a whole word; single-line macro bodies drop trailing comments; `#IF` inside a macro body is evaluated at expansion; an unterminated `INTERFACE` is reported instead of swallowing the file; `v = ERROR n` builds a VT_ERROR variant; `@` is accepted as the right operand of `^`; `CLASS METHOD` / `CLASS PROPERTY` parse inside a class and the no-progress parser loop is now a named panic; `"$CRT_DLLNAME"` inside a string keeps its quotes balanced; `obj.@@ptr[0]` parses. Compilation-only verification (no header function was run); no statement coverage change (952 rows, 918 implemented).
> batch 490 (v0.2.284): an explicit `BYREF` on an `AS ANY` parameter now passes the address of the argument instead of its value. `DwmSetWindowAttribute` in Walt Decker's DWM frame demo returned `0x800703E6` because the call site passed `policy` (1/2) as a pointer; it now returns 0 on x64 and i686 and the frame switches. No statement coverage change (952 rows, 918 implemented).
> batch 490 (v0.2.283): a `DECLARE ... LIB "x.dll"` without `ALIAS` now imports the spelling written in the source instead of the upper-cased identifier (the lexer folds identifiers for case-insensitive matching, while COFF symbols and `GetProcAddress` are case-sensitive). This fixes `DECLARE FUNCTION GetTickCount LIB "KERNEL32.DLL"` failing to link on x64/i686 and the `.lib` form returning `0x80004005` at run time. `pb_dyn_proc` also falls back to a case-insensitive PE export-table walk (forwarders skipped), and `DECLARE` without `LIB` keeps the upper-cased name so existing `.sll`/`.obj` hosts still link. No statement coverage change (952 rows, 918 implemented).
> batch 490 (v0.2.281): packaging-only follow-up - the Windows installer now reads `[Paths]` `Include0..Include7` from `<install>\bin\PBWin.ini` for every PB/Win installation before falling back to `\WINAPI`, and when several PowerBASIC installations are found it prints a numbered list (PB/Win, PB/DLL, PB/CC, newest version first, PB/CC flagged as a different header set) and asks the user which headers to use. PB/CC is offered only when no PB/Win installation exists; `-NonInteractive` keeps the unattended path and `-IncludeDir` still wins over both. No Rust source change, no statement coverage change (952 rows, 918 implemented).
> batch 490 (v0.2.280): bare `#IF` conditions are now truthy and bitwise, not silently false - `#IF 1` keeps its block, `AND`/`OR` operands split correctly, and `TRUE`/`FALSE`/built-in equates resolve. The exact 64-bit path handles literals, arithmetic, bitwise masks and shifts; `/`, `\` and `CVQ` keep PBWin float semantics. `batch490_test.bas` pins the floor and a `DECLARE` inside `#IF 1`; 11 unit tests, full regression numbers in the changelog. No statement coverage change (952 rows, 918 implemented).
> batch 489 (v0.2.279): Windows SDK detection reads the registry KitsRoot10 value (HKLM, plus the WOW6432Node view) before falling back to the two Program Files roots, then picks the newest Lib\<version>\um\<arch> across all of them - the SDK root is fixed by the first install and can sit on any drive, so the old C:\Program Files-only scan could resolve nothing. Three unit tests cover newest-version selection, a version without um\<arch>, and arch matching; behaviour on this machine is unchanged (10.0.26100.0\um\x86 and um\x64). Examples: two untracked "- Copy" fixtures and their build products were removed, and batch489_test pins the v0.2.279 floor. Full: 567 .bas files, 565 standalone programs compiled 0 failed on x64 and i686 (2 _inc fragments); x64 --all-headless 403 compiled / 399 ran OK / 0 failed / 4 no-exe; cargo test 7/7, fmt/clippy 0. No statement coverage change (952 rows, 918 implemented).
> batch 488 (v0.2.278): measurement-only release - `--opt 0|1|2|3` is now a build switch, and the first A/B of the same IR at three levels showed `-O2` was already the fastest: five-run medians at SIG_LEN=104 are x64 4.48 / 4.06 / 3.23 s and i686 3.22 / 2.62 / 2.71 s for -O0/-O1/-O2, with byte-identical numeric output from all six binaries. `-O1` is not adopted; the default stays -O2 for single-unit builds and -O0 for the split main module. `--opt` rejects a missing or out-of-range value with exit code 2. Full: x64 `--compile-all` 566/0, i686 566/0, x64 `--all-headless` 403 compiled / 399 ran OK / 0 failed / 4 no-exe, `cargo test` 9/9, fmt/clippy 0. No statement coverage change (952 rows, 918 implemented).
> batch 487 (v0.2.277): `CODEPTR(<code label>)` - a `label:` followed by `! db ...` is now addressable. LLVM 22's i686 COFF backend miscompiles `blockaddress` to 1 (reproduced with plain C), so the compiler emits the label's bytes as a 4-byte-aligned .rdata constant and returns that address; the inline `db` bytes stay in place. Inline-asm label folding is now driven by references across the whole run, so forward targets such as `NeLoop:` keep folding into the block while `! db` data labels stay PB labels - the old backward-only check left unresolved `neexit`/`eqexit` symbols in `batch481_test`. Johan's `Detect HyperV.bas` (PUMP pid 159) now compiles and runs on i686 ("Not inside a Hyper-V virtual machine."), and the x64 build links (the sample itself is x86-only: `StrPtr` in a `DWORD`, `esi`/`edi`). `examples/batch487_test.bas` pins the bytes, a DWORD read and a second table; x64/i686 exit 0. Full: x64 `--compile-all` 566/0, i686 566/0, x64 `--all-headless` 403 compiled / 399 ran OK / 0 failed / 4 no-exe, `cargo test` 4/4, fmt/clippy 0. Boundary: only plain `db` byte lists are materialised (`db "AB"`, `dw`, `dd` still unsupported); the pointer is read-only.
> batch 486 (v0.2.276): batch18 residual close-out - 0993's bisector exposed two real gaps.  A `GRAPHIC PIE` whose start and end angles are a sub-pixel apart (`a-0.001, a+0.001`) rounds both endpoints onto the same pixel, and GDI answers a coincident start/end with a full ellipse, so the wedge colour repainted the whole outline: the reference was a blue upper arc, a red lower-right arc and a dark-red bisector, PB64 was a black ellipse.  `pb_graphic_pie` now draws just the two radii for that degenerate sweep and `pb_graphic_arc` skips it.  Second, `%rgb_DarkRed` was unknown and folded to 0 because the built-in table carried only 29 of the 139 `%RGB_*` names that PBWin's `compiler-built-in.inc` defines; the remaining 111 unique names are now compiled in with their exact values.  0993 went 0.934% -> 0.237% (residual one-pixel arc antialiasing).  `examples/batch486_test.bas` pins a colour sample and the degenerate-pie path.  Remaining batch18 non-identical samples are boundaries: 1217 GDI+ wide-line antialiasing, 0439 PrintWindow child-window capture, 1064 timer phase, 1014 animation frame, five `no_pair` x86-only ABI or own-array overrun.  `0274` remains x86-only on x64 and `0820` remains `no_pair`.
> batch 485 (v0.2.274): packaging-only follow-up - no Rust source changed and statement coverage is unchanged. A clean v0.2.273 install compiled all 561 examples but the run layer went red on 21 of 395, because 21 fixtures (batch445-batch460, batch477, batch478, batch479, batch481, batch482) asserted `IF VERSION$() <> "v0.2.269"` - an equality pin that is false on every later build. They now assert a floor instead, `LEFT$(VERSION$(), 5) <> "v0.2." OR VAL(MID$(VERSION$(), 6)) < 269`, which stays green on this and later releases and still fails an older compiler; `examples/batch485_test.bas` pins the predicate itself (running build passes, v0.2.999 passes, v0.2.100 fails, v0.3.001 rejected). `release.py` gained the `exverpin` gate, which scans `examples/*.bas` for `VERSION$() <> "vX.Y.Z"` pins and blocks the release, so the defect cannot ship again. Verified on the packaged zip in a scratch folder: `--compile-all` 561/561, `--all-headless` 395 run ok / 0 run fail / 4 no-exe (the batch277 dll/sll samples, batch297_pblibmain_test, batch401_export - all expected). `0274` (x86-only on x64) and `0820` (`no_pair`) unchanged.
> batch 484 (v0.2.273): batch18 Gary Beene corpus - 50 previously unused samples, 50/50 compile on both compilers, semantic 40 identical / 4 near / 1 diff / 5 no-window (the diff is 1064's oscilloscope one timer tick apart; 0439's 2.2% is a PrintWindow capture limitation, a real screen grab shows the child toolbar in place). Five real defects fixed. (1) A statement-level call with a `TO` result target (`SendMessage hRE, %EM_LineIndex, i, 0 To P.cpmin`, sample 0858) raised "Unexpected token after arguments: To"; the parser now parses the target for both the bare and the parenthesised call forms and emits the assignment. (2) A GRAPHIC control on a virtual canvas rebuilt its scrollbars only when the bitmap grew, so a later WM_SIZE left the scroll range stale (0368 now identical). (3) A user `%equate` that aliases a compiler built-in equate (`%Blocked = %Blue`) was folded to 0 because the preprocessor only looked in its own table; the 786-entry built-in table moved to `pb/src/builtin_equates.rs` and the preprocessor now falls back to it (1014: 1.368% -> 0.15%). (4) `DIALOG NEW Pixels, hParent, ...` evaluated the parent and threw it away, so the child dialog became a stray top-level window; `pb_window_new_dlg` now takes the parent as its ninth `CreateWindowExA` argument (0439). (5) A ListView created with no LVS_TYPEMASK bits was forced to report view, which shows nothing when no column is ever inserted; a list that still has no columns when its first item arrives and carries a normal image list now falls back to icon view (1055 now identical). Remaining non-identical samples are boundaries, not fixes: 0276 and 0641 are x86-only source ABI (PB string header via `[esi-4]`; a pointer stored in a DWORD), 0663/0665/1019 overrun their own arrays and get PB64's subscript check (exit 9), and 0439's residual 2.2% is the capture harness - PrintWindow on PB64's dialog class does not composite WS_CHILD windows, while a real screen grab shows the toolbar drawn in place. `0274` remains x86-only on x64 and `0820` remains `no_pair`.
> batch 483 (v0.2.272): packaging-only follow-up - batch 483 is reused, no Rust source changed and statement coverage is unchanged. It ships the two `CHK_CONSOLE.EXE` fixes made after v0.2.271. First, `CHK_CONSOLE.EXE build JKIDE_TEST.BAS` without `--target` linked with exit 630 (`machine type x64 conflicts with x86`): the wrapper assumed the 64-bit runtime while `PB64Basic.exe` used its own default target `i686-pc-windows-msvc` and the x86 SDK import libraries, so the wrapper now passes an explicit `--target x86_64-pc-windows-msvc` when the flag is omitted. Second, a bare file name had no parent folder, so the wrapper passed `--include-dir ""` and every `#INCLUDE` next to the source failed with 475; the path is now canonicalized and empty include directories are dropped. Verified in the installed folder: `Success: JKIDE_TEST.exe`, exit code 0. `0274` (x86-only on x64) and `0820` (`no_pair`) unchanged.
> batch 483 (v0.2.271): packaging-only follow-up - batch 483 is reused, no Rust source changed and statement coverage is unchanged. It ships the JK-IDE addon fixes made after v0.2.270: `Compilers -> <compiler> -> Run` always looked for `<source>_x64.exe` in the source folder, so any project with `#COMPILE EXE "name"` failed with `Compile OK but executable not found` - and a name without `=` is a relative name, so PB64Basic and PBWin write the EXE into the compiler working directory (`Pb64Cwd` / `PbwinCwd`), never next to the source. Run now honours the `#COMPILE EXE` name and probes the source folder first, then the compiler cwd; "execute last compiled" tries `_x64`, `_x86` and the bare name against all three working directories. `Setup.bat` also copies `userdll.dll` into `Addon\`, which is where JK-IDE 2.5 actually loads it - without that file the `Compilers` menu never appears. Verified in a real install: the Output Window shows `Success: JKIDE_DEMO.exe`, `Compile OK (EXITCODE=0)` and `Compile OK - starting: ...\JKIDE_DEMO.exe`. `0274` (x86-only on x64) and `0820` (`no_pair`) unchanged.
> batch 483 (v0.2.270): packaging-only follow-up - batch 483 is reused and statement coverage is unchanged. Two fixes that were on `main` but not in v0.2.269 are now shipped: a bare zero-argument `FUNCTION` passed to `BYREF ... AS ASCIIZ` (GH #12) and relative `#INCLUDE` / `#RESOURCE` resolved through `--include-dir` after the x64 port. The JK-IDE addon was rebuilt: Run reads `#COMPILE EXE "name"` and the PB64Basic compile paths pass `Pb64Inc`. `0274` (x86-only on x64) and `0820` (`no_pair`) unchanged.
> batch 483 (v0.2.269): default diagnostic cost removed safely - normal runs no longer create `pb_debug.log` (lazy crash log; `PB64_DEBUG=1` restores it), and programs that never reference `CALLSTK` skip its instrumentation. `CALLSTK$` numeric snapshots no longer carry a PRINT-style leading space. BigFloat `%SIG_LEN=14` default: 2.43/2.54 s down to 0.035-0.048 s on x64/i686, same result hash; `PB64_DEBUG=1` restores a 5,606,078-byte log at 1.921 s. Crash probe `UD2` writes a 481-byte log with `[TRACE]` and `CRASH`. A latent WORD/BYTE BYVAL width bug (i16 actual left in an i32 slot; `batch326_test` saw a random negative `word-max`) is fixed by zero-extending I8/I16 actuals, and `batch326_test` now reports `FAILURES: 0` on both targets. x64/i686 `--compile-all` 562/0; x64 headless 399 compiled / 395 ran OK / 0 failed / 4 no-exe. `0274` remains x86-only on x64 and `0820` remains `no_pair`; neither is reported as fixed.
> batch 482 follow-up (v0.2.268): batch17 residual close-out - 0902 bitmap-DC reuse (PlgBlt now renders), 0208 modeless default pushbutton (`DM_GETDEFID`/`BS_DEFPUSHBUTTON`), 0387 ListBox scroll range (`SetScrollInfo`), and 1207 capture-harness target/DWM rounding. Semantic: **41 identical / 0 near / 0 diff / 9 no_pair**; 0820 is `no_pair` because 32-bit PB/Win writes `C:\test` through UAC VirtualStore while x64 PB64 cannot, so the timing comparison is not a compiler result.
> batch 482 (v0.2.267): batch17 Gary Beene corpus - 50/50 compile on both compilers; 37 identical / 4 near / 1 diff / 8 no_pair. Fixed a 0849 REDIM hang (arrays >64 KB now heap descriptors), 0177 `CALL DWORD ... USING BYVAL` parsing, 0612 `EDITSTREAM` x64 layout, and pointer-sized WGL/GLU returns (1207 renders at 0.030%). Remaining diff 0902 (`PlgBlt` blank); 0612/1211/0275 are x86-only source ABI. x64/i686 --compile-all 561/0 (the x64 first pass saw 559/2 because the concurrent i686 run rebuilt the shared batch277 SLLs for 32-bit; both hosts rebuilt cleanly afterwards); x64 headless 398 compiled / 394 ran / 0 failed / 4 no-exe.
> batch 481 (v0.2.266): 0274 x64 inline ASM close-out - pushad/popad dropped on both targets because LLVM preserves named clobbers; x64 pointer aliases already rewrite esi/edi and [esi-4] operands to rsi/rdi/rcx. Equal j=0, unequal j=1; batch481 self-check exits 0 on both targets. x64/i686 --compile-all 560/0; x64 headless 397 compiled / 393 ran / 0 failed / 4 no-exe.
> batch 480 (v0.2.265): batch16 residual close-out - 1634 ListBox Pixels height/scrollbar fixed, 0389 HScroll regression fixed, 1124 ClearType capture made deterministic, 0558 classified as PB64 extra because the PB/Win reference is genuinely blank. Semantic: 49 identical / 1 pb64_extra / 0 near / 0 diff / 0 no-pair; both compilers 50/50.
> batch 479 (v0.2.264): legacy close-out - 0903 flat ARC identical (0 px), 0274 i686 pushad/popad ESP-shift fixed (x64 target-mismatch diagnostic), 1250 x64 COM/ATL 8 s survival, CoTaskMemFree AS ANY scalar pointer 20k loop exit 0. x64/i686 --compile-all 557/0; x64 headless 395 compiled / 391 ran / 0 failed / 4 no-exe.
> batch 478 (v0.2.263): batch16 Gary Beene corpus - 50/50 compile on both compilers; 47 identical / 3 near / 0 diff / 0 no-pair. Fixed focus-aware custom draw (0009), GRAPHIC SET VIEW scrolling and visible-area blit (0363), %DC_BRUSH/%DC_PEN/%RGB_SALMON (0449), LVN_GETDISPINFOW ANSI-to-UTF-16 conversion (0558), CASE = expressions and UDT ARRAY SORT stride (1634/1466). Near: 0558 0.858% (PB/Win blank at startup), 1634 0.812% (PrintWindow non-client origin; identical outer/client/child geometry), 1124 0.007% (anti-aliasing).
> batch 477 (v0.2.262): help packaging fix - `Binary Index=Yes` in `PB64Basic.hhp`, plus a one-time stale `hh.dat` reset when the bundled CHM changes. No compiler language or runtime ABI change. CHM 1,573,287 B / SHA256 `2E7DD85BB7568A5C7B14E1E8DC710BEA0BA5A583C6E417A08934A51A650F7BCE`; verify_full 28/0, F1 2,148/0.
> batch 475 (v0.2.261): batch15 close-out - Unicode text-box/wide-concat fix (0010), virtual GRAPHIC canvas and scrollbar geometry (0372), %RGB_WHEAT/%RGB_PERU (0903); x64/i686 --compile-all 555/0. Semantic: 45 identical / 1 near / 0 diff / 3 no_pair / 1 x86-only.
> batch 475 (v0.2.260): six front-end/codegen gaps from the batch15 Gary Beene corpus: parenthesized `SHELL` arguments, `Put#1` without a space, `ISFALSE`/`ISTRUE`/`CBOOL` on `PTR`, `@ptr[i]` compound assignment, `SELECT CASE` pre-body statements, and `GLOBAL name()` beside a local `DIM`. `-ldbghelp` added. x64/i686 `--compile-all`: 554 compiled / 0 failed.
> batch 474 (v0.2.259): 32-bit fixture release, no compiler language or ABI change. Five i686 examples now build for the architecture they target: x86 stdcall companion objects (`sum_x86.obj`, `batch327_data_x86.obj`), CDECL exports in `batch277_lib.bas`, 64-bit inline asm guarded by `#IF %TARGET_64`, and PB arithmetic for the QUAD section of `batch285`. i686 `--compile-all`: 552 compiled / 0 failed (was 547 / 5).
> batch 473 (v0.2.258): `CQUD()` of a `DWORD` UDT member-array element now zero-extends instead of sign-extends. `F.aSig(i)` was parsed as `MethodCall` but `expr_pb_type` did not resolve the indexed member element, so `CQUD` emitted `sext i32`; `SigRoundIncrement` corrupted adjacent limbs and `ln(123)` differed near the 28th digit. `batch473_test` checks the raw limb value and a seven-limb all-ones carry; x64 and i686 PASS. The original BigFloat sample now matches the PB/Win reference for `ln(123)`. This is a codegen-only release; no runtime ABI change.
> batch 472 (v0.2.257): i686 BYVAL QUAD/INTEGER64 literal-0 ABI fix. A 32-bit literal was converted to a pointer and pushed as 4 bytes, shifting later arguments; `binarysplittingRamanujanPI 0, k, p, q, r` crashed at line 2256. `batch472_test` recursively calls a QUAD/BYREF SUB with literal 0; x86 and x64 both PASS. Retains v0.2.256 pointer-dereference stores; BigFloat Pi, ln2, sin(123) and cos(123) match the reference, while ln(123) still differs near the 28th digit (separate precision issue, not fixed here).
> batch 471 (v0.2.256) - pointer-dereference assignment now stores through `@p` / `@p[i]` (previously silently dropped); DWORD values from user functions and DWORD arithmetic are zero-extended/unsigned; BigFloat_PB Pi, ln2, asin and acos now print correct values. x64 549/0 compile, 386/382 run; i686 544/5 known fixtures.
> batch 470 (v0.2.255) - wrapper-only release: CHK_CONSOLE hides an orphan console (classic conhost and Windows Terminal CASCADIA host); build-release-v2.ps1 now copies CHK_CONSOLE.EXE and the tested compile.bat, and verify_release_zip.py requires four core binaries plus wrapper entry points. batch470 DIM AT smoke.
> batch 469 (v0.2.254) - verification/packaging release: batch14 final 48 identical / 1 pb64_extra / 1 console-only / 0 near; CHK_CONSOLE.EXE explicitly packaged and PE-checked; batch469 DIM AT test x64+i686.
> batch 468 (v0.2.253) - batch14 Gary Beene 50-sample dual-compile/dual-run; 46 identical / 3 near / 0 diff / 1 console-only no_pair. Fixed GRAPHIC(VIEW.X/Y) parse+codegen. x64 compile-all 547/0; x64 headless 384 compiled / 380 ran / 4 no-exe; i686 542/5 known fixtures. CHK_CONSOLE.EXE included; MP4 42.0 s.
> batch 467 (v0.2.252) - follow-up to v0.2.251. `CHK_CONSOLE.EXE` no longer mistakes DDT `GRAPHIC PRINT` (and `TXT PRINT`) for console `PRINT`, and now canonicalizes the original source directory before rewriting relative `#RESOURCE` paths in the ported copy. Without that, `.\examples\batch178_test.bas` rewrote its icon path under the temp port directory; the compiler warned that the icon was missing and the IMAGEX 48x48 check failed. The scanner accepts `PRINT` only at statement start or directly after `THEN`/`ELSE`, skips `PRINT #file`, and preserves explicit `#CONSOLE ON`/`#CONSOLE OFF`. `batch178_test`, `batch367_test`, `batch467_test`, and the version-locked batch445-batch460 checks pass.
> batch 466 (v0.2.250) - Walt Decker's CLONE_DRAW_017.BAS (PUMP tid=142 pid=1309): fixed LOF/LOC/SEEK optional #, CASE IS equality shorthand, chained $ string equates, EXE.INST, MAKWRD/MAKDWD, and 40 PBWin built-in constants; missing #INCLUDE is now a hard error and missing #RESOURCE files warn. setup.ps1 finds the Windows SDK through both registry views and WindowsSdkDir. batch466_test covers the parser/runtime paths.
> batch 465 (v0.2.249) - Gary Beene batch 13: 50 new samples, 50/50 compile on both compilers, 49/50 windows plus 1 console-only, 45 identical / 3 near / 1 diff. Fixed `DIM ... AT` absolute arrays, PB-layout `NMTREEVIEWW` W-code notifications, `HDS_FILTERBAR` two-row headers, `CONTROL ADD GRAPHIC` auto-attach, real `HIMAGELIST` handles, inclusive bitmap stretch, x64 `GWL_WNDPROC` thunks, and 2-D `ARRAY ASSIGN` column-major order. `CHK_CONSOLE.EXE` full example sweep is recorded in `docs/archive/dev-notes/2026-12-09-chk-console-sweep.md`.
> batch 464 (v0.2.248) - CHK_CONSOLE packaging: the official zip now carries `CHK_CONSOLE.EXE`; `compile.bat`, `setup.bat` and `jkide/JKIDE.ini` use it. Full-sweep fixes: the wrapper puts the PB/Win include directory ahead of an empty local `win32api.inc` stub and removes an empty ported copy, resolves relative `#LINK`/`OBJEXTERN` paths after porting, handles non-UTF-8 sources, and supplies a default output path and runtime object. i686 now defaults to `pb_runtime_x86.obj`; 32-bit JK-IDE writes `_x86.exe`. x64: 543 standalone sources, 537 passed first pass and all six failures passed after targeted reruns. i686: 528/543 first pass, 10 of 15 failures passed after reruns; the remaining five are x64-only fixtures or a known i686 SLL export-name issue, so i686 is not claimed 543/543.
> batch 462 (v0.2.247) - Official CHM A-Z statement audit: 374 pages, 794 syntax blocks, 1,940 sample blocks; 478 deduplicated sample lines parsed, 449 PASS / 29 FAIL, all 29 FAILs are block headers, hard-wrapped fragments or prose, not swallowed statements. Fixed `IF expr GOTO/GOSUB` (parser plus stale `ret_addr` at the GOSUB return point), anonymous `INTEGER ARRAY` parameters in `DECLARE`, `CALL ProcName(UDTVar AS STRING)` (UDT bytes copied to a VT_BSTR Variant), call-site `BYREF`, and optional `[, expression]` in `ARRAY INSERT`. `batch462_test` and `batch463_test` compile and run on x64 and i686. Boundary: single-level GOSUB only; 198 CHM pages carry no sample; the 29 FAILs were classified manually as harness fragments, not a 100% semantic run of every official sentence.
> batch 461 (v0.2.246) - Compiler: `DIM ... AT` / `REDIM ... AT` absolute arrays fixed (parser no longer drops the `AT` clause; codegen uses `absolute_base` instead of a THREADED descriptor); i686 `ARRAY SORT` string-array stride now uses pointer width instead of a fixed 8 bytes and `descend` is emitted as i32; i686 `ARRAY SCAN` string value is widened to i64. `batch461_test` exits 0 on x64 and i686; `batch272_test` reports `batch272 test ok` on i686. Full x64 sweep: 541/541 compiles, 378 headless compiled, 374 ran, 0 failures. Test fixtures updated: batch190 pointer-width declarations, batch387/388 x64 layout, batch410 ANSI alias, and version-locked self-checks.
> batch 460 (v0.2.245) - Help packaging: rebuilt `PB64Basic.chm` with an A-Z sorted `.hhk` index (1,160 entries, 0 inversions, 0 duplicates; 27 language-core pages retained). No compiler language or runtime change.
> batch 459 (v0.2.244) - Packaging release: the rebuilt JK-IDE `userdll.dll` (136,192 B / SHA256 `56C0CAF3B621DE8AE2A9CBDBE4F7E3B858CCA31A3CEC3E008E7654698CE5E58A`) is now inside the official zip. `Compilers -> Open PB Help` opens the official `PBWin.chm` on new installs. No compiler language change; Gary Beene batch 12 results are unchanged.
> batch 458 (v0.2.243) - Gary Beene batch 12: 50/50 PB64 and 50/50 PBWin compile; fixed Unicode `TEXTOUT` argument types (typed `pb_textout` wrapper), `WSTRING` members of arrays of user types (wide `TRIM$` via `pb_wtrim`), and caption-less popup non-client sizing (`WM_NCCALCSIZE` + `AdjustWindowRectEx`). Comparison MP4 attached.
> batch 456 (v0.2.241) - Gary Beene batch 11: 50/50 identical; PBR named-resource write fix (UpdateResourceId/UpdateResourceStr + Stop), named ICON/BITMAP embedding, TreeViewEX runtime, LISTVIEW SET IMAGE offset, SHLWAPI link, numeric GRAPHIC RENDER resource IDs, CRLF samples.
> batch 455 (v0.2.240) - JK-IDE F1 context help: bundled PB64Basic.chm + PB64Basic.map exact-topic lookup; 27 help topics added; Open PB Help restored to original PBWin.chm.
> batch 447 (v0.2.229) - setup.bat now copies User_Exit.bas and sets ReloadFilesAtStartup=0 in JK-IDE.ini; the v0.2.228 session restore and the port-first addon are installed by setup, not by hand.
> batch 446 (v0.2.228) - JK-IDE 2.5 addon: saves every open editor tab to `%LOCALAPPDATA%\JK-IDE\session.txt` on main-window close and restores them on the next start; native `ReloadFilesAtStartup` stays disabled, so `File modified externally` is not used. JK-IDE 2.5 still shows its stock `Error #70` before the addon loads; click OK once.
> batch 445 (v0.2.226) - command-line port tool is now a stand-alone pbabi64.exe built with PyInstaller; compile.bat and build_mydll.bat prefer it and fall back to Python only in source checkouts; the package includes both exe and .py.
> batch 445 (v0.2.227) - JK-IDE 2.5 addon: full active-file path from the MDI child title plus PATHNAME$/DIR$ fallback; automatic pbabi64 port before x64 builds; setup writes Pb64PortEnabled=1 and Pb64PortTool. Verified 0127 and pbPacMan; no compiler language semantics changed.
> batch 444 (v0.2.225) - command-line port-first: compile.bat ports before build; README/SETUP document the two-step x64 flow; compiler promotes TOKEN/CALLBACK; setup keeps Pb64HelpFile/Pb64Cwd.
> batch 443 (v0.2.224) - Gary Beene batch 10 close-out: 0867 / 1108 / 1221 now identical; full rerun 41 identical / 0 near / 6 diff / 3 run_skipped.
> batch 442 (v0.2.222) - batch 9 closure: 0348/1130 identical, 1110 icons, 1218 capture, 0556 no crash, 1351 documented; full rerun 40 identical / 4 near / 5 diff / 1 skipped.
> batch 441 (v0.2.221) - 0433 Toolbar dynamic icons and 0556 ListView subclass closed without replacing samples; full details in CHANGELOG.md.
> batch 440 (v0.2.220) - Gary Beene batch 9: 50 samples never used by batches 1-8. Both compilers compile 50/50 and 49/50 windows launch (0770 is a modal folder picker, compile-only). Pixel comparison: 42 identical, 2 near (0348 0.617%, 1130 0.745%), 2 differing (1110 animated sprites caught on different frames, 24.5%; 1218's two child-label OpenGL surfaces return blank to the grabber while a manual full-screen check shows both cubes), 1 size-mismatch (1351 reports TIX timings, so the digits differ by design) and 2 known failures kept visible rather than replaced: 0433 (Toolbar dynamic icons, exit 9) and 0556 (ListView subclass, 0xC0000005). Fixed: a literal 0 passed to a BYREF numeric parameter of a user Sub/Function was lowered to a null pointer, so OpenGL DrawScene(..., 0) crashed on first dereference; only external Win32 declarations now receive NULL. Self-check: examples/batch440_test.bas.
> batch 439 (v0.2.219) - README subsystem claim corrected to GUI (subsystem 2); a GUI compile containing PRINT now warns at build time; #CONSOLE ON documented as a fork extension (PB/Win 10: Error 418).
> batch 438 (v0.2.218) - STATIC labels now erase their own cell before every repaint: WM_CTLCOLORSTATIC answers with an OPAQUE solid brush in the dialog face colour instead of TRANSPARENT + NULL_BRUSH, so a label rewritten by a timer no longer keeps the previous digits on screen. Gary Beene sample 1595 (two labels on 250 ms timers) previously merged the accumulating strokes into solid black blobs and is now pixel-identical to PBWin10; the forced batch 7 rerun is 48 identical / 2 near (0915 0.016%, 1161 0.844%) and batch 8 is 50 identical. The comparison harness parks the foreground on a dummy window before capture, because the default button's dotted focus ring is a transient active-window artefact (PB64 inset 3 vs PBWin inset 4), not a rendering difference. Self-check: `examples/batch438_test.bas`.
> batch 437 (v0.2.217) - Gary Beene batch 8 completion: the seven non-identical pairs from batch 436 were fixed (0109, 0143, 0941, 0982, 0623, 1625, 0898); full rerun is 50 identical / 0 near / 0 diff. Runtime x86 declarations fixed to `uintptr_t`; x64 and x86 runtime objects rebuilt. JK-IDE documentation page now uses a real JK-IDE 2.5 window screenshot instead of the wrong CHM image.
> batch 436 (v0.2.216) - Gary Beene batch 8: 50 new samples, 50/50 compile and 50/50 run on both compilers, 43 identical / 2 near / 4 diff / 1 size-mismatch; the seven non-identical pairs are documented with measured causes, not reported as identical.
> batch 435 (v0.2.215) - Gary Beene batch 7: 50/50 compile and 50/50 run on both compilers, 48 identical / 2 near on the GUI pixel comparison. Fixed `DIR$` NEXT filter and `DirData` forms plus `%SUBDIR`; double-precision pie/arc angles with PBWin's geometric polar conversion; GRAPHIC canvas rebuild on resize and scroll-bar `nMax`; ListBox `WS_VSCROLL` creation and auto toggle; `DIALOG NEW` 32-bit arguments and focus selection; TreeView 32-bit item tokens and UTF-8 text; transparent `TEXTOUT`, edit margins, saturated `RGB()`, 16-bit `LO(BYTE, ...)`, clipboard pointer returns, `DISPATCH`, `STRINGZ`, and `THREAD CREATE` comma. Remaining near: 0915 0.016% and 1595 0.053%. Self-check: `examples/batch435_test.bas`.
> batch 434 (v0.2.214) - MACROTEMP handle-width fix (Discussion #10 follow-up): a `MACROTEMP` identifier receives a four-digit expansion suffix, which previously hid the `pProc` spelling from the x64 wide-slot rule. PBForms.INC's `PBFormsInitComCtls` therefore kept `GetProcAddress` in a 32-bit slot and crashed at `CALL DWORD pProc`. Trailing expansion digits are now stripped before the handle/pointer name checks; Erol's PBForms GUI sample now opens its `Dialog1` window on x64 without editing the include file. Self-check: `examples/batch434_macro_temp_handle.bas` passes on x64 and x86 (`macro-proc-fails= 0`).
> batch 433 (v0.2.213) - x64 automatic pointer-return promotion: a user function declared `AS DWORD`/`AS LONG` that returns a PTR-typed local (or a known pointer-returning API) now returns a full 64-bit value, so the original `DibLoadImage ... AS DWORD` source works without editing to `AS QUAD`. Genuine 32-bit numeric returns keep DWORD width. Self-check: `examples/batch433_auto_ptr_return.bas` passes on x64 and x86 (`=== FAILURES: 0`), and the exact Apollo11 `DibLoadImage` body reads and dereferences a BMP correctly on x64.
> batch 432 (v0.2.212) - fix examples/hello.bas CRLF and any-key console input (Discussions #11); default and --small outputs byte-identical
> batch 430 (v0.2.210) - Win64 callback and DIB fixes for Discussions #10 (`Apollo11` quits silently): six allocation APIs (`GLOBALREALLOC`, `LOCALREALLOC`, `HEAPALLOC`, `COTASKMEMALLOC`, `COTASKMEMREALLOC`, `SHALLOC`) now return a full 64-bit pointer instead of a truncated `DWORD`; `SIZEOF(@udtvar)` / `SIZEOF(@array(i))` now report the pointed-to UDT layout (previously 0, so the DIB header pointer stayed on `BITMAPFILEHEADER`); and bounded `STATIC` arrays declared inside a function now use module-level storage instead of a per-call stack slot, so a callback keeps the pointers it stored in `WM_CREATE` when `WM_PAINT` runs. Verified with the `Apollo11` sample (four 220x240 DIBs draw, `SetDIBitsToDevice` returns 240) and new `examples/batch430_static_ptr_array.bas` (`static= 77 sizeof= 14`, `=== FAILURES: 0`).
> batch 429 (v0.2.209) - Setup/MSVC installer fix: `setup.bat` / `setup.ps1` now install Visual C++ Build Tools (MSVC) when missing, load the MSVC and Windows SDK `INCLUDE`/`LIB`/`PATH` environment, and run a `stdio.h` + `link.exe` smoke test before building. The prebuilt release package skips Rust/source rebuilds but still installs MSVC because every user program needs `link.exe`. `setup.bat` now explains each step, UAC, disk/time cost, and the manual fallback; new `SETUP.md` is the step-by-step guide. No compiler behavior change.
> batch 428 (v0.2.208) - Close the Long Pointer numeric-operation family, per-window dialog callback routing, unsigned DWORD output, and the tab-page callback path: pointer +=/-= and comparisons no longer fall into string concatenation, illegal pointer arithmetic is rejected with Error 477, modeless dialogs and tab pages dispatch by window handle, and PRINT/STR$/PRINT#/LPRINT/TXT PRINT render DWORD unsigned. 509 examples compile, 347 headless build and 343 run with 0 failures, 40 negative probes and both link targets are clean.
> batch 427 (v0.2.207) - Close the remaining dialog defects from Gary Beene batches 3 and 4: empty-argument `CALL DlgProc()` in DIALOG SHOW MODAL/MODELESS, numeric `CB.HNDL` in superclass procedures, `ES_MULTILINE` initial focus for superclassed edits, and re-entrant `WM_INITDIALOG` when a modeless child is created inside the parent handler. Batch 6 is 50/50 identical (0 near, 0 diff); samples 1359/1360, 0287/0289 and 0335 now open and compare. Batch 4 rerun is 42 identical / 2 near / 1 diff (0335 2.613%), with six PBWin10-only compile failures.
> batch 426 (v0.2.206) - Fix x86_64 0263 array and pointer crash paths: multi-variable REDIM, STATIC array descriptor lifetime, ARRAYATTR totals, and POKE pointer addresses. Add examples/batch426_array_static_test.bas; all six 0263 buttons now complete under the full 100000-iteration loop, and 505 examples compile with 0 failures.
> batch 425 (v0.2.205) - Implemented a true 10-byte x87 Extended type: LEN=10, MKE$/CVE$, 80-bit scalar/array/UDT/global layout, 80-bit arithmetic and output, VAL(), and function argument/return passing. The x87 control word is initialised to 0x037F at process and thread entry, and f80 helpers cover SQR/EXP/LOG/trig/pow/round. Floating literals now carry PBWin's default precision class (<=6 digits SINGLE, 7-16 DOUBLE, 17+ EXT; !/#/## override), and `^` always evaluates on the x87 stack. Gary Beene batch 5 is now 50 of 50 pixel-identical; batch 2 rerun is 39 identical / 3 dependency skip / 2 dynamic pass / 6 PBWin10 compile failures. Self-check: examples/batch421_ext_test.bas and examples/batch424_ext_thread_test.bas.
> batch 415 (v0.2.204) - Close the six remaining Gary Beene GUI residuals: 0398 and 0513 ListView header and delete-row geometry, 0899 subsystem 4.0 border width, 1135 global dynamic array shadowing, 0263 inline-asm Long Pointer and label merging (including the x86_64 noinline rule), and 0361 WM_GETMINMAXINFO plus GRAPHIC RENDER edge semantics. All six are pixel-identical at 0.0 percent with equal screenshot size and equal PNG SHA-256. Batch 5 was 42 of 50 at that release; the eight remaining items were closed in v0.2.205. Self-check: examples/batch415_test.bas.
> batch 414 (v0.2.203) - Fifth Gary Beene GUI batch: 50 previously unused samples. All 50 compile with both compilers and all 50 launch. 49 of 50 are pixel-identical (0.0%, same screenshot size); sample 0398 remains at 6.7% because its ListView header text composition still differs. Fixed COMCTL notification constants, ProgressBar bar colour, Tab-page background/focus, ListView header height/font and top seam, Font New handle semantics, status-bar 1px offset, graphic quadrant and closed-interval rendering, empty ListView style slots, and removed the implicit full-row select that PBWin does not use. 0737 was excluded because PBWin10 itself fails with Error 519 and the published icons are gone; it was replaced by self-contained 0740. Three stale ListView fixtures now assert PBWin10's measured zero extended style. Self-check: examples/batch414_test.bas.
> batch 413 (v0.2.202) - Closed the remaining common-dialog gaps: classic 431x319 font dialog with Script=Western, and 555x385 Open/Save via the 370x237 NEWFILEOPENV2ORD template. Batch 4: PB64 50/50 compiles, 38/40 comparable windows identical, 2 near (0.03% / 0.044%), 1 size mismatch (0771). Self-check: examples/batch413_test.bas.
> batch 412 (v0.2.201) - Close the last deterministic batch-4 control gaps: LISTVIEW default extended style, modal focus fallback, bitmap native-1 render, GroupBox brush, owner-draw ListBox row height, and button `WM_CTLCOLORBTN` focus-rectangle color. PB64Basic compiles 50/50 samples; of 37 comparable windows 35 are pixel-identical and 2 are near-identical (0.03-0.04%). No keyword change; coverage stays at 952 rows / 918 implemented. Self-check: examples/batch412_test.bas.
> batch 410 (v0.2.200) - Closed the deterministic defects from the third Gary Beene GUI batch: empty DIALOG NEW style/exstyle slots, GRAPHIC CLEAR colon boundaries, the ANSI %LVN_GETDISPINFO alias, Win64 widening of BYVAL DWORD/LONG handle parameters in header SUB wrappers, LVITEM 32-bit item indices, pointer-sized NMCUSTOMDRAW.dwItemSpec/lItemlParam, %RGB_PALETURQUOISE, WM_NOTIFY LRESULT propagation, RichEdit ES_NOHIDESEL initial-selection behaviour and LISTVIEW SET STYLEXX mask handling. Batch 3: PB64 46/50 compile, PBWin10 42/50, both 42/50, PB64-only failures 0; semantic identical 25, near 2, diff 9. Remaining diffs are control-fidelity gaps, not parser/codegen failures.
> batch 409 (v0.2.199) - Fixed Discussion #8's José Roca include-file parse failures: reserved-word method names (`METHOD Xor`, `METHOD On`), nested pointer-field dereference (`@p.@field`, as in `@pImageCodecInfo.@MimeType`), and macro-name reuse in a `FUNCTION MAKEFOURCC` declaration. The full gbClientCapture v2.1 source now parses and builds x86_64 with the `C:\PBWin10\WinAPI` headers; `batch409_test` covers the new syntax at run time.
> batch 408 (v0.2.198) - Fixed the setup-time Android blank-key bug: `setup.bat` now passes a normalized repository path, `find_android.ps1` accepts the release-root `PB64Basic.exe` and searches ancestor folders for the Android checkout, and the Windows zip carries a minimal `PB64Basic-Android` builder so a fresh install can produce an APK. See the v0.2.198 changelog entry.
> batch 407 (v0.2.197) - Gave the default x86_64 output an `_x64` suffix so PB64Basic can sit beside a PBWin-built `<source>.exe` for side-by-side comparison, and tightened the `DirData` / `DIR$` compatibility path. `Success:` now reports the final EXE path. See the v0.2.197 changelog entry.
> batch 405 (v0.2.195) - Closed the APK / PB/CC / GUI residual set: GRAPHIC BOX negative-corner, omitted-corner and aspect semantics now match PBWin pixel for pixel, GRAPHIC COPY and the POLYGON/POLYLINE/XPRINT declarations were corrected, user procedures whose names start with GRAPHIC_/MENU_/XPRINT_ are no longer swallowed, the Android MSGBOX link guard was fixed, and the 20-APK suite was rebuilt and passed 20/20 emulator probes. All Windows source gates are clean.
> batch 404 (v0.2.194) - Fixed the two defects behind Discussion #5 with the José Roca WINAPI headers: POINT/POINTAPI are registered before any TYPE layout (a user-declared POINT still wins), and #INCLUDE accepts a quoted path with no closing quote at EOL. Window.bas builds and shows its main dialog with both the José Roca and stock PBWin10 header sets on x86_64 and i686; 488 compilable examples, 331 headless examples, 34 negative probes and the x86_64/i686 link smoke are clean. See the v0.2.194 changelog entry.
> batch 403 (v0.2.193) - Closed the six headless regressions and the runtime semantics behind them. TEXTBOX controls now keep WS_BORDER clear, matching PBWin10's real style 0x50010080 with the frame drawn by WS_EX_CLIENTEDGE; the earlier "+WS_BORDER" conclusion was disproved and its false-positive test corrected; GRAPHIC CONTROL preserves a supplied style instead of replacing it with SS_OWNERDRAW; FONT NEW handles are no longer mistaken for raw HFONTs; GRAPHIC WINDOW and GRAPHIC WINDOW TEXT report POWERGRAPH and POWERTEXT respectively; GRAPHIC BOX optional-argument parsing was corrected in the regression programs; and the x86-only QUAD declarations that truncated 32-bit WinAPI returns were narrowed to the x64 branch. Also closed the batch 403 parser, GDI-lifecycle, dialog-unit, capture, GET$ ASCIIZ, missing-DLL, ListView-width and focus-restore items. All examples compile; headless, negative, link, fmt and clippy gates are clean. See the v0.2.193 changelog entry.
> batch 402 packaging follow-up (v0.2.192) - Rebuilt the 958-page CHM, fixed the full-text-search claim, added the JK-IDE Android APK menu and setup-time Android toolchain probe, and refreshed the add-on DLL. Compiler behavior is unchanged. See the v0.2.192 changelog entry.
> batch 402 packaging (v0.2.191) - Added the optional Android toolchain installer and a 958-page CHM with a complete Android demo APK guide; compiler behavior is unchanged. See the v0.2.191 changelog entry.
> batch 402 (v0.2.190) - Closed the GRAPHIC text-metric, font-selection, BYVAL floating-argument, WSTRING storage and XMLENCODEBASE64 Variant gaps: Page Unit printing, documented CELL/CHR/CELL-position forms, real GDI cursor movement, exact 14-cell comma zones, correct FONT NEW argument bounds and BSTR SafeArray ownership. 479 examples compile, 319 headless samples run with 0 failures, and the 20-demo Android APK suite is rebuilt at v0.2.190.
> batch 401 (v0.2.189) - Closed the batch 401 array-parameter, dynamic DLL and PB/CC sample gaps: static arrays passed through `BYREF` now follow callee `REDIM`; `DECLARE ... LIB` uses runtime loading; `#EXPORT` controls the export table; 56/56 PB/CC samples build on both targets. PBWin10 sample results remain 152/159 on both targets, with the seven rejects invalid in PBWin10 itself. Android runtime and the 20-demo APK suite were rebuilt at v0.2.189.
> batch 400 (v0.2.188) - Replaced four index-based codegen argument loops with iterator loops to satisfy Rust 1.100.0 `clippy::needless_range_loop`. Argument order and bounds are unchanged; there is no compiler behavior change.
> batch 399 (v0.2.187) - WINMAIN and legacy MAIN entry points now compile only the reachable function/sub closure, matching the existing PBMAIN path; this lets standard Win32 SDK window samples build against large header sets that declare unused BYREF array helpers. `ARRAY REDIM INCR`/`DECR` now updates the live one-dimensional bound and zeros the regrown tail, so `UBOUND` and element access agree after grow/shrink cycles. `batch399_test.bas` and `batch378_redim.bas` pass on x86_64, and Discussion #5's `Window.bas` builds and displays its window with both the José Roca WINAPI_III_107 and stock PBWin10 include sets.
> batch 398 (v0.2.186) - Windows sample conformance: target-aware import libraries, 32-bit stdcall callbacks and CODEPTR thunks, architecture-aware dialog callback signatures, fixed-width GLOBAL strings, synthetic WINMAIN hInstance, pointer-width conversion, GET TEXT fixed buffers and pre-body dynamic global array descriptors. 152 of 159 PBWin10 samples build on x64 and x86; the other 7 are invalid in PBWin10. 64 GUI candidates, 10 include wrappers, 7 resource scripts and 6 resource-embedding samples verified.
> batch 397 (v0.2.185) - GUI conformance: grouped `LOCAL`/`DIM` types, per-dialog font/DLU mapping, DDT dialog styles and manifest embedding, ListView style/header, GRAPHIC `WM_INITDIALOG` dispatch, canvas/client units, COLORREF constants, default line colour, `PRINT` line advance, integer position APIs, runtime `REDIM`, `PARSE` lower-bound indexing and buffered control-DC presentation. 12 of 13 paired windows match PBWin10 exactly; all 13 fonts match.
> batch 396 (v0.2.184) - DIALOG SHOW MODELESS and result targets: `DIALOG SHOW MODELESS hDlg[,] CALL proc [TO result]` now registers the callback and writes the `DIALOG END` result into `result`; `DIALOG SHOW MODAL hDlg[,] CALL proc TO result` writes the modal result; `DIALOG SHOW STATE ... TO result` and `DIALOG DOEVENTS [sleep] [TO count]` now consume and return their optional arguments. `CB.HNDL` values are passed to DIALOG statements without a second `inttoptr`, fixing `DIALOG SET USER CB.HNDL` and `DIALOG POST CB.HNDL` builds. `GRAPHIC LINE [STEP] [(x1,y1)] - [STEP] (x2,y2)` now accepts the omitted-start and STEP forms used by PBWin10 samples. The all-source audit covers 159 sample `.bas` files: 96 full x64 builds succeed (88 EXE and 8 DLL) and 63 fail on unrelated syntax/link gaps. `batch396_test.bas` passes on x86_64 and i686.
> batch 395 (v0.2.183) - DDT optional separator commas: `DIALOG NEW` accepts `..., style, TO hDlg`; `DIALOG SHOW MODAL` accepts `hDlg, CALL proc` and `hDlg, TO result`. PBWin10 compiles all four comma/no-comma variants; the previous parser rejected the comma before `TO` and silently dropped the modal callback when a comma preceded `CALL`. `batch395_test.bas` passes on x86_64 and i686, and `batch395_modal_probe.bas` covers both modal forms at compile time.
> batch 394 (v0.2.182) - Android-only runtime patch: native blocking `MSGBOX` through a JNI `AlertDialog` with Win32 `ID*` return codes, `BEEP` through the system notification sound, `PLAY SOUND` through `AudioTrack`, and deterministic input/MSGBOX test hooks. The 20-demo APK suite is published separately as `android-demos-v0.2.181` (20/20 package/ABI/zipalign/signature checks and 20/20 device probes). Windows behavior is unchanged; `batch394_test.bas` covers the Windows `BEEP`/`PLAY SOUND` link path and passes on x86_64 and i686. ARM64 APKs remain build/static-verified only; GUI/COM/GDI/menu/printer/serial surfaces and `TCP NOTIFY` dispatch remain outside the Android runtime.
> batch 393 (v0.2.181) - Android runtime compatibility closure: native console input for `WAITKEY$`/`INKEY$`, console-page routing for `CON.STDERR`, file and directory wrappers with backslash/drive-path normalization, a cooperative thread suspend/resume layer, Winsock-compatible TCP/UDP loopback, a process-local clipboard/global-memory layer, real `DATE$`/`TIME$`/`TIMER`, `FRE`, process/thread priorities, and one file-number namespace shared by files and sockets (TCP `ACCEPT` now allocates through `pb_freefile()`). `batch393_test.bas` passes on x86_64 and i686. The PB/CC-specific console subset is 381 rows: 379 Implemented and 2 Established (`INTERFACE / END INTERFACE (DIRECT)` and `INTERFACE/END INTERFACE (IDBIND)`), with 0 Not implemented; there is no PB/CC compiler on this host, so those rows are verified by source/CHW review and by the Windows console regressions, not by a PB/CC differential run. Android boundaries remain explicit: GUI/COM/GDI/menus/printers/serial ports, `TCP NOTIFY` message dispatch, native modal `MSGBOX`, and audio output are not implemented, and the ARM64 APK was link-verified but not run on ARM64 hardware.
> batch 392 (v0.2.180) - ported the still-applicable WinAPI structure-layout work from the old `pbsrc` tree onto `pbsrc_b378`: `WSTRINGZ * %MAX_PATH` inline fixed wide strings, `QUAD`/`QWORD` and `NATIVE` alignment, parenthesized/bitwise constant expressions, `SIZEOF(TYPENAME)` and `FixedWString` sizing, and the fork-only `%PB64_TARGET_64` marker. `batch392_test.bas` passes on x86_64 and i686. The old `setup.ps1` was already byte-identical to b378, and the old `setup.bat` / JK-IDE locator changes were superseded by later b378 commits, so they were not reverted.
> batch 391 (v0.2.178) - closed the legacy audit: BSTR/C-string boundary in PRINT/COMM/GRAPHIC, REGREPL return type, dynamic control getters, i686 BYTE rotate, embedded-NUL round-trips, STRING/ASCIIZ file-input padding, END, TCP LINE INPUT and COM GETCOM; batch391_test and the full headless suite pass on both targets.
> batch 390 (v0.2.177) - fixed the JK-IDE help installer on CRLF configuration files: `Set-IniValue` now finds a section header without swallowing the carriage return, so `Pb64HelpFile` is written and `setup.bat` no longer stops with `section [Compilers] not found`; the installer also normalises mixed line endings.
> batch 389 (v0.2.176) - signed INTEGER semantics fixed for TYPE fields and i686 locals, and the 952-page language reference was rebuilt with official Purpose/Syntax/Parameters/Remarks text, complete examples, four pseudo-object pages and the refreshed CHM.
> batch 388 (v0.2.175) - the JK-IDE add-on now exposes PB64Basic (64bit) and PB64Basic (32bit) as separate Compilers menu entries. Both entries call the same PB64Basic.exe; the 64-bit entry selects the x86_64 target and runtime, the 32-bit entry selects the i686 target and runtime, and the 32-bit output is named <source>_x86.exe. The 32-bit compile and run paths are live-verified with command IDs 55028 and 55029, and the menu keeps the PBWin 10, PBXB64, Compile (default), Open PB Help, PB64BASIC.CHM and JKIDE.INI entries in their documented order.
> batch 387 (v0.2.174) - target-aware pointer width in TYPE layout and array element sizing on i686.
> batch 386 (v0.2.173) - dynamic LSET/RSET honours ABS and USING, string modification no longer frees non-BSTR old pointers, and string-array operations use the target pointer width; batch386_test passes on x86_64 and i686.
> batch 385 (v0.2.172) - embedded-NUL string semantics aligned with PBWin10 across the string builtins, fixed-string TYPE fields, ASC with an explicit position, dynamic LSET/CSET, REPLACE/REPLACE ANY and SPLIT; COMM SET DTR/RTS/BREAK now drives EscapeCommFunction; the runtime builds clean under -Wall -Wextra on x86_64 and i686; batch385_test passes on both targets.
> batch 384 (v0.2.171) - CON.STDIN.LINE dynamic buffer, Ctrl-Z EOF and CON.STDEOF state; console setter and GETSTDVID error-code closure; reproducible batch384 probes.
> batch 383 (v0.2.170) - lazy reachable-body codegen for large WINAPI header sets. EXE builds compile only bodies reachable from PBMAIN, external DECLARE and import libraries are emitted on first reference, and indirect reachability covers ON CALL, CODEPTR, THREAD CREATE, DIALOG SHOW MODAL, CONTROL CALL, OOP methods/properties, EVENTS, FOR EACH, interface dispatch and THREAD OBJECT. Global array shapes are resolved before any body is compiled. Erol's ConsTest builds in 3.2 s with WINAPI_III_107 and all 453 examples compile.
> batch 381 (v0.2.169) - JK-IDE help installer hardening. setup.bat keeps PbHelpFile on PB.chm until the four-file copy succeeds, skips the installer when bundled help is absent, and uses the full Windows PowerShell path; install_help.ps1 documents .chw as a companion copy; README-jkide and batch381 package smoke updated. Runtime F1/menu clicks not automated.
> batch 380 (v0.2.168) - the complete PB64Basic help set is bundled in jkide and installed into JK-IDE; F1 and Open PB Help resolve to the bundled help; the original PBWin help is backed up once as *.pbwin-bak; compiler code is unchanged.
> batch 379 (v0.2.167) - file-I/O evidence and console probes; WIDE SEEK byte offsets, ANSI 0x1A EOF, LINE INPUT # arrays, fixed WSTRING arrays, dynamic ARRAY REDIM, LPRINT separators, and RemarksData width fixed; CON.VIEW remains host-limited.
> batch 377 (v0.2.166) - the PB/CC console family was re-checked against the CHW reference. `CON.PRINT` / `CON.STDOUT` write character-by-character on the active page with the current attribute and scroll at the bottom; `PAGE` separates active and visible pages; `CON.CURSOR.OFF/ON` preserves the visible cursor size; `CON.SCREEN` / `CON.VIRTUAL` failures set Error 5 and successful size operations clear it; `CON.INPUT` / `CON.LINE.INPUT` always use the console keyboard and release their temporary BSTRs; stdio redirection is reported by `CON.IN` / `CON.OUT`; and `DESKTOP GET SIZE` now calls the runtime `pb_desktop_get_size` so i686 programs no longer hit `0xC0000005` at process exit. `examples/batch377_test.bas` passes on x86_64 and i686; real mouse events and exact ConPTY pixel geometry remain environment boundaries, not claimed as fully aligned.
> batch 376 (v0.2.165) - the PB/CC console pseudo-object family is implemented end to end: `CON` / `CONSOLE` dotted statements and getters for print, clear, colour, cells, cursor, pages, scroll, screen/virtual/view/size/location, caption, focus, handles, input, keys, mouse and standard streams; `?` lowers to `CON.PRINT` under `#CONSOLE ON` and to `MSGBOX` otherwise; bare `SCREENATTR` and `CONSNAME$` are accepted. `setup.bat` / `setup.ps1` now ship the new JK-IDE and PBxB64 locators; `setup.bat` finds `D:\JK-IDE` and writes non-empty `Pbxb64Exe` / `Pbxb64Cwd`.
> batch 375 (v0.2.164) - explicit CDECL/STDCALL/SDECL/BDECL on FUNCTION and SUB survive parser and AST; i686 emits x86_stdcallcc for STDCALL/SDECL/BDECL; SLL and DLL default to stdcall when the descriptor is omitted; x64 keeps one convention. Batch 374 adds the PB/CC console screen family (LOCATE, CON.CELL, CURSORX/CURSORY, CLS, COLOR Count, TAB/SPC) and the fork-only PRINT AT.
> batch 373 (v0.2.163) - parser accepts `Name ()` zero-argument calls with a space before the empty group; codegen resolves bare zero-argument FUNCTION references, including forward references.
> batch 372 (v0.2.162) - THREAD OBJECT examples now return their FAILURES count as the process exit code; both targets still print FAILURES: 0 and exit 0.
> batch 371 (v0.2.161) - THREAD OBJECT member semantics match CHW: CLOSE, JOIN, LAUNCH, PRIORITY SET and STACKSIZE SET return no value, direct THREAD METHOD calls are rejected in statement and expression position, and `AS MyType POINTER` plus `BYVAL VARPTR(...)` now read fields through the pointer; batch371_test passes on x86_64 and i686.
> batch 370 (v0.2.160) - THREADED array DIM bounds are evaluated at run time, so `DIM tA(1 TO n)` publishes the real per-thread shape, and `UBOUND` is -1 before that thread dimensions the array; batch370_test passes on x86_64 and i686.
> batch 368 (v0.2.159) - the 12-member TXT pseudo-object and the 18-member IPowerThread model are implemented, zero-length PBR entries are accepted, and the 32-bit WNDPROC ABI is fixed; batch368_test and batch369_test pass on x86_64 and i686.
> batch 367 (v0.2.158) - legacy PBR/PBRES resources are decoded and embedded; batch367_test reads its RT_STRING payload on x86_64 and i686; TXT/THREAD OBJECT, printer/serial, and #314 remain open.
> batch 366 (v0.2.157) - THREADED arrays now use a per-thread runtime descriptor: threads may DIM the same array with different shapes, and indexing, LBOUND/UBOUND, ARRAYATTR, REDIM PRESERVE and bulk array operations read the calling thread's live bounds; batch366_test passes on x86_64 and i686; PBRES/PBR, TXT/THREAD OBJECT, printer/serial, and #314 remain open.
> batch 365 (v0.2.156) - PRINT # comma separators now advance to the next 14-column print zone; batch365_test matches the PBWin10 reference byte-for-byte on x86_64 and i686; PBRES/PBR, TXT/THREAD OBJECT, THREADED shapes, printer/serial, and #314 remain open.
> batch 364 (v0.2.155) - multi-line MACRO FUNCTION statement bodies now lower inline; batch364_test matches PBWin10 on both targets; PRINT # comma zones, PBRES/PBR, TXT/THREAD OBJECT, THREADED shapes, printer/serial, and #314 remain open.
> batch 363 (v0.2.154) - sequential CHR=WIDE is implemented as a UTF-16LE text layer (PRINT #/WRITE # formatting, wide CRLF, LINE INPUT #/INPUT # lexing, FILESCAN and EOF, 0x1A marker); fixed WSTRING storage is inline [n x i16] with capacity LEN and space padding, mixed STRING/WSTRING comparisons promote to UTF-16, and EOF(#n) is accepted; batch363_test passes on both targets with fails=0 and a 140-byte output matching PBWin10 SHA256 8D4150BA9C552A618DA13AB6D45A135DE767652BAFED929F3D13F5F8B05912CE; the multi-line MACRO FUNCTION form was closed in batch 364; PRINT # comma print zones remain open.
> batch 362 (v0.2.153) - REDIM PRESERVE shrink clears every dropped tail slot (PBWin10 101 202 0 0), EnumPrintersW is resolved dynamically and no longer crashes PB-linked executables, and the existing OEMTEXT/CB.NM*/D4 probes are recorded; multi-line MACRO FUNCTION, sequential CHR=WIDE, PBRES/PBR, TXT/THREAD OBJECT, THREADED per-thread shapes, and other recorded gaps remain open.
> batch 361 (v0.2.152) - one-line MACRO FUNCTION expands as an expression macro, multi-line MACROTEMP identifiers receive unique four-digit expansion suffixes, and EXIT MACRO jumps to a generated end label; multi-line MACRO FUNCTION lowering, sequential CHR=WIDE, PBRES/PBR, EnumPrintersW, TXT/THREAD OBJECT, and other recorded gaps remain open.
> batch 360 (v0.2.151) - SESSION-struct global STRING fields reserve four FIELD-descriptor pointer slots, CHR=WIDE is accepted as a CHW no-op for BINARY/RANDOM files while sequential WIDE remains an explicit compile error; REDIM PRESERVE repeated AS type confirmed against PBWin10 to preserve prefix values, no code change; sequential UTF-16 conversion and other known gaps remain open.
> batch 359 (v0.2.150) - OPEN ACCESS/LOCK/BASE implemented with runtime enforcement, OPEN failures set ERR 53/70/75, bare CLOSE and multiple-file CLOSE implemented, FIELD no longer overflows pointer-sized string slots (i686 C0000005 fixed), CHR=WIDE rejected explicitly; TCP LINE INPUT drained-line behaviour confirmed against CHW; CHR=WIDE, MACROTEMP/EXIT MACRO, PBRES/PBR, EnumPrintersW, TXT/THREAD OBJECT, REDIM PRESERVE edge semantics remain open.
> batch 358 (v0.2.149) - CSET ABS/USING implemented, $$CRLF/$$DQ2/$$SQ2/$$QCQ/$$WHITESPACE wide equates with code-unit LEN, BYVAL VARIANT expression arguments via a temporary container, STR$/PRINT # single-precision literal formatting aligned with PBWin10, TCP CLOSE drains queued bytes so a reply in flight is not lost to an RST (batch205 loopback is now 10/10), UNION/TYPE bit fields covered by a regression probe; OPEN clauses, MACROTEMP/EXIT MACRO, PBRES/PBR, EnumPrintersW, TXT/THREAD OBJECT remain open.
> batch 357 (v0.2.148) - i686 THREAD CREATE Error 7 gone (stdcall boot thunk), DIALOG NEW creates hidden and SHOW reveals it, thread-local CALLSTK (F4 heap corruption 9/100 -> 0/200), NOTIFY window-message probes on both targets, 32-bit Hello 155,648 B; TXT/THREAD OBJECT still open with explicit diagnostics.
> - **batch 356**: i686 `WNDCLASSEX`/`MSG`/`NMHDR`/`TCITEMA` use the 32-bit layout and `pb_wndproc` the 32-bit ABI; 32-bit GUI windows are created again and no longer crash.
> batch 355 (v0.2.146) - new FORK EXTENSION `VERSION$()`: a zero-argument string function that returns the release version the running compiler was built from, baked in from the repository VERSION file at build time (the same string the banner and `PB64Basic --version` report). Both `VERSION$()` and the bare `VERSION$` spelling compile; the value is copied into a real BSTR. Coverage now 948 rows with 31 fork extensions. Self-check: `examples/batch355_test.bas`.
> batch 354 (v0.2.145) - compiler banner prints `[PB64Basic] Version ...` first; `--version` added; version is baked in from the repository VERSION file at build time; release gate `versionfile` blocks a stale banner.
> batch 353 (v0.2.144) - TCP/UDP NOTIFY now register with WSAAsyncSelect (full CHW clause, Error 57 on failure); CHRBYTES returns 2 for wide strings; two keywords move to Implemented.
> batch 352 (v0.2.143) - on x86_64 a BYVAL DWORD/LONG parameter receiving a 64-bit STRPTR/VARPTR/HANDLE keeps the full i64 width (the i686 stack-slot truncation is retained for 32-bit targets only), and a BYREF optional pointer passed literal 0 reaches the callee as NULL instead of a pointer to a zeroed temp slot; covered by examples/batch352_test.bas (FAILURES: 0).
> batch 351 (v0.2.142) - the ASC assignment statement now rejects a WSTRING / UDT / numeric left-hand type with a named parser error instead of falling through an empty codegen arm and dropping the assignment silently; the STRING and STRING * N paths are unchanged, covered by examples/batch351_test.bas (FAILURES: 0) and the b351_asc_wstring negative probe.
> > batch 350 (v0.2.141) - TCP LINE INPUT now returns a partial line when the receive buffer drains and reports EOF TRUE (first byte still waits, timeout still Error 24; batch205 loopback re-ran clean); TCP/UDP NOTIFY compile with a warning that the event mask is stored but never delivered, and their coverage rows move to Not implemented; THREAD OBJECT/THREAD NEW and the TXT pseudo-object now name the missing model instead of a generic parse error, and i686 THREAD CREATE warns about the runtime error 7 at compile time.
> > batch 349 (v0.2.140) - compiler stack sizing and THREADED FLS init hardening: the front end now runs on an explicitly sized 32 MB stack thread, so the debug build no longer dies with 0xC00000FD at the parse stage and a 200-level nested expression compiles in both the debug and the release profile (self-check `examples/batch349_test.bas`, FAILURES 0); FLS initialisation is a CAS-guarded exactly-once block instead of a plain global read/write; the intermittent 0xC0000374 in the THREADED stress example is measured at 6-8% over 100 runs across runtime generations and recorded as a pre-existing low-frequency multi-thread issue, not fixed; a 32-bit hello built with the shipped obj is 155,648 bytes, so the reported 516,096-byte size does not reproduce. No new keyword; coverage stays at 947 rows / 915 implemented.
> > batch 348 (v0.2.139) - conversion-slot guards plus DIM/TLS boundaries: every numeric conversion helper now rejects a whole structure (`Error 420: ... not a structure`) and a whole array written with empty subscripts (`Error 420: ... not an array`) instead of reading the first field / silently taking element 1; `DIM` carries an `explicit_type` flag, so `DIM a(...) AS LONG` overrides an inherited THREADED Integer/STRING element type or a pending GLOBAL type while a bare `DIM` still inherits it (this also removes a C0000005 when a GLOBAL STRING array was re-DIMmed `AS LONG`); a THREADED array dimensioned with two different shapes is now compile error 482 instead of silently keeping the first shape; thread exit frees each THREADED block through an FLS callback (peak private memory 10.8 MB over 40 rounds x 10 threads x 400 KB, where the registration-disabled control build reaches 158.5 MB); `MEMORY FILL` and `EXTRACT$` read the BSTR prefix length so an embedded NUL keeps the payload. `CharToOemA`/`OemToCharA` and the COM marshalling slot keep strlen by design (NUL-terminated Win32 API / interned C-string constant without a BSTR prefix). 3 negative probes, self-check `examples/batch348_test.bas` FAILURES 0. No new keyword; coverage stays at 947 rows / 915 implemented.
> > batch 347 (v0.2.138) - C-family numeric conversions (CINT, CLNG, CDWD, CLNGINT, CUINT, CULNG, CQUAD, CQUD, CDWORD, CBYTE/CBYT, CWORD/CWRD, CDBL, CEXT, CSNG, CFLT, CCUR, CCUX) reject a string/pointer operand at compile time with Error 420 (numeric operand expected) instead of silently passing the BSTR pointer bit pattern into the integer/float conversion; the dispatcher forwards the keyword name to guard_numeric_operand. CINT/CLNG/CQUD/CDBL/CSNG align with the measured PBWin10 behaviour; the fork-only extensions follow the same rule. 13 negative probes added under _negative_probes/b347_*; positive witness examples/batch347_test.bas, FAILURES 0. No new keyword; coverage stays at 947 rows / 915 implemented.
> batch 346 (v0.2.137) - refactored 23 range loops in pbcompiler/src/codegen.rs to direct iterator form to clear the newer clippy needless_range_loop lint that the CI runner promotes to an error under -D warnings; loops that still compute a byte-stride offset keep the index via enumerate. Behavior-preserving internal change, emitted IR and executables unchanged. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check examples/batch344_test.bas; compile-all 399 ok / 0 failed, headless 257 ran / 0 failed.
> batch 345 (v0.2.136) - setup.ps1 runtime build reads the object name and target triple into plain scalar variables before invoking clang; previously the hashtable property was interpolated into --target= as the type name System.Collections.Hashtable.Triple and clang rejected it with unknown target triple. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check examples/batch344_test.bas, dual-run fork vs PBWin10 FAILURES 0.
> batch 344 (v0.2.135) - repeatable --include-dir switch plus PB-style /I alias (/I<dir> and /I <dir>, case-insensitive): a bare #INCLUDE header name searches the command-line directories first (in order, de-duplicated), then the built-in PBWin install candidates, then the source parent; separator-bearing relative paths still resolve against the source parent only. Preprocessor full Win32API include set drops from about 208s to about 2.6s via single-scan HashMap equate/macro lookup, IR line-for-line identical. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check examples/batch344_test.bas, dual-run fork vs PBWin10 FAILURES 0.
> batch 343 (v0.2.134) - numeric-to-string family compile-time type guard: STR$/CSTR$, HEX$, OCT$, BIN$, DEC$ reject a string/pointer operand at compile time with Error 420 (numeric operand expected) instead of silently rendering the BSTR pointer bit pattern as a garbage number; eight existing examples drop the spurious STR$ around string variables (numeric STR$ preserved), batch025 moves a REGISTER string to LOCAL. Six negative probes in _negative_probes; self-check examples/batch343_test.bas, dual-run fork vs PBWin10 FAILURES 0. No new keyword; coverage stays at 947 rows / 915 implemented.
> batch 342 (v0.2.133) - ON ERROR retry loop and COM failure conformance plus embedded-NUL string length: bare RESUME retry re-enters the clear-before block so the residual error code is cleared before the statement runs again; NEWCOM/GETCOM/ANYCOM failure sets NOTHING without raising Error 99; the retry checkpoint entry block is captured before the body for IR dominance; CHRTOUTF8$/UTF8TOCHR$, BUILD$, JOIN$, CLIP$/SHRINK$/REMOVE$/RETAIN$/REMAIN$ read the BSTR prefix length. CLIPBOARD TEXT/OEMTEXT keep strlen by Win32 NUL-terminated format semantics. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: examples/batch342_test.bas, batch343_test.bas.
> batch 341 (v0.2.132) - Ship the i686 runtime object in the release package and lock linker size options: the zip now carries pb_runtime_x86.obj for --target i686-pc-windows-msvc; both runtime objects are rebuilt -O2 with per-function COMDAT sections; the linker passes /OPT:REF, /OPT:ICF and /DEBUG:NONE for both targets; the zip smoke links hello.bas for x86_64 and i686. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: examples/batch340_test.bas.
> batch 340 (v0.2.131) - NUL-safe string length: WRAP$/UNWRAP$/MCASE$/VARIANT$/VARIANT$$ read the BSTR 4-byte length prefix (pb_str_len) instead of C strlen; VARIANT$$ uses explicit-length MultiByteToWideChar twice (need -> malloc -> got). An embedded NUL no longer truncates the payload. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: examples/batch340_test.bas.
> batch 339 (v0.2.130) - #284 Error 51 (Internal error) and Error 99 (Object error) conformance: Added NULL check for pb_com_new() calls in codegen. When NEWCOM/GETCOM/ANYCOM fails (returns NULL), runtime now triggers Error 99 (Object error). Verified existing Error 51 trigger point in RENAME operation. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: examples/batch339_test.bas.

**Changes:**
- Added NULL check for `pb_com_new()` in codegen.rs (Expr::ComNew branch). When COM object creation fails (returns NULL), runtime now raises Error 99 (Object error).
- Verified existing Error 51 trigger point in RENAME operation (pb_runtime.c:6578).

**Verification:**
- cargo fmt --all: clean
- cargo clippy --release -D warnings: clean
- Test program: NEWCOM with invalid ProgID correctly triggers Error 99
> batch 337 (v0.2.128) - CHR$ range inverted-range overflow fix: `CHR$(a TO b)` with `a > b` previously computed count = b - a + 1 (negative), malloc'd a huge buffer, and wrote bytes at negative offsets.  Now clamps count to >= 0 so an inverted range yields an empty string.  No new keyword; coverage stays at 947 rows / 915 implemented.  Self-check: `examples/batch337_test.bas`.
> batch 336 (v0.2.127) - string negative-count overflow fix: `STRING$`, `SPACE$`, and `STRING$$` previously allocated n+1 (or n*2) bytes and wrote the NUL terminator at buf[n], which for n < 0 writes one or two bytes *before* the malloc'd buffer.  Now clamps n to >= 0 with icmp+select so the loop never runs and the terminator lands at buf[0], matching CHW "negative count produces an empty string".  Also extracted `fb.raise_error(code)` to deduplicate the 9 runtime-error trap sites.  No new keyword; coverage stays at 947 rows / 915 implemented.  Self-check: `examples/batch336_test.bas`.
> batch 335 (v0.2.126) - runtime Error 6 division edge-case trap: integer division (`\`) and modulo (MOD) now also check for the INT_MIN / -1 edge case on top of the existing division-by-zero trap, calling pb_raise_error(6) when the mathematical result cannot be represented in i32/i64. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: `examples/batch335_test.bas`.
> batch 334 (v0.2.125) - runtime Error 6 add/sub overflow trap and Error 5 math-domain trap: signed i32/i64 addition and subtraction now use `@llvm.sadd.with.overflow.*` / `@llvm.ssub.with.overflow.*` and branch to pb_raise_error(6) on overflow, and SQR of a negative number / LOG of zero or negative call pb_raise_error(5) ("Error 5: Illegal function call"). No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: `examples/batch334_test.bas`.
> batch 333 (v0.2.124) - runtime Error 6 overflow trap and Error 9 subscript trap: signed i32/i64 multiplication now uses `@llvm.smul.with.overflow.*` and branches on the overflow flag to call the noreturn helper pb_raise_error(6) ("Error 6: Overflow"), and every array access inserts a per-dimension bounds check that calls pb_raise_error(9) ("Error 9: Subscript/Pointer out of range") when the index falls outside the declared [lower, upper] range. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: `examples/batch333_test.bas`.
> batch 332 (v0.2.123) - runtime Error 11 division-by-zero trap and Error 482 mapping refinement: integer division (PB `\`) and modulo (MOD) now emit a compiler-inserted zero-divisor check that calls a new noreturn runtime helper pb_raise_error(11), printing "Error 11: Division by zero" and exiting instead of letting LLVM sdiv/srem raise an unhandled hardware exception.  The parser message "END (mismatched block)" is no longer misclassified as Error 482 (data type mismatch); it now falls through to the generic syntax code 477. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: `examples/batch332_test.bas`.
> batch 331 (v0.2.122) - i686 BYVAL truncation fix and precise parse error codes: i64 builtin results inlined into narrow integer BYVAL parameters on the 32-bit target are now explicitly truncated at the call boundary (previously the full 8 bytes shifted every subsequent argument on the i686 stack), and parser expect() emits PBWin-style messages mapped to the exact CHW 411-459 expected-code range instead of the generic 477 fallback, with the first error message embedded in the summary so the process exit code carries the precise code. No new keyword; coverage stays at 947 rows / 915 implemented.
> batch 330 (v0.2.121) - CLI command-line handling and PEEK/POKE data type conformance: bare positional runtime objects are now linked and a normal build links an executable by default (unrecognized/conflicting arguments exit with code 2, new --obj-only flag), numeric PEEK correctly maps INTEGER to signed 16-bit and DWORD to unsigned 32-bit (new pb_peek16s/pb_peek32u) and recognizes EXT/CUR/CUX, PEEK$ with no count is a clear error, and POKE multi-value stride and EXT/CUR/CUX writes are fixed. No new keyword; coverage stays at 947 rows / 915 implemented. Self-check: `examples/batch330_test.bas`.
> batch 329 (v0.2.120) - hash (#) metastatement family CHW conformance: built-in compiler equates defined with real identity, #IF compile-time arithmetic with banker's rounding (Error 427 on float literals), #COMPILE EXE/DLL explicit output names (Error 496), and #RESOURCE BITMAP/RCDATA/WAVE/TYPELIB/STRING/RES support (legacy PBR reports a clear error).
> batch 328 (v0.2.119) - The FORK EXTENSION keyword `EXTERN` is renamed `OBJEXTERN` and gains an embedded object syntax: `OBJEXTERN ["file.obj"] [32|64] name [ALIAS "sym"] AS type`. Naming a file auto-links and de-duplicates it without a separate `#LINK`; a bare `32`/`64` marker is validated against the COFF machine header and auto-skips non-matching targets, while an unmarked object is verified against the current target. The old `EXTERN` keyword is removed with no alias. Also fixes a pointer-to-integer conversion that hard-coded `i32` and truncated 64-bit addresses, and the 32/64-bit object machine-type conflict through target-aware preprocessor macros. Coverage stays at 947 rows with 30 fork extensions. Self-check: `examples/batch327_test.bas`.
> batch 327 (v0.2.118) - New FORK EXTENSION keyword EXTERN declares external COFF data symbols: a pointer type returns the embedded data address and a scalar type loads the external value (label_size). IR names carry no underscore (ALIAS is used verbatim; Win32 clang adds the underscore), the 32-bit link passes /SAFESEH:NO and PEEK$ accepts a pointer-typed address. bin2coff plus #LINK plus EXTERN plus PEEK$ embeds and reads binary data. Coverage now 947 rows with 30 fork extensions. Self-check: `examples/batch327_test.bas`.
> batch 326 (v0.2.117) - U/V/W keyword family CHW conformance: UBOUND/LBOUND boundary values, binary-safe UCASE/LCASE, LOCK/UNLOCK TO ranges, USING, UNION and UDP fixes; VERIFY, the VAL function and VAL statement and 64-bit VARPTR; WINMAIN wide-pointer dereference and LEN, WORD, WRITE#, WINDOW GET/SET, WHILE/WEND and WRAP/UNWRAP. The l3 test reserved-word variable was renamed and the 32-bit runtime objects rebuilt. No keyword coverage change (946 rows, 915 implemented). Self-check: `examples/batch326_test.bas`.
> batch 325 (v0.2.116) - THREADED arrays are now supported: declared with empty parentheses and dimensioned with DIM/REDIM (including PRESERVE), each thread gets its own zero-initialized buffer with cross-procedure visibility and an independent main-thread copy. THREADSAFE procedures take an automatic SRW-lock semaphore through the unified return layer; THREAD CREATE parses StackSize/SUSPEND and CLOSE/SUSPEND/RESUME require a TO clause (the no-TO form was restored after a parser regression). TCP LINE INPUT uses a dynamically growing buffer instead of the fixed 4096-byte limit, and TCP OPEN resolves string ports via getservbyname. The batch205 loopback test was made headless with readiness flags. No keyword coverage change (946 rows, 915 implemented). Self-check: `examples/batch325_test.bas`.
> batch 324 (v0.2.115) - TCP CHW conformance fixes: the default TCP timeout is 60000 ms instead of an indefinite block, a timed-out operation returns Error 24 (Device timeout) via WSAGetLastError, and TCP SEND is NUL-safe because it uses the string length rather than strlen. TCP RECV returns a string sized to the actual bytes. No keyword coverage change (946 rows, 915 implemented). Self-check: `examples/batch324_test.bas`.
> batch 323 (v0.2.114) - JK-IDE addon release: Copy File now opens the source folder automatically. After the file is copied to the clipboard as a wide CF_HDROP descriptor, the folder containing the active file is opened so the file can be pasted immediately without browsing manually. The temporary diagnostic logging was removed for a clean final build, while the permanent MDI and tab subclassing and all seven context-menu actions are retained. The same seven actions are available from both the tab context menu (right-click a document tab) and the editor context menu (right-click in the editor area). No keyword coverage change (946 rows, 915 implemented). Smoke example: `examples/batch323_test.bas`.
> batch 322 (v0.2.113) - JK-IDE addon release: editor tab context menu. Right-clicking an editor tab now opens a menu mirroring the legacy PB_IDE tab menu, with seven actions (Copy Path, Copy File Name, Copy, Open with, Open in Explorer, Rename, Close Tab) and two separators. Copy Path and Copy File Name place the full path or only the file name on the clipboard; Copy places a wide CF_HDROP file descriptor that can be pasted into Explorer; Open with runs the system "Open with" dialog; Open in Explorer opens the file's folder; Rename renames the file on disk and updates the tab title; Close Tab closes the active document. The menu is built through the addon usercontextmenu hook without modifying the signed JK-IDE executable. No keyword coverage change (946 rows, 915 implemented). Smoke example: `examples/batch322_test.bas`.
> batch 338 (v0.2.129) - Error 7 (Out of memory) runtime check: added `malloc_or_raise` helper in codegen.rs that checks for NULL after every `malloc()` call and raises runtime Error 7 (`pb_raise_error(7)`) if allocation fails. Covers all 9 malloc call sites: CHR$ range, CHR$ multi, CHR$$ multi, STR$, HEX$, num_to_string, STRING$, SPACE$, STRING$$. This completes the runtime error coverage for CHW error code 7. #284 progress: runtime errors now landed: 5 (Illegal function call), 6 (Overflow), 7 (Out of memory), 9 (Subscript/Pointer out of range), 11 (Division by zero), 24 (Device timeout). Remaining: 51 (Internal error), 99 (Object error).
> batch 321 (v0.2.112) - Parser fix for a parenthesized expression as the first SUB argument. A statement such as `Check (1 = 1), "label", nfail` (a space before the LParen) was misread as a parenthesized call `Check(1=1)`, so only one argument was parsed and the end-of-line recovery silently discarded the rest, leaving the callee with garbage pointers and an access violation (0xC0000005). A new column-based adjacency check (`lparen_is_adjacent`) routes only an adjacent LParen (`SubName(args)`) to the parenthesized-call path; a space-separated LParen now goes through the no-paren call path that parses every argument. The minimal probes and the new self-check `examples/batch321_test.bas` run with exit 0; the full regression is green and adjacent calls/array indexes are unchanged.
> batch 320 (v0.2.111) - DECLARE hardening follow-up: an unrecognized identifier in the DECLARE calling-convention position now produces a clear parse error naming the bad token, instead of being silently swallowed so the DECLARE degenerated to a parameterless default stdcall and later failed at link with a misleading `_NAME@0`. This covers a misspelled convention such as `cdelc` (the correct spelling is `CDECL`). Non-identifier tokens (ALIAS, LIB, parameter list, end of line) still flow through as before. The valid conventions remain CDECL, SDECL (STDCALL) and BDECL; the correct CDECL external-object path and the internal FASTPROC block are unaffected. Smoke example: `examples/batch320_test.bas`.
> batch 319 (v0.2.110) - DECLARE calling-convention hardening (forum report): the DECLARE statement now rejects FASTPROC with a clear parse error instead of silently swallowing the token and later failing at link with a misleading `undefined symbol`. Per the CHW, FASTPROC is a procedure block (FASTPROC...END FASTPROC), not an external calling convention; the valid DECLARE conventions are CDECL, SDECL (STDCALL) and BDECL. A live i686 CDECL external-object probe links and runs correctly (caller cleans the stack, symbol `_sum`), and the legitimate internal FASTPROC block is unaffected. Smoke example: `examples/batch319_test.bas`.
> batch 318 (v0.2.109) - R/S-family CHW audit (77 units): 35 real defects fixed with zero carried over. RESET now zero-initializes; REGEXPR/REGREPL fix group capture; REPLACE ANY and REMAIN honor a negative start; RANDOMIZE uses a per-thread PB-style PRNG with TIMER seconds since midnight; READ$ uses per-procedure DATA scope; REGISTER plus Error 491; REDIM AT overlay and PRESERVE; RESOURCE$ distinguishes numeric/string ids; ROTATE/SHIFT are width-aware; ROUND uses llvm.roundeven (ties-to-even); SHELL is synchronous CreateProcess; SWITCH uses a real CFG for short-circuit; SPLIT WORD; STR$ 1-18 digits; SWAP Error 482. The mandatory end-of-family double-run is byte-identical to PowerBASIC 10 and all gates G1-G5 pass.
> batch 317 (v0.2.108) - N/O-family CHW audit (22 units): NAME now maps to Win32 MoveFileEx/GetFileAttributes (missing source=53, destination exists=58, access denied=51); NOT and AND/OR/XOR/Eqv/Imp on floats round half-to-even before the bitwise op (matching measured PBWin, not a type error); NEWCOM ProgID accepts a string expression; OPEN accepts an omitted FOR (default RANDOM) and tolerates ACCESS/LOCK/BASE/CHR clauses; OEMTOCHR$ supports the GRAPHIC/WIDE form with control-code pass-through; OBJRESULT$ added as the descriptive hResult string (FormatMessage system text, bare form equals OBJRESULT$(OBJRESULT)); OBJECT LET/SET/RAISEEVENT no longer hard-error; OBJPTR narrows to DWORD. ON CALL reclassified as a fork extension (PBWin rejects it with Error 477). The consolidated double-run is byte-identical to PowerBASIC 10.
> batch 316 (v0.2.107) - M-family CHW audit (51 keywords): fixed fixed-length MID$ statement, MEMORY FILL byte count, MID$ function range/boundary rules, variadic MIN/MAX, MENU argument/state handling and MOUSEPTR; plus explicit DECLARE calling conventions and the i686 Varptr width fix.
> batch 314 (v0.2.106) - Fixed the packaged runtime object missing function-sections. The shipped pbcompiler/runtime/pb_runtime_x64.obj was a stale build without -ffunction-sections, merging its code into one 220 KB non-COMDAT .text so /OPT:REF could not drop unused runtime routines (a minimal EXE was 509,952 B instead of 163,840 B). It is rebuilt with the canonical setup.ps1 flags (-ffunction-sections -fdata-sections, no -O2): 988 .text, 3,329 total, 3,324 COMDAT, 639,999 B. build-release-v2.ps1 now rebuilds the runtime with those flags before packaging, verify_release_zip.py requires at least 1,000 COMDAT sections in the packaged object, and the CI workflow builds both runtime objects with the same flags. No keyword coverage change (945 rows, 0 unimplemented).
> batch 313 (v0.2.105) - Three 32-bit codegen fixes. Object compilation now uses -ffunction-sections -fdata-sections so the linker keeps a single main/PBMAIN body instead of two; no-LIB external DECLARE on i686 now emits the default stdcall convention and the decorated symbol (for example _sum@8), with a new llvm_ident helper quoting special-character aliases into valid IR; and DECLARE ... LIB now treats every non-stubbed user DLL as stdcall on i686, fixing the exit crash when calling a PowerBASIC stdcall DLL (the matching import library uses llvm-dlltool -k). The dual-side probes are byte-identical to PowerBASIC 10. No keyword coverage change (945 rows, 0 unimplemented).
> batch 312 (v0.2.104) - L-family completion and floating-point literal precision. The lexer now applies the PowerBASIC literal rules: up to six written digits round to Single and widen to Double, 7-16 digits use Double, and the !/#/## suffixes force the precision; this makes the LPRINT double probe byte-identical (365 bytes). The LPRINT, LET, LISTBOX and LISTVIEW families were completed against the CHW (real LPRINT$ device function, OPEN_EXISTING/Error 68, numeric spacing, FORMFEED, compound assignment, EMPTY, variant-preserving assignment, and the full control action sets). All 83 L keywords were dual-run verified; full regression is green (compile-all, headless, 32-bit link, fmt, clippy, 35 coverage checks). No keyword coverage change (945 rows, 0 unimplemented).
> batch 311 (v0.2.103) - L-family numeric fidelity and JK-IDE help. LOG, LOG2 and LOG10 now render exactly like PowerBASIC 10: the runtime number renderer was reworked as a portable x87-style formatter (correct 15-digit decimal rounding and half-even last digit), so the LOG/LOG2/LOG10 dual-run is byte-identical, including LOG(10)=2.30258509299404. LOWRD gained a clean dual-run probe (the earlier bare-PRINT probe failed on the PBWin side with Error 477; the new ConPrint probe is identical). The JK-IDE add-on now integrates PowerBASIC Help and can compile with either PB64Basic or PBXB64.exe. No keyword coverage change (945 rows, 0 unimplemented).
> batch 310 (v0.2.102) - Console subsystem and runtime dead-code fixes. `#CONSOLE ON` now links /SUBSYSTEM:CONSOLE so PRINT reaches the console (a new --console CLI flag forces it and overrides #CONSOLE OFF); the default and #CONSOLE OFF keep the GUI subsystem. The runtime is built with -ffunction-sections -fdata-sections, so lld-link /OPT:REF discards unreferenced functions; a minimal EXE shrinks from 502,272 B to 163,840 B (about 67%). No keyword coverage change (945 rows, 0 unimplemented).
> batch 310 (v0.2.101) - Fixed a 32-bit (i686) codegen pointer-width bug. STRPTR and VARPTR were hard-coded to materialise the pointer via ptrtoint i64; on 32-bit, a BYVAL STRPTR/VARPTR in a stdcall frame pushed 8 bytes instead of 4, shifting every later argument and the callee stack cleanup and causing a deterministic access violation (C0000005). ptrtoint now uses the native pointer width (i32 on 32-bit, i64 on 64-bit). No keyword coverage change (945 rows, 940 implemented).
> batch 309 (v0.2.100) - JK-IDE addon release: inline error annotation (a one-line red band printed directly under the error line, no hover/timer/dwell), save-before-compile, error-line jump, unified red standard output across all six addon entries, and the RUN-path fatal-error fix. No keyword coverage change (945 rows, 938 implemented).
> batch 308 (v0.2.099) - F/G/H/I family CHW audit; fixed GOSUB return-point loop, HIWRD/HIBYT/LOWRD/LOBYT masks, bare ISFALSE, INPUT# space delimiting; dual-run probes byte-identical, compile-all 358/358.
> batch 307 (v0.2.098) - legacy backlog cleared to zero: 10 headless run FAIL fixed, TYPE multi-dim read side aligned, DECLARE-#IF closed, CLIPBOARD/COMM/#BLOAT/OBJECT dispositioned (environment limits documented), FASTPROC and batch029 confirmed closed.
> batch 301 (v0.2.097) - E-project audit and fixes: `%EnumName.Member` constant references now lex correctly; ENUM BITS auto-values follow 0,1,2,4,8; the two-argument EXTRACT$(MainStr, MatchStr) form is disambiguated from the start-index form. All verified dual-compile vs PBWin 10, output identical.
> batch 300 (v0.2.096) - A/B/C re-audit closes real gaps: BIT CALC reset no-op, ISNULL/ISNOTNULL/ISNOTHING, FASTPROC (END FASTPROC = expr), six # meta-directives accepted; CSV +13 rows (945, 938 implemented); verify 35/35; compile-all 340/340.
> Re-audit of the historical A/B/C batches (ARRAY ASSIGN, BIT family, CHOOSE and
the other keyword pages shipped before the D batch) is complete. Using the
corrected enumeration (underscore normalization) over all 1275 CHW pages, every
page was re-checked against the CSV and the codegen. Real gaps found and fixed
in this batch: BIT CALC reset (was a no-op), ISNULL/ISNOTNULL/ISNOTHING
(newly implemented; ISOBJECT null-type bug fixed in the same sweep), FASTPROC
(full parse + END FASTPROC = expr return), and the six # meta-directives
#ALIGN/#BLOAT/#COM/#EXPORT/#PAGE/#UNIQUE VAR (now accepted without error).
ISINTERFACE and ISMISSING are recorded as Not implemented (they need
optional-parameter and interface-query machinery the fork does not have yet).
Every fix is probe-verified on both PBWin 10 and this fork (BIT CALC 8/24/8,
ISNULL -1, FASTPROC 7); note that PBWin command-line builds reject bare
PRINT/WAITKEY$ (errors 477/415) so the PBWin probes use the Win32 console
pattern (AllocConsole/WriteFile) exactly like the batch 234 examples.
> Audit method for batch 299-302: enumerate the CHW keyword pages (534 keyword .htm files under pbwin_chm/html) and diff the base names against the coverage CSV. The earlier hhk-index audit missed the pseudo-variable pages (ME_pseudo-variable.htm, MYBASE_pseudo-variable.htm), the numbered-suffix page (VARIANT_function1.htm) and the LET variants, so this batch adds the pseudo-variable / numbered / LET families to the enumeration regex. 13 real gaps were found and closed: ARRAYATTR (already implemented in codegen, CSV row added), GUID$/GUIDTXT$, ME/MYBASE, VARIANT$/VARIANT$$, #INCLUDE (already implemented), and the #MESSAGES/#OPTIMIZE/#STACK/#TOOLS/#UTILITY/#DEBUG meta-statements.
> Batch 293-298 (v0.2.094): B-class D-audit completion - FOR EACH/NEXT, CB.* family, OBJACTIVE/OBJEQUAL, VARIANT#/VARIANTVT, PROGID$, PBLIBMAIN/WINMAIN, PROPERTY GET/SET/END PROPERTY; boolean TRUE now prints -1 like PBWin.
> Audit note (batch 291): D-batch A-class rows added and verified - DO/LOOP, WHILE/WEND, DATE$, TIME$, LBOUND, UBOUND, INPUTBOX$, OBJRESULT, OBJPTR, ISOBJECT, PBMAIN (CHW signatures + codegen hits + dual-run probes; the datetime/inputbox probe is compile-verified only, run-forbidden as it mutates the system clock and opens an input dialog). VERSION$ classified as a false hit (LIB "VERSION", not a function) and removed from the audit list.
> > batch 288 (v0.2.092) - JK-IDE addon: compiler paths are read from JKIDE.ini at runtime (no hardcoded paths, setup.bat writes local paths on any machine); new "JKIDE.INI" item in the Compilers menu opens the config inside the JK-IDE editor via the WM_COPYDATA %IDE_Open protocol.
> > batch 287 (v0.2.091) - JK-IDE Compilers menu error UX: PBWin10 now runs JK-IDE's own compile command (editor highlight + red gutter dot + caret jump, same as F9), PB64Basic/PBXB64 stream the log to the Output Window (error lines auto-red) and fake the jump via the editor's Scintilla control (SCI_GOTOLINE + red roundrect marker); setup.bat overwrites the addon files on every Y run, so re-running it updates an existing JK-IDE install to the latest addon.
> batch 286 (v0.2.090) - JK-IDE Compilers menu integration shipped in the release (userdll addon + JKIDE.ini paths + optional zip-root setup.bat install step).
> > batch 285 (v0.2.089) - inline-asm hardening (clobber scan, hex/oct/bin immediates, WORD unsigned reads) + three asm examples with dual-side behavioral verification (cpuid byte-identical, math 10/10 both sides, simd 4/0 both sides - PBWin10 upgraded from stub to real MMX/x87/SSE).
> > batch 284 (v0.2.088) - NEWCOM/GETCOM/ANYCOM with CLSID + LIB registry-free COM creation; PRINT# byte-exact separator/number semantics matched to PBWin.
> > batch 283 (v0.2.087) - MK*$ pack family: 11/11 upgraded to Implemented after PBWin dual-run probes (MKCUR$/MKCUX$ fixed-point pack + CVCUR$/CVCUX$ read-back fixed, PRINT negative leading space fixed, MKE$ 10-byte 80-bit extended + CVE$ read-back + ASC BSTR-length NUL fix).
> > batch 282 (v0.2.087) - Established pool audit: 113 keywords promoted Established -> Implemented (codegen/parser/runtime + dual-run evidence); 13 kept Established - INTERFACE x2 (CLASS interface object model, next feature) and MK*$ x11 (not implemented).
> > batch 280 (v0.2.086) - SLL toolchain (#COMPILE SLL official forms + #LINK host + implicit extern BYREF), nested TYPE/UNION structures with LEN(UDT) crash fix, $/$$ string equates, reserved-word TYPE members, NEWCOM method calls (OBJECT CALL/GET + VARIANT marshalling, Unicode string args), OBJECT compound member chains via per-level IDispatch, WSTRING true UTF-16 type end-to-end (BSTR layout, COM type code 12). OBJECT upgraded to Implemented.
> batch 276 (v0.2.085) - DLL toolchain batch: in-source #COMPILE DLL/SLL detection, LIBMAIN/DLLMAIN entry points, DECLARE ... LIB import-library linking with named-missing-file error, official DLL samples (batch276_MyDLL.bas / batch276_testDLL.bas) + build_mydll.bat, top-level UNION/ENUM, DEFtype family, READ$ / DATA case preservation, DEC$ banker rounding, CHR$ range form, BSTR NUL-safe string functions, CLASS NEWCOM instantiation, ERR 54 file/COMM distinction, PRINT# CRLF output.
> batch 266 (v0.2.084) - CB.NM* behavioural verification: 13 common %WM_* equates (%WM_NOTIFY, %WM_INITDIALOG, %WM_ERASEBKGND, %WM_NCCALCSIZE, %WM_SYSCOMMAND, %WM_PARENTNOTIFY, %WM_GETMINMAXINFO, %WM_HELP, %WM_MOVE, %WM_SETFOCUS, %WM_KILLFOCUS, %WM_SETREDRAW, %WM_USER) were missing from the built-in equate table and silently resolved to 0; added per WinUser.inc. New self-triggering GUI example batch266_cbnm_click.bas verified CB.NMCODE/NMID/NMHWND/NMHDR/NMHDR$ against PBWin10 under real WM_NOTIFY (LVN_ITEMCHANGED). Zero regression (MATCH 153 / DIFF 0).
> > batch 265 (v0.2.083) - C-batch completion: CLASS interface object model (INTERFACE official shape) + ERR 54 / ON ERROR triple fix / ERR variable split + COMM RECV ERR 5 + batch213 CLASS fix (ONLY-FORK 3->2) + COMM function CSV row added.
> > statement-level alignment complete: CB.NM* five-piece set + CALLBACK FUNCTION/SUB top-level declarations, COMM error-code table fully aligned against PBWin measurements, CLIPBOARD GET OEMTEXT/UNICODE fallback, METHOD = expr.
> batch 260 (v0.2.080) - #LINK metastatement links external MS COFF object modules (.obj/.lib) into EXE/DLL hosts (extension over .SLL/.PBLIB; PBWin 10 rejects .obj with Error 630); DECLARE without LIB now generates a real external symbol (ALIAS keeps case, else upper-case ProcName per CHW) - undefined external calls fail at link instead of silently returning 0; #LINK relative paths resolve against cwd then the source file's folder. New examples batch260_make_obj.txt (how to build an object module with clang), sum.c/sum.obj/build_sum_obj.bat, batch260_link_test.bas (prints 50). Dual-run baseline headless 134 / MATCH 131 / DIFF 0 / EMPTY 1 / ONLY-FORK 2 (batch029 Inline ASM extension + batch260 #LINK .obj).
> batch 254 (v0.2.079) - MSGBOX full syntax (statement/function/? shorthand, default title "PB64Basic"); CONTROL by-id verbs per CHW; CONTROL ADD SCROLLBAR/TAB txt$ slot; TAB()/TAB$() function forms; batch174 DIALOG GET CLIENT height after MENU ATTACH; batch205 TCP OPEN SERVER ADDR bind + CRLF line endings. Dual-run baseline MATCH 115 / DIFF 7 (env/resource) / EMPTY 1 / ONLY-FORK 1 (batch029 Inline ASM extension).
> batch 249 (v0.2.078) - all 12 CONTROL ADD controls aligned to the CHW official 11-argument syntax (style&/exstyle&/CALL callback passthrough; CONTROL ADD has no TO clause - CONTROL HANDLE fetches the handle; CALLBACK FUNCTION ... AS LONG with FUNCTION=0 bodies); TEXTBOX DLU height -1 fixed (batch177 DIFF->MATCH); the `WS_BORDER` part of that fix was disproved in v0.2.193, because PBWin10's real default style is 0x50010080 and the frame comes from WS_EX_CLIENTEDGE; LABEL 11-arg layout clippy fix; dual-run baseline MATCH 115 / DIFF 2 (batch174 env, batch205 tcp) / EMPTY 0 / ONLY-FORK 1.
> batch 238 (v0.2.077) - DIALOG SHOW MODAL hDlg TO Result official syntax (HelloDDT x64); DIALOG END optional result; 421/519 error-code alignment with PBWin10 (#DIM ALL/OPTION EXPLICIT); numeric IP network-order unified &H0100007F (UDP SEND/TCP OPEN raw, UDP RECV network order); repository detached+renamed hanlokesu/PB64Basic, compiler binary PB64Basic.exe, full rebrand of examples/docs/demo/IDE; Apache-2.0 4(b) notices; dual-run baseline MATCH 116 / DIFF 1 / EMPTY 0 / ONLY-FORK 1.
> batch 237 (v0.2.076) - 27 dual-run DIFFs closed to MATCH (XPRINT env 7 / handle-value 10 / GUI controls 7 / misc 4; only batch205 stays a documented environment DIFF); XPRINT GET->STRING 0xC0000005 crash fixed in pb_runtime.c (char** BSTR write); batch190/191 CONTROL ADD / LISTVIEW-TREEVIEW-SCROLLBAR MATCH; batch236 TCP ACCEPT fix included; full baseline MATCH 114 / DIFF 1 / EMPTY 1 / ONLY-FORK 2.
> batch 235 (v0.2.075) - batch224 WriteFile/ReadFile BYVAL fix; pb_runtime.c measured fixes (ERROR$ table, OPEN binary modes, LOC per mode, CLIPBOARD TRUE/FALSE, ARRAY DELETE collapse); codegen REDIM-zero / GLOBALMEM LOCK width / HEX$ sign-extend / PARSE$ comma default; full dual-run baseline MATCH 72 / DIFF 40.
> batch 234 (v0.2.074) - REMOVE$/RETAIN$/REMAIN$ ANY sentinel fix, CHOOSE out-of-range type default (0/0.0/""), TREEVIEW INSERT ITEM x64 (PB_TVI_LAST=-2, i64->i32 store width); dual-run MATCH 62 / DIFF 49.
> batch 232 (v0.2.073) - 2026-10-09: dual-compile verification (239/239 PBWin10 + fork) and 3 compiler bug fixes (STR$/PRINT number formatting, ERROR$ text parity, FixedString NUL safety)
> > batch 230 (v0.2.072) - examples PBWin10 dual-compile parity complete: 239/239 compile under both PBWin10 and fork (163 -> 0). PBWin10 syntax rulings: #OPTION EXPLICIT unsupported (use #DIM ALL); #DEBUG/#BREAK/#UNIQUE/#BLOAT/#COM/#EXPORT/#MESSAGES meta commented; GRAPHIC ATTACH 2-arg; BITMAP NEW TO target LONG; STR$ balanced parens (ISFILE/LEN); LOCAL waitk decls; END IF closures; & STR$(q) QUAD concat. fork compile-all 239/0, headless 117/0.
> > batch 226 (v0.2.071) - fix string `&` numeric concat type mismatch: `"x" & LEN(...)` / `& n` / `& q&` now convert the numeric operand to text instead of passing an i32 Val as a pointer to `pb_str_concat` (previously corrupted or dropped the whole output; behind the hello.bas 0xC0000005 family and the lost ISFILE/CURDIR$ values). Same conversion applied to numeric operands in string comparisons. New example batch226_test.bas, dual-compiler (fork + PBWin10). compile-all 239/0, headless 115/0.
> > batch 225 (v0.2.070) - PBWin10 example compatibility: STR$ string Error 420 cleared (41 files), nested STR$(STR$(x)) balanced-bracket fix (12 files), INPUT FLUSH removed, %MY_PBVER compile-time discriminator added to all 237 examples
> batch 224 (v0.2.069) - dual-compatible example conversion (PRINT/WAITKEY$/#CONSOLE -> ConPrint/ConWaitKey Win32 wrappers, one side implements both-compilable) + x64 i32->ptr inttoptr fix (WriteFile/ReadFile slot-5 high-bits garbage crash); 236 examples CRLF/BOM/meta normalization; TRACE/GRAPHIC/XPRINT PRINT collateral fixes (10); single-line IF-ELSE expander colon-split-inside-quotes fix (batch029); IMAGELIST/GLOBALMEM 64-bit handle QUAD fixes (batch173/199c crashes, batch201 FAILURES cleared); fork compile-all 237/0, headless 112/0
> batch 222 (v0.2.068) - OOP event bus: EVENT SOURCE / EVENTS FROM / EVENTS END / RAISEEVENT real implementations; INSTANCE marked Implemented; dotted method calls now resolve SUB-style (void) methods too. Counts: 713 implemented / 148 established / 861 available / 0 not implemented.
> batch 221 (v0.2.067) - WAITKEY$ on 60 console examples; ARRAY SELECT/ARRAY_SELECT_OP argument-shift crash fixed; 23 GUI examples revert WAITKEY$; batch021 process-exit hang fixed. Counts unchanged: 709 implemented / 148 established / 857 available / 4 not implemented.
> batch 220 (v0.2.066) - make the last 125 short-argument codegen arms loud (sweep 143 -> 0): every malformed short spelling now stops the build with a line number and the official syntax; harden GET#/PUT# record arms (non-lvalue and dynamic-string targets report, pointing to GET$ / PUT$); fix the PUT$ runtime write bug (pb_put_string's early return was unconditional, so PUT$ never wrote); add batch220_test.bas witness (MEMORY FILL / NAME / PUT$ / GET$ / SEEK / DIR / DESKTOP GET family, FAILURES: 0).
> batch 219 (v0.2.065): 50 argument-count guards are loud. A short `LISTVIEW` / `TREEVIEW` / `COMBOBOX` / `SCROLLBAR` / `PROGRESSBAR` / `DIALOG` / `FILECOPY` / `SETATTR` / `SEEK` statement now fails the build with the official syntax and a line number instead of compiling into a no-op (`FILECOPY requires its arguments: FILECOPY sourcefile , destfile`). Only arms whose guard equals the official minimum were touched (50 = silent AND official==guard); the 140 whose guard is looser are left for a batch that implements the short form. The first attempt patched `GRAPHIC ATTACH` too and broke 13 examples - the example corpus caught it, and the set now excludes the three arms that already report. `sweep_arm_arg_guards.py` learned the `if call.args.len() < N { return Err(...) }` shape, so the silent count moved 198 -> 143. Witnesses: `_b219_probes/*.bas` exit 1, `batch170`/`batch183`/`batch184`/`batch201`/new `batch219_test` run with FAILURES: 0, corpus 233 compiled / 0 failed.
> batch 218 (v0.2.064) - a malformed `GLOBALMEM` statement is loud now. The batch-217 reachability suspects (GLOBALMEM / DISPLAY / CLIPBOARD) were an artefact of my own reconnaissance regex - the names are built with `format!` or are dedicated AST statements, so a literal-name scan reports zero; all three are wired end to end and GLOBALMEM already had witnesses (batch201 / batch017). What was real: every GLOBALMEM arm is `if call.args.len() >= 2 { work }` with nothing before the guard, so `GLOBALMEM FREE h` (the official syntax carries `TO vHndl`) compiled cleanly and did nothing - the block leaked silently. All five arms now report `GLOBALMEM FREE requires its destination: ...` with the line number. Witnesses: `examples/batch201_globalmem_trace_test.bas` runs clean (`=== FAILURES: 0`), `_b218_probes/globalmem_no_target.bas` fails loudly (rc=1). Counts unchanged.
> batch 217 (v0.2.063) - the dotted method call `o.M(args)` is real: the parser used to build `o.GetIt` as a plain field access, so the call never reached codegen (`Runtime error: Unknown field: C.GETIT`, then `lld-link: error: undefined symbol: PBMAIN`); the receiver is now kept in the AST and codegen lowers it to the qualified procedure `<Class>_<Method>(o, args)` - expression position, statement position (result discarded) and a real argument list after the dot. An unknown method and a receiver that is not a TYPE instance stop the build instead of yielding a value (3/3 negative witnesses loud). batch 216 rides along: a METHOD body reaches the instance fields through the implicit BYREF receiver `this`. Counts unchanged: 709 implemented / 148 established / 857 available / 4 not implemented.
> batch 214 (v0.2.062) - CLASS/METHOD part 2: METHOD blocks are real bodies. END METHOD terminates a method inside CLASS, the method leaves the parser as <Class>_<Method> (an ordinary function, so codegen needed nothing new), a top-level METHOD keeps its AS-type return value (batch 159 dropped it, so calls silently yielded 0), a method without a terminator is reported instead of swallowing the file, and the top-level driver no longer eats the next declaration's first token. Counts unchanged: 709 implemented / 148 established / 857 available / 4 not implemented.
> batch 211 (v0.2.061) - ACCEL ATTACH gets a real runtime: the table is sized from the array's declared element count, created with CreateAcceleratorTableA, and consulted by both message pumps through TranslateAcceleratorA; the optional TO clause keeps the handle. INSTANCE / EVENTS / EVENT SOURCE / RAISEEVENT stay parked and reported, because they need a CLASS/INTERFACE/METHOD object model codegen does not have.
> batch 210 (v0.2.060) - coverage correction: `ACCEL ATTACH` / `EVENT SOURCE` / `EVENTS` / `INSTANCE` / `RAISEEVENT` were listed as Implemented although codegen emits no code for them (parked OOP/DDT arm). Status corrected to Not implemented, so the tables match the compiler; the sample corpus names exactly these five in its `.unimplemented.log` files.
> batch 209 (v0.2.060) - the 5 parked OOP/DDT drops (`ACCEL_ATTACH`/`EVENT_SOURCE`/`EVENTS`/`RAISEEVENT`/`INSTANCE`) are reported now: the arm pushes to compiler.warnings, producing the WARNING line and an `<output>.unimplemented.log` with statement + line. `sweep_noop_arms` no-op 2 -> 1.
> Batch 197 audit: the family-early-return warning from v0.2.047 was a false alarm (IMAGELIST_* and other covered families are implemented) and it inflated the silently-dropped inventory. The push was removed; only the genuinely empty arm still reports. Witness: examples/batch197_witness.bas prints the image-list handle it receives.
> Batch 196 audit: fixed the duplicate "accepted but emits no code" warning that v0.2.047 introduced (both the empty arm and the family early return pushed it). Verification is the sample log line count: examples/batch196_test.bas uses 4 statements and the log must contain exactly 4 statement lines.
> Batch 195 audit: codegen-side no-op groups (`INSTANCE` / `EVENTS` / `EVENT SOURCE` / `RAISEEVENT` / `ACCEL_ATTACH`) now emit a compiler warning instead of dropping the statement in silence. Turning them into hard errors was measured and rejected: it broke 2 and 41 shipped examples respectively. Baseline re-measured: all 203 examples compile with 0 failures.
> Batch 192 (v0.2.046): 23 statement forms that used to be compiled as silent no-ops now report an error, including the top-level catch-all for unrecognised statements.
> batch 191 (v0.2.045): DDT unknown sub-commands now hard-fail (LISTVIEW / TREEVIEW / SCROLLBAR); no coverage change.
> batch 190 (v0.2.044) - +3 official keywords: CONTROL ADD MONTHCAL / ANIMATE / RICHEDIT (parser + codegen + runtime, class names SysMonthCal32, SysAnimate32, RICHEDIT50W with msftedit.dll loaded). examples/batch190_test.bas = 12 checks, FAILURES:0.
> batch 189 (v0.2.043) - CONTROL ADD TRACKBAR / UPDOWN / HOTKEY / IPADDRESS: parser + codegen + runtime for four more common-control types, witnessed by class name, GWL_STYLE and a SendMessageA round trip in examples/batch189_test.bas.
> batch 187 (v0.2.042) - PRINT's trailing `;` / `,` suppresses the newline (PrintStmt::trailing carried through the parser; l14 regression test, both targets)
> batch 186 (v0.2.041) - fix, no coverage change: a `PRINT` program now links for the 32-bit target (`legacy_stdio_definitions.lib` is passed to the linker for i686, in both the EXE and the DLL link step). Guarded by `pbcompiler/tests/l13_print_link.bas` through `scripts/link_smoke_32.py`.
> batch 185 (v0.2.040) - the last seven Tier-3 statements implemented, which empties the Tier-3 list: GRAPHIC INSTAT, GRAPHIC INPUT, GRAPHIC INPUT FLUSH, GRAPHIC LINE INPUT, GRAPHIC INKEY$, GRAPHIC WAITKEY$ and GRAPHIC SPLIT (with its WORD variant). The graphic window's WM_CHAR / WM_KEYDOWN handlers now collect keys into a byte queue that reproduces the documented INKEY$ contract exactly - an empty string when nothing is pending, one ASCII byte for a normal key, and a leading NUL plus the scan code for an extended key - and every read statement pumps this thread's message queue first, because the graphic window in these programs has no message loop of its own to do it. GRAPHIC SPLIT was the one statement whose parser arm already existed while codegen emitted nothing at all, so it silently did nothing; it now measures the text with GetTextExtentPoint32A against the current font and keeps Part1Len in page units as the official page specifies rather than counting characters, and the WORD form backs up to the last space instead of cutting a word. Two limits are recorded rather than left to be discovered: the official syntax is ambiguous for the one spelling "GRAPHIC INPUT name$, age" (prompt is defined as a string, so a leading string operand followed by a comma is read as the prompt), and GRAPHIC INPUT / GRAPHIC LINE INPUT block until ENTER, so the sample compiles both but runs neither. 0 Tier-3 DDT keywords remain.
> batch 182 (v0.2.039) - the six GRAPHIC image/capture statements implemented (GRAPHIC IMAGELIST / RENDER / SET SCROLLTEXT / GET SCROLLTEXT / STRETCH, including its PAGE form, plus GRAPHIC BITMAP CAPTURE, which the official help does not document and which the coverage table therefore records as a fork extension); four defects were found and fixed while verifying, and the sample is what found two of them - the STRETCH parser consumed only two of the four coordinate pairs so the target rectangle was dropped and the stretch silently drew nothing, none of the seven new runtime functions had a declare_function entry so the IR used an undefined value, handle operands were narrowed to i32 in IMAGELIST / STRETCH / STRETCH PAGE, and STRETCH / STRETCH PAGE passed the caller's HBITMAP where StretchBlt wants a DC so they painted nothing while the compiler and the linker both reported success. GRAPHIC SPLIT deliberately stays Tier-3: its parser branch is in place but codegen emits nothing for it. One defect is recorded rather than fixed - a graphic window still alive at process exit terminates the process with 0xC0000005, reproduced by a six-line window+box program that uses no batch-182 statement. 7 Tier-3 DDT keywords remain.
> batch 181 (v0.2.038) - the six GRAPHIC viewport statements implemented (GRAPHIC REDRAW / SET FOCUS / SET LOC / SET CLIENT / SET OVERLAP / GET OVERLAP), the last of the GRAPHIC group to leave Tier-3; one defect found and fixed while verifying - GRAPHIC GET LOC had answered 0,0 unconditionally while the CSV called the row Implemented, and the help page reserves 0,0 for the "no Graphic Window selected" case, so it now reports the real screen position through GetWindowRect. Two limits are recorded in the source and the release notes rather than left to be discovered: the overlap flag is one runtime-wide switch because the runtime keeps a single current DC, and SET CLIENT treats its operands as pixels because the dialog-unit path of a DDT graphic control is not modelled. 13 Tier-3 DDT keywords remain.
> batch 180 (v0.2.037) - the eight GRAPHIC WINDOW statements implemented (NEW / TEXT / CLICK / END / HIDE / MINIMIZE / NORMALIZE / STABILIZE / NONSTABLE), each window an independent top-level PBGRAPHIC_CLASS window that paints from its own memory DC and becomes the current GRAPHIC target on creation; one defect found and fixed while verifying - a drawing statement wrote into that buffer but nothing invalidated the window, so UpdateWindow found an empty update region, sent no WM_PAINT and the window kept showing the buffer as it was when it was created; the GDI drawing statements now mark the window dirty through pb_gw_touch(). This release also repairs three documentation defects: statement-coverage.md's summary table had accumulated duplicate rows, its "All keywords (N rows)" heading was stale at 738, and the v0.2.036 counts line said 830 available where 680 + 148 = 828 - the duplication was caused by sync_coverage_docs.py appending to the table instead of rebuilding it, which is fixed in the same change. 19 Tier-3 DDT keywords remain.
> batch 179 (v0.2.036) - the last three Tier-3 CONTROL statements implemented (CONTROL ADD GRAPHIC / ADD HEADER / SET COLOR), which empties the CONTROL group of the Tier-3 list; the two-operand GRAPHIC ATTACH hDlg, id& form now really targets the control instead of attaching to nothing; four defects found and fixed while verifying - CONTROL SET COLOR treated every negative pair as "reset" so the documented -2 released the entry, GRAPHIC CLEAR built an empty RECT so it painted nothing on a DC target, a supplied style dropped the mandatory %WS_CHILD/%WS_VISIBLE bits so the control was never created, and the shared TREEVIEW/TOOLBAR/STATUSBAR/GRAPHIC operand loop read the TO clause before style/exstyle while the documented order is the other way round, so "..., style& TO hCtl&" silently did nothing. 27 Tier-3 DDT keywords remain.
> batch 178 (v0.2.035) - the eight resource-image CONTROL statements implemented (CONTROL ADD IMAGE / ADD IMAGEX / ADD IMGBUTTON / ADD IMGBUTTONX and CONTROL SET IMAGE / SET IMAGEX / SET IMGBUTTON / SET IMGBUTTONX); the format argument is optional and the runtime discovers it (icon first, bitmap second) and ORs %SS_ICON/%SS_BITMAP or %BS_ICON/%BS_BITMAP into the style, the X forms add %SS_REALSIZECONTROL or scale through LoadImageA, the SET forms reuse the format already on the control and release the image they replace; the sample also caught a real defect - an image button never received its documented default %WS_TABSTOP because the check tested `st == 0` after the format discovery had already set %BS_ICON/%BS_BITMAP. 30 Tier-3 DDT keywords remain.
> batch 177 (v0.2.034) - the six "plain and static" CONTROL statements implemented (CONTROL ADD OPTION / ADD CHECK3STATE / ADD FRAME / ADD TEXTBOX / ADD LINE, plus CONTROL SET OPTION); the work also exposed a dead-branch defect: the pre-existing EDITBOX guard still listed TEXTBOX as an alias and sits earlier in the parser, so every CONTROL ADD TEXTBOX had been compiling as an EDITBOX and the new implementation was unreachable (the tell was that pb_control_add_textbox never appeared in the linker's undefined-symbol list); the EDIT class additionally clears WS_BORDER when no WS_EX_CLIENTEDGE is passed, so both EDIT helpers now pass it, verified against a plain ctypes CreateWindowExA probe. 38 Tier-3 DDT keywords remain.
> batch 176 (v0.2.033) - the ten CONTROL message/state statements (HANDLE / SEND / POST / REDRAW / SET FOCUS / SET FONT / SHOW STATE / NORMALIZE / SET USER / GET USER), plus the 64-bit wParam truncation in the runtime's SendMessageA/PostMessageA declarations that they exposed. 44 Tier-3 DDT keywords remain.
> batch 175 (v0.2.032) - the six CONTROL geometry statements implemented (CONTROL GET/SET CLIENT, GET/SET LOC, GET/SET SIZE); they now share the 7x14 dialog-unit base that CONTROL ADD lays controls out with (measured: routing them through GetDialogBaseUnits made a button added at 10,10 read back 8,8 and a 60x20 button read back 52x17) and CONTROL SET LOC no longer adds the parent client origin that SetWindowPos already implies for a child window (the same bug put "SET LOC 20,30" at 64,75); the probe that found those also found and fixed DIALOG SET SIZE passing SWP_SHOWWINDOW with no SWP_NOMOVE, which moved the dialog to 0,0 on every resize
> batch 174 (v0.2.031) - the three remaining MENU statements implemented (MENU ATTACH / MENU CONTEXT / MENU DRAW BAR); MENU ATTACH reuses the existing dialog-menu path and is proven by reading the attached handle back with GetMenu plus the client-area shrink-and-restore; the same work found and fixed a real defect in the established CALL DWORD statement, which had been calling its target with no arguments at all because the parser swallowed the USING argument list
> batch 173 (v0.2.030) - IMAGELIST image-loading family implemented (ADD BITMAP/ADD ICON/ADD MASKED/NEW ICON/SET OVERLAY); adding an icon needs ImageList_ReplaceIcon because the legacy ImageList_AddIcon macro returns -1, and the #id resource form now passes GetModuleHandleA(0) so an icon embedded in the EXE is found
> batch 172 (v0.2.029) - TREEVIEW family completed: 18 statements implemented (GET BOLD/CHECK/CHILD/EXPANDED/NEXT/PARENT/PREVIOUS/ROOT/SELECT/USER, SELECT, UNSELECT, SET BOLD/CHECK/EXPANDED/IMAGELIST/TEXT/USER), and CONTROL ADD TREEVIEW now accepts the documented optional style&/exstyle& so %TVS_CHECKBOXES can reach the control; NEXT and SELECT are keyword tokens, not identifiers
> batch 171 (v0.2.028) - the three missing samples for batches 167/168/169 written and passing (19 + 39 + 14 statements); CHR$() on a BYTE-typed argument no longer emits illegal IR (to_i32 had no IrType::I8 arm); HEADER GET ITEM / SET ITEM corrected to the documented one-based Index&
> batch 166 (v0.2.023) - CONTROL ADD classname$ implemented and proven at runtime; CONTROL ADDSTRING removed (not an official statement); a 64-bit handle stored into a 4-byte LOCAL LONG fixed across nine DIALOG/CONTROL arms
> batch 165 (v0.2.022) - DIALOG family: 23 DDT statements implemented, and two verb-only parser guards fixed (DIALOG SET TEXT / DIALOG SHOW MODAL) that had been silently killing whole statement families - including DIALOG SHOW STATE, which the table had listed as Implemented while the parser could never reach it; three non-official rows (DIALOG TRAXOMATIC, DIALOG XLAT, CONTROL TRAXOMATIC) removed and DIALOG CENTER reclassified as a fork extension
> batch 164 (v0.2.021) - TOOLBAR + STATUSBAR: 9 DDT statements implemented (7 TOOLBAR + 2 STATUSBAR) plus the two CONTROL ADD forms; three real comctl32 defects fixed (TB_GETSTATE needs a command id, not an index; TB_ADDSTRINGA id; TB_BUTTONSTRUCTSIZE re-sent per insertion)
> (2026-09-24: +2 official keyword(s) from batch 163 — DIALOG GET SIZE / DIALOG SET SIZE (Tier-3 DDT), both expressed in dialog units through the same GetDialogBaseUnits conversion DIALOG NEW already uses, so DIALOG NEW ... w,h followed by DIALOG GET SIZE round-trips exactly; two unreachable PROGRESSBAR / HEADER_CTRL runtime stubs were deleted in the same batch. 737 rows / 488 implemented / 148 established / 100 Tier-3 / 1 fork extension / 636 available.)
> (2026-09-24: docs accuracy pass from batch 162 — corrected a stale summary line in statement-coverage.md that still claimed 2 unimplemented keywords (METRICS, UCODE$); both were implemented in batch 160. No keyword status changed: 738 rows / 487 implemented / 148 established / 102 Tier-3 / 1 fork extension / 635 available.)
> (2026-09-23: +3 official keyword(s) from batch 160 — METRICS (GetSystemMetrics, all 20 official metric names), UCODE$ / ACODE$ (real UTF-16LE conversion via MultiByteToWideChar / WideCharToMultiByte).)

**All 922 official keywords currently available for use (alphabetical):**

| Keyword | Keyword | Keyword | Keyword | Keyword |
|---------|---------|---------|---------|---------|
| ABS | CURDIR | GRAPHIC LINE | MACRO/END MACRO | TAB GET SELECT |
| ACCEL ATTACH | CURDIR$ | GRAPHIC LINE INPUT | MAK | TAB GET TEXT |
| ACODE | CURSORX | GRAPHIC PAINT | MAT | TAB INSERT PAGE |
| ACODE$ | CURSORY | GRAPHIC PIE | MAX | TAB RESET |
| AND | CVBYT | GRAPHIC POLYGON | MCASE | TAB SELECT |
| ANYCOM | CVCUR | GRAPHIC POLYLINE | MCASE$ | TAB SET IMAGE |
| ARRAY ADD | CVCUX | GRAPHIC PRINT | ME | TAB SET IMAGELIST |
| ARRAY ARRAYIX | CVD | GRAPHIC REDRAW | MEMORY | TAB SET TEXT |
| ARRAY ASSIGN | CVDWD | GRAPHIC RENDER | MEMORY FILL | TAB$ |
| ARRAY COPY | CVE | GRAPHIC SAVE | MEMORY FILLS | TALLY |
| ARRAY DELETE | CVI | GRAPHIC SCALE | MENU ADD POPUP | TAN |
| ARRAY INSERT | CVL | GRAPHIC SCALE PIXELS | MENU ADD STRING | TCP ACCEPT |
| ARRAY REDIM DECR | CVQ | GRAPHIC SET AUTOSIZE | MENU ATTACH | TCP CLOSE |
| ARRAY REDIM INCR | CVS | GRAPHIC SET BITS | MENU CONTEXT | TCP LINE INPUT |
| ARRAY REVERSE | CVW | GRAPHIC SET CAPTION | MENU DELETE | TCP NOTIFY |
| ARRAY SCAN | CVWRD | GRAPHIC SET CLIENT | MENU DRAW BAR | TCP OPEN |
| ARRAY SHUFFLE | CWORD | GRAPHIC SET CLIP | MENU GET STATE | TCP PRINT |
| ARRAY SORT | CWRD | GRAPHIC SET FIXED | MENU GET TEXT | TCP RECV |
| ARRAY SWAP | DATA | GRAPHIC SET FOCUS | MENU NEW BAR | TCP SEND |
| ARRAY TAGARRAY | DATACOUNT | GRAPHIC SET FONT | MENU NEW POPUP | THREAD CLOSE |
| ARRAY TAGARRAY ERASE | DATE | GRAPHIC SET LOC | MENU SET STATE | THREAD CREATE |
| ARRAY UNIQUE | DAYNAME | GRAPHIC SET MIX | MENU SET TEXT | THREAD GET PRIORITY |
| ARRAYATTR | DAYNAME$ | GRAPHIC SET OVERLAP | METHOD / END METHOD | THREAD RESUME |
| ASC | DEC | GRAPHIC SET PIXEL | METRICS | THREAD SET PRIORITY |
| ASM | DEC$ | GRAPHIC SET POS | MID | THREAD STATUS |
| ASMDATA / END ASMDATA | DECLARE | GRAPHIC SET SCROLLTEXT | MID$ | THREAD SUSPEND |
| ATN | DECR | GRAPHIC SET SIZE | MIN | THREADCOUNT |
| BEEP | DEF | GRAPHIC SET STRETCHMODE | MKBYT | THREADED |
| BGR | DEFBYT | GRAPHIC SET TEXTALIGN | MKBYT$ | THREADID |
| BIN | DEFCUR | GRAPHIC SET VIEW | MKCUR$ | TIME |
| BIN$ | DEFCUX | GRAPHIC SET VIRTUAL | MKCUX | TIMER |
| BIT | DEFDBL | GRAPHIC SET WORDWRAP | MKCUX$ | TIX |
| BIT CALC | DEFDWD | GRAPHIC SET WRAP | MKD$ | TOOLBAR ADD BUTTON |
| BITS | DEFEXT | GRAPHIC SPLIT | MKDIR | TOOLBAR ADD SEPARATOR |
| BITS$ | DEFINT | GRAPHIC STRETCH | MKDWD | TOOLBAR DELETE BUTTON |
| BITSE | DEFLNG | GRAPHIC STYLE | MKDWD$ | TOOLBAR GET COUNT |
| BUILD | DEFQUD | GRAPHIC TEXT SIZE | MKE | TOOLBAR GET STATE |
| BUILD$ | DEFSNG | GRAPHIC WAITKEY$ | MKE$ | TOOLBAR SET IMAGELIST |
| BYTE | DEFSTR | GRAPHIC WIDTH | MKI$ | TOOLBAR SET STATE |
| CALL | DEFWRD | GRAPHIC WINDOW | MKL$ | TRACE |
| CALL DWORD | DESKTOP GET CLIENT | GRAPHIC WINDOW CLICK | MKQ$ | TREEVIEW DELETE |
| CALLSTK | DESKTOP GET LOC | GRAPHIC WINDOW END | MKS | TREEVIEW GET BOLD |
| CALLSTK$ | DESKTOP GET PPI | GRAPHIC WINDOW HIDE | MKS$ | TREEVIEW GET CHECK |
| CALLSTKCOUNT | DESKTOP GET SIZE | GRAPHIC WINDOW MINIMIZE | MKWRD | TREEVIEW GET CHILD |
| CB.CTL | DIALOG DEFAULT FONT | GRAPHIC WINDOW NONSTABLE | MKWRD$ | TREEVIEW GET COUNT |
| CB.CTLMSG | DIALOG DISABLE | GRAPHIC WINDOW NORMALIZE | MOD | TREEVIEW GET EXPANDED |
| CB.HNDL | DIALOG DOEVENTS | GRAPHIC WINDOW STABILIZE | MONTHNAME | TREEVIEW GET NEXT |
| CB.LPARAM | DIALOG ENABLE | GUID | MONTHNAME$ | TREEVIEW GET PARENT |
| CB.MSG | DIALOG END | GUIDTXT | MOUSEPTR | TREEVIEW GET PREVIOUS |
| CB.NMCODE | DIALOG GET CLIENT | HEADER GET COUNT | MSGBOX | TREEVIEW GET ROOT |
| CB.NMHDR | DIALOG GET LOC | HEADER GET ITEM | MYBASE | TREEVIEW GET SELECT |
| CB.NMHDR$ | DIALOG GET SIZE | HEADER SEND | NAME | TREEVIEW GET TEXT |
| CB.NMHWND | DIALOG GET TEXT | HEADER SET ITEM | NEWCOM | TREEVIEW GET USER |
| CB.NMID | DIALOG GET USER | HEX | NOT | TREEVIEW INSERT ITEM |
| CB.WPARAM | DIALOG HIDE | HEX$ | NUL$ | TREEVIEW RESET |
| CBOOL | DIALOG MAXIMIZE | HI | OBJACTIVE | TREEVIEW SELECT |
| CBYT | DIALOG MINIMIZE | HIINT | OBJECT | TREEVIEW SET BOLD |
| CBYTE | DIALOG NEW | HIWRD | OBJEQUAL | TREEVIEW SET CHECK |
| CCUR | DIALOG NONSTABLE | HOST ADDR | OBJPTR | TREEVIEW SET EXPANDED |
| CCUX | DIALOG NORMALIZE | HOST NAME | OBJRESULT | TREEVIEW SET IMAGELIST |
| CDBL | DIALOG PIXELS | IF | OBJRESULT$ | TREEVIEW SET TEXT |
| CDWD | DIALOG POST | IF/END IF | OCT | TREEVIEW SET USER |
| CDWORD | DIALOG REDRAW | IIF | OCT$ | TREEVIEW UNSELECT |
| CEIL | DIALOG SEND | IMAGELIST ADD BITMAP | OEMTOCHR | TRIM |
| CEXT | DIALOG SET CLIENT | IMAGELIST ADD ICON | OEMTOCHR$ | TRIM$ |
| CFLT | DIALOG SET COLOR | IMAGELIST ADD MASKED | ON CALL | TRY/END TRY |
| CHDIR | DIALOG SET ICON | IMAGELIST COUNT | ON ERROR | TYPE SET |
| CHDRIVE | DIALOG SET LOC | IMAGELIST GET COUNT | ON GOSUB | TYPE/END TYPE |
| CHOOSE | DIALOG SET SIZE | IMAGELIST KILL | ON GOTO | UBOUND |
| CHR | DIALOG SET TEXT | IMAGELIST NEW | OPEN | UCASE |
| CHR$ | DIALOG SET USER | IMAGELIST NEW BITMAP | OPTION EXPLICIT | UCASE$ |
| CHRBYTES | DIALOG SHOW MODAL | IMAGELIST NEW ICON | OR | UCODE$ |
| CHRTOOEM | DIALOG SHOW MODELESS | IMAGELIST SET OVERLAY | PARSE | UCODEPAGE |
| CHRTOOEM$ | DIALOG SHOW STATE | IMP | PARSE$ | UDP CLOSE |
| CHRTOUTF8 | DIALOG STABILIZE | IMPORT | PARSECOUNT | UDP NOTIFY |
| CHRTOUTF8$ | DIALOG UNITS | INCR | PATHNAME | UDP OPEN |
| CINT | DIM | INPUT FLUSH | PATHNAME$ | UDP RECV |
| CLASS/END CLASS | DIR | INPUT# | PATHSCAN | UDP SEND |
| CLIP | DIR CLOSE | INPUTBOX$ | PATHSCAN$ | UNION |
| CLIP$ | DIR$ | INSTANCE | PBLIBMAIN | UNLOCK |
| CLIPBOARD | DISKFREE | INSTR | PBMAIN | UNWRAP |
| CLNG | DISKSIZE | INT | PEEK | UNWRAP$ |
| CLOSE | DISPLAY BROWSE | INTEGER | PLAY | USING |
| CLS | DISPLAY COLOR | INTERFACE / END INTERFACE (DIRECT) | PLAY SOUND | USING$ |
| CLSID | DISPLAY FONT | INTERFACE/END INTERFACE (IDBIND) | PLAY WAVE | UTF8TOCHR |
| CODEPTR | DISPLAY OPENFILE | ISFALSE | POKE | UTF8TOCHR$ |
| COLOR | DISPLAY SAVEFILE | ISFILE | PREFIX | VAL |
| COMBOBOX ADD | DLLMAIN | ISFOLDER | PRINT# | VARIANT# |
| COMBOBOX DELETE | DO LOOP | ISINFINITE | PRINTER$ | VARIANT$ |
| COMBOBOX FIND | DOUBLE | ISINTERFACE | PRINTERCOUNT | VARIANT$$ |
| COMBOBOX FIND EXACT | END | ISMISSING | PROCESS GET PRIORITY | VARIANTVT |
| COMBOBOX GET COUNT | ENUM | ISNORMAL | PROCESS SET PRIORITY | VARPTR |
| COMBOBOX GET SELCOUNT | ENVIRON | ISNOTHING | PROFILE | VERIFY |
| COMBOBOX GET SELECT | ENVIRON$ | ISNOTNULL | PROGID$ | WAITKEY |
| COMBOBOX GET STATE | EOF | ISNULL | PROGRESSBAR GET POS | WAITKEY$ |
| COMBOBOX GET TEXT | EQV | ISOBJECT | PROGRESSBAR GET RANGE | WHILE WEND |
| COMBOBOX GET USER | ERASE | ISTRUE | PROGRESSBAR SET POS | WINDOW GET |
| COMBOBOX INSERT | ERL | ISWIN | PROGRESSBAR SET RANGE | WINDOW SET |
| COMBOBOX RESET | ERL$ | ITERATE | PROGRESSBAR SET STEP | WINMAIN |
| COMBOBOX SELECT | ERR | JOIN$ | PROGRESSBAR STEP | WORD |
| COMBOBOX SET TEXT | ERRCLEAR | KILL | PROPERTY GET / SET / END PROPERTY | WRAP |
| COMBOBOX SET USER | ERROR | LBOUND | PUT | WRAP$ |
| COMBOBOX UNSELECT | ERROR$ | LCASE | PUT STR | WRITE |
| COMM | EVENT SOURCE | LCASE$ | PUT WSTR | WRITE# |
| COMM CLOSE | EVENTS | LEFT | PUT$ | XOR |
| COMM LINE | EXE | LEFT$ | PUT$$ | XPRINT ARC |
| COMM LINE INPUT | EXIST | LEN | QUAD | XPRINT ATTACH |
| COMM OPEN | EXIT | LET | RAISEEVENT | XPRINT BOX |
| COMM PRINT | EXP | LET *(WITH OBJECTS)* | RANDOMIZE | XPRINT CANCEL |
| COMM RECV | EXP10 | LET *(WITH TYPES)* | READ | XPRINT CELL |
| COMM RESET | EXP2 | LET *(WITH VARIANTS)* | READ$ | XPRINT CELL SIZE |
| COMM SEND | EXPORT | LIBMAIN | REDIM | XPRINT CHR SIZE |
| COMM SET | EXTRACT | LINE INPUT# | REGEXPR | XPRINT CLOSE |
| COMM TIMEOUT | EXTRACT$ | LISTBOX ADD | REGISTER | XPRINT COLOR |
| COMMAND | FASTPROC | LISTBOX DELETE | REGREPL | XPRINT COPY |
| COMMAND$ | FIELD | LISTBOX FIND | REM | XPRINT ELLIPSE |
| CONTROL ADD | FILEATTR | LISTBOX FIND EXACT | REMAIN | XPRINT FORMFEED |
| CONTROL ADD ANIMATE | FILECOPY | LISTBOX GET COUNT | REMAIN$ | XPRINT GET ATTACH |
| CONTROL ADD BUTTON | FILENAME | LISTBOX GET SELCOUNT | REMOVE | XPRINT GET CANVAS |
| CONTROL ADD CHECK3STATE | FILENAME$ | LISTBOX GET SELECT | REMOVE$ | XPRINT GET CLIENT |
| CONTROL ADD CHECKBOX | FILESCAN | LISTBOX GET STATE | REPEAT | XPRINT GET CLIP |
| CONTROL ADD COMBOBOX | FIX | LISTBOX GET TEXT | REPEAT$ | XPRINT GET COLLATE |
| CONTROL ADD FRAME | FLUSH | LISTBOX GET USER | REPLACE | XPRINT GET COLOR |
| CONTROL ADD GRAPHIC | FONT END | LISTBOX INSERT | RESET | XPRINT GET COLORMODE |
| CONTROL ADD HEADER | FONT NEW | LISTBOX RESET | RESOURCE$ | XPRINT GET COPIES |
| CONTROL ADD HOTKEY | FOR / NEXT | LISTBOX SELECT | RESUME | XPRINT GET DC |
| CONTROL ADD IMAGE | FOR EACH / NEXT | LISTBOX SET TEXT | RETAIN | XPRINT GET DUPLEX |
| CONTROL ADD IMAGEX | FORMAT | LISTBOX SET USER | RETAIN$ | XPRINT GET LINES |
| CONTROL ADD IMGBUTTON | FORMAT$ | LISTBOX UNSELECT | RETURN | XPRINT GET MARGIN |
| CONTROL ADD IMGBUTTONX | FRAC | LISTVIEW DELETE COLUMN | RGB | XPRINT GET MIX |
| CONTROL ADD IPADDRESS | FRE | LISTVIEW DELETE ITEM | RIGHT | XPRINT GET ORIENTATION |
| CONTROL ADD LABEL | FREEFILE | LISTVIEW FIND | RIGHT$ | XPRINT GET OVERLAP |
| CONTROL ADD LINE | FUNCNAME | LISTVIEW FIND EXACT | RMDIR | XPRINT GET PAGES |
| CONTROL ADD LISTBOX | FUNCNAME$ | LISTVIEW FIT CONTENT | RND | XPRINT GET PAPER |
| CONTROL ADD LISTVIEW | FUNCTION / END FUNCTION | LISTVIEW FIT HEADER | ROTATE | XPRINT GET PAPERS |
| CONTROL ADD MONTHCAL | GET | LISTVIEW GET COLUMN | ROUND | XPRINT GET PIXEL |
| CONTROL ADD OPTION | GET STR | LISTVIEW GET COUNT | RSET | XPRINT GET POS |
| CONTROL ADD PROGRESSBAR | GET WSTR | LISTVIEW GET HEADER | RSET$ | XPRINT GET PPI |
| CONTROL ADD RICHEDIT | GET$ | LISTVIEW GET HEADERID | RTRIM | XPRINT GET QUALITY |
| CONTROL ADD SCROLLBAR | GET$$ | LISTVIEW GET MODE | RTRIM$ | XPRINT GET SCALE |
| CONTROL ADD STATUSBAR | GETATTR | LISTVIEW GET SELCOUNT | SCROLLBAR GET PAGESIZE | XPRINT GET SELECTION |
| CONTROL ADD TAB | GETCOM | LISTVIEW GET SELECT | SCROLLBAR GET POS | XPRINT GET SIZE |
| CONTROL ADD TEXTBOX | GLOBAL | LISTVIEW GET STATE | SCROLLBAR GET RANGE | XPRINT GET STRETCHMODE |
| CONTROL ADD TOOLBAR | GLOBALMEM | LISTVIEW GET STYLEXX | SCROLLBAR GET TRACKPOS | XPRINT GET TEXTALIGN |
| CONTROL ADD TRACKBAR | GRAPHIC ARC | LISTVIEW GET TEXT | SCROLLBAR SET PAGESIZE | XPRINT GET TRAY |
| CONTROL ADD TREEVIEW | GRAPHIC ATTACH | LISTVIEW GET USER | SCROLLBAR SET POS | XPRINT GET TRAYS |
| CONTROL ADD UPDOWN | GRAPHIC BITMAP END | LISTVIEW INSERT COLUMN | SCROLLBAR SET RANGE | XPRINT GET WORDWRAP |
| CONTROL DISABLE | GRAPHIC BITMAP LOAD | LISTVIEW INSERT ITEM | SEEK | XPRINT GET WRAP |
| CONTROL ENABLE | GRAPHIC BITMAP NEW | LISTVIEW RESET | SELECT CASE/END SELECT | XPRINT IMAGELIST |
| CONTROL GET CHECK | GRAPHIC BOX | LISTVIEW SELECT | SETATTR | XPRINT LINE |
| CONTROL GET CLIENT | GRAPHIC CELL | LISTVIEW SET COLUMN | SETEOF | XPRINT PIE |
| CONTROL GET LOC | GRAPHIC CELL SIZE | LISTVIEW SET HEADER | SGN | XPRINT POLYGON |
| CONTROL GET SIZE | GRAPHIC CHR SIZE | LISTVIEW SET IMAGE | SHELL | XPRINT POLYLINE |
| CONTROL GET TEXT | GRAPHIC CIRCLE | LISTVIEW SET IMAGE2 | SHIFT | XPRINT PREVIEW |
| CONTROL GET USER | GRAPHIC CLEAR | LISTVIEW SET IMAGELIST | SHRINK | XPRINT PRINT |
| CONTROL HANDLE | GRAPHIC COLOR | LISTVIEW SET MODE | SHRINK$ | XPRINT RENDER |
| CONTROL HIDE | GRAPHIC COPY | LISTVIEW SET OVERLAY | SIN | XPRINT SCALE |
| CONTROL KILL | GRAPHIC DETACH | LISTVIEW SET STYLEXX | SINGLE | XPRINT SET CLIP |
| CONTROL NORMALIZE | GRAPHIC ELLIPSE | LISTVIEW SET TEXT | SIZEOF | XPRINT SET COLLATE |
| CONTROL POST | GRAPHIC GET BITS | LISTVIEW SET USER | SLEEP | XPRINT SET COLOR |
| CONTROL REDRAW | GRAPHIC GET CANVAS | LISTVIEW SORT | SPACE | XPRINT SET COLORMODE |
| CONTROL SEND | GRAPHIC GET CAPTION | LISTVIEW UNSELECT | SPACE$ | XPRINT SET COPIES |
| CONTROL SET CHECK | GRAPHIC GET CLIENT | LISTVIEW VISIBLE | SPLIT | XPRINT SET DUPLEX |
| CONTROL SET CLIENT | GRAPHIC GET CLIP | LO | SQR | XPRINT SET FONT |
| CONTROL SET COLOR | GRAPHIC GET DC | LOC | STATIC | XPRINT SET MIX |
| CONTROL SET FOCUS | GRAPHIC GET LINES | LOCAL | STATUSBAR SET PARTS | XPRINT SET ORIENTATION |
| CONTROL SET FONT | GRAPHIC GET LOC | LOCATE | STATUSBAR SET TEXT | XPRINT SET OVERLAP |
| CONTROL SET IMAGE | GRAPHIC GET MIX | LOCK | STR | XPRINT SET PAGES |
| CONTROL SET IMAGEX | GRAPHIC GET OVERLAP | LOF | STR$ | XPRINT SET PAPER |
| CONTROL SET IMGBUTTON | GRAPHIC GET PIXEL | LOG | STRDELETE | XPRINT SET PIXEL |
| CONTROL SET IMGBUTTONX | GRAPHIC GET POS | LOG10 | STRDELETE$ | XPRINT SET POS |
| CONTROL SET LOC | GRAPHIC GET PPI | LOG2 | STRING | XPRINT SET QUALITY |
| CONTROL SET OPTION | GRAPHIC GET SCALE | LOINT | STRINSERT | XPRINT SET STRETCHMODE |
| CONTROL SET SIZE | GRAPHIC GET SCROLLTEXT | LONG | STRINSERT$ | XPRINT SET TEXTALIGN |
| CONTROL SET TEXT | GRAPHIC GET SIZE | LOWRD | STRPTR | XPRINT SET TRAY |
| CONTROL SET USER | GRAPHIC GET STRETCHMODE | LPRINT | STRREVERSE | XPRINT SET WORDWRAP |
| CONTROL SHOW STATE | GRAPHIC GET TEXTALIGN | LPRINT ATTACH | STRREVERSE$ | XPRINT SET WRAP |
| COS | GRAPHIC GET VIEW | LPRINT CLOSE | SWAP | XPRINT SPLIT |
| CQUAD | GRAPHIC GET WORDWRAP | LPRINT FLUSH | SWITCH | XPRINT STRETCH |
| CQUD | GRAPHIC GET WRAP | LPRINT FORMFEED | SWITCH$ | XPRINT STYLE |
| CSET | GRAPHIC IMAGELIST | LPRINT$ | TAB DELETE | XPRINT TEXT SIZE |
| CSET$ | GRAPHIC INKEY$ | LSET | TAB GET COUNT | XPRINT WIDTH |
| CSNG | GRAPHIC INPUT | LSET$ | TAB GET DIALOG |  |
| CSTR | GRAPHIC INPUT FLUSH | LTRIM | TAB GET IMAGE |  |
| CULNG | GRAPHIC INSTAT | LTRIM$ | TAB GET PAGE |  |

## Official keywords implemented by this project

> **920 official keywords implemented by this project** - together with 2 keywords established in the official PB documentation, that makes **922 official keywords currently available for use**. Verified via live compilation and testing. The 920 keywords implemented by this project are listed alphabetically below.

**The keywords implemented by this project (alphabetical):**

| Keyword | Keyword | Keyword | Keyword |
|---------|---------|---------|---------|
| ABS | DIALOG DISABLE | ISNOTHING | RSET$ |
| ACCEL ATTACH | DIALOG DOEVENTS | ISNOTNULL | RTRIM |
| ACODE | DIALOG ENABLE | ISNULL | RTRIM$ |
| ACODE$ | DIALOG END | ISOBJECT | SCROLLBAR GET PAGESIZE |
| AND | DIALOG GET CLIENT | ISTRUE | SCROLLBAR GET POS |
| ANYCOM | DIALOG GET LOC | ISWIN | SCROLLBAR GET RANGE |
| ARRAY ADD | DIALOG GET SIZE | ITERATE | SCROLLBAR GET TRACKPOS |
| ARRAY ARRAYIX | DIALOG GET TEXT | JOIN$ | SCROLLBAR SET PAGESIZE |
| ARRAY ASSIGN | DIALOG GET USER | KILL | SCROLLBAR SET POS |
| ARRAY COPY | DIALOG HIDE | LBOUND | SCROLLBAR SET RANGE |
| ARRAY DELETE | DIALOG MAXIMIZE | LCASE | SEEK |
| ARRAY INSERT | DIALOG MINIMIZE | LCASE$ | SELECT CASE/END SELECT |
| ARRAY REDIM DECR | DIALOG NEW | LEFT | SETATTR |
| ARRAY REDIM INCR | DIALOG NONSTABLE | LEFT$ | SETEOF |
| ARRAY REVERSE | DIALOG NORMALIZE | LEN | SGN |
| ARRAY SCAN | DIALOG PIXELS | LET | SHELL |
| ARRAY SHUFFLE | DIALOG POST | LET *(WITH OBJECTS)* | SHIFT |
| ARRAY SORT | DIALOG REDRAW | LET *(WITH TYPES)* | SHRINK |
| ARRAY SWAP | DIALOG SEND | LET *(WITH VARIANTS)* | SHRINK$ |
| ARRAY TAGARRAY | DIALOG SET CLIENT | LIBMAIN | SIN |
| ARRAY TAGARRAY ERASE | DIALOG SET COLOR | LINE INPUT# | SINGLE |
| ARRAY UNIQUE | DIALOG SET ICON | LISTBOX ADD | SIZEOF |
| ARRAYATTR | DIALOG SET LOC | LISTBOX DELETE | SLEEP |
| ASC | DIALOG SET SIZE | LISTBOX FIND | SPACE |
| ASM | DIALOG SET TEXT | LISTBOX FIND EXACT | SPACE$ |
| ASMDATA / END ASMDATA | DIALOG SET USER | LISTBOX GET COUNT | SPLIT |
| ATN | DIALOG SHOW MODAL | LISTBOX GET SELCOUNT | SQR |
| BEEP | DIALOG SHOW MODELESS | LISTBOX GET SELECT | STATIC |
| BGR | DIALOG SHOW STATE | LISTBOX GET STATE | STATUSBAR SET PARTS |
| BIN | DIALOG STABILIZE | LISTBOX GET TEXT | STATUSBAR SET TEXT |
| BIN$ | DIALOG UNITS | LISTBOX GET USER | STR |
| BIT | DIM | LISTBOX INSERT | STR$ |
| BIT CALC | DIR | LISTBOX RESET | STRDELETE |
| BITS | DIR CLOSE | LISTBOX SELECT | STRDELETE$ |
| BITS$ | DIR$ | LISTBOX SET TEXT | STRING |
| BITSE | DISKFREE | LISTBOX SET USER | STRINSERT |
| BUILD | DISKSIZE | LISTBOX UNSELECT | STRINSERT$ |
| BUILD$ | DISPLAY BROWSE | LISTVIEW DELETE COLUMN | STRPTR |
| BYTE | DISPLAY COLOR | LISTVIEW DELETE ITEM | STRREVERSE |
| CALL | DISPLAY FONT | LISTVIEW FIND | STRREVERSE$ |
| CALL DWORD | DISPLAY OPENFILE | LISTVIEW FIND EXACT | SWAP |
| CALLSTK | DISPLAY SAVEFILE | LISTVIEW FIT CONTENT | SWITCH |
| CALLSTK$ | DLLMAIN | LISTVIEW FIT HEADER | SWITCH$ |
| CALLSTKCOUNT | DO LOOP | LISTVIEW GET COLUMN | TAB DELETE |
| CB.CTL | DOUBLE | LISTVIEW GET COUNT | TAB GET COUNT |
| CB.CTLMSG | END | LISTVIEW GET HEADER | TAB GET DIALOG |
| CB.HNDL | ENUM | LISTVIEW GET HEADERID | TAB GET IMAGE |
| CB.LPARAM | ENVIRON | LISTVIEW GET MODE | TAB GET PAGE |
| CB.MSG | ENVIRON$ | LISTVIEW GET SELCOUNT | TAB GET SELECT |
| CB.NMCODE | EOF | LISTVIEW GET SELECT | TAB GET TEXT |
| CB.NMHDR | EQV | LISTVIEW GET STATE | TAB INSERT PAGE |
| CB.NMHDR$ | ERASE | LISTVIEW GET STYLEXX | TAB RESET |
| CB.NMHWND | ERL | LISTVIEW GET TEXT | TAB SELECT |
| CB.NMID | ERL$ | LISTVIEW GET USER | TAB SET IMAGE |
| CB.WPARAM | ERR | LISTVIEW INSERT COLUMN | TAB SET IMAGELIST |
| CBOOL | ERRCLEAR | LISTVIEW INSERT ITEM | TAB SET TEXT |
| CBYT | ERROR | LISTVIEW RESET | TAB$ |
| CBYTE | ERROR$ | LISTVIEW SELECT | TALLY |
| CCUR | EVENT SOURCE | LISTVIEW SET COLUMN | TAN |
| CCUX | EVENTS | LISTVIEW SET HEADER | TCP ACCEPT |
| CDBL | EXE | LISTVIEW SET IMAGE | TCP CLOSE |
| CDWD | EXIST | LISTVIEW SET IMAGE2 | TCP LINE INPUT |
| CDWORD | EXIT | LISTVIEW SET IMAGELIST | TCP NOTIFY |
| CEIL | EXP | LISTVIEW SET MODE | TCP OPEN |
| CEXT | EXP10 | LISTVIEW SET OVERLAY | TCP PRINT |
| CFLT | EXP2 | LISTVIEW SET STYLEXX | TCP RECV |
| CHDIR | EXPORT | LISTVIEW SET TEXT | TCP SEND |
| CHDRIVE | EXTRACT | LISTVIEW SET USER | THREAD CLOSE |
| CHOOSE | EXTRACT$ | LISTVIEW SORT | THREAD CREATE |
| CHR | FASTPROC | LISTVIEW UNSELECT | THREAD GET PRIORITY |
| CHR$ | FIELD | LISTVIEW VISIBLE | THREAD RESUME |
| CHRBYTES | FILEATTR | LO | THREAD SET PRIORITY |
| CHRTOOEM | FILECOPY | LOC | THREAD STATUS |
| CHRTOOEM$ | FILENAME | LOCAL | THREAD SUSPEND |
| CHRTOUTF8 | FILENAME$ | LOCATE | THREADCOUNT |
| CHRTOUTF8$ | FILESCAN | LOCK | THREADED |
| CINT | FIX | LOF | THREADID |
| CLASS/END CLASS | FLUSH | LOG | TIME |
| CLIP | FONT END | LOG10 | TIMER |
| CLIP$ | FONT NEW | LOG2 | TIX |
| CLIPBOARD | FOR / NEXT | LOINT | TOOLBAR ADD BUTTON |
| CLNG | FOR EACH / NEXT | LONG | TOOLBAR ADD SEPARATOR |
| CLOSE | FORMAT | LOWRD | TOOLBAR DELETE BUTTON |
| CLS | FORMAT$ | LPRINT | TOOLBAR GET COUNT |
| CLSID | FRAC | LPRINT ATTACH | TOOLBAR GET STATE |
| CODEPTR | FRE | LPRINT CLOSE | TOOLBAR SET IMAGELIST |
| COLOR | FREEFILE | LPRINT FLUSH | TOOLBAR SET STATE |
| COMBOBOX ADD | FUNCNAME | LPRINT FORMFEED | TRACE |
| COMBOBOX DELETE | FUNCNAME$ | LPRINT$ | TREEVIEW DELETE |
| COMBOBOX FIND | FUNCTION / END FUNCTION | LSET | TREEVIEW GET BOLD |
| COMBOBOX FIND EXACT | GET | LSET$ | TREEVIEW GET CHECK |
| COMBOBOX GET COUNT | GET STR | LTRIM | TREEVIEW GET CHILD |
| COMBOBOX GET SELCOUNT | GET WSTR | LTRIM$ | TREEVIEW GET COUNT |
| COMBOBOX GET SELECT | GET$ | MACRO/END MACRO | TREEVIEW GET EXPANDED |
| COMBOBOX GET STATE | GET$$ | MAK | TREEVIEW GET NEXT |
| COMBOBOX GET TEXT | GETATTR | MAT | TREEVIEW GET PARENT |
| COMBOBOX GET USER | GETCOM | MAX | TREEVIEW GET PREVIOUS |
| COMBOBOX INSERT | GLOBAL | MCASE | TREEVIEW GET ROOT |
| COMBOBOX RESET | GLOBALMEM | MCASE$ | TREEVIEW GET SELECT |
| COMBOBOX SELECT | GRAPHIC ARC | ME | TREEVIEW GET TEXT |
| COMBOBOX SET TEXT | GRAPHIC ATTACH | MEMORY | TREEVIEW GET USER |
| COMBOBOX SET USER | GRAPHIC BITMAP END | MEMORY FILL | TREEVIEW INSERT ITEM |
| COMBOBOX UNSELECT | GRAPHIC BITMAP LOAD | MEMORY FILLS | TREEVIEW RESET |
| COMM | GRAPHIC BITMAP NEW | MENU ADD POPUP | TREEVIEW SELECT |
| COMM CLOSE | GRAPHIC BOX | MENU ADD STRING | TREEVIEW SET BOLD |
| COMM LINE | GRAPHIC CELL | MENU ATTACH | TREEVIEW SET CHECK |
| COMM LINE INPUT | GRAPHIC CELL SIZE | MENU CONTEXT | TREEVIEW SET EXPANDED |
| COMM OPEN | GRAPHIC CHR SIZE | MENU DELETE | TREEVIEW SET IMAGELIST |
| COMM PRINT | GRAPHIC CIRCLE | MENU DRAW BAR | TREEVIEW SET TEXT |
| COMM RECV | GRAPHIC CLEAR | MENU GET STATE | TREEVIEW SET USER |
| COMM RESET | GRAPHIC COLOR | MENU GET TEXT | TREEVIEW UNSELECT |
| COMM SEND | GRAPHIC COPY | MENU NEW BAR | TRIM |
| COMM SET | GRAPHIC DETACH | MENU NEW POPUP | TRIM$ |
| COMM TIMEOUT | GRAPHIC ELLIPSE | MENU SET STATE | TRY/END TRY |
| COMMAND | GRAPHIC GET BITS | MENU SET TEXT | TYPE SET |
| COMMAND$ | GRAPHIC GET CANVAS | METHOD / END METHOD | TYPE/END TYPE |
| CONTROL ADD | GRAPHIC GET CAPTION | METRICS | UBOUND |
| CONTROL ADD ANIMATE | GRAPHIC GET CLIENT | MID | UCASE |
| CONTROL ADD BUTTON | GRAPHIC GET CLIP | MID$ | UCASE$ |
| CONTROL ADD CHECK3STATE | GRAPHIC GET DC | MIN | UCODE$ |
| CONTROL ADD CHECKBOX | GRAPHIC GET LINES | MKBYT | UCODEPAGE |
| CONTROL ADD COMBOBOX | GRAPHIC GET LOC | MKBYT$ | UDP CLOSE |
| CONTROL ADD FRAME | GRAPHIC GET MIX | MKCUR$ | UDP NOTIFY |
| CONTROL ADD GRAPHIC | GRAPHIC GET OVERLAP | MKCUX | UDP OPEN |
| CONTROL ADD HEADER | GRAPHIC GET PIXEL | MKCUX$ | UDP RECV |
| CONTROL ADD HOTKEY | GRAPHIC GET POS | MKD$ | UDP SEND |
| CONTROL ADD IMAGE | GRAPHIC GET PPI | MKDIR | UNION |
| CONTROL ADD IMAGEX | GRAPHIC GET SCALE | MKDWD | UNLOCK |
| CONTROL ADD IMGBUTTON | GRAPHIC GET SCROLLTEXT | MKDWD$ | UNWRAP |
| CONTROL ADD IMGBUTTONX | GRAPHIC GET SIZE | MKE | UNWRAP$ |
| CONTROL ADD IPADDRESS | GRAPHIC GET STRETCHMODE | MKE$ | USING |
| CONTROL ADD LABEL | GRAPHIC GET TEXTALIGN | MKI$ | USING$ |
| CONTROL ADD LINE | GRAPHIC GET VIEW | MKL$ | UTF8TOCHR |
| CONTROL ADD LISTBOX | GRAPHIC GET WORDWRAP | MKQ$ | UTF8TOCHR$ |
| CONTROL ADD LISTVIEW | GRAPHIC GET WRAP | MKS | VAL |
| CONTROL ADD MONTHCAL | GRAPHIC IMAGELIST | MKS$ | VARIANT# |
| CONTROL ADD OPTION | GRAPHIC INKEY$ | MKWRD | VARIANT$ |
| CONTROL ADD PROGRESSBAR | GRAPHIC INPUT | MKWRD$ | VARIANT$$ |
| CONTROL ADD RICHEDIT | GRAPHIC INPUT FLUSH | MOD | VARIANTVT |
| CONTROL ADD SCROLLBAR | GRAPHIC INSTAT | MONTHNAME | VARPTR |
| CONTROL ADD STATUSBAR | GRAPHIC LINE | MONTHNAME$ | VERIFY |
| CONTROL ADD TAB | GRAPHIC LINE INPUT | MOUSEPTR | WAITKEY |
| CONTROL ADD TEXTBOX | GRAPHIC PAINT | MSGBOX | WAITKEY$ |
| CONTROL ADD TOOLBAR | GRAPHIC PIE | MYBASE | WHILE WEND |
| CONTROL ADD TRACKBAR | GRAPHIC POLYGON | NAME | WINDOW GET |
| CONTROL ADD TREEVIEW | GRAPHIC POLYLINE | NEWCOM | WINDOW SET |
| CONTROL ADD UPDOWN | GRAPHIC PRINT | NOT | WINMAIN |
| CONTROL DISABLE | GRAPHIC REDRAW | NUL$ | WORD |
| CONTROL ENABLE | GRAPHIC RENDER | OBJACTIVE | WRAP |
| CONTROL GET CHECK | GRAPHIC SAVE | OBJECT | WRAP$ |
| CONTROL GET CLIENT | GRAPHIC SCALE | OBJEQUAL | WRITE |
| CONTROL GET LOC | GRAPHIC SCALE PIXELS | OBJPTR | WRITE# |
| CONTROL GET SIZE | GRAPHIC SET AUTOSIZE | OBJRESULT | XOR |
| CONTROL GET TEXT | GRAPHIC SET BITS | OBJRESULT$ | XPRINT ARC |
| CONTROL GET USER | GRAPHIC SET CAPTION | OCT | XPRINT ATTACH |
| CONTROL HANDLE | GRAPHIC SET CLIENT | OCT$ | XPRINT BOX |
| CONTROL HIDE | GRAPHIC SET CLIP | OEMTOCHR | XPRINT CANCEL |
| CONTROL KILL | GRAPHIC SET FIXED | OEMTOCHR$ | XPRINT CELL |
| CONTROL NORMALIZE | GRAPHIC SET FOCUS | ON CALL | XPRINT CELL SIZE |
| CONTROL POST | GRAPHIC SET FONT | ON ERROR | XPRINT CHR SIZE |
| CONTROL REDRAW | GRAPHIC SET LOC | ON GOSUB | XPRINT CLOSE |
| CONTROL SEND | GRAPHIC SET MIX | ON GOTO | XPRINT COLOR |
| CONTROL SET CHECK | GRAPHIC SET OVERLAP | OPEN | XPRINT COPY |
| CONTROL SET CLIENT | GRAPHIC SET PIXEL | OPTION EXPLICIT | XPRINT ELLIPSE |
| CONTROL SET COLOR | GRAPHIC SET POS | OR | XPRINT FORMFEED |
| CONTROL SET FOCUS | GRAPHIC SET SCROLLTEXT | PARSE | XPRINT GET ATTACH |
| CONTROL SET FONT | GRAPHIC SET SIZE | PARSE$ | XPRINT GET CANVAS |
| CONTROL SET IMAGE | GRAPHIC SET STRETCHMODE | PARSECOUNT | XPRINT GET CLIENT |
| CONTROL SET IMAGEX | GRAPHIC SET TEXTALIGN | PATHNAME | XPRINT GET CLIP |
| CONTROL SET IMGBUTTON | GRAPHIC SET VIEW | PATHNAME$ | XPRINT GET COLLATE |
| CONTROL SET IMGBUTTONX | GRAPHIC SET VIRTUAL | PATHSCAN | XPRINT GET COLOR |
| CONTROL SET LOC | GRAPHIC SET WORDWRAP | PATHSCAN$ | XPRINT GET COLORMODE |
| CONTROL SET OPTION | GRAPHIC SET WRAP | PBLIBMAIN | XPRINT GET COPIES |
| CONTROL SET SIZE | GRAPHIC SPLIT | PBMAIN | XPRINT GET DC |
| CONTROL SET TEXT | GRAPHIC STRETCH | PEEK | XPRINT GET DUPLEX |
| CONTROL SET USER | GRAPHIC STYLE | PLAY | XPRINT GET LINES |
| CONTROL SHOW STATE | GRAPHIC TEXT SIZE | PLAY SOUND | XPRINT GET MARGIN |
| COS | GRAPHIC WAITKEY$ | PLAY WAVE | XPRINT GET MIX |
| CQUAD | GRAPHIC WIDTH | POKE | XPRINT GET ORIENTATION |
| CQUD | GRAPHIC WINDOW | PREFIX | XPRINT GET OVERLAP |
| CSET | GRAPHIC WINDOW CLICK | PRINT# | XPRINT GET PAGES |
| CSET$ | GRAPHIC WINDOW END | PRINTER$ | XPRINT GET PAPER |
| CSNG | GRAPHIC WINDOW HIDE | PRINTERCOUNT | XPRINT GET PAPERS |
| CSTR | GRAPHIC WINDOW MINIMIZE | PROCESS GET PRIORITY | XPRINT GET PIXEL |
| CULNG | GRAPHIC WINDOW NONSTABLE | PROCESS SET PRIORITY | XPRINT GET POS |
| CURDIR | GRAPHIC WINDOW NORMALIZE | PROFILE | XPRINT GET PPI |
| CURDIR$ | GRAPHIC WINDOW STABILIZE | PROGID$ | XPRINT GET QUALITY |
| CURSORX | GUID | PROGRESSBAR GET POS | XPRINT GET SCALE |
| CURSORY | GUIDTXT | PROGRESSBAR GET RANGE | XPRINT GET SELECTION |
| CVBYT | HEADER GET COUNT | PROGRESSBAR SET POS | XPRINT GET SIZE |
| CVCUR | HEADER GET ITEM | PROGRESSBAR SET RANGE | XPRINT GET STRETCHMODE |
| CVCUX | HEADER SEND | PROGRESSBAR SET STEP | XPRINT GET TEXTALIGN |
| CVD | HEADER SET ITEM | PROGRESSBAR STEP | XPRINT GET TRAY |
| CVDWD | HEX | PROPERTY GET / SET / END PROPERTY | XPRINT GET TRAYS |
| CVE | HEX$ | PUT | XPRINT GET WORDWRAP |
| CVI | HI | PUT STR | XPRINT GET WRAP |
| CVL | HIINT | PUT WSTR | XPRINT IMAGELIST |
| CVQ | HIWRD | PUT$ | XPRINT LINE |
| CVS | HOST ADDR | PUT$$ | XPRINT PIE |
| CVW | HOST NAME | QUAD | XPRINT POLYGON |
| CVWRD | IF | RAISEEVENT | XPRINT POLYLINE |
| CWORD | IF/END IF | RANDOMIZE | XPRINT PREVIEW |
| CWRD | IIF | READ | XPRINT PRINT |
| DATA | IMAGELIST ADD BITMAP | READ$ | XPRINT RENDER |
| DATACOUNT | IMAGELIST ADD ICON | REDIM | XPRINT SCALE |
| DATE | IMAGELIST ADD MASKED | REGEXPR | XPRINT SET CLIP |
| DAYNAME | IMAGELIST COUNT | REGISTER | XPRINT SET COLLATE |
| DAYNAME$ | IMAGELIST GET COUNT | REGREPL | XPRINT SET COLOR |
| DEC | IMAGELIST KILL | REM | XPRINT SET COLORMODE |
| DEC$ | IMAGELIST NEW | REMAIN | XPRINT SET COPIES |
| DECLARE | IMAGELIST NEW BITMAP | REMAIN$ | XPRINT SET DUPLEX |
| DECR | IMAGELIST NEW ICON | REMOVE | XPRINT SET FONT |
| DEF | IMAGELIST SET OVERLAY | REMOVE$ | XPRINT SET MIX |
| DEFBYT | IMP | REPEAT | XPRINT SET ORIENTATION |
| DEFCUR | IMPORT | REPEAT$ | XPRINT SET OVERLAP |
| DEFCUX | INCR | REPLACE | XPRINT SET PAGES |
| DEFDBL | INPUT FLUSH | RESET | XPRINT SET PAPER |
| DEFDWD | INPUT# | RESOURCE$ | XPRINT SET PIXEL |
| DEFEXT | INPUTBOX$ | RESUME | XPRINT SET POS |
| DEFINT | INSTANCE | RETAIN | XPRINT SET QUALITY |
| DEFLNG | INSTR | RETAIN$ | XPRINT SET STRETCHMODE |
| DEFQUD | INT | RETURN | XPRINT SET TEXTALIGN |
| DEFSNG | INTEGER | RGB | XPRINT SET TRAY |
| DEFSTR | ISFALSE | RIGHT | XPRINT SET WORDWRAP |
| DEFWRD | ISFILE | RIGHT$ | XPRINT SET WRAP |
| DESKTOP GET CLIENT | ISFOLDER | RMDIR | XPRINT SPLIT |
| DESKTOP GET LOC | ISINFINITE | RND | XPRINT STRETCH |
| DESKTOP GET PPI | ISINTERFACE | ROTATE | XPRINT STYLE |
| DESKTOP GET SIZE | ISMISSING | ROUND | XPRINT TEXT SIZE |
| DIALOG DEFAULT FONT | ISNORMAL | RSET | XPRINT WIDTH |

## Established keywords (mature in the official PB docs)

> These are the **148** keywords the coverage CSV labels `Established` — *mature in the official PB documentation*. That label is **not** a claim that upstream `benstopics/powerbasilisk` implemented them, and this project does not publish a count of upstream's own keyword set. The next section lists the 8 keywords whose implementation this project completed or corrected.

| Keyword | Keyword | Keyword | Keyword | Keyword |
|---------|---------|---------|---------|---------|
| INTERFACE / END INTERFACE (DIRECT) | INTERFACE/END INTERFACE (IDBIND) |  |  |  |


## Upstream keywords improved by this project (8)

> These 8 keywords came from upstream, but this project fixed or completed their implementation to match real PowerBASIC behavior. They are counted in the upstream table above; the fix itself is this project's contribution.

| Keyword | What this project improved |
| --- | --- |
| `CINT / CLNG` | Banker's rounding (ties-to-even) via llvm.nearbyint.f64, matching PB semantics; fixed l5 test expectation. |
| `CVD / CVS` | Read bytes as binary doubles/singles instead of VAL() text semantics (was wrong for packed strings). |
| `LEN` | Honor the 4-byte BSTR length prefix so binary strings (e.g. MKD$) report correct byte length. |
| `OPEN` | OPEN FOR BINARY no longer truncates an existing file (open r+b first, fall back to w+b). |
| `INPUT#` | Strip CSV double-quotes per PB semantics when reading files written by WRITE#. |
| `CHR$` | Multi-argument form CHR$(a,b,c) concatenates one byte per argument (CHR$(13,10)=CR+LF). |
| `RND` | Bare form RND (no parentheses) works like RND(); seeded random double in [0,1). |
| `PRINT` | Console output flushed immediately after each line (visible under redirection / on abort). |

## Known Limitations and Platform Boundaries

The statement catalogue in `docs/statement-coverage.csv` is the current source of
truth: 954 rows.  Of the 922 official PB/Win keywords, 920 are **Implemented**
and 2 are **Established** (documented PB behaviour that has no separate runtime
path); the remaining 32 rows are fork extensions.  No official PB/Win statement
or function-class keyword listed in that catalogue is still deferred, and no row
is **Not implemented**.  In particular, `ON ERROR GOTO`, the DDT GUI
family (`DIALOG`/`CONTROL`/`MENU`/`TOOLBAR`/`STATUSBAR`/`COMBOBOX`/`LISTBOX`/
`TREEVIEW`/`LISTVIEW`/`XPRINT`), `LBOUND`/`UBOUND`, `FRAC`, `NUL$`, `TAB$`,
`COMMAND$`, `ENVIRON$`, `THREADID`, `MCASE$`, `FORMAT$`, `USING$`, `CALLSTK$`,
`FUNCNAME$`, `INPUTBOX$`, `GUID$`/`GUIDTXT$`, `CLSID$`/`PROGID$`, `ARRAYATTR`,
`ENUM`, `UNION`, `FASTPROC`, `PROPERTY`, `FOR EACH`, and the `OBJ*` family are
implemented and covered by examples or batch probes.

Remaining boundaries are platform / environment constraints, not missing
statements:

- **Android ARM64 execution**: both `arm64-v8a` and `x86_64` APKs are built and
  statically verified, but this machine has only an x86_64 Android 15 emulator.
  ARM64 APKs have not been run on a real ARM64 device or image.  Android also
  has no GUI/COM/GDI/menu/printer/serial implementation, no 32-bit
  (`armeabi-v7a`/`x86`) runtime baseline, and `TCP NOTIFY` has no window message
  pump on Android.
- **PB/CC differential testing**: the 381-row PB/CC subset is 379 Implemented +
  2 Established, and the Windows console matrix passes on both x64 and i686.
  No PB/CC compiler is installed on this machine, so PB/CC results are validated
  against the CHW documentation and this project's own console regression,
  not by a live PB/CC side-by-side run.
- **GUI pixel comparison**: the 98-sample PBWin10 dual-compile matrix is used for
  visual regression.  Remaining differences are limited to DWM/theme rendering
  (title bars, button theming, edit-control borders); statement-level behaviour,
  layout, graphics, and menu structure are compared separately.  Pixel identity
  is not claimed for OS-themed non-client areas.
- **Runtime string ownership**: dynamic-string assignment follows PB pointer
  semantics.  Rewrite helpers that assign a fresh BSTR (`GET$`/`GET$$`,
  `LSET`/`RSET`, `CSET`, and the other dynamic-assignment paths) intentionally
  do not free a previous destination that may point at a codegen string
  constant or a malloc-backed buffer.  Pathological loops that repeatedly
  overwrite the same destination can therefore retain memory.  This is a
  deliberate safety trade-off (freeing a constant or foreign allocation would
  corrupt the heap); it is not a data-corruption path.
- **Debug APKs**: the Android demo suite is debug-signed for local testing.
  Distribution requires a release keystore.

---

## Comparison videos

The same PowerBASIC source, compiled twice: PB/Win 10 on the left and PB64Basic on the right. Direct MP4 downloads from GitHub Releases.

| Video | Covers | Captures | Length |
|---|---|---|---|
| [Batches 1-8 retrospective](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.224/pb64basic-vs-pbwin10-batch1-8.mp4) | First eight Gary Beene batches; 401 selected sources. Batches 1-2 are the source-only foundation; batches 3-7 are each batch's recorded close-out; batch 8 is the v0.2.221 re-run. | 8 batches | 63 s |
| [Batch 8 initial run](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.218/pb64basic-vs-pbwin10-batch8.mp4) | 50 samples on v0.2.218; superseded by the Batch 8 re-run below. | 50/50 identical | 55 s |
| [Batch 8 re-run](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.221/pb64basic-vs-pbwin10-batch8upg.mp4) | 50 samples on v0.2.221. | 50/50 identical | 52 s |
| [Batch 9](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.220/pb64basic-vs-pbwin10-batch9.mp4) | 50 fresh samples on v0.2.220. | 40 identical / 4 near / 5 diff / 1 skipped | 83 s |
| [Batch 10](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.224/pb64basic-vs-pbwin10-batch10.mp4) | 50 fresh samples on v0.2.224. | 41 identical / 6 diff / 3 skipped | 61 s |
| [Batch 11](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.242/pb64basic-vs-pbwin10-batch11.mp4) | 50 fresh samples on v0.2.242. | 50/50 identical | 53 s |
| [Batch 12](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.244/pb64basic-vs-pbwin10-batch12.mp4) | 50 fresh samples on v0.2.244. | 42 identical / 1 near / 7 diff | 54 s |
| [Batch 13](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.249/pb64basic-vs-pbwin10-batch13.mp4) | 50 fresh samples on v0.2.249. | 45 identical / 3 near / 1 diff / 1 console-only | 48 s |
| [Batch 14](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.253/pb64basic-vs-pbwin10-batch14.mp4) | 50 fresh samples on v0.2.253; final semantics after the v0.2.254 re-audit. | 48 identical / 1 PB64-only / 1 console-only (v0.2.253 report: 46 / 3 / 1) | 42 s |
| [Batch 15](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.261/pb64basic-vs-pbwin10-batch15.mp4) | 50 fresh samples on v0.2.261; final semantics after the 0010/0372 fixes. | 45 identical / 1 near (0.095%) / 3 no-pair / 1 x86-only | 43 s |
| [Batch 16](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.263/pb64basic-vs-pbwin10-batch16.mp4) | 50 fresh samples on v0.2.263; this video records the initial batch16 run, before the v0.2.265 close-out. | 47 identical / 3 near (0.858% / 0.812% / 0.007%) / 0 diff / 0 no-pair | 49 s |
| [Batch 17](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.268/pb64basic-vs-pbwin10-batch17-v0.2.268.mp4) | 50 fresh samples on v0.2.268; final semantics after the 0902/0208/0387/1207 close-out. | 41 identical / 0 near / 0 diff / 9 no-pair | 49 s |
| [Batch 18](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.273/pb64basic-vs-pbwin10-batch18-v0.2.273.mp4) | 50 fresh samples on v0.2.273; statement-level TO targets, built-in equate aliases, DIALOG NEW parents and the ListView icon fallback. | 40 identical / 4 near / 1 diff / 5 no-window | 49 s |
| [Batch 26](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.303/pb64basic-vs-pbwin10-batch26-v0.2.303.mp4) | 50 fresh samples on v0.2.303; 1635 Placement II and 0114 Desktop Shortcut now pixel-identical. | 46 identical / 2 nondeterministic / 1 environment_diff / 1 windowless semantic equivalent | 69 s |
| [Batch 27](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.304/pb64basic-vs-pbwin10-batch27-v0.2.304.mp4) | 50 fresh samples on v0.2.304; COM BYVAL numeric ABI (1491), captionless WS_BORDER PIXELS frame (1633), GRAPHIC GET CLIENT on a memory bitmap (1101), initial focus preservation (0570/0580). | 42 identical / 5 environment_diff / 2 windowless semantic equivalent / 1 nondeterministic | 70 s |
| [Batch 28](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.305/pb64basic-vs-pbwin10-batch28-v0.2.305.mp4) | 36 fresh PB/Win 10-compilable samples on v0.2.305; FOR EACH over late-bound COM collections (0291), implicit suffix variable in DIALOG DOEVENTS TO (1479), plus PB-Maze root causes. | 22 identical / 1 near / 11 environment_diff / 1 windowless semantic equivalent / 1 unsupported source | 87 s |
| [Batch 32](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.310/pb64basic-vs-pbwin10-batch32-v0.2.310.mp4) | 50 fresh gsfsoftware/Tutorials samples on v0.2.310; MAT matrix algebra, whole-array file I/O, UDT comparisons, thread-safe TXT.PRINT, status bar and edit/tooltip drawing. | 35 identical / 2 near / 8 nondeterministic / 3 pb64_extra / 1 environment_diff / 1 source_oob | 81 s |
| [Batch 38](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.326/pb64basic-vs-pbwin10-batch38-v0.2.326.mp4) | 50 fresh samples (45 gsfsoftware/Tutorials + 5 Jose Roca forum Petzold) on v0.2.326; compiler resource-base fix and 64-bit MLG look-and-feel parity. | 16 identical / 17 near / 5 MLG look-and-feel residual / 3 nondeterministic / 5 semantic no-window / 3 DLL-only / 1 upstream typo | 40 s |
| [Batch 37](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.317/pb64basic-vs-pbwin10-batch37-v0.2.317.mp4) | 50 fresh gsfsoftware/Tutorials samples on v0.2.317; batch 37 validation sweep (no compiler or runtime source change; MLG.SLL / MLG.DLL x86 boundaries, RMChart i686 witnesses). | 11 identical / 14 near / 5 nondeterministic / 3 environment_diff / 2 PB/DLL array and string-ABI / 1 no-window / 1 source_oob / 2 DLL-only / 11 compile_failed | 76 s |
| [MLG 64-bit](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.319/pb64basic-mlg-64bit-v0.2.319.mp4) | MLG for PB64Basic on v0.2.319: clean-room MLG.dll / MLG.SLL, the 46 GSFSoftware MLG demos on x64, and the feature tour. | 31 grid / 2 CSV dialog / 7 config check / 6 CDEF check | 66 s |

### Defect evidence videos

These are not side-by-side comparisons. Each one records one defect and the captured output of its fix.

| Evidence video | Covers | Captures | Length |
|---|---|---|---|
| [v0.2.259 CQUD fix](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.259/pb64basic-v0.2.259-cqud-fix.mp4) | `CQUD()` on a `DWORD` member-array element, x64 and i686, captured from the released binaries. | `4232428902` plus the 7-limb carry chain, `FAILURES: 0` on both targets | 39 s |

All videos are 1920x1080 H.264 MP4. Same-name duplicate assets are linked to the newest release: `pb64basic-vs-pbwin10-batch12.mp4` is attached to both v0.2.243 and v0.2.244, and the v0.2.244 copy is linked above. Batch 8 initial (55 s) and Batch 8 re-run (52 s) are different runs, so both are listed. Batch 9's skipped sample is documented in its release notes; batch 10's three skipped samples and six diff pairs, batch 12's one near and seven diff pairs, batch 13's three near / one diff / one console-only sample, batch 14's former three near samples (two caret artifacts now identical, one PB64-only bitmap) plus one console-only sample and its archived runtime gaps, batch 15's one near / three no-pair / one x86-only sample, batch 16's initial three near samples (later closed to 49 identical / 1 PB64-only / 0 near under v0.2.264-v0.2.265), and batch 17's nine no-pair samples are documented in `CHANGELOG.md` and the release notes. Batches 1-2 are not claimed as pixel-proven because no standalone pixel-pair set is stored in this repository.

## Credits & License

Original project and code: [Ben Ward (benstopics)](https://github.com/benstopics)
— see upstream `LICENSE`.

This enhanced branch is maintained by **HANLOKESU**, with AI assistance from
**Doubao**. The enhancements are additive and do not remove any upstream
copyright notice.

Licensed under the **Apache License 2.0**. See the `LICENSE` file (from
upstream) for the full license text.

---

## Disclaimer

This is a community enhancement of an open-source project. PowerBASIC is a
trademark of its respective owner; this project is not affiliated with or
endorsed by the PowerBASIC company.

---

## Changelog
### v0.2.327 (2027-01-02)

**WinExtra.inc menu constants completed (BBS topic 37)**: the PB64Basic overlay now defines the menu item flags and state constants that Windows API Headers III v1.07 leave commented out, so existing PowerBASIC menu code using `%MF_*` and `%MFS_*` compiles without unknown-equate errors.

- **Header update**: `include\PB64Basic\WinExtra.inc` now provides `%MF_ENABLED`, `%MF_GRAYED`, `%MF_DISABLED`, `%MF_CHECKED`, `%MF_UNHILITE`, `%MF_HILITE`, and the corresponding `%MFS_*` aliases including `%MFS_DEFAULT`. Values follow WinUser.h; the include guard and existing definitions remain.
- **Compatibility**: no compiler, runtime, IDE, or statement coverage change; programs that do not include `WinExtra.inc` are unaffected. Existing installations keep their customized `WinExtra.inc` and receive new definitions during setup upgrade.
- **Verification**: `examples\batch534_test.bas` includes `WinExtra.inc` directly, checks the constant values on x86_64 and i686, and prints `BATCH534=ok FAILURES:0`; release packaging and fresh-download ZIP verification confirm the updated header is present.
- **Boundary**: this is a header-overlay correction only; no new Windows API implementation or runtime behavior is claimed.

### v0.2.326 (2027-01-02)

**Batch 38 validation sweep and MLG 64-bit paint parity**: this release records 50 fresh PowerBASIC samples (45 from `gsfsoftware/Tutorials`, 5 José Roca forum Petzold samples), keeps every original BAS unchanged, and improves the compiler and bundled MLG control found during the three-layer compile/runtime/semantic comparison. Final reviewed outcomes: **16 identical, 17 near, 5 MLG look-and-feel residual, 3 nondeterministic, 5 semantic-equivalent no-window, 3 DLL-only, 1 upstream missing-DLL typo**. The five `diff` cases are MLG Workbook/Printing samples with remaining border/tab-bar raster differences, documented rather than claimed pixel-identical.

- **Compiler preprocessor**: `#RESOURCE` and manifest paths now resolve relative to the directory of the top-level `.bas` project file, even when the directive is expanded from an `#INCLUDE`d library in another folder. Explicit `#LINK "MLG.SLL"` overrides are redirected by basename to the shipped 64-bit MLG so a 32-bit vendor SLL cannot be picked up accidentally.
- **MLG 64-bit clean-room control** (`MLG.dll` / `MLG.SLL`, rebuilt): fixed cell format override detection so an all-zero override no longer wipes column alignment; centered ID columns, restored row numbers when `/a2` is used, aligned info-bar height/text, redrew the tab strip and arrow buttons, restored the native checkbox drawing, and drew the active-cell border. Samples 028/030 improved from 17.9%/28.9% at the start of the investigation to 3.208%/3.631%; sample 047 became pixel-identical.
- **Batch 38 evidence MP4**: the batch 38 evidence MP4 (1,550,874 bytes, 1920x1080, 15 fps, 40.27 s) shows the title, reviewed outcome table, nine real PB64Basic vs PB/Win 10 screenshot pairs and the boundary statement. It is the second asset on the v0.2.326 GitHub Release.
- **Verification**: `examples\batch533_test.bas` prints `BATCH533=ok FAILURES:0` on x86_64 and i686; `verify_coverage_docs.py` remains 37 checks / 0 failures; release packaging, fresh-download ZIP smoke test and independent online readback verify the hashes.
- **Boundary**: MLG is a clean-room API-compatible 64-bit implementation, not the original vendor binary; five Workbook/Printing samples still show MLG tab-bar/border look-and-feel raster differences (6.959%-26.624%). Android was not rebuilt or retested; the standalone IDE is not a claim of 100% JK-IDE equivalence.

### v0.2.325 (2027-01-01)

**DDT Visual Designer demo video and 44-video gallery**: this release adds the requested 56-second demo of the standalone PB64Basic IDE DDT Visual Designer and updates the sticky Video Gallery to 44 videos with a short description for every entry. It is a video, documentation and verification release; compiler, runtime and IDE behavior are unchanged from v0.2.324.

- **DDT demo video**: `PB64Basic-IDE-DDT-Designer-demo.mp4` (1,271,991 bytes, 1280x900, 30 fps, 55.97 s) shows a Customer Entry dialog built with all 11 control types, property editing, moving and resizing, undo/redo, `.pbdesign` save and PowerBASIC DDT source generation into the editor. The MP4 is the second asset on the v0.2.325 GitHub Release.
- **Video Gallery**: the BBS Video Gallery (topic 24, post 26) now lists 44 MP4 downloads, each with a short description checked against its title card or frames. All videos stay on GitHub Releases; no video or attachment is stored on the BBS server.
- **Generated source check**: the IDE-generated `customer_entry.bas` with 11 DDT controls was compiled and launched on x64 through `compile.bat` (ABI port of the dialog handle) and on i686 from the unmodified generated source; both showed the `Customer Entry` dialog and exited with code 0 after WM_CLOSE. The x64-ported copy is not intended for i686.
- **Verification**: `examples\batch532_test.bas` prints `BATCH532=ok FAILURES:0` on x64 and i686; coverage documentation remains at 954 rows / 920 implemented / 2 established / 922 available / 32 fork extensions with `verify_coverage_docs.py` 37 checks and 0 failures; release packaging and fresh download readback verify the ZIP and MP4 hashes.
- **Boundary**: the DDT designer covers the documented 11-control set, not every JK_VD property or wizard; the IDE is not a claim of 100 percent JK-IDE equivalence, and native PB64Basic source-level step debugging remains unimplemented.

### v0.2.324 (2027-01-01)

**PB64Basic IDE intelligent completion and snippets**: the editor now opens a ranked, non-focus-stealing completion popup while typing and expands structured PowerBASIC skeletons. This is an IDE-only release; the compiler and runtime behavior are unchanged from v0.2.323.

- **Typing completion**: after two identifier characters the popup offers matching keywords, directives, multi-word statements, snippets, procedure symbols and document identifiers. Typing `fu` puts `FUNCTION` first; typing `for` puts the `FOR ... NEXT` snippet first. Use Up/Down to choose, Enter or Tab to accept, Esc to close, and Ctrl+Space to open completion manually.
- **Vocabulary**: 586 single-token keywords and directives, 514 multi-word statements and 13 snippets (`FOR`, `FOR EACH`, `IF`, `SELECT CASE`, `WHILE`, `DO`, `FUNCTION`, `SUB`, `PBMAIN`, `TYPE`, `CLASS`, `TRY`, `WITH`). Parser-internal underscore names are excluded, and real forms such as `GRAPHIC CIRCLE`, `MEMORY FILL` and `XPRINT GET COLOR` are included.
- **Indentation and context**: snippets expand with the current line indent and place the caret in the body. Completion stays closed inside strings, apostrophe and REM comments, and inline assembly lines; Backspace refreshes or closes the popup.
- **Verification**: 11 IDE core tests, real Tk GUI integration, x64/i686 build-run-input, six-build three-target project integration, frozen `PB64BasicIDE.exe` rebuild with completion assertions in its smoke test, `examples\batch531_test.bas` x64/i686 self-check, and release-ZIP verification.
- **Boundary**: completion is local vocabulary and symbol matching, not a semantic language server. Native PB64Basic source-level step debugging remains not implemented, and no claim of 100 percent JK-IDE equivalence is added.

### v0.2.323 (2027-01-01)

**PB64Basic IDE name change**: the independent IDE is now **PB64Basic IDE**, installed as `pb64basic_ide\PB64BasicIDE.exe`. This removes the case-insensitive filename collision with the separate PBasic64 project's `pb64ide.exe`. The frozen single-EXE design, editor, Output panel, project builds, DDT designer, Android build commands and compiler targets are unchanged; JK-IDE is still not modified or replaced.

- **Renamed package**: application title, window title, setup.bat prompt, Desktop and Start Menu shortcuts, config file `PB64BasicIDE.ini`, `PB64BasicIDE_DATA_DIR`, print file prefix, build spec and frozen executable (`dist\PB64BasicIDE.exe`) all use the new name.
- **No old-name alias**: the release package and installed layout ship no old `pb64ide` folder and no old `PB64IDE.exe`. The Python package folder is `pb64basic_ide` because Python import names cannot contain a hyphen.
- **Docs and offline help**: README, docs/INDEX.md, the IDE guide, compatibility matrix, useful links, CHANGELOG and the rebuilt `jkide\PB64Basic.chm` guide topic point to the new names. Historical v0.2.322 notes remain as released.
- **Verification**: IDE core and GUI integration tests, frozen EXE smoke test, three-target project builds, full x64 and i686 compile-all (599 compiled ok / 0 failed on each target), x64 headless regression (435 compiled ok / 0 failed; 431 ran ok, 4 no-exe), `examples\batch530_test.bas` x64 and i686 self-check (`BATCH530=ok FAILURES:0`), setup.bat installation, and 83 release-ZIP checks with zero failures.
- **Boundary**: this is a naming and packaging release; compiler and runtime behavior is unchanged from v0.2.322. Native PB64Basic source-level step debugging remains not implemented, and no claim of 100 percent JK-IDE equivalence is added.

### v0.2.322 (2027-01-01)

**Independent PB64Basic IDE and interactive console fixes**: the release now includes `pb64ide\PB64IDE.exe`, a frozen Windows development environment that needs no customer Python installation. It provides multi-tab PowerBASIC editing, projects, visible Output, interactive program input, external tools, an independent visual DDT designer, and Windows/Android build commands. `setup.bat` offers optional Desktop and Start Menu shortcuts without modifying or replacing JK-IDE.

- **Editing and files**: GBK/UTF-8 BOM and CRLF preservation, syntax highlighting, line numbers, folding, zoom, split views, find/replace, Find in Files, Codefinder, TODOs, bookmarks, session restore, recent files, disk-change checks, file operations, templates and printing.
- **Projects and builds**: new/import/from-folder projects and persistent `.pbproj` files; PB64Basic x64/i686, original PBWin, optional PBXB64, current-file all-target builds and project-wide x64/i686/PBWin builds; Android ARM64, x86_64, dual-ABI APK and configured install/run commands.
- **Output and interaction**: clickable diagnostics, streaming stdout/stderr, Send input, Stop, and a DBWIN/OutputDebugString viewer. Ordinary console PRINT and INPUT/LINE INPUT prompts now follow redirected stdout/stdin instead of bypassing an IDE pipe through `CONOUT$`/`CONIN$`; an attached console screen buffer stays synchronized for CLS/LOCATE/CURSORX/CURSORY, and comma and semicolon prompt separators are accepted.
- **No-argument `compile.bat` fixed**: output paths now come from the effective source after the default is applied. Double-clicking the batch builds `examples\hello_x64.exe` instead of trying the invalid empty-argument target `\_x64.exe`; the release-ZIP verifier runs this exact path.
- **Persistent Clang PATH fixed**: setup previously changed only its own process PATH, so a later terminal could not find Clang. It now also updates the per-user PATH without duplicates and broadcasts the environment change. An isolated test verified first write, idempotency and paths containing spaces, then restored its test variable.
- **Visual DDT designer**: 11 control types, property editing, move/resize, delete, undo/redo, unsaved-change protection, `.pbdesign` save/open and editable DDT source generation. Generated source has compile coverage on x64 and i686.
- **Android codegen**: non-x86 targets use double-precision libm helpers instead of emitting x87-only EXT helpers and FPU initialization assembly; Windows x64/i686 retain the x87 path. ARM64, x86_64 and dual-ABI APK builds are verified, without claiming device execution.
- **Installation and help**: the frozen IDE, installer, JK-IDE-style README, useful-links guide and detailed compatibility matrix are packaged. The offline CHM now contains 986 topic pages plus an index, including a PB64Basic IDE guide. Release paths are resolved dynamically from the installation root.
- **Verification**: IDE core and GUI integration tests, real x64/i686 compile-run-input tests, three-target project builds, designer dual-target compilation, a complete setup.bat installation, and 81 release-ZIP checks with zero failures. The final Android ARM64 plus x86_64 APK contains both native libraries. `examples\batch529_ide_test.bas` passes on x64 and i686. A 40-second recorded IDE demonstration ships as a separate release asset.
- **Boundary**: native PB64Basic source-level step debugging is not implemented. Proprietary JK-BASIC/JKB compilation, JK-IDE plugin binary compatibility and proprietary JK_VD behavior are not reproduced. The detailed matrix identifies other exact UI differences instead of claiming 100 percent JK-IDE equivalence.

### v0.2.321 (2026-12-30)

**zSpinPB10 and PBUtils 64-bit clean-room SLLs and x64 auto-redirect**: PB64Basic now ships `zspin\zSpinPB10.sll` (clean-room replacement for GSFSoftware's spinner SLL) and `pbutils\PBUtils.sll` (clean-room replacement for GSFSoftware's message-box helper), so the `Windows_Splash_Screens_part1` and `Projects_MsgBox_part3` PowerBASIC tutorials compile and run unchanged on x64. On x64 a bare `#LINK "zSpinPB10.sll"` resolves to `zspin\zSpinPB10.sll` and a bare `#LINK "PBUtils.SLL"` resolves to `pbutils\PBUtils.SLL`.

- **zSpin bundle (`zspin\`)**: `zSpinPB10.sll` (24,436 bytes, exports `ZSPINNERINIT`, `ZSPINNERCLOSE`, carries a `PB64_LINK_PROTO` block so `#LINK` alone supplies the prototypes), clean-room `zSpinPB10_body.bas` / `zSpinPB10_SLL.bas`, a synthetic four-frame 32x32 `demo.ski`, and `README.md` with file sizes and SHA256.
- **Auto-redirect**: `pbcompiler\src\main.rs` x64 resolve override adds `zSpinPB10.sll -> zspin\zSpinPB10.sll` and `PBUtils.sll -> pbutils\PBUtils.SLL` beside the existing `rmchart.inc`, `MLG.SLL` and `MLG.DLL` entries. Explicit paths are never redirected; i686 builds keep the original 32-bit ZE SLLs.
- **Runtime behavior**: reads the 8-byte `.ski` header (`width`, `height`, `version`), decompresses the LZNT1 payload to straight-alpha BGRA, converts to premultiplied alpha, shows a topmost layered `ZSPINNER` popup centered on the parent window's rectangle (or primary screen when `hParent = 0`), and advances one frame every 75 ms on the caller's timer pump. `ZSPINNERINIT` returns 1 on success, 0 on failure; `ZSPINNERCLOSE` is idempotent. `flags` is accepted and ignored, as the tutorial passes 0.
- **Verified**: the original GSFSoftware `Windows_Splash_Screens_part1` (v030) tutorial compiles unchanged on x64 through the redirect and ran the complete UI flow (gear01 209x209 spinner, First Dialog, loading 150x150 spinner, close, Finished message box), matching the PB/Win 10 32-bit run. Captured frames matched the original `.ski` sprites with 0.0 mean error: gear01 3/3, wait 8/8, loading 10/10. `examples\batch527_zspin_test.bas` is the headless self-check (`BATCH527=ok FAILURES:0` on x64; i686 prints a skip line).
- **Docs**: new README section `zSpinPB10 with PB64Basic` before `JK-IDE Integration and PB64Basic Help`, a nav entry, a new `Spinners and splash screens` entry in `docs\INDEX.md`, a zSpinPB10 notice in `THIRD-PARTY-NOTICES.md`, and original GSFSoftware tutorial links (no third-party `.bas`, `.ski` or 32-bit SLL redistributed).
- **Scope**: clean-room implementation of the two exports, verified on `.ski` version-1 assets; header version read but not rejected; one spinner active at a time; the caller must keep pumping messages while the spinner is shown. PB64Basic i686 does not parse the original ZE-format 32-bit SLL prototype block; use PB/Win 10 for a 32-bit build of the tutorial, or PB64Basic x64 with the bundled SLL.
- **PBUtils bundle (`pbutils\`)**: `PBUtils.sll` (1,413,736 bytes, exports `PBMsgbox` and `PBRemoveString`, carries a `PB64_LINK_PROTO` block so `#LINK` alone supplies both prototypes), clean-room `PBUtils_body.bas` / `PBUtils_SLL.bas`, and `README.md` with API, file sizes, SHA256 and tutorial links. No original `PBUtils.bas`, `PBUtils.inc`, `PBUtils.dll`, `PBUtils.sll` or tutorial icons are redistributed.
- **PBUtils behavior**: `PBMsgbox` shows a `PBWIN_DLG_CLASS` dialog with pipe-delimited buttons (IDs 1001+), label/icon/RichEdit controls, `&` accelerators stripped from the clicked caption, optional read-only `RichEdit20A` hyperlink opened with `ShellExecute`, default index 0/out-of-range behavior matching the original tutorial; `PBRemoveString` returns `REMOVE$(s, c)`. The SLL carries the four resource icon names `PBCritical`, `PBInformation`, `PBQuestion`, `PBExclamation` supplied by the host's `PBUtils.inc`.
- **PBUtils verified**: the original `Projects_MsgBox_part3` tutorial copied without `PBUtils.sll` compiled unchanged on x64 through the bare `#LINK "PBUtils.SLL"` redirect and run; its dialog geometry, label/buttons/URL text and `Delete` / `Keep` / `Archive` return values matched PB/Win 10. `examples\batch528_pbutils_test.bas` is the self-check (`BATCH528=ok FAILURES:0` on x64; i686 prints a skip line), covering `PBRemoveString`, invalid-argument returns and two real dialogs closed from a worker thread.
- **PBUtils scope**: this release covers the `PBUtils.SLL` static-link route (`Projects_MsgBox_part3`); `Projects_MsgBox_part1`, `part2` and `WindowsCompiler_Part29` call `IMPORT "PBUtils.DLL"` directly and are not changed by the redirect. Use the original 32-bit DLL with a 32-bit compiler for those, or the SLL route on x64; no x64 `PBUtils.dll` is shipped. The dialog is API-compatible, not pixel-identical, and shows a placeholder icon if the host lacks the four icon resources.
- **Docs**: new README sections `zSpinPB10 with PB64Basic` and `PBUtils with PB64Basic` before `JK-IDE Integration and PB64Basic Help`, nav entries, new `Spinners and splash screens` and `Dialogs and message boxes` entries in `docs\INDEX.md`, zSpinPB10 and PBUtils notices in `THIRD-PARTY-NOTICES.md`, and original GSFSoftware tutorial links (no third-party `.bas`, `.ski`, `.inc`, icons or 32-bit binaries redistributed).

### v0.2.320 (2026-12-30)

**Varargs call fix (BBS topic 23) and 64-bit RMChart/MLG auto-redirect**: two changes for existing PowerBASIC source. The compiler now passes `OPTIONAL BYREF ANY` varargs the way PB/Win 10 does, and x64 builds automatically find the bundled RMChart and MLG files without editing source paths.

- **BBS topic 23 root cause**: a bare `ANY` parameter (written without `AS`, as in `OPTIONAL BYREF ANY`) was parsed as a real `VARIANT`. A call-site scalar then became a 16-byte VARIANT container, so a `wsprintfA` call took 63 stack slots (`add esp, 252`) instead of 18 slots (72 bytes).
- **Call fix**: `BYVAL` on an `ANY` parameter now passes one pointer-width slot; an omitted optional `ANY` pushes a zero slot, matching the PB/Win 10 gold build (its `VarArgDemo` disassembly shows `push 0` and `add esp, 0x40`).
- **64-bit RMChart and MLG auto-redirect**: on an x64 build, a bare `#INCLUDE "rmchart.inc"` reads `rmchart\rmchart.inc`, a bare `LIB "RMCHART.DLL"` links `rmchart\RMCHART.dll`, a bare `LIB "MLG.DLL"` links `mlg\MLG.dll`, and a bare `#LINK "MLG.SLL"` links `mlg\MLG.SLL` from the installed PB64Basic folder. Explicit paths with a drive or slash are never redirected, and all i686 builds keep using the user's own 32-bit files.
- **Runtime fallback**: if the packaged DLL path no longer exists when the EXE runs (for example after moving the EXE to another machine), the runtime retries the DLL by bare file name, so a copy beside the EXE still loads.
- **Self-check**: `examples\batch526_vararg_any_test.bas` compiles and runs headless on x64 and i686 with `FAILURES: 0`; it covers the original `wsprintfA` demo, negative and `%lu` values, `STRPTR` and all 16 optional slots.
- **Verified**: the original `VarArgDemo.bas` compiles on x64 and i686 and shows identical output; the i686 stack cleanup is 72 bytes. Existing RMChart and MLG samples compile unchanged through the redirect, and the full x64/i686 example suites pass.
- **Docs**: README sections for RMChart and MLG now describe the automatic x64 lookup and the runtime fallback.

### v0.2.319 (2026-12-30)

**MLG 64-bit clean-room control (DLL + SLL)**: PB64Basic now ships `mlg\MLG.dll`, `mlg\MLG.SLL` and `mlg\MLG.lib`, an x64 replacement for MyLittleGrid (`MYLITTLEGRID`) built from the public `MLG.INC` declarations. Existing PowerBASIC source that includes its own `MLG.INC` compiles unchanged for x64, on both the run-time DLL route and the static SLL route.

- **MLG bundle (`mlg\`)**: `MLG.dll` and `MLG.SLL` with the same 15 exports - the 14 names the vendor `MLG.DLL` exports (`MLG_INIT`, `MLG_INITEX`, `MLG_GET`, `MLG_GETZ`, `MLG_GETEX`, `MLG_PUT`, `MLG_PUTZ`, `MLG_PUTEX`, `MLG_ARRAYREDIM`, `MLG_ARRAYREDIMZ`, `MLG_CREATE`, `MLGHSIZERPROC`, `MLGVSIZERPROC`, `MLGTABPROC`) plus `MLG_SETPROPERTY` from `MLG.INC` - an import library, clean-room source and `README.md` with file sizes and SHA256.
- **Message coverage**: all 201 command-message and notification constants defined in `MLG.INC` are handled, across 122 distinct message cases; the 54 further names in the author's help are `wParam`/`lParam` selectors, not messages. Implemented areas include cell get/put and bulk arrays, column formats, headers, grid lines, splitters, wheel, block and multi-selection, edit-in-place with undo, text and numeric sort, save/load, printing with margins and preview, worksheets and workbook properties, and all seven callbacks.
- **Splitters**: `%MLG_SHOWTHESPLITTERS` keeps the grid as one pane, as the vendor control does, until a split is created by dragging the top-left corner grip (vertical or horizontal); dragging a divider moves it and sends `%MLGN_SPLITTERCHANGE`.
- **Static SLL route**: `MLG.SLL` carries a prototype block, so `%MLGSLL = 1` plus `#LINK "MLG.SLL"` compiles without any hand-written `DECLARE` and the output EXE needs no DLL at run time - the same contract as the original PowerBASIC SLL.
- **Compiler additions for SLL**: the preprocessor reads a `PB64_LINK_PROTO_BEGIN/END` block from a linked `.SLL` and injects its declarations; codegen links `.SLL` inputs as plain objects instead of DLL imports; SLL exports are written as extra archive members.
- **Runtime fix**: string assignment now checks the destination with `VirtualQuery` instead of `IsBadWritePtr`. The old probe raised a first-chance access violation on every string assignment, which the crash reporter printed as `CRASH code=C0000005` on stderr and wrote to `pb_debug.log` even though the program kept running. Self-checks now run with clean stderr and no debug log.
- **Verified**: 46 demo programs built from the 26 GSFSoftware MLG tutorial packages compile unchanged and start on x64 - 31 show their grid, 2 open their own CSV file dialog, 7 AutoForm demos stop on their own configuration-file check and 6 CDEF demos stop on their own grid-definition database check. `examples\batch524_mlg_test.bas` is the DLL self-check (`BATCH524=ok FAILURES:0`) and `examples\batch525_mlg_sll_test.bas` is the SLL self-check (`BATCH525=ok FAILURES:0`, runs alone in an empty folder).
- **Original examples**: README links the original GSFSoftware tutorial index, all 26 MLG tutorial zips, ten browser-viewable source pages and three PowerBASIC forum threads; no third-party `.bas` files are redistributed and the author's `MLG.INC` is not shipped.
- **Scope**: API-compatible and export-complete, not pixel-identical. `MLG_CREATE` and `MLG_SETPROPERTY` return 0 without acting; freeze panes (`%MLG_FREEZE`, deprecated in the author's help) and the outline gutter are not drawn; the generic `MLG(hGrid, op, PB)` entry is not exported, because the vendor 32-bit DLL does not export it either (14 named exports, checked with `llvm-readobj`).
- **Docs**: new README section `MLG with PB64Basic` between `SQLite with PB64Basic` and `JK-IDE Integration and PB64Basic Help`, a nav entry, a new `Grids` entry in `docs/INDEX.md`, and a MyLittleGrid notice in `THIRD-PARTY-NOTICES.md`.

### v0.2.318 (2026-12-29)

**RMChart 64-bit clean-room DLL (186/186 APIs)**: PB64Basic now ships `rmchart\RMCHART.dll`, an x64 replacement for RMChart 4.12 built from the public `rmchart.inc` API declarations. Existing PowerBASIC source that does `#INCLUDE "rmchart.inc"` and links `LIB "RMCHART.DLL"` compiles unchanged for x64.

- **RMChart bundle (`rmchart\`)**: `RMCHART.dll` (186 `RMC_*` exports verified), original unmodified `rmchart.inc`, clean-room source `RMCHART.bas`, and `README.md`. The PB64Basic zip does not include the original 32-bit `rmchart.dll`.
- **Usage**: x64 copies `rmchart.inc` and `RMCHART.dll` beside the source and compiles with PB64Basic x64; i686 uses the original 32-bit `rmchart.dll` with the same include. Never mix architectures.
- **Original package asset**: the unmodified RMChart 4.12 setup zip is hosted as a separate GitHub release asset `RMCHART.zip` (SHA256 D71537B3D806270F 34E145893FBB6480 E09CCEB51236EEA2 13D085C587B58B3D); the README links to it for 32-bit users and for the original `PieChart.bas` and `Test.bas` examples.
- **Original examples**: README links the original GSFSoftware tutorial pages and zip downloads (not mirrored on GitHub); no third-party `.bas` files are redistributed.
- **Verified**: ten collected original RMChart samples (official `PieChart.bas` and `Test.bas`; GSFSoftware ActiveChart, GenericBarChartGenerator, GenericPieChartGenerator and Dashboards Part 1-5) compile unchanged and run with both the 32-bit original DLL and the 64-bit replacement. An all-API compile/run probe calls all 186 functions.
- **Self-check**: `examples\batch523_test.bas` compiles and runs headless with `BATCH523=ok FAILURES:0` on x64 (version 4.12, chart on DC, region, grid, data axis, label axis, bar series, PNG export).
- **Builtin equates**: `%OFN_PATHMUSTEXIST`, `%PD_RETURNDC` and `%PD_SHOWHELP` added with PB/Win 10 probe values (2048, 256, 2048), removing unknown-equate warnings in RMChart samples.
- **Scope**: API-complete and export-complete, not pixel-identical. Many newer setters only store state, tooltips return 0, zoom and magnifier only store state, one chart control is tracked at a time, and `RMC_Draw2Printer` was verified with a DC rather than printer hardware.
- **Docs**: new README section `RMChart with PB64Basic` before `JK-IDE Integration and PB64Basic Help`; new `Charts` entry in `docs/INDEX.md`; RMChart notice in `THIRD-PARTY-NOTICES.md`.

### v0.2.317 (2026-12-29)

**Batch 37 validation sweep**: 50 fresh `gsfsoftware/Tutorials` samples verified through compile, run and semantic layers; original BAS files unchanged. Reviewed outcomes: 11 identical, 14 near, 5 nondeterministic, 3 environment_diff, 2 PB/DLL array and string-ABI, 1 semantic_equivalent_no_window, 1 source_oob, 2 DLL-only, 11 compile_failed; 0 unexplained diff. No compiler or runtime source changes.

- **Compile layer**: PB64 x64 39/50 and i686 39/50; PB/Win 10 50/50. The 11 PB64 failures (016-019, 035-041) set `%MLGSLL=1` and link the 32-bit-only `MLG.SLL`; DLL declarations are skipped, so PB64 reports unknown `MLG_INIT`. No 64-bit SLL source exists.
- **Run / semantic layer**: 11 identical, 14 near (0.275%-2.055%; frame, border and focus raster), 5 nondeterministic (random maps and timer animations), 3 environment_diff (x86-only `rmchart.dll`; i686 witnesses render all charts), 2 PB/DLL array and string-ABI (`MLG.DLL`; i686 witnesses render grids, old PB/DLL layout differs), 1 source_oob (sample 001 reads `g_aUButtons(-2)`), 1 no-window (sample 015 exits 0 in both compilers), 2 DLL-only projects.
- **Evidence**: batch 37 comparison video attached to the release; i686 witness screenshots and per-sample result JSON retained locally.
- **Gates**: no compiler change; fmt, clippy, unit tests, compile-all x64/i686 and all-headless rerun before release; `verify_coverage_docs.py` passes (954 rows, 920 implemented, 922 available).
- **Self-check**: new `examples/batch522_test.bas` passes on PB64 x64 and PB64 i686 with `BATCH522=ok FAILURES:0` (array bounds, FOR/NEXT, STR$, HIINT/LOINT).

### v0.2.316 (2026-12-29)

**Batch 36 / batch 521**: 50 fresh `gsfsoftware/Tutorials` samples verified through compile, run and semantic layers; original BAS files unchanged. Reviewed outcomes: 13 identical, 8 near, 8 nondeterministic, 3 environment_diff, 2 PB/DLL string-ABI, 2 semantic_equivalent_no_window, 1 source_oob, 8 DLL-only, 5 compile_failed; 0 unexplained diff.

- **Compile layer**: PB64 x64 45/50 and i686 45/50; PB/Win 10 50/50. The five PB64 failures (020, 021, 022, 030, 031) set `%MLGSLL=1` and link the 32-bit-only `MLG.SLL`; DLL declarations are skipped, so PB64 reports unknown `MLG_INIT`. No 64-bit SLL source exists.
- **Preprocessor**: `%DEF(...)` expands as a compile-time test in ordinary statements (for example `IF %DEF(%DEBUG) THEN`), while a quoted `"%DEF(%DEBUG)"` stays literal.
- **Parser**: accepts `COM INTERFACE` `METHOD`/`PROPERTY` declarations with `dispid`, indented `(n).field` statements inside `PREFIX`, and a colon statement separator after `DIALOG DOEVENTS`.
- **Codegen**: late-bound COM `PROPERTY GET` results use the declared return type (for example `AS WSTRING`).
- **Runtime**: a program `WM_CTLCOLORSTATIC` callback runs before the built-in LABEL color fallback, so a dialog handler applies to LABEL controls that have no registered `CONTROL SET COLOR` slot (sample 008 banner).
- **Builtin equates**: `%DS_NOFAILCREATE` corrected from `0x00000800` to `0x00000010`, matching PB/Win 10 and separating it from `%DS_CENTER`.
- **Self-check**: new `examples/batch521_test.bas` passes on PB64 x64, PB64 i686 and PB/Win 10 with `BATCH521=ok FAILURES:0`. Unit tests: pb 26/26 and pbcompiler 11/11.
- **Gates**: fmt and clippy clean; compile-all x64 590/0 and i686 590/0; all-headless 426 compiled / 422 ran ok / 0 failed / 0 timed out / 4 no-exe.
- **Evidence**: batch 36 comparison video (92.0 s, 1380 frames, 1920x1080) attached to the release; i686 witness screenshots and per-sample result JSON are retained locally.

### v0.2.315 (2026-12-28)

**Batch 35 / batch 520**: 50 fresh `gsfsoftware/Tutorials` samples verified through compile, run and semantic layers; original BAS files unchanged. Reviewed outcomes: 20 identical, 6 environment_diff, 5 near, 2 nondeterministic, 2 pb64_extra, 2 PB/DLL string-ABI, 3 no-window, 5 DLL-only, 5 compile_failed; 0 unexplained diff.

- **Compile layer**: PB64 x64 45/50 and i686 45/50; PB/Win 10 50/50. The five PB64 failures (007, 030, 034, 040, 045) are samples whose original source links 32-bit-only ZE SLL or MLG-lite libraries; no 64-bit source exists to rebuild.
- **Preprocessor**: `$SERVICE_DESCRIPTION` is no longer expanded as a macro, and a declaration name followed by `AS` (NMHeader/NMHDR) is not macro-expanded.
- **Parser**: accepts `BYREF INOUT` parameters, bare `PRINT #lngFile`, and tracks `Param.is_wstringz`.
- **Codegen**: BYREF ASCIIZ/FixedString/FixedWString members use lvalue addresses; recursive REDIM prescan covers all control flow and skips STATIC arrays so their module-backed storage is not shadowed by a stack local; internal PB BYREF WSTRING slots follow PB/Win; COM typed BYVAL pointers keep i64 and COM BYREF WSTRING BSTR slots distinguish is_wstringz. An experimental external BYREF STRING char pointer change was rolled back after MLG i686 crashed.
- **Runtime**: `ACODE$(NULL)` returns an empty BSTR; PowerTime sets ft=0; DLU-to-pixel mapping for GRAPHIC COPY bitmap/rect and GRAPHIC GET PIXEL; failed COM HRESULT sets error 99; `CONTROL SET IMGBUTTON/IMGBUTTONX` probes and records BS_ICON/BS_BITMAP when the button has no format bit, fixing four blank toolbar icons in sample 041.
- **Harness**: short-lived windows are captured without blocking SetWindowPos/force_foreground calls while wait_idle is active; the i686 witness script records 32-bit results for architecture-bound samples.
- **Self-check**: new `examples/batch520_test.bas` passes on x64 and i686 with `BATCH520=ok FAILURES:0`. Unit tests: pb 23/23 and pbcompiler 11/11.
- **Gates**: fmt and clippy clean; compile-all x64 589/0 and i686 589/0; all-headless 426 compiled, 422 ran ok, 0 failed, 4 no-exe (matches the v0.2.314 baseline; both regressions from the first pass are fixed).
- **Evidence**: batch 35 comparison video (81.0 s, 1215 frames, 1920x1080) attached to the release; i686 witness screenshots and per-sample result JSON are retained locally.

### v0.2.314 (2026-12-28)

**Issue #14 fix / batch 519**: HIINT and LOINT are now builtin functions, matching PB/Win 10.

- **HIINT / LOINT builtins**: `HIINT(x)` returns bits 31..16 and `LOINT(x)` returns bits 15..0 of x as a signed INTEGER, exactly as PB/Win 10 does. Each argument is widened by its own type first: INTEGER and LONG sign-extend, BYTE, WORD and DWORD zero-extend, so `HIINT(vInt)` with `vInt = &H8000` is -1 while `HIINT(vWord)` with `vWord = &H8000` is 0. v0.2.313 had no builtin branch for the two names, so the call fell through to an external symbol and the link failed with `lld-link: undefined symbol: HIINT` on the issue #14 source (ARCBALL.BAS, José Roca forum).
- **Builtin equates %SC_MONITORPOWER and %SC_SCREENSAVE**: PB/Win 10 defines both as builtins (values 0xF170 and 0xF140 read from a live PB/Win 10 compile). ARCBALL.BAS uses `%SC_MONITORPOWER`; the compiler no longer logs an "unknown equate" warning for it and the build of that source is warning-free.
- **Issue #14 second symptom**: `HI(x)` with one argument is not a PB64Basic defect. PB/Win 10 rejects `HI(vLong)` with Error 477 (syntax error) as well; `HI` and `LO` are the two-argument `HI(datatype, value)` family.
- **Self-check**: added `examples/batch519_test.bas`, covering HIINT and LOINT over signed and unsigned arguments, sign extension, signed compare and arithmetic, the HIWRD/LOWRD/HIBYT/LOBYT and HI(INTEGER)/LO(INTEGER) relatives, and the two new SC equates; it runs headless with zero failures on x64 and i686.
- **Coverage**: HIINT and LOINT rows added to the statement coverage matrix; 954 rows, 920 implemented, 922 available.
- **Gates**: cargo fmt clean, clippy clean, `pb` 19/19 tests, `pbcompiler` 11/11 tests; x64 and i686 compile-all both 588/0; all-headless 426 compiled, 422 ran ok, 0 failed, 4 no-exe.
- **Evidence**: HIINT/LOINT and HI/LO probe output from PB/Win 10, PB64Basic x64 and PB64Basic i686 is line-for-line identical. No comparison video for this issue-fix release (same as the v0.2.292 issue fix).

### v0.2.313 (2026-12-28)

**Batch 34 follow-up / batch 518**: three root-cause fixes found while reviewing the batch 34 samples, re-verified over the same 50 `gsfsoftware/Tutorials` samples without editing the original BAS files.

- **Reviewed results (v0.2.313 rerun)**: 32 identical, 10 nondeterministic, 1 environment_diff, 2 semantic_equivalent_no_window, 2 dll_no_run, 1 near, 1 source_defect, 1 source_oob; 0 diff, 0 size_mismatch, 0 no_pair, 0 unexplained. Against v0.2.312: sample 016 and sample 034 are now identical; samples 033 and 046 are reclassified nondeterministic after forced reruns.
- **DDT CONTROL ADD scalar arguments normalized to i32**: every CONTROL ADD handler now converts its scalar arguments (position, size, id, style) to 32-bit integers before the runtime call. A floating-point geometry expression such as `(nWidth / 2) - 85` arrived as x86_fp80 and mis-aligned the argument slots: i686 crashed with 0xC000041D and x64 created a zero-height button with a NULL callback. The sample 041 i686 witness is pixel-identical.
- **REDIM inside SUB**: `compile_sub` now runs the REDIM prescan just like functions do, allocating each REDIM'd array at its max size before the body is compiled. Sample 041 re-REDIMs `aData` and `aColor` inside a SUB; the second REDIM used to write past the one-element allocation. A bare REDIM (no AS clause) now keeps the element type of the earlier typed REDIM or DIM instead of reverting to LONG, so `REDIM a(0) AS DOUBLE` followed by `REDIM a(3)` stays a 4-element DOUBLE array.
- **Synchronous SHELL pumps messages**: `pb_shell_sync` now waits with MsgWaitForMultipleObjects and dispatches the thread queue while the child process runs, matching PB/Win 10. Before, the UI thread froze for the whole shell (Not Responding, no repaint, cross-process SendMessage or PrintWindow deadlocked). A WM_QUIT seen while waiting is re-posted and ends the wait. Sample 016 (SHELL of Notepad through the Windows 11 packaged stub) is now pixel-identical.
- **Non-identical samples, all explained**: 10 nondeterministic from time-seeded RND, live clocks or progress timing (011, 015, 027, 032, 033, 035, 039, 044, 046, 049); 1 environment_diff from the x86-only `rmchart.dll` (041, whose i686 witness is identical 0.0); 2 no-window programs (004 COM3 unavailable, 013 browser only); 2 compile-only DLL samples (020, 026); 1 source out-of-bounds index (010); 1 malformed source string literal (021); 1 low-amplitude near raster (025, pct 0.0).
- **Comparison harness**: added a hung-window guard (SendMessage timeout) and per-sample settle times for two timing-sensitive samples (001 short-lived window, 012 long SAPI speech), so a slow capture no longer hangs the batch runner.
- **Self-check**: added `examples/batch518_test.bas`, covering REDIM re-dimension and type inheritance inside a SUB plus floating-point geometry passed to CONTROL ADD; it runs headless with zero failures on x64 and i686.
- **Gates**: cargo fmt clean, clippy clean, `pb` 19/19 tests, `pbcompiler` 11/11 tests; x64 and i686 compile-all both 587/0; all-headless 425 compiled, 421 ran ok, 0 failed, 4 no-exe.
- **Evidence**: batch 34 comparison video attached to this release; every count comes from the reviewed summary CSV.

### v0.2.312 (2026-12-28)

**Batch 34 / batch 517**: 50 fresh samples from `gsfsoftware/Tutorials`, compiled and compared against original PB/Win 10 without editing the original BAS files.

- **Reviewed results**: 32 identical, 9 nondeterministic, 2 environment_diff, 2 semantic_equivalent_no_window, 2 dll_no_run, 1 near, 1 source_defect, 1 source_oob; 0 diff, 0 size_mismatch, 0 no_pair, 0 unexplained.
- **GRAPHIC COPY mix style**: the optional trailing `, %MIX_*` argument on the bitmap, rectangle and coordinate `GRAPHIC COPY` forms is parsed, passed through codegen and mapped by the runtime to the PB/Win BitBlt ROP code. Sample 043 (3D Maps) is now pixel-identical.
- **OPEN empty path**: `OPEN ""` and `OPEN RANDOM ""` now set `ERR=64` and `ERROR$(64)="Bad file name"`, matching PB/Win 10. Sample 028 (Zip Utility) is now pixel-identical.
- **XPRINT ATTACH device probe**: attaching to a missing or unavailable device now probes `WINSPOOL` with `CreateDCA`, sets `ERR=68` and `ERROR$(68)="Device unavailable"`, and clears `ERR` on success; the simulated display DC still performs rendering without printing. Sample 024 (Printing Part 2) is now pixel-identical.
- **Non-identical samples, all explained**: 9 nondeterministic from time-seeded RND, live clock-cycle or `TIME$` readouts, and polling/thread screenshot phase; 2 environment_diff from the Windows 11 packaged Notepad launch timing (016) and the x86-only `rmchart.dll` (041); 2 no-window programs (004 COM3 unavailable, 013 browser only); 2 compile-only DLL samples (020, 026); 1 source out-of-bounds index (010); 1 malformed source string literal (021); 1 low-amplitude near raster (025, pct 0.0).
- **Self-check**: added `examples/batch517_test.bas`, covering GRAPHIC COPY mix-style compilation plus the ERR 64 and ERR 68 paths; it runs headless with zero failures on x64 and i686.
- **Gates**: cargo fmt clean, clippy clean, `pb` 19/19 tests, `pbcompiler` 11/11 tests; x64 and i686 compile-all both 586/0; all-headless 424 compiled, 420 ran, 0 failed, 4 no-exe.
- **Evidence**: batch 34 comparison video attached to this release; every count comes from the reviewed summary CSV.

### v0.2.311 (2026-12-27)

**Batch 33 / batch 516**: 50 fresh samples from `gsfsoftware/Tutorials`, compiled and compared against original PB/Win 10 without editing the original BAS files.

- **Reviewed results**: 39 identical, 3 nondeterministic, 2 pb64_extra, 1 environment_diff, 3 near, 2 source_oob; 0 diff, 0 size_mismatch, 0 no_pair, 0 unexplained.
- **Parser**: `PLAY WAVE` accepts `SYNCH`, `NOSTOP`, `LOOP`, `YIELDMS(ms)` and `TO result&`; `CONTROL SEND` accepts an optional trailing comma before `TO`.
- **Equates**: added standard `%SB_*`, `%SIF_*`, `%SBS_VERT`, `%WM_CHAR`, `%WM_MBUTTONDOWN`, `%WM_MOUSEWHEEL`, `%OFN_*` and `%NORMAL_PRIORITY_CLASS` constants.
- **PLAY WAVE runtime**: new `pb_play_wave_ex` supports `SYNCH`, `NOSTOP`, `LOOP`, `YIELDMS` and a `1`/`0` result through `TO`; missing files now fail without the Windows default-sound fallback (`SND_NODEFAULT`).
- **Fields and arrays**: `SPLIT`/field parsing uses BSTR length, so embedded NUL characters work as delimiters; `ARRAY SORT` tolerates NULL string-array elements.
- **Dialogs**: `DIALOG NEW` no longer flashes `WS_VISIBLE` before show; only the active modal dialog writes the result and posts quit, so closing a modeless splash keeps the modal loop alive.
- **Browse dialog**: `DISPLAY BROWSE` uses modern `SHBrowseForFolder`, selects `EXE.PATH$` and keeps Make New Folder.
- **Ownerdraw listbox**: fixed-height ownerdraw listboxes no longer pre-subtract 11 pixels; live geometry 810x312 now matches PB/Win 10.
- **Standalone GRAPHIC WINDOW**: virtual vertical and horizontal scrollbars plus the size-grip corner are built and rebuilt on `WM_SIZE`; the sample improved from 15.764% to a 0.002% antialias residual.
- **GRAPHIC state**: clip-origin blitting is reset during `WM_PAINT`/`WM_PRINT`; wrapped `GRAPHIC PRINT` keeps spaces; per-window fore/back/overlap colors are saved and restored on window switch.
- **Read-only EDIT**: uses `COLOR_BTNFACE` and reserves the scrollbar in `WM_NCCALCSIZE`.
- **Self-check**: added `examples/batch516_test.bas`, covering the new equates, `PLAY WAVE ... TO` and NULL-safe `ARRAY SORT`; it passes headless.
- **Gates**: cargo fmt clean, clippy clean, `pb` 19/19 tests, `pbcompiler` 11/11 tests; x64 and i686 compile-all both 585/0; all-headless 423 compiled, 419 ran, 0 failed, 4 no-exe.
- **Evidence**: batch 33 comparison video attached to this release; every count comes from the reviewed summary CSV.

### v0.2.310 (2026-12-27)

gsfsoftware/Tutorials batch 32: 50 fresh samples from the tutorial repository (658 `.bas`, 395 compile under PB/Win 10; none used in earlier batches). Final: 35 identical, 8 nondeterministic, 3 pb64_extra, 1 environment_diff, 2 near, 1 source_oob; 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained.

* **MAT matrix algebra.** MAT statements now handle the matrix/vector forms used by the tutorial samples: 2-D * 1-D, 1-D * 2-D and 1-D dot products, with operands derived from the live array dimensions.
* **UDT values and collections.** Whole-UDT comparisons follow PB/Win 10 field semantics; Queue (Count, Enqueue, Dequeue) and List collection operations exercised by the samples behave like PB/Win 10.
* **Files, arrays and pointers.** Whole-array `GET #f, pos, arr()` / `PUT #f, pos, arr()` transfers are supported; RANDOM-mode read at or past EOF leaves an all-zero destination; `@pArray[i]` on a `STRING POINTER` array loads the string pointer instead of the slot address; empty PATHSPEC searches the bare name; RESET keeps an array's shape.
* **Time, strings and built-in equates.** PowerTime date/time helpers, `%PB_COMPILETIME`, `HEX$` exact digit width, Base32 helpers, date-library calls and the compiler equates used by the samples match PB/Win 10.
* **Threads and Windows.** `WaitForMultipleObjects` / `MsgWaitForMultipleObjects` handle arrays are widened on x64; `TXT.PRINT` statements from worker threads are serialized; status-bar text drawing, text-control tab handling, `PrintWindow` retained client content, edit-control margins and tooltip drawing match PB/Win 10.
* **Parser and preprocessor.** Optional CHOOSE selector modifiers, parenthesized short-circuit conditions, `a_stbData(lngR).Add` method targets, `GET #f, pos, array() TO count`, macro and conditional-compilation edge cases are accepted as written.
* **IMPORT ADDR writes only the destination width.** `pb_import_addr` now takes the byte width of each output variable and stores exactly that many bytes. A 4-byte LONG handle passed beside a 64-bit address no longer overwrites the adjacent stack slot (`batch182_test`'s `gpH` had clobbered the GetDC function pointer `dcA` and crashed with 0xC0000005). Verified on x64 and i686.
* **Non-identical samples, all explained.** 8 nondeterministic: four live CPU-cycle readouts (008, 015, 026, 038), RANDOMIZE TIMER / RND data (012, 034, 035) and five-thread log interleaving (030). 3 pb64_extra: PB/Win 10 StringBuilderA.Insert corrupts a buffer byte in 014 (PB64 matches the documented semantics), and PB/Win 10 VARIANT$ transcodes UDT raw bytes through UTF-16 to CP936 in 031/032 while PB64 keeps the readable bytes; item operations match. 1 environment_diff: 021 the INI line truncates differently because the two build folders have different path lengths. 2 near: 024 (3 antialias pixels, max channel 10, pct 0.000) and 050 (13 pixels over threshold in a 493-pixel TextBox selection, pct 0.004). 1 source_oob: 004 reads one past a 16-record array; PB64 traps Error 9, PB/Win 10 does not check bounds.
* **Batch 32 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 35 identical, 8 nondeterministic, 3 pb64_extra, 1 environment_diff, 2 near, 1 source_oob. `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 11/11, fmt/clippy clean. `examples/batch515_test.bas` prints `BATCH515=ok FAILURES:0` and exits 0. Full `--compile-all`: x64 584 compiled / 0 failed; i686 584 compiled / 0 failed. `--all-headless`: 422 compiled / 418 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.309 (2026-12-26)

SQLite 3.55.0 dual-architecture bundle and 64-bit help viewer fix. No compiler or runtime change; PB64Basic.exe is rebuilt with the new version stamp only.

* **Bundled SQLite 3.55.0 (public domain).** The release ZIP now ships `third_party\sqlite\3.55.0\sqlite3.c` plus matching x64 and x86 files in `3.55.0-x64\` and `3.55.0-x86\`: `sqlite3.dll`, `sqlite3.lib`, `sqlite3.obj` and `sqlite3.def`, with `README.md` and `SHA256SUMS.txt`. Users no longer need to download SQLite or convert a 32-bit DLL. Never mix x64 and x86 files.
* **How the objects and libraries were built.** `sqlite3.obj` was compiled from the official amalgamation with clang 22.1.8 (`-O2 -c -DSQLITE_OMIT_LOAD_EXTENSION -DSQLITE_THREADSAFE=1`); `sqlite3.lib` was generated from `sqlite3.def` with `llvm-dlltool` for each architecture. The x64 and x86 DLLs and `.def` files are the official SQLite 3.55.0 binaries.
* **Verified matrix from the clean release ZIP.** PB64Basic v0.2.309 builds and runs all four combinations: x64 dynamic (`sqlite3.dll` + `sqlite3.lib`), x64 static (`sqlite3.obj`), i686 dynamic and i686 static. Every probe passes all 11 steps. Each static EXE runs alone in an empty directory with no `sqlite3.dll` and does not import one.
* **Help.** `jkide\PB64Basic.chm` is rebuilt. The "SQLite with PB64Basic" page now documents the bundled `third_party\sqlite\` files and both routes without download steps; page count is 986 topic pages plus an index. JK-IDE F1 now launches the 64-bit help viewer through the full `C:\Windows\hh.exe` path instead of the WOW64 32-bit viewer, fixing the Index freeze after typing H characters.
* **Packaging, verification and notices.** `build-release-v2.ps1` copies the SQLite files excluded by its default filters and verifies every SHA256; `verify_release_zip.py` checks the exact SQLite file set, manifest hashes and runs the four SQLite smoke tests from the extracted ZIP. `THIRD-PARTY-NOTICES.md` carries the SQLite public-domain notice. No statement coverage change (952 rows, 918 implemented).

### v0.2.308 (2026-12-26)

SQLite 3 support package: two include files under `include\PB64Basic\` declare a 20-function SQLite C API subset for PB64Basic. No compiler change; PB64Basic.exe is rebuilt with the new version stamp only.

* **`include\PB64Basic\sqlite3.pb64.inc` (dynamic route).** 20 CDECL declarations bound with `LIB "sqlite3.dll"`: open, close, exec, prepare_v2, step, reset, finalize, bind_int, bind_text, column_count, column_int, column_int64, column_text, column_bytes, column_type, changes, last_insert_rowid, libversion, libversion_number, errmsg. Handles are QUAD on x64 and DWORD on i686 via `#IF %TARGET_64`. Including the file without calling a function links with no import library.
* **Static include (`sqlite3.static.pb64.inc`).** Same 20 declarations written with explicit `ALIAS` names (a declaration without LIB folds names to upper case) plus a trailing `#LINK "sqlite3.obj"` for an object built from the SQLite amalgamation.
* **Verified matrix (SQLite 3.55.0).** x64 dynamic, x64 static, i686 dynamic and i686 static all run the 11-step probe to PASS (libversion, open, ddl, insert, exec, text insert, text read, int64, errmsg, select, close). Each static exe runs alone in an empty folder and its import table lists only OLEAUT32.dll and KERNEL32.dll. The dynamic exe import table also lists only those two DLLs: the sqlite3_* names are bound at run time from sqlite3.dll, which must sit beside the exe.
* **Help.** New CHM page "SQLite with PB64Basic" with setup steps for both routes, the 20-function table and a complete example that prints `Ada 36`. Help topic count is now 985 pages plus an index.
* **Docs and packaging.** `README.md` and `jkide/README.md` now report 985 topic pages. `examples/batch514_test.bas` includes the dynamic include file and passes on x64 and i686 with output `SQLITE_INC=ok FAILURES:0`. The release ZIP ships both include files. No statement coverage change (952 rows, 918 implemented).

### v0.2.307 (2026-12-26)

gsfsoftware/Tutorials batch 31: 50 fresh samples from the tutorial repository (658 `.bas`, 395 compile under PB/Win 10; none used in earlier batches). Final: 37 identical, 10 nondeterministic, 3 near, 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained.

* **EXT 80-bit literals (014).** Decimal EXT literals longer than 18 significant digits are truncated (not rounded) to PB/Win 10's 18-digit rule, and `f80_literal_hex` now generates the fraction bits with u128 long division instead of a checked_shl that overflowed at 21-digit pi. `3.14159265358979323846##` prints `3.14159265358979323` like PB/Win 10; a new unit test covers the long path.
* **Preprocessor, lexer and equates.** Built-in `%PB_WIN32` and `%PB_DLL32` are -1 and `%PB_CC32` is removed; `BS_CHECKBOX` through `BS_FLAT` compiler-predefined equates added; `MACRO CONST = MACRO`, `CLOSE#lngFile`, one-pass macro parameter substitution, `$NAME` after `=`, unquoted DATA quotes doubled, `GET XF, , XML$`, PREFIX-scoped IDs, nested UDT pointer fields, `LinkListCollection`, TXT window font.
* **BINARY GET and INSTR ANY (039).** A BINARY-mode string GET fills the existing buffer with raw bytes (`LEN(dest)`), keeping the 2-byte length prefix only for RANDOM mode; `INSTR(start, main$, ANY chars$)` and the 3-argument form use the ANY sentinel and new runtime scanners instead of searching for the literal sentinel.
* **CLASS event interfaces (040).** `EVENTS FROM source CALL sink` now uses the internal CLASS event bus when the source declares `EVENT SOURCE` (still COM otherwise), resolves the sink class through `interface_impls`, attaches/detaches the real object pointer, and bridges handlers through per-handler ABI thunks (BYREF slots, BYVAL scalars, up to two event arguments). Plain inline CLASS variables use their storage address, fixing `EVENTS FROM s` on `LOCAL s AS Subscriber` (batch222_test prints got=42 again).
* **Runtime and semantics.** `SLEEP` now pumps messages (`pb_sleep`); standalone GRAPHIC WINDOW endpoints are inclusive and non-1:1 scaling uses nearest-centre; `DM_SETDEFID` is checked as 0x0401; FOR narrow-integer loop counters hide the i32 slot; `FORMAT$` widths for SINGLE/DOUBLE/CUR/CURX; PowerTime `TimeDiff`/`TimeString24`; `VAL` d/D exponents and F64 temporary slots; `REMAIN$` negative start and numeric first argument; CSV-aware `PARSE$`/`PARSECOUNT`/`PARSE`; TXT.PRINT CR/LF and long-line handling; `StringBuilderA`; `FOR EACH` three-parameter Item with BYREF WSTRING to STRING conversion; `STRING$(n,0)`; `ARRAY SORT` explicit subscripts rebased to 1-based ordinals; external API BYREF literal 0 only passes NULL for numeric scalars; x64 DWORD REDIM bounds truncate/zero-extend; PBR x64 resource manifests are architecture-neutral.
* **Non-identical samples, all explained.** 10 nondeterministic: select_case and macro_functions_part_2 (RND), parameters, numeric_variables and build_string (live CPU cycles), string_handling_part_2 (clock), guids (CoCreateGuid), encryption (random AES ciphertext; success/plaintext lines match), event_interface_in_a_class (SLEEP timing; Started processing, 25%, 50% shown), multiple_timers (clock seconds). 3 near: remain_and_extract (1 anti-aliased pixel, 0.0001%), verify (2 anti-aliased pixels, 0.0003%), checkboxes (0.222%: one-pixel horizontal offset of the 259x34 confirm.bmp inside the checkbox bitmap text area after the DM_SETDEFID fix made the default OK frame identical).
* **Batch 31 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 37 identical, 10 nondeterministic, 3 near, 0 diff / size_mismatch / no_pair / unexplained. `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 11/11, fmt/clippy clean. `examples/batch513_test.bas` prints `PI= 3.14159265358979323 ANY=4 FAILURES:0` on PB/Win 10 and exits 0 on PB64 x64/i686. Full `--compile-all`: x64 582/0, i686 582/0; `--all-headless`: 420 compiled / 416 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.306 (2026-12-25)

Gary Beene corpus batch 29 plus 19 local `C:\pbwt` probes: 50 fresh samples (31 official IDs never used in batches 1-28, plus 19 local probes). Final: 27 identical, 13 environment_diff, 5 semantic_equivalent_no_window, 5 nondeterministic, 0 diff / 0 near / 0 size_mismatch / 0 no_pair / 0 unexplained.

* **Edit control margins (0012, 1518).** `pb_edit_apply_pbwin_margins` no longer repeats `EM_SETMARGINS(1)` for the Tahoma 12 band (tmHeight 14-19); both samples become pixel-identical (350x190 and 200x100).
* **Dialog minimum track size (1605).** `WM_GETMINMAXINFO` clears `ptMinTrackSize` only for dialogs carrying `WS_POPUP` or `WS_CHILD`; both builds report a 130x52 client area and the only remaining difference is the live CPU percentage (raw frame comparison near 0.207%, mean 0.497, max channel diff 240), classified nondeterministic.
* **RESOURCE path expansion and resource-handle returns (1198).** `#RESOURCE` now expands `$equate` names in the path (for example `$MyImage`), and `FINDRESOURCE`, `FINDRESOURCEEX`, `LOADRESOURCE` and `LOCKRESOURCE` are declared as Win64 pointer-returning APIs. Both builds write byte-identical `floor.bmp` (58 B) and `floor.png` (70 B); full SHA-256 hashes are recorded in the batch 29 reference.
* **LOCAL declaration initialization (1119, root cause).** PB/Win initializes a LOCAL variable once at procedure entry even when the declaration appears inside a loop; PB64Basic re-executed the initializer on every iteration, so a LOCAL string was reset to empty inside `PlotThread`. `FunctionBuilder` now collects entry stores (`store_entry`), and `compile_dim` routes FixedString/AsciiZ, FixedWString, scalar String/numeric and local-array zero initializers through them; `REDIM` still clears at run time. The `For i = 1 To 3: Local s As String: s = s & "x"` probe now prints `x / xx / xxx` like PB/Win 10, and the fps readout in 1119 renders again.
* **Thread-local GRAPHIC state (1119).** `g_gr_font`, `g_gr_fore` and `g_gr_back` are now thread-local (`__declspec(thread)`), so the main thread's `Graphic Set Font` (Courier New 100) and random brown `Graphic Color` no longer leak into the `PlotThread` worker; 1119 shows the same black small `fps=24.96` readout as PB/Win 10's `fps=25`, with only animation phase/timing differing.
* **Non-identical samples, all explained.** 13 environment_diff: the 12 local MLG probes (i386-only `MLG.DLL` cannot load in an x64 process; the same sources built for PB64 i686 match PB/Win 10 pixel-for-pixel, 12/12 identical) plus 0017 Shutdown Windows (destructive, not rerun: PB64 exits 0, PB/Win 10 exits 0xC000026B). 5 semantic_equivalent_no_window: local resource/Image/FindResource probes, a client-size probe and 1198 (no visible window; outputs/sizes/hashes checked). 5 nondeterministic: 1119 sprite timing, 1605 live CPU meter and three local screen-saver probes whose full-screen capture is unstable on both builds.
* **Batch 29 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 27 identical, 13 environment_diff, 5 semantic_equivalent_no_window, 5 nondeterministic, 0 diff / 0 near / 0 size_mismatch / 0 no_pair / 0 unexplained. All three multithreaded samples (0012, 0840, 1119) were rerun on the final thread-local runtime and match; the remaining single-threaded results are unchanged by TLS.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. `examples/batch512_test.bas` checks LOCAL-in-loop initialization for a String and a Long (expected `x|xx|xxx|` and `N=10`) and exits 0 on x64 and i686. Full `--compile-all`: x64 581/0, i686 581/0; `--all-headless`: 419 compiled / 415 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.305 (2026-12-24)

Gary Beene corpus batch 28: 36 fresh samples that PB/Win 10 can compile (none used in batches 1-27). Final: 22 identical, 1 near, 11 environment_diff, 1 semantic_equivalent_no_window, 1 pb64_compile_failed, 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained.

* **FOR EACH over late-bound COM collections (0291).** When `FOR EACH` cannot find a static implementation class for the collection interface, it now emits a late-bound IDispatch loop: fetch `Count`, then call `Item(1..Count)` with three DISPPARAMS groups. PowerCollection 0291 compiles for x64 and i686 and its Push button pops 5, 6, 7 in both PB64Basic and PB/Win 10.
* **Implicit suffix variable in DIALOG DOEVENTS TO (1479).** `lvalue_ptr` now auto-declares an implicit suffix variable such as `Count&` in `DIALOG DOEVENTS TO Count&`; the Capture Sound dialog keeps running its timer and matches PB/Win 10 at 309x150 with only the START button focus outline differing (0.982%).
* **PB-Maze root causes (same-day, included).** `GetAsyncKeyState`'s i16 return value is sign-extended or zero-extended according to the declared PB return type (0x8000 no longer becomes 32768), and GRAPHIC logical coordinates in non-PIXELS dialogs are mapped from DLU to client pixels (round(coord*client/(design+1))), with rounded-rectangle radii computed on the mapped device size.
* **Non-identical samples, all explained.** 0011 Fetch Solution fails at the same live-network TLS boundary on both builds (different OS error dialogs). 0023 VideoCapX needs a third-party OCX that is not registered on this host (AtlAxCreateControlLic 0x800401F3 in both builds). 0589 (MLG.DLL, i386-only) and 0861 (x86 inline asm) compile and match PB/Win 10 pixel-for-pixel under the PB64 i686 target. 0801/0802 pair x86 asm with a camera; 0781-0785 are DirectShow camera samples and this host has no camera device (both builds exit 0xC0000005). 1260 is a windowless console helper (both exit 0). 0249 combines 32-bit x86 asm with TX TextWindow and is reported honestly as pb64_compile_failed.
* **Batch 28 measurements.** Compile layer: PB64 x64 32/36 (the four failures are x86 32-bit inline asm), PB64 i686 35/36 (only 0249, which also needs TX TextWindow), PB/Win 10 x64 36/36. Run/semantic layer: 22 identical, 1 near (1479), 11 environment_diff, 1 semantic_equivalent_no_window (1260), 1 pb64_compile_failed (0249), 0 diff/size_mismatch/no_pair/unexplained.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. `examples/batch511_test.bas` checks FOR EACH over a PowerCollection (COUNT=3 TOTAL=18) and a BYREF implicit suffix variable (IMP=42) and exits 0 on x64 and i686. Full `--compile-all`: x64 580/0, i686 580/0; `--all-headless`: 418 compiled / 414 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.304 (2026-12-23)

Gary Beene corpus batch 27: 50 fresh samples (none used in batches 1-26). Final: 42 identical, 5 environment_diff, 2 semantic_equivalent_no_window, 1 nondeterministic, 0 diff / 0 size_mismatch / 0 no_pair / 0 unexplained.

* **COM BYVAL numeric arguments (1491).** Dynamic COM method calls passed every non-pointer argument through `to_i64`, so a SINGLE parameter arrived as an integer (0.1 became 0) and 32-bit integers were widened to an i64/pointer slot. `pb_com_invoke` now compiles BYVAL parameters with their declared PB type: x64 passes an f32 in XMM, i686 uses the 4-byte stack slot. 1491 Volume Control sets master volume 0.1 and both builds exit with code 10.
* **Captionless WS_BORDER PIXELS dialogs (1633).** WS_BORDER (0x00800000) overlaps the WS_CAPTION mask (0x00C00000), so frame logic treated a border-only popup as captioned and cut a thin frame out of a 440x35 ruler (client 434x6 instead of 438x33). Caption detection now tests WS_DLGFRAME alone and keeps the historical thin frame only for DLU border dialogs. 1633 On-screen Ruler is 438x33 pixel-identical.
* **GRAPHIC GET CLIENT on a memory bitmap (1101).** PB/Win reports the client area of the attached window; a standalone memory bitmap has none, so CLIENT is 0x0 while CANVAS still returns the bitmap size. PB64 returned the bitmap size, and `GRAPHIC RENDER` expanded a zero-size rectangle to the whole 48x48 image. A 0x0 render now draws the single 1x1 marker PB/Win paints, and standalone GRAPHIC WINDOWs still round-trip SET CLIENT/GET CLIENT through their buffer.
* **Initial focus preservation (0570/0571/0579/0580).** A child control that calls SetFocus while it is created (MyLittleGrid) keeps that focus when the dialog is shown instead of being replaced by the first tab stop; the auto-assigned first tab stop is still eligible for tab-page descent.
* **MLG.DLL samples.** 0570/0571/0579/0580 link MyLittleGrid's MLG.DLL, which is i386-only (PE machine 0x14C). The x64 build cannot load it, so these four are environment_diff by DLL bitness; the same sources built for i686-pc-windows-msvc match PB/Win 10 pixel-for-pixel (0.000%, max channel diff 0).
* **Batch 27 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 42 identical, 5 environment_diff (four MLG.DLL bitness, plus 1096 screen capture copying the live desktop; same-binary self-diff 10.294%/10.273% exceeds the 1.628% cross-build difference), 2 semantic_equivalent_no_window (1105 tray utility, 1491 volume control exit code 10 on both), 1 nondeterministic (1101 clock-seeded Randomize marker layout, self-diff 0.027%). No unexplained item.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. `examples/batch510_test.bas` checks CLIENT=0x0 / CANVAS=4x4 and exits 0. Full `--compile-all`: x64 579/0, i686 579/0; `--all-headless`: 417 compiled / 413 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.303 (2026-12-22)

Gary Beene corpus batch 26 follow-up: samples 1635 Placement II and 0114 Desktop Shortcut now capture pixel-identical screenshots; batch 26 stands at 46 identical, 2 nondeterministic, 1 environment_diff, 1 semantic_equivalent_no_window, 0 diff, 0 size_mismatch, 0 no_pair, 0 unexplained.

* **Status bar, toolbar and dashed GRAPHIC outlines (1635).** `%SBARS_SIZEGRIP` (`&H0100`) is now a built-in equate so the status bar requests the resize grip. `TOOLBAR ADD SEPARATOR` subtracts the one-pixel divider from `iBitmap`, matching PB/Win's 19 px gap for width 20. `GRAPHIC LINE`/`BOX`/`ELLIPSE` synchronize the DC background mode and colour from `GRAPHIC COLOR` before drawing, so dashed keepout boxes fill their gaps with the control background instead of white. 1635 is pixel-identical (0.000%, max channel diff 0).
* **COM failure handling and Untrapped Error #99 (0114).** When dynamic COM invocation fails or returns a null interface, the runtime clears the destination result slot instead of leaving stale data, so a later member call no longer dereferences a bogus pointer. A null interface invocation raises a PB/Win-style modal `Error` dialog (`#32770`, 329x140 client) reporting `Untrapped Error #99 (Object error)` with OK/Cancel; OK returns to the caller, Cancel or close exits 255. 0114 is pixel-identical (0.000%, max channel diff 0).
* **Batch 26 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 46 identical, 2 nondeterministic (0391 listbox self-diff 18.952%/37.886%, cross 37.881%; 1100 screensaver self-diff 9.472%/9.447%, cross 9.440%), 1 environment_diff (1649 extra hidden MSCTFIME UI window; 404 vs 405 found this run), 1 semantic_equivalent_no_window (1613 tray utility hidden dialog), 0 diff/size_mismatch/no_pair/unexplained. 1653 matched pixel-for-pixel on the full run.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. `examples/batch509_test.bas` checks `%SBARS_SIZEGRIP` and exits 0. Full `--compile-all`: x64 578/0, i686 578/0; `--all-headless`: 416 compiled / 412 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.302 (2026-12-21)

Gary Beene corpus batch 26 finalization: all 50 outcomes are reviewed and accounted for - 43 pixel-identical screenshots, 1 near, 2 nondeterministic, 3 environment_diff and 1 windowless semantic equivalent; 0 diff, 0 size_mismatch, 0 no_pair, 0 unexplained.

* **SHBrowseForFolder and BYREF handles.** A `ByRef hWnd As Dword` parameter is widened to an 8-byte handle slot inside the callee on x64; the caller now uses the same `byref_param_pointee_ir` width for expression temporaries, so the passed `hwndOwner` no longer contains stack garbage and the folder dialog opens (0885). `SHBrowseForFolder` returns a 64-bit PIDL, `lpIDList` is treated as a pointer, and embedded `UNION` fields in structures are aligned to their natural boundary (BROWSEINFO callback now lands at offset 40 on x64).
* **Common-control styles.** Added 11 missing `%CCS_*` equates (`%CCS_TOP` through `%CCS_NOMOVEX`) that WINAPI III leaves commented out; unknown style names previously evaluated to 0, producing a style-less toolbar in sample 1635.
* **GRAPHIC runtime.** `GRAPHIC COLOR` now keeps the active control's saved fore/back/overlap state in sync, and `GRAPHIC ATTACH` saves the old colours before releasing a control DC, so a colour set before bitmap work (1100 PowderBlue background) survives re-attach. `TOOLBAR SET IMAGELIST` and `IMAGELIST COUNT` accept a raw 64-bit HIMAGELIST returned by `CONTROL SEND` as a fallback. `GRAPHIC REDRAW` repaints through `InvalidateRect`/`UpdateWindow` (WM_PAINT) instead of direct BitBlt to the child window DC every timer tick, eliminating synthesized WM_NCHITTEST/WM_SETCURSOR/WM_MOUSEMOVE storms that made full-screen screensaver 1100 close itself.
* **Batch 26 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 43 identical, 1 near (1635: 0.479% cosmetic toolbar 1px border shades plus 88 px PB/Win dialog resize grip), 2 nondeterministic (0391 listbox self-diff 31.150%/37.899%, cross 25.654%; 1100 screensaver self-diff 9.482%/9.443%, cross 9.479%), 3 environment_diff (0114 original sample UCode$ failure on PB/Win 10 itself; 1649 extra hidden MSCTFIME UI window giving 411 vs 410; 1653 live desktop child-window count 808 with 808/809/810/812 drift), 1 semantic_equivalent_no_window (1613 tray utility hidden dialog), 0 diff/size_mismatch/no_pair/unexplained.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. Full `--compile-all`: x64 576/0, i686 576/0; `--all-headless`: 414 compiled / 410 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.301 (2026-12-21)

Installer upgrade refinement: overlay migration now uses the closest older sibling version and keeps the user's whole `WinExtra.inc` file as the base before adding definitions introduced by the new release.

* **Closest older install.** When several sibling `PB64Basic-*` folders exist, setup reads their `vX.Y.Z` names (or the new folder's `VERSION` file), ignores newer versions, and picks the highest version that is still older than the new install. Explicit old `Pb64Exe`/`Pb64Cwd` paths from JK-IDE's `JKIDE.ini` and the cached JK-IDE folder still take priority.
* **User-owned `WinExtra.inc`.** The old `WinExtra.inc` is copied whole to the new folder (comments, spacing, ordering, line endings and BOM preserved). Any definition present in the new bundled file but missing from the old file is inserted before the final `#ENDIF`; existing old definitions are never replaced. If an old value differs from the new bundle value, the old value is kept and setup prints a `[WARN]` naming it. A file without an `#ENDIF` guard is copied byte-for-byte with a warning and no insertion.
* **Tests.** PowerShell 5.1 tests covered sibling selection among 0.2.296/0.2.297/0.2.299 and a newer 0.2.301 (picks 0.2.299 even when 0.2.296 has a newer timestamp), installing 0.2.298 beside 0.2.299/0.2.296 (picks 0.2.296), explicit JK-IDE path overriding siblings, old-base merge with UTF-8 BOM/CRLF preservation and conflict warning, no-`#ENDIF` copy, idempotent second run, and first-time bundle untouched. No compiler/runtime change; statement coverage stays at 952 rows / 918 implemented.

### v0.2.298 (2026-12-21)

Gary Beene corpus batch 25 finalization: all 50 outcomes are now reviewed and accounted for - 34 pixel-identical screenshots, 1 near, 3 nondeterministic, 3 environment_diff, 3 pb64_extra and 6 windowless semantic equivalents; 0 diff, 0 size_mismatch, 0 no_pair, 0 unexplained. The main fix completes the WebBrowser COM event chain so sample 1295 is pixel-identical.

* **COM connection-point events.** `INTERFACE ... AS EVENT` now keeps the event IID written in the source; `EVENTS FROM source CALL eventObject` keeps the sink argument. Runtime adds `pb_com_sink_new_iid`, `pb_com_advise_events` (QueryInterface IConnectionPointContainer, FindConnectionPoint, Advise) and `pb_com_unadvise_events` (Unadvise); codegen lowers `EVENTS FROM` / `EVENTS END` to these while keeping the old PB event-bus detach. Sample 1295 now receives `DocumentComplete` and installs its UI handler.
* **COM property get.** A bare COM member read in an interface assignment (`pIHTMLDocument2 = pIWebBrowser2.Document`) is compiled with `DISPATCH_PROPERTYGET` (wflags=2) instead of `DISPATCH_METHOD`, so `IWebBrowser2.Document` no longer returns `DISP_E_MEMBERNOTFOUND` (1295).
* **GRAPHIC and dialogs.** `GRAPHIC SET BITS` writes into a same-sized top-down 32-bpp DIB section in place and keeps the caller's hBMP handle valid (0436 toolbar icons now render); `GRAPHIC SAVE` writes 24-bit BI_RGB with `biSizeImage = 0`, converts WSTRING filenames to ANSI and widens ANSI arguments passed to `WSTRINGZ*N` parameters (1199 now produces a byte-identical 75,654-byte BMP); `GRAPHIC GET CANVAS` returns max(virtual, client) (0370); fixed-frame dialogs are no longer clamped by `SM_CXMAXTRACK`/`SM_CYMAXTRACK` (1658 now 1920x1080 identical); the x64 `h`-segment handle heuristic is limited to DWORD handles and strong pointer names so LONG parameters such as `hCont` stay 32-bit (0369/0370).
* **Codegen and strings.** Assignment targets no longer compile their RHS twice, so side-effectful values such as `Rnd()` are consumed once (1463 3-click sort now identical); integer `+`, `-`, `*` operands of `/` are evaluated in f80 context to match PB/Win without i32 overflow traps (0369/0370); raw WSTRINGZ pointer dereferences convert with `pb_wcstr_to_bstr` instead of reading a BSTR length prefix (1468 SAPI voices).
* **Batch 25 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 34 identical, 1 near (0917 same-state burst residual 0.327 %, fixed 2 s capture 4.211 %), 3 nondeterministic (0234 raw stack dump, 0436 timer-seeded icon colors, 1111 timer-seeded 1000 sprites), 3 environment_diff (0796/0800/0803: no Camera/Image PnP device on this host), 3 pb64_extra (0813/0814/0816: 0-byte `gbsnippets_temp.dll` placeholder; PB/Win exits 0xC000007B, PB64 opens the dialog), 6 semantic_equivalent_no_window (1106/1199/1410/1411/1416/1468; 1199 BMP byte-identical), 0 diff/size_mismatch/no_pair/unexplained.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. Full `--compile-all`: x64 576/0, i686 576/0; `--all-headless`: 414 compiled / 410 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.297 (2026-12-21)

Gary Beene corpus batch 25 finalization: 50 previously unused samples compiled with PB64Basic x64/i686 and PB/Win 10 x64 and compared pixel by pixel. 26 of 50 outcomes are pixel-identical, 6 differ (animation frame timing, toolbar icon rendering, unseeded `Rnd` row order, one WebBrowser page shifted 2 px), 1 is near, 1 differs in window height by 9 px, and 16 have no usable PB/Win pair; 0 unexplained. The main fix turns the WebBrowser COM container sample 1295 from a crash into a working window.

* **COM INTERFACE blocks and early-bound vtable dispatch.** Parser records top-level `INTERFACE Name [DIRECT|IDBIND]` / `INHERIT` / `METHOD` blocks (`Program.interfaces`, `InterfaceDecl`, `InterfaceMethod`), and `CLASS ... AS EVENT | AS COMMON` bodies keep their interface methods in vtable order. Codegen emits a COM vtable per `AS EVENT` / `AS COMMON` class (`ensure_com_class`) and resolves interface method calls by declared slot (`iface_decl_method`, IUnknown base = 3 slots) before falling back to late binding; interface-to-interface assignment calls `QueryInterface` when the destination declares its IID. `pWindow.CreateWindow(...)` stays a member call (WinUser.inc's `MACRO CreateWindow = CreateWindowW` is no longer expanded across the dot).
* **x64 COM pointer widths.** `TypeField.raw_name` keeps the programmer's spelling so the `p` + uppercase rule can widen 32-bit header pointer fields (`CWindow_CREATEPARAMS.pWindow`, vtable slots spelled `AS DWORD`, `pthis`); `PSI` and BYREF `ppv*` out-pointers are QUAD on x64 end to end, including recording the widened parameter shape. `WNDCLASSEX.cbWndExtra` is rounded up to the pointer size on x64. CLASS instances are allocated below 4 GB so 32-bit header fields can still hold their addresses. The runtime adds `pb_unk_is_pbclass` / `pb_unk_addref` / `pb_unk_release` / `pb_unk_queryinterface` so the x64 IUnknown trio accepts PB class instances, and `pb_com_disp_param_count` for dispatch calls.
* **i686 link fix.** `DefWindowProcW` is declared per target (`unsigned int` wParam/lParam on i686), so the stdcall import matches `_DefWindowProcW@16`; the x64-shaped prototype produced `_DefWindowProcW@24` and every i686 example failed to link.
* **Language and runtime details.** `WHILE ... LOOP` accepted as an alias of `WHILE ... WEND`; `o.Method arg1, arg2` without parentheses; `GRAPHIC BITMAP END` optional `[hBmp&]`; `XPRINT(TEXT.SIZE.X|Y, s$)` function form plus `XPRINT PRINT TAB(n)` / `SPC(n)` (`pb_xprint_tab` / `pb_xprint_spc`); builtin equates extended.
* **Batch 25 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 26 identical, 6 diff (0436 toolbar icons 1.406 %, 1463 3-click sort 1.182 % unseeded `Rnd`, 1125 tiled images 2.276 %, 1295 WebBrowser page 10.089 % shifted 2 px, 0917 10.069 % and 1111 24.326 % animation frames), 1 near (1107 sprite 0.617 %), 1 size_mismatch (1658 video resolution window 1920x1071 vs 1920x1080), 16 no_pair (console samples, PB/Win reference crashes, or PB64 exits), 34 pairs.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. Full `--compile-all`: x64 576/0, i686 576/0; `--all-headless`: 414 compiled / 410 ran ok / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.296 (2026-12-19)

Gary Beene corpus batch 24 finalization: 50 previously unused samples compiled with PB64Basic x64/i686 and PB/Win 10 x64 and compared pixel by pixel. 45 of 50 outcomes are pixel-identical, 4 have no PB/Win reference capture because the PB/Win build crashes during CWindow WebBrowser event setup (PB64 runs), and 1 is an environment-only difference from live foxnews.com page-load timing; 0 near, 0 diff, 0 unexplained.

* **Runtime / controls.** RichEdit1 modal-focus scroll guard preserves the control scroll position across registered window messages and restores the ShowWindow / SetActiveWindow / initial-focus order (0667). RichEdit50W default font, modal edit-like font and dialog default font now follow PB/Win 10 (0619, 0646, 1470, 1471). GRAPHIC `CONTROL SET CLIENT` geometry adds the +2px PB/Win border extent (1174). Fixed-string stores cap the copy length to the destination element size, and WSTRING BSTR slots zero two UTF-16 terminator bytes (0005). New `pb_wcstr_to_bstr` / `pb_wcstr_to_ansi` helpers convert raw UTF-16 C strings.
* **Codegen and language semantics.** OPTIONAL BYVAL parameters clear result slots by LLVM IR type (1609). Pointer-valued local slots and DWORD/LONG COM pointer fields are widened to I64 on x64, and native 8-byte packing is preserved for Win64 pointer fields in 32-bit headers (1287, 1282). `compile_for` uses an effective I64 wide counter. Parser resolves `$$` as WString before generic string comparison. Preprocessor expands inline multi-line MACRO invocations for WINAPI III OLECON.INC headers, and builtin equates cover LVM / HRESULT / COM / VT_* constants.
* **Batch 24 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 45 identical, 4 reviewed `pb64_extra` (1292, 1293, 1294, 1317: the PB/Win 10 reference exits 0xC0000005 while creating the CWindow WebBrowser event sink; PB64 opens and stays alive), 1 reviewed `environment_diff` (1287: live foxnews.com WebBrowser load timing; blank/blank reruns are identical), 0 near, 0 diff, 0 no_pair, 0 unexplained. 46 plausible pairs = 45 identical + 1 reviewed environment_diff.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. Full `--compile-all`: x64 576/0, i686 576/0; `--all-headless`: 414 compiled / 410 ran ok / 0 failed / 4 no-exe. `examples/batch500_test.bas` remains the release-gate compile/run witness. No statement coverage change (952 rows, 918 implemented).

### v0.2.295 (2026-12-18)

Installer fix: `setup.bat` now reports an error and exits with code 1 when a running JK-IDE locks `userdll.dll`, instead of printing a false success message.

* **JK-IDE addon copy failure detection.** After copying `userdll.dll` to the JK-IDE root and `Addon\` folder, `setup.bat` now checks `errorlevel` after each copy. If either copy fails (for example because JK-IDE is still running and Windows keeps the DLL locked), it prints `[ERROR] Could not update the JK-IDE addon files in: <folder>` and `[ERROR] Close JK-IDE completely, then run setup.bat again.`, sets `SETUP_RC=1`, skips the remaining JK-IDE steps, and exits with code 1.
* **Reproduction context.** Reported in PUMP thread 142 when a JK-IDE build reported a missing path and exit code 3 after `setup.bat` had claimed the addon files were updated. The DWM sample itself compiles on x64; the remaining exit code 3 is a stale `JKIDE.ini` path pointing at a removed compiler folder, not a compiler defect.
* **Tests.** Temporary harness runs covered both branches with a locked target: failure printed both error lines and returned exit code 1; the success branch still printed the ok message and returned 0. `examples/batch500_test.bas` remains the release-gate compile/run witness because no compiler or runtime code changed. No statement coverage change (952 rows, 918 implemented).

### v0.2.294 (2026-12-18)

Gary Beene corpus batch 23 finalization: 50 previously unused samples compiled with PB64Basic and PB/Win 10 (x64 and i686) and compared pixel by pixel. 42 of 50 sample outcomes are pixel-identical, 6 sprites are repeat-proven nondeterministic, 1 sample fails on both compilers from a shared LO(BYTE) quirk, and 1 has no PB/Win reference capture because the PB/Win build crashes during initialization; 0 near, 0 diff, 0 no_pair, 0 unexplained.

* **ASCIIZ PTR dereference to BSTR.** `StartupInformation.@lpTitle` (a raw `LPSTR` from `GetStartupInfoA`) was passed to string builtins as if it were a BSTR, reading a garbage length header and crashing. New runtime `pb_cstr_to_bstr` measures the NUL-terminated C string and allocates a BSTR; `Expr::Deref` on an `ASCIIZ PTR` target calls it. Gary Beene 0210 is identical.
* **Docked status bars and toolbars.** `CONTROL ADD STATUSBAR ..., 0,0,0,0` creates a 0x0 status bar that only docks after `WM_SIZE`. The runtime sends the parent's initial client size when creating a status bar and forwards `WM_SIZE` from the dialog window procedure to direct child `msctls_statusbar32` / `ToolbarWindow32` controls (`TB_AUTOSIZE`). Gary Beene 0212, 0215 and 1616 render identically; 1616 also uses the screen BitBlt capture path for its callback `WM_PAINT` grid.
* **FOR floating-point bounds and STEP rounding.** `compile_for` converts float start/end/step to the integer loop counter with `fptosi_round` (ties-to-even) instead of truncation. `For x = 0 To 150 Step 150/8` now uses step 19 (18.75 rounds to 19), matching PB/Win 10; previously 18 shifted every hatch line. Gary Beene 0997 is identical.
* **GRAPHIC POLYGON / POLYLINE UDT coordinate rounding.** `pb_poly_udt_points` converts SINGLE vertex coordinates to LONG with round-to-nearest, ties-to-even (`pb_f32_to_long_rne`) instead of C truncation, matching PB/Win 10. Gary Beene 0913 and 0914 go from 0.15 % / 0.72 % edge residuals to pixel-identical same-state burst frames; 0918 stereogram animation is also pixel-identical under same-state burst capture.
* **CLASS / INTERFACE and language semantics.** Parser pre-scans `INTERFACE` names and drains pending `CLASS` methods at end of file, so interfaces declared after `PBMAIN` and classes at the end of the file resolve; object creation invokes `Class Method Create`; `INCR` on an implicit instance field uses `this` (1386, 1387, 1389, 1392). `FUNCTION = udtvar` to a dynamic String uses TYPE SET raw-byte semantics (0197); `EXE.PATH$`/`NAME$`/`FULL$`/`INST` passed BYREF yields a temporary slot (0866); an empty string literal passed to an ASCIIZ BYREF parameter passes NULL (1449, 1453); `FORMAT$` converts DWORD unsigned (1597); `MSGBOX` converts a WString concatenation and title through `pb_acode` to ANSI (1253).
* **Runtime and control defaults.** Regex capture writes are skipped when the caller passes NULL arrays (`pb_regex_scan`, 1512); ANSI one-character resource names are no longer misread as UTF-16 (0444); `FRAME` defaults to `0x50000007` without BS_LEFT/BS_TOP, `LISTVIEW` defaults to `0x50000009` (REPORT | SHOWSELALWAYS, no SINGLESEL), a style-less `GRAPHIC` adds WS_TABSTOP, and modal initial focus picks the first visible enabled non-static tab-stop in creation order (0036).
* **Batch 23 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 42 identical, 6 `nondeterministic` (1112/1113/1114/1115/1116/1118 sprites call argument-less `Randomize`, self-repeat evidence recorded), 1 `pb64_extra` (1083: the PB/Win reference build crashes during initialization with 0xC000041D, while PB64 opens normally), 1 `both_error` (0919: both builds hit the shared `LO(BYTE, byref \\ 256)` low-WORD quirk, PB64 reports trapped Error 6 and PB/Win reports untrapped Error 5), 0 near, 0 diff, 0 no_pair, 0 unexplained.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. Full `--compile-all`: x64 576/0, i686 576/0; `--all-headless`: 414 compiled, 410 ran ok, 0 failed, 4 no-exe. `examples/batch500_test.bas` verifies GRAPHIC POLYGON UDT ties-to-even vertex rounding. No statement coverage change (952 rows, 918 implemented).

### v0.2.293 (2026-12-18)

Gary Beene corpus batch 22 finalization: 50 previously unused samples compiled and compared against PB/Win 10. 47 of 50 screenshot pairs are pixel-identical; 2 reviewed PB64-extra cases, 1 nondeterministic case, and 0 unexplained near/diff/no-pair differences.

* **Re-entrant dialog callbacks.** `pb_dialog_set_text` now copies text to a stack or heap buffer before calling `SetWindowTextA`, so a nested `WM_SETTEXT` callback cannot overwrite the temporary string. New `pb_invoke_dialog_cb` saves and restores all callback globals, the NM snapshot and the callstk frame; the nine callback call sites in `pb_wndproc` use it. Gary Beene 0690 (title survives temp-string and nested `WM_SETTEXT` re-entry) is identical.
* **GRAPHIC control scalar parameters.** The `CONTROL ADD` branch for `TOOLBAR`, `STATUSBAR`, `GRAPHIC` and `HEADER` normalizes `id`, `x`, `y`, `w`, `h`, `style` and `exstyle` to 32-bit values. Gary Beene 1231 creates the Graphic control at the right size and the OpenGL cube renders; identical.
* **Same-size GRAPHIC BITMAP LOAD.** `pb_graphic_bitmap_load_ex` reads the native bitmap dimensions with `GetObjectA`; when the requested width and height equal the native size it returns the loaded handle unchanged instead of running the 565 quantizer. Quantization now applies only to real resizes. Gary Beene 1224 texture mapping is identical after adding its missing `garyfaceb.bmp` fixture dependency (deterministic generator in `prepare_batch22.py`).
* **Sample-side 64-bit correction.** Gary Beene 0695 declares `pDoc` as `Quad` so the pointer is not truncated on x64; identical.
* **Batch 22 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 47 identical, 2 reviewed `pb64_extra` (0676 Scintilla notification trace; 1232 in-work window-tree match with PB64 cube and masked PB/Win capture), 1 `nondeterministic` (1212 `Randomize Timer` height field, repeat evidence), 0 near, 0 diff, 0 no_pair, 0 unexplained.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. Full `--compile-all`: x64 575/0, i686 575/0; `--all-headless`: 413 compiled, 409 ran ok, 0 failed, 4 no-exe. `examples/batch499_test.bas` with `batch499_test.bmp` verifies a native-size 4x4 BMP keeps its 24-bit pixels. No statement coverage change (952 rows, 918 implemented).

### v0.2.292 (2026-12-17)

PB64Basic overlay include folder for missing Windows constants (GitHub Discussion #13, reported by Erol-2022).

* **WinExtra.inc overlay.** New `include\PB64Basic\WinExtra.inc`, kept outside Jose Roca's unmodified header folder, provides `%MF_UNCHECKED = &H00000000` (absent from the 3.1.07 headers) and `%TPM_RIGHTBUTTON = &H0002` (defined only in DDT.inc; the WinUser.inc lines are malformed). `#INCLUDE ONCE "WinExtra.inc"` works when the overlay folder is on the include path.
* **Portable setup integration.** `setup.ps1` appends `IncludeDir=include\PB64Basic` after the chosen Windows API include folder in `PB64Basic.ini`, so the compiler searches the overlay after the main headers, including when setup choice 0 leaves the main IncludeDir empty. `setup.bat` skips the overlay entry when copying IncludeDir into `JKIDE.ini` as `Pb64Inc`.
* **Packaging and docs.** `README-PB64Basic.txt` points to the overlay folder; `verify_release_zip.py` requires `include/PB64Basic/WinExtra.inc` in the release ZIP (42 checks). Corrected control-character typos in the v0.2.291 CHANGELOG/README note (`examples/batch032_test`, `batch316_mat_test`).
* **Tests.** `examples/batch498_test.bas` verifies both equate values and the include guard. x64 and i686 probes compile and run exit 0 with `#INCLUDE ONCE "WinExtra.inc"`; a relative `PB64Basic.ini` IncludeDir resolves the overlay with an empty main IncludeDir and with a main-plus-overlay pair. No statement coverage change (952 rows, 918 implemented).

### v0.2.291 (2026-12-17)

Gary Beene corpus batch 21 finalization: 50 previously unused samples compiled and compared against PB/Win 10. 48 of 49 screenshot pairs are pixel-identical; 2 environment differences are documented with evidence (1 live HTTP Date header, 1 no print spooler), and 0 remain unexplained.

* **FONT NEW default 8 pt.** `GRAPHIC FONT` and `FONT NEW` now share the 8.0-point default (previously 12.0); Gary Beene 0273 is pixel-identical.
* **GRAPHIC control client-area sizing.** In non-virtual mode, `CONTROL SET SIZE` on a GRAPHIC control treats width/height as client-area dimensions and converts them through `AdjustWindowRectEx`; virtual mode keeps outer-window sizing. Samples 0991, 0992 and 1542 lose the extra 1 px right/bottom border.
* **Graphic Get DC survives resize.** Resizing now reuses the existing DC and swaps the backing bitmap (copying old pixels first), so an HDC saved before `DIALOG SHOW` stays valid. Sample 1626 screen magnifier works.
* **%MIX_* ROP3 and STRETCH PAGE.** Added the 16 PB/Win `%MIX_*` built-in equates and `pb_mix_rop3` mapping for GRAPHIC/XPRINT stretch and XPRINT COPY; `GRAPHIC STRETCH PAGE` presents the updated control. Samples 1056 and 1063 are identical.
* **Column-major 2D arrays.** All ordinary and `AT` multi-dimensional arrays now store the first subscript fastest; dynamic descriptors compute strides from earlier live dimensions, and ARRAY ASSIGN flat ordinals map directly to slots. Sample 1225 texture mapping is pixel-identical.
* **MAT algebra uses column-major storage.** IDN, TRN, * and INV in pb_mat_identity, pb_mat_trn, pb_mat_mul and pb_mat_inv now index as row + col*rows, and MAT multiplication reads the source column count dynamically. examples/batch032_test and batch316_mat_test pass again.
* **XPRINT COPY forms and bare XPRINT.** Parser accepts the three official COPY layouts (plus optional style), codegen routes them to `pb_xprint_copy_bmp`, and a bare XPRINT emits `pb_xprint_newline`.
* **CODEPTR end labels.** A bare label immediately after a `!db` data table is registered as base+length, so `CODEPTR(end)-CODEPTR(start)` returns the table size.
* **Default Win32 import libraries.** New links include wininet, wsock32, netapi32, setupapi, iphlpapi, secur32, crypt32 and mapi32, covering the system DLLs recognized by `is_win32_stdcall_dll`.
* **i686 inline assembly.** Pointer operands fall back to `*m` memory-slot constraints when the 6-GPR budget is exhausted, avoiding "requires more registers" errors.
* **Batch 21 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 48 identical, 2 environment_diff (1270 live HTTP Date header at 0.040%; 1401 clipboard XPrint with no print spooler), 0 near, 0 diff, 0 no_pair, 0 unexplained. Missing input assets for 1048/1079/1080 are documented synthetic placeholders; 1245 reuses WinMsg.dll from batch 2.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, fmt/clippy clean. Full `--compile-all`: x64 573/0, i686 573/0; `--all-headless`: 411 compiled, 407 ran ok, 0 failed, 4 no-exe. `examples/batch497_test.bas` covers `%MIX_*` constants, column-major flat overlay and CODEPTR end-label ranges. No statement coverage change (952 rows, 918 implemented).

### v0.2.290 (2026-12-16)

Gary Beene corpus batch 20 finalization: every remaining run/semantic difference was either fixed at the compiler/runtime layer or classified with evidence. 44 of 49 screenshot pairs are pixel-identical, 2 are near (0.026 % and 0.028 %), 4 are reviewed non-bug differences, and 0 remain unexplained.

* **GRAPHIC GET/SET BITS on GRAPHIC controls.** GET BITS now reads the control backing bitmap as an 8-byte header plus top-down 32-bpp pixels, and SET BITS replaces that backing bitmap and its stored dimensions. The header is decoded through unsigned bytes so a height such as 200 is no longer sign-extended to -56 and copied as 56 rows. Gary Beene 1013 Fire II is pixel-identical.
* **Fresh-process default RND stream.** The default PRNG state is `0xFFFFFFFF`; the previous constant was the state after 27 draws in an earlier probe. The first bare `RND` is again 0.9686200609, matching PB/Win 10.
* **GRAPHIC RENDER ICON resampling.** Icon resizing now uses inclusive-endpoint straight-alpha bilinear sampling with `GetIconInfo`, matching PB/Win 10's 1 px halo and blue core on a 16x16 to 24x24 help.ico. Gary Beene 1036 Read and Store Icon is pixel-identical.
* **GRAPHIC PRINT numeric spacing.** Numeric `GRAPHIC PRINT` appends one trailing space after the `STR$` text, as measured with `GRAPHIC GET POS`, and widens the opaque background cell to match PB/Win 10. GRAPHIC angle-to-point conversion now truncates instead of rounding.
* **REDIM AT global arrays and overlays.** `REDIM ... AT address` on a global array now uses a module-level pointer slot so later callbacks do not read a dangling stack pointer; runtime bounds route through `pb_dynamic_array_bind`. 2D overlay arrays use column-major order (first subscript fastest), mapping a pixel array onto `StrPtr(bmp$) + 8`. 1013 Fire II's bitmap overlay now works.
* **Preprocessor equate fixes.** String equates are no longer expanded inside string literals (1421 WordWrap keeps its parenthesized `$crlf` text verbatim and becomes pixel-identical); literal suffix chains such as `&HFFFFFFFF???` are consumed whole, so WinAPI equates like `%HWND_TOPMOST` no longer fall back to 0.
* **Batch 20 final measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 44 identical, 2 near (0.026 %, 0.028 %), 1 semantic equivalent without a window (0869), 1 nondeterministic (1054 `Randomize Timer`), 1 PB64 extra (1078 world-transform bitmap), 1 environment difference (1654 desktop window order), 0 unexplained diffs.
* **What remains differs, honestly classified.** 013 is a 0.028 % desktop capture residual; 038 is a 0.026 % same-state burst frame residual where GRAPHIC PIE radial edges differ by about 1 px; 014 calls SHFileOperation without a window on either side; 028 shows PB64 self-diff 17.492 %, PB/Win self-diff 19.456 %, cross-build 18.563 %; 033 draws the rotated bitmap in PB64 while PB/Win 10 Redraw restores the stored unrotated image; 049 lists live desktop windows whose HWND order and transient shell windows change between runs, and a controlled snapshot probe matches.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, `cargo fmt --check` clean, `cargo clippy --all-targets -- -D warnings` clean. Full `--compile-all`: x64 572/0, i686 572/0; `--all-headless`: 410 compiled, 406 ran ok, 0 failed, 4 no-exe (known helper fixtures). `examples/batch496_test.bas` covers the equate and fresh-RND checks. No statement coverage change (952 rows, 918 implemented).

### v0.2.289 (2026-12-16)

Gary Beene corpus batch 20: 50 previously unused samples compiled with both compilers and compared against PB/Win 10 pixel by pixel. This release fixes the GRAPHIC and x64 pointer-width defects the batch exposed.

* **GRAPHIC PRINT accepts numeric arguments.** `GRAPHIC PRINT` passed integer and float expressions through the string pointer conversion, which bitcast the value instead of formatting it; a LONG array element such as `Graphic Print D(i,j)` became an invalid pointer and crashed. Numeric values now go through the same number-to-string path as `STR$`. Gary Beene 1638 Sudoku is pixel-identical.
* **BYREF calls pass UDT fields by address.** A nested field such as `wList(iCount).R` was copied to a temporary before a BYREF API call, so `GetWindowRect` filled the temporary and left every element at zero. `Expr::TypeMember` now takes the field address. Gary Beene 1654 WinSpy II restores its 183x439 window and real coordinates; the residual 5.913 % is desktop window enumeration order between runs.
* **Graphic Set Size on a GRAPHIC control.** The control branch uses a client-size target and resizes the retained off-screen canvas; Gary Beene 1655 Word Cloud is pixel-identical.
* **World-transform presentation.** A GRAPHIC control DC switched to `GM_ADVANCED` with a world transform made the presentation `BitBlt` fail and left the control blank. `pb_graphic_src_blit` now saves the transform, presents with identity, and restores it. Gary Beene 1078 World Transform draws the rotated sprite; the residual 36.557 % is the animation frame captured on each side.
* **GRAPHIC WINDOW ownership and thread targets.** `Graphic Attach hWin, 0` now rebinds an existing GRAPHIC WINDOW backing DC and bitmap through `pb_graphic_attach_gw`; switching targets no longer caches or deletes a GRAPHIC WINDOW DC (`pb_graphic_release_current_dc`); `pb_gw_track_replace` updates the slot after `Graphic Set Bits`. Graphic target state is thread-local so a timer's attach/detach cannot clear another thread's target. The default Graphic text background is white and a GRAPHIC WINDOW starts with the COLOR_BTNFACE face; word wrap defaults to off and wraps whole words when enabled. Gary Beene 1120 Sprite 13 previously crashed at line 234; it now runs at about 24.98 fps on both sides, with a 16.879 % residual from sprite positions at grab time.
* **64-bit handle variables in 32-bit source.** `is_win64_handle_var_name` now treats LONG variables whose names end in `START`, `BASE` or `OFFSET` as pointer-wide, so `BmpStart = StrPtr(s) + 8` is not truncated on x64. Same-length string assignment reuses an existing writable buffer (checked with `IsBadWritePtr`) so a `STRPTR` alias taken before the assignment stays live and `Bmp2 = Bmp` stops allocating every frame. `examples/batch495_test.bas` checks both.
* **Other parser fixes.** `OPEN ... SHARED AS #n`, `?(args)` as the function form of the `?` MSGBOX shorthand, `SCREEN(...)` as a function, and `GRAPHIC(CLIP.X/Y)` clip extents.
* **Batch 20 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50. Run/semantic layer: 40 identical, 2 near (0.004 %, 0.155 %), 6 diff (1.78 % to 63.24 %), 2 without a window pair.
* **What remains differs.** 002 and 013 are a tiny pixel residual and a desktop screen-capture timing difference; 020 Fire II depends on frame rate; 024 Icon Test uses a synthetic help.ico; 028 Maze uses `Randomize Timer`; 1078 and 1120 are grabbed at different animation frames; 1654 lists desktop windows in a different order; 014 Move to Recycle Bin has no window on either side; 036 is a zero-size screensaver dialog that neither harness can capture.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, `cargo fmt --check` clean, `cargo clippy --all-targets -- -D warnings` clean. Full `--compile-all`: x64 571/0, i686 571/0; `--all-headless`: 409 compiled, 405 ran ok, 0 failed, 4 no-exe (known helper fixtures). No statement coverage change (952 rows, 918 implemented).

### v0.2.288 (2026-12-16)

Compiler fixes from the batch 19 follow-up: narrower `FOR` loop variables and 0-based `ARRAY SCAN`.

* **`FOR` loop control variables keep their declared width.** `compile_for` now converts the start value and reads the loop variable through its declared type (`Integer`, `Word`, `Byte`, `Long`) instead of always loading and storing a 32-bit value into a narrower slot. A `FOR i AS INTEGER = 1 TO 3` loop no longer stays at 1 or corrupts adjacent locals; Gary Beene 1534 now compiles, runs and captures a matching window pair (`near`, 0.991 %). The residual difference is RichEdit first-line colour/strikeout attributes, not loop control.
* **`ARRAY SCAN` with a 0-based array.** The compiler rebases an explicit source start subscript by the declared `LBOUND` before calling the runtime scanner (which works in 1..total ordinals); the default start remains the first element. `ARRAY SCAN s(0)` on a 0-based array now reports the same relative result as PB/Win 10 instead of one element later.
* **Regression example.** `examples/batch494_test.bas` checks `FOR` with `Integer`, `Byte` and `Word` counters and `ARRAY SCAN` with explicit/default starts on a 0-based `STRING` array (x64 and i686, exit 0).
* **Batch 19 status.** The 1534 `no_pair` from v0.2.286 is now `near` (0.991 %). The remaining 8 differences are unchanged: sample-side bitwise brush test (1617), source encoding (0638), capture focus/window/timing (1324, 1372, 0211, 0231), sample ANSI/Unicode mix (0654), and sample out-of-bounds access (0664).
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, `cargo fmt --check` clean, `cargo clippy --all-targets -- -D warnings` clean. Full `--compile-all`: x64 570/0, i686 570/0; `--all-headless` 408 compiled / 404 ran OK / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.287 (2026-12-16)

Installer release: the ZIP now carries José Roca's Windows API Headers III v. 1.07 unmodified, setup always asks which include folder to use, and the compiler reads that choice from PB64Basic.ini.

* **Bundled headers.** `include\WINAPI-III-3.1.07\` holds the complete set from the author's WINAPI_III_107 archive: 1,201 files, 78,555,444 bytes, byte-identical to the source. The author gave written permission to include and redistribute the complete, unmodified set with attribution (PUMP forum thread 142, post 1350). `THIRD-PARTY-NOTICES.md` in the package root quotes the license and the permission; `README-PB64Basic.txt` inside the header folder repeats the attribution. No WinFBX files are included, and the licensed PowerBASIC headers are still never redistributed.
* **Setup include menu.** `setup.ps1` now always prints a numbered list: every detected PowerBASIC installation (PB/Win, PB/DLL, PB/CC, ranked newest first), the bundled headers, and `0` to skip or type another folder path. A single detected folder is no longer taken silently; the user always chooses. `-NonInteractive` or redirected input takes the first entry. The result is written to `PB64Basic.ini` next to the installed compiler as `[Include]` `IncludeDir=...`; choice `0` writes an empty value.
* **Compiler reads `PB64Basic.ini`.** `PB64Basic.exe` now looks for `PB64Basic.ini` next to itself, then in the current directory, and appends its `IncludeDir=` folder to the include search path after any `--include-dir` or `/I` folders. An explicit command-line include folder still comes first; a relative `IncludeDir=` value resolves against the folder holding the ini. Unit tests cover BOM, comments, sections, quotes and relative paths.
* **JK-IDE.** `setup.bat` reads `IncludeDir` from `PB64Basic.ini` and writes it to `JKIDE.ini` as `Pb64Inc=...`, so PB64Basic builds started from JK-IDE use the same headers.
* **Docs.** README quick start and SETUP.md describe the numbered menu, the bundled headers and PB64Basic.ini.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 10/10, `cargo fmt --check` clean, `cargo clippy --all-targets -- -D warnings` clean. Full `--compile-all`: x64 569/0, i686 569/0; `--all-headless` 407 compiled / 403 ran OK / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).

### v0.2.286 (2026-12-16)

Gary Beene corpus batch 19: 50 previously unused samples (24 categories) compiled with both compilers and compared against PB/Win 10 pixel by pixel. Two compiler/runtime defects were fixed; the rest of the deltas are traced to the samples or to the capture environment.

* **`inttoptr` on a value that is already a pointer.** `DIM w(1) AS WORD AT STRPTR(s$)` (and the offset form `AT STRPTR(s$) + n`) asked the builder to convert a `ptr` to `ptr`, so clang rejected the whole module with `invalid cast`. `FunctionBuilder::inttoptr` now returns the operand unchanged when it is already a pointer. Regression: `examples/batch492_test.bas` (both AT forms, x64 and i686, exit 0).
* **`WM_CTLCOLORDLG` is now answered for custom dialog classes.** A PB/Win dialog procedure may return a background brush for its client area (Gary Beene 1617 builds a 10x10 pattern brush in `WM_INITDIALOG`). Our dialogs use a private window class, so Windows never asked the question and the client stayed flat grey. The window procedure now forwards `WM_CTLCOLORDLG` to the callback and returns its brush; `WM_ERASEBKGND` asks for that brush when the callback declines to paint and fills the client with it (the brush belongs to the program and is not deleted).
* **Batch 19 measurements.** Compile layer: PB64 x64 50/50, PB/Win 10 x64 50/50, PB64 i686 50/50 (`--compile-all` per sample, real EXEs). Run/semantic layer: 41 identical, 1 near (0.05 %), 3 diff (1.0 %, 2.9 %, 6.2 %), 1 size-mismatch diff, 4 without a comparable pair.
* **What the remaining deltas are.** 1617's `IF gShowGrid AND ghBrush` is a *bitwise* test, so the grid is painted only when the GDI brush handle happens to have bit 0 set - the PB/Win run got an odd handle, ours an even one; the sample renders grey under PB64 and the code path itself is faithful. 0638 is the PB/Win side reading a source file through the ANSI code page (PB64 shows the text, PB/Win shows mojibake, 1105 B vs 22805 B). 1324 logs two extra focus transitions because the capture steals focus. 1372 draws on a layered overlay window, and the two harnesses screenshot different windows (60x60 overlay vs the dialog). 0664 and 1534 exit with `Error 9` because their own source indexes out of range (`Dim s(2)` then `s(3)`); PB64 always bounds-checks, PB/Win does not by default. 0211 and 0231 are splash / inverted-window samples that the capture step could not grab on either side.
* **Boundaries recorded for the corpus.** `PowerCollection`, `PowerArray` and `PowerTime` are PB/Win runtime classes, not COM servers (no `HKCR\PowerCollection`, no CLSID), so late binding cannot reach them; supporting them needs built-in classes in the runtime. Samples whose source contains 32-bit inline assembly (`!pusha`, `!push esi`) cannot be built for x64 at all; batch 19 excludes them by rule.
* **Tests and regression.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 7/7, `cargo fmt --check` clean, `cargo clippy --all-targets -- -D warnings` clean. `examples/batch493_test.bas` covers two-dimensional dynamic arrays with a 0 lower bound. Full `--compile-all`: x64 569/0, i686 569/0; `--all-headless` 407 compiled / 403 ran OK / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented).
* **Runtime objects.** `pb_runtime_x64.obj` / `pb_runtime_x86.obj` were rebuilt with clang 22.1.8 for both targets and are shipped in the zip and the repository root.


### v0.2.285 (2026-12-15)

Header-compatibility release: José Roca's WINAPI III 3.1.07 header set now compiles end to end on both targets - **1186 of 1186 `.inc` files** build a probe EXE on x64 and i686.

* **How it was measured.** `compile_all_headers.py` (in `third-party/WinAPI-III-test/`) generates one probe per header (`#COMPILE EXE`, `#CONSOLE ON`, `#INCLUDE "Windows.inc"`, `#INCLUDE "<header>"`, an empty `PBMAIN`) and builds a real EXE, not a parse-only pass. The header root is the archive.org copy of José Roca's 3.1.07 tree (1,201 files, 78,555,444 B, Tree SHA256 split in two here so it fits a phone screen - join the halves without a space: `F9D9221BB06EDA6EEC34DF38FD6C2834` `D42EE70FE13DDB1AC996B7E1310B8C81`). Results: x64 1186 ok / 0 failed in 43.6 min, i686 1186 ok / 0 failed in 48.3 min; CSVs `results_x64.csv` / `results_x86.csv`, per-file logs in `logs_x64` / `logs_x86`.
* **Reserved words in name positions.** `token.rs` gained `keyword_spelling()` (the canonical spelling of every keyword) and `parser.rs` uses it wherever PB10 accepts a reserved word as a name: `METHOD Sub/Remove/Step`, `PROPERTY GET Union`, `DECLARE FUNCTION remove`, dotted members (`m_pDescriptors.Remove`), UNION/ TYPE fields (`empty AS BYTE` in WinSnmp.inc, `Next`, `Function`, `Dim`), and parameter names (`BYVAL remove AS LONG` in srv.inc, `BYVAL BYREF AS LONG` in time.inc).
* **Repeated pass modes.** `CGdipPath.inc:225` writes `BYVAL BYVAL startAngle AS SINGLE`. A pass-mode keyword directly followed by `AS` is now the parameter name; otherwise repeated `BYVAL`/`BYREF` are consumed as modifiers. Two parser tests pin both forms.
* **`MACRO` prefix false positive.** `MacroInstructionCount AS DWORD` (D3D10shader.inc:368) was treated as a macro definition header. `starts_with_keyword()` now requires a space, tab or end of line after `MACRO`, which also fixed the D3D10*/D3DX10*/D2DUtils set.
* **Single-line `MACRO` bodies** keep a trailing `' comment` out of the body (`MACRO DBL_EPSILON = 2.22e-016 ' ...` in CComplex.inc).
* **`#IF` inside a macro body** is evaluated when the macro is expanded (`MACRO OC_DP(st)` in OLECON.INC), instead of shipping the directive text into the parse stream.
* **Unterminated `INTERFACE` no longer swallows the file.** The block scanner only treats line-leading `INTERFACE` / `END INTERFACE` as delimiters (CDOSys.inc's `BYVAL Interface AS WSTRING` parameter used to raise the depth and hide `PBMAIN`), and reaching EOF with depth > 0 now reports `unterminated INTERFACE block (started on line N)`.
* **`v = ERROR %code`** builds a VT_ERROR variant (`vt=10` at +0, `scode` at +8), matching the layout documented in `pb_runtime.c`'s `pb_variant_missing` helpers (CVariant.inc:1508).
* **`^` accepts `@`.** `10 ^ @pv.scale` (CVariant.inc:1798) parses; `@` was previously only valid on the left of a power expression.
* **`CLASS METHOD` / `CLASS PROPERTY`** are parsed inside a `CLASS` body (CWindow.inc, CAfxSmtpMail.inc), and the fallback statement skipper can no longer spin on a single-line `IF ... ELSE` (the 600 s hang was a no-progress loop). A `peek()` watchdog turns any future no-progress loop into an immediate panic that names the token, line and file instead of hanging a build.
* **`"$CRT_DLLNAME"` inside a string literal** substitutes the DLL name without its own quotes (stdlib.inc:257 produced `LoadLibrary(""msvcrt.dll"")`).
* **`obj.@@ptr[0]`** — a double `@` member dereference — is accepted (UIRibbonPropertyHelpers.inc:290). A bracket index on a dereferenced member lowers to the same `PEEKPTR` form as `@ptr[i]`.
* **Tests.** `cargo test -p pb` 19/19, `cargo test --release -p pbcompiler` 7/7, `cargo fmt --check` and `cargo clippy --all-targets -- -D warnings` clean. `examples/batch491_test.bas` pins the reserved-word field names, the repeated `BYVAL` parameter and the version floor; it exits 0 on x64.
* **Full regression.** x64 `--compile-all` 567/0; x64 `--all-headless` 404 compiled / 400 ran OK / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented); batch 491 adds no keyword.
* **Boundaries.** The 1186 probes prove *compilation* only - none of the header functions was executed. The `ERROR n` variant layout follows the runtime's own comments and CPropVariant usage, and has not been checked line by line against the PB/Win documentation. Bracket indexing on a dereferenced member is lowered as a byte read (`PEEKPTR`), the same rule already used for `@ptr[i]`; PB/Win's exact width for `obj.@@ptr[i]` was not verified.

### v0.2.284 (2026-12-15)

Calling-convention fix: an explicit `BYREF ... AS ANY` parameter now receives the address of the argument, not its value.

* **The report.** Walt Decker's DWM frame demo declares `DwmSetWindowAttribute` with `BYREF pvAttribute AS ANY` and calls it with `policy` (1 = legacy, 2 = modern). Under PB/Win 10 the frame changes; under PB64Basic v0.2.283 the dialog and label work, but the frame does not change and the call returns `0x800703E6` (`ERROR_INVALID_ACCESS`).
* **Why it happened.** The parser recorded `AS ANY` but dropped the explicit `BYREF`; `compile_call_args` then sent every `AS ANY` argument through the by-value path. The call site passed `policy` itself as the pointer, so `DwmSetWindowAttribute` read address `0x1`. `CONTROL SET TEXT` was unaffected, which is why the label still changed and hid the failure.
* **Fix.** `Param` and `ParamInfo` now carry `is_byref`; the parser sets it when `BYREF` is present. The `AS ANY` fast path is taken only when `is_any && !is_byref && !is_byval_override`; an explicit `BYREF` falls through to the normal by-reference path and passes the variable's address. The generated call now passes `ptr %r2` (the `policy` alloca) instead of `inttoptr`.
* **Tests.** New parser test `declare_byref_any_keeps_explicit_byref`. The same demo returns `rc=0` on x64 and i686, and the frame switches between legacy and modern. `cargo test -p pb` 16/16, `cargo test --release -p pbcompiler` 7/7, fmt/clippy 0.
* **Full regression.** x64 `--compile-all` 566/0, i686 `--compile-all` 566/0, x64 `--all-headless` 404 compiled / 400 ran OK / 0 failed / 4 no-exe. No statement coverage change (952 rows, 918 implemented); batch 490 is reused.

The current release is listed here. The complete history is in [CHANGELOG.md](CHANGELOG.md).
