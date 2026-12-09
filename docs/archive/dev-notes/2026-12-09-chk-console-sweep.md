# CHK_CONSOLE full example sweep — v0.2.249

Date: 2026-12-09

Gate: every `examples/*.bas` is built through `CHK_CONSOLE.EXE`; x64 is also
run headless. i686 runs are reported with their known GUI-heavy limits, not
claimed all-green.

Commands (from the repo root):

```
python <skill>\scripts\run_examples.py --compiler .\CHK_CONSOLE.EXE --runtime-lib .\pb_runtime_x64.obj --compile-all --report chk_console_x64_compileall.txt
python <skill>\scripts\run_examples.py --compiler .\CHK_CONSOLE.EXE --runtime-lib .\pb_runtime_x64.obj --all-headless --report chk_console_x64_headless.txt
python <skill>\scripts\run_examples.py --compiler .\CHK_CONSOLE.EXE --runtime-lib .\pb_runtime_x86.obj --target i686-pc-windows-msvc --compile-all --report chk_console_x86_compileall.txt
python <skill>\scripts\run_examples.py --compiler .\CHK_CONSOLE.EXE --runtime-lib .\pb_runtime_x86.obj --target i686-pc-windows-msvc --all-headless --report chk_console_x86_headless.txt
```

## Results (all four rounds invoke `CHK_CONSOLE.EXE`)

| Round | Compiled | Compile failed | Ran OK | Run failed | No EXE | Notes |
|---|---:|---:|---:|---:|---:|---|
| x64 `--compile-all` | 544 | 0 | — | — | — | 546 files total; 2 `_inc.bas` are include-only and not separately compiled |
| x64 `--all-headless` | 381 | 0 | 377 | 0 | 4 | 377/377 runnable passed; batch329 resource fix and batch277 host link race both cleared |
| i686 `--compile-all` | 539 | 5 | — | — | — | same five x64-only fixtures as the earlier direct-compiler run |
| i686 `--all-headless` | 377 | 4 | 364 | 9 | 4 | same nine historical GUI/runtime failures; i686 is not claimed all-green |

### x64 run failures fixed in this sweep

- `batch329_test` — `CHK_CONSOLE.EXE` treated every `#RESOURCE` quoted field as
  a relative file path and prefixed `#RESOURCE STRING, 1, "Batch329 string
  resource"` with the source directory, so `RESOURCE$(STRING, 1)` returned
  `C:\...\examples\Batch329 string resource`. The wrapper now skips
  `#RESOURCE STRING` (literal text) and only absolutizes file-backed resource
  types. Re-run: exit 0, `FAILURES: 0`.
- `batch268_test` — `C0000005` at `ARRAY SORT ... CALL CmpLen`.
  Two defects: a bare `CALL CmpLen` parsed as `Variable` so codegen passed a
  null comparator; and `BYREF a AS STRING*4` still bound the parameter as a
  BSTR slot after fixed-string array elements became inline `[N x i8]`.
  Fixed both. Output is `scall=a|bb|ccc|xxxx`, exit 0.
- `batch325_test` and `batch329_test` — both pass when run individually and in
  the full headless sweep after the same rebuild.

### i686 expected compile failures

`batch260_link_test`, `batch277_host_nodeclare`,
`batch285_asm_math_test`, `batch327_test`, and the duplicate
`batch327_test - Copy.bas` are x64-only fixtures or reference x64 objects.

### i686 run failures (known, not fixed in this release)

`batch068_test` (XPRINT), `batch164_test` (toolbar/statusbar),
`batch167_test` (progressbar), `batch168_test` (control handles),
`batch172_test` (ListView navigation), `batch189_test` (graphic),
`batch273_test` (exit 17), `batch304_test` (C0000005),
`batch316_mk_test` (3 assertion failures).

These are 32-bit GUI/runtime limits already present before the batch-13
changes; this release does not claim i686 headless parity.

## Console semantics probe (DIM ... AT + PRINT)

The forum sample

```basic
FUNCTION PBMAIN () AS LONG
    LOCAL s AS STRING*44
    LOCAL i AS LONG
    DIM m(10) AS DWORD AT VARPTR(s)
    FOR i=0 TO 10
        MID$(s, 4 * i + 1, 4) = MKL$(i)
    NEXT
    FOR i=0 TO 10
        PRINT i,m(i)
    NEXT
    WAITKEY$
END FUNCTION
```

has no `#CONSOLE ON/OFF`. `CHK_CONSOLE.EXE` reports `PRINT found without #CONSOLE directive: add --console`; both `x86_64-pc-windows-msvc` and `i686-pc-windows-msvc` builds produce subsystem 3 (Windows CUI), and both print `0 0` through `10 10` in a console window. The i686 build logs `32-bit target: skip pbabi64 port`.

This also fixes the apparent "run failed" when output is piped: `PRINT` writes the Windows console screen buffer, not ordinary stdout. A pipe or `stdout` redirect can be empty even though the window displays the rows. `DDT` is debugger output and does not turn `PRINT` into a MessageBox; console subsystem is the correct choice when a real `PRINT`/`PRINT AT` is present.

## Harness fix found by the sweep

`run_examples.py` deleted `batch277_conversion.sll` when it skipped the
non-runnable SLL source, so `batch277_conversion_host` failed to link. The
non-runnable branch now keeps `.sll`/`.dll` and removes only
`.exe/_x64.exe/_x86.exe/.ll/.obj/.log`.
