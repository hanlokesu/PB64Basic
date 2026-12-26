# SQLite 3.55.0 (public domain)

These files are bundled with PB64Basic so a release ZIP is self-contained for
SQLite projects on Windows x64 and i686.

SQLite is in the public domain. The official copyright page explicitly allows
anyone to copy, modify, compile, sell, and distribute the original SQLite code
in source or binary form:
https://www.sqlite.org/copyright.html

Official downloads used for this folder (https://www.sqlite.org/download.html):

- sqlite-amalgamation-3550000.zip
  SHA256 C3408626159420E3096FF78825648787EB92E3E1250ECBAE1EA096CFEB1FD782
- sqlite-dll-win-x64-3550000.zip
  SHA256 7A33322371A02704554EACE07EEB93D05F424533BD58CA4208C982D944E5E046
- sqlite-dll-win-x86-3550000.zip
  SHA256 21AB280AAFEB868B02778D38254DDD942BEE70C2129D744604E13EC4E0B59EF0

## Folder layout

- `3.55.0/sqlite3.c` - official SQLite 3.55.0 amalgamation source.
- `3.55.0-x64/` - Windows x64 runtime and build files:
  - `sqlite3.dll` - official x64 DLL.
  - `sqlite3.lib` - x64 import library generated from `sqlite3.def`.
  - `sqlite3.obj` - x64 COFF object built from `sqlite3.c` with clang.
  - `sqlite3.def` - official export definition.
- `3.55.0-x86/` - the matching Windows i686 (32-bit) files.

Never mix architectures: an x64 EXE needs the `3.55.0-x64` files, and an i686
EXE needs the `3.55.0-x86` files.

## How to use

Dynamic route (`include\PB64Basic\sqlite3.pb64.inc`):

1. Copy `sqlite3.dll` and `sqlite3.lib` from the folder matching the target
   beside your source file.
2. Build with the include file; keep `sqlite3.dll` beside the output EXE.

Static route (`include\PB64Basic\sqlite3.static.pb64.inc`):

1. Build from the folder matching the target (it contains `sqlite3.obj`), or
   put a copy of that `sqlite3.obj` in the build directory.
2. The include file ends with `#LINK "sqlite3.obj"`, so the resulting EXE is
   self-contained and does not need `sqlite3.dll` at run time.

## Build flags for the bundled object files

```
clang --target=x86_64-pc-windows-msvc -O2 -c -DSQLITE_OMIT_LOAD_EXTENSION -DSQLITE_THREADSAFE=1 sqlite3.c -o sqlite3.obj
clang --target=i686-pc-windows-msvc   -O2 -c -DSQLITE_OMIT_LOAD_EXTENSION -DSQLITE_THREADSAFE=1 sqlite3.c -o sqlite3.obj
llvm-dlltool -m i386:x86-64 -D sqlite3 -d sqlite3.def -l sqlite3.lib
llvm-dlltool -m i386        -D sqlite3 -d sqlite3.def -l sqlite3.lib
```

The headers in `include\PB64Basic\` declare the verified 20-function SQLite C
API subset. SQLite 3.55.0 was tested with PB64Basic in all four combinations:
x64/i686 x dynamic/static. SHA256SUMS.txt lists the exact bytes in this folder.