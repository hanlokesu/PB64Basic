@echo off
rem 32-bit (i686) companion objects for the dual-target fixtures.
rem
rem WHY: PowerBASIC's default calling convention on 32-bit is SDECL
rem (stdcall), so a 32-bit companion object must export the decorated
rem symbol (`_sum@8`).  The x64 objects (sum.obj, batch327_data.obj) are
rem built by build_sum_obj.bat / the batch327 doc; these are their i686
rem counterparts, required by the `--target i686` sweep.
rem
rem Usage: run from anywhere; paths are relative to this file.
rem Requires clang (LLVM) on PATH.
setlocal
cd /d "%~dp0"

echo Building sum_x86.obj (32-bit stdcall sum) ...
clang -c -O2 --target=i686-pc-windows-msvc sum_x86.c -o sum_x86.obj
if errorlevel 1 goto :fail

echo Building batch327_data_x86.obj (32-bit EXTERN data block) ...
clang -c -O2 --target=i686-pc-windows-msvc batch327_data_x86.c -o batch327_data_x86.obj
if errorlevel 1 goto :fail

echo OK - 32-bit companion objects written:
echo   sum_x86.obj, batch327_data_x86.obj
echo The batch277 32-bit SLL is a source build:
echo   PB64Basic.exe build batch277_lib.bas --target i686-pc-windows-msvc --runtime-lib ..\pb_runtime_x86.obj -o batch277_lib_x86.sll
exit /b 0

:fail
echo [ERROR] clang failed. Is LLVM installed and on PATH?
exit /b 1
