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