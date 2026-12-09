### v0.2.249 (2026-12-09)

Gary Beene batch 13 — 50 new samples (none used in batches 1–12), both compilers 50/50 compile; 49/50 windows launched plus one console-only sample; pixel result **45 identical / 3 near / 1 diff**, and a 48 s comparison MP4 is attached.

Compiler and runtime fixes in this batch:

- **`DIM ... AT` absolute arrays keep every element.** The forum sample `DIM m(10) AS DWORD AT VARPTR(s)` now prints `0 0` through `10 10`; parser keeps the `AT` clause, the array carries `absolute_base`, and codegen uses the compile-time shape instead of a THREADED descriptor.
- **TreeView notifications use the PB layout, not the native layout.** `NMTREEVIEWW` is 148 bytes with 4-byte packing (`itemOld@28`, `itemNew@84`, `itemNew.hItem@92`); the runtime now builds a PB-layout copy and tokenises both the ANSI (`-149/-148/-147/-146`) and Unicode (`-454/-455/-450/-451`) notification codes. This restores the `c:\` root and child expansion in 0129.
- **`HDS_FILTERBAR` gets a two-row header.** `pb_header_height()` reads `GWL_STYLE & 0x0100` and returns `(text_height + 6) * 2 + 1`; the header subclass handles `WM_STYLECHANGED` and nudges the ListView width so rows re-lay out. 0521 now matches PB/Win 10.
- **`CONTROL ADD GRAPHIC` auto-attaches the control**, matching the CHM rule when no explicit `GRAPHIC ATTACH` follows; drawing helpers check the target exists.
- **Real `HIMAGELIST` handles are accepted.** `Control Send ... TB_GETIMAGELIST` returns a native handle; the runtime no longer discards anything above the synthetic 1..`PB_IL_MAX` range.
- **`GRAPHIC ATTACH hBMP, 0` clears the previous control**, and bitmap stretch endpoints use PB/Win's inclusive coordinates; 0944 keeps its 160×120 bitmap instead of the old 198×148 canvas.
- **x64 `SetWindowLong(GWL_WNDPROC)` keeps the 64-bit procedure pointer.** A synthetic WNDPROC table (`pb_set_window_proc` / `pb_call_window_proc`) replaces the 32-bit `SetWindowLongW` call; 0990's user `WM_PAINT` now runs.
- **`ARRAY ASSIGN` on 2-D string arrays uses PB/Win column-major order.** The runtime maps column-major coordinates onto the compiler's row-major flat slots; 0241's bubble sort is identical.
- **`SIZEOF` constant evaluation, fixed-string array element IR, `PARSE`/`JOIN$` on `STRING*1` arrays** are covered by the 0196 return-UDT path.
- **Fixed-string array elements used as values decay to a BSTR, and `ARRAY SORT ... CALL CmpLen` resolves the bare `CmpLen` name.** `BYREF a AS STRING*4` now binds to the inline `[N x i8]` element rather than a BSTR slot; `RTRIM$` no longer receives an array by value. This removes the `C0000005` in `batch268_test` while keeping the 0196 path green.
- **`CHK_CONSOLE.EXE` is included in the zip.** v0.2.247's package omitted the wrapper while `JKIDE.ini` already pointed `Pb64Exe` at it; v0.2.248 added it; v0.2.249 copies it next to `PB64Basic.exe` and `verify_release_zip.py` requires it. A real `PRINT`/`PRINT AT` selects the console subsystem; `DDT` is debugger output and does not convert the `PRINT` into a MessageBox. `PRINT` writes the Windows console screen buffer, so a pipe or `stdout` redirect can look empty; capture the console window when testing. The wrapper also skips `#RESOURCE STRING` literals when absolutizing resource paths, so `RESOURCE$(STRING, 1)` keeps its text (`batch329_test`).

Verification boundaries, stated exactly:

- `0928` remains **diff 1.072%**: the image pixels are identical, but PB64's default dialog text uses a TrueType face while PB/Win 10 renders the `MS Sans Serif` bitmap strikes; this is a font-rasterisation difference, not a failed image operation.
- `0196` is **near 0.66%** (message-box font/placement), `1088` **near 0.08%** (screen-capture timing), `0942` **near 0.02%** (anti-alias phase).
- `1340` is a **console-only sample** (`no_pair`): both compilers produce an EXE and run it, but there is no window to capture.
- `CHK_CONSOLE.EXE` remains the packaged entry point. The x64 path ports first; i686 skips `pbabi64 port`; a real `PRINT` / `PRINT AT` without `#CONSOLE OFF` is treated as `#CONSOLE ON`.
- The pre-release wrapper sweep (all `examples\*.bas`, x64 and i686, compile and run) is recorded in `docs/archive/dev-notes/2026-12-09-chk-console-sweep.md`.
