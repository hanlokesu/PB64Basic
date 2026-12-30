# PB64Basic — Official Statement Coverage Matrix

> **Last updated from batch 528 (v0.2.321)** — 2026-12-30. All statements through batch 528 are reflected in this matrix.

Ground truth: **PowerBASIC official documentation** (MIT license, 735 keywords / 1282 topic pages, PB/Win 10+11 / PB/CC 6+7).

> **Status-column key**: `Implemented` = this project generates real code. `Established` = a keyword that is *mature in the official PB documentation* - it is **NOT** a claim that upstream benstopics/powerbasilisk implemented it. `Not implemented` = an official keyword this project does not implement yet. `FORK EXTENSION` = implemented by this project but **not** an official PB keyword. This matrix does not publish a count of upstream's own keyword set.

- Rows in this matrix: **954** (14 BLOCK, 289 FUNCTION, 5 OPERATOR, 613 STATEMENT, 32 FORK EXTENSION).
- **922** official keywords currently available (✅ Implemented by this project + ✅ Established in the official PB docs).
- **0** documented keywords still not implemented; **0** Tier-3 DDT GUI items deferred; **32** fork extension (implemented here, not an official PB keyword).

## Summary

| Status | Count | Notes |
|--------|-------|-------|
| ✅ Implemented (this project) | 920 | Real codegen added by this project (Win32 calls / runtime helpers / control flow) |
| ✅ Established | 2 | Mature in the official PB documentation (not a claim about upstream's shipped set) |
| ✅ **Total available** | **922** | Implemented + Established |
| ❌ Not implemented | 0 | Official PB keywords this project does not implement yet |
| 🔧 Fork extension | 32 | Implemented here but not an official PB keyword (ACOS, ACOSH, ARRAY SELECT, ASIN, ASINH, ATANH, ATN2, CBRT, COSH, COT, COTH, CSC, CSCH, DIALOG CENTER, ERF, EXPM1, FLOOR, GRAPHIC BITMAP CAPTURE, HYPOT, ISEVEN, ISODD, LOG1P, NUL, OBJEXTERN, PRINT AT, RESOURCE SAVE FILE, SEC, SECH, SINH, TANH, TRUNC, VERSION$) |
| 🔲 Proposed (not yet implemented) | 0 | Documented upstream, no codegen evidence yet |
| 🛠 Tier-3 DDT (deferred) | 0 | DDT GUI / window-callback framework, high effort, deferred |

## All keywords (954 rows)

|---------|------|----------|--------|
| ABS | FUNCTION | LLVM intrinsic | Implemented |
| ACCEL ATTACH | STATEMENT | PB/Win only | Implemented |
| ACODE | FUNCTION | PB/Win + PB/CC | Implemented |
| ACODE$ | FUNCTION | Win32 | Implemented |
| ACOS | FORK EXTENSION | LLVM intrinsic | Implemented |
| ACOSH | FORK EXTENSION | LLVM intrinsic | Implemented |
| AND | OPERATOR | PB/Win + PB/CC | Implemented |
| ANYCOM | STATEMENT | PB/Win only | Implemented |
| ARRAY ADD | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY ARRAYIX | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY ASSIGN | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY COPY | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY DELETE | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY INSERT | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY REDIM DECR | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY REDIM INCR | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY REVERSE | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY SCAN | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY SELECT | FORK EXTENSION | PB/Win + PB/CC | Implemented |
| ARRAY SHUFFLE | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY SORT | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY SWAP | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY TAGARRAY | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY TAGARRAY ERASE | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAY UNIQUE | STATEMENT | PB/Win + PB/CC | Implemented |
| ARRAYATTR | FUNCTION | PB/Win + PB/CC | Implemented |
| ASC | STATEMENT | PB/Win + PB/CC | Implemented |
| ASIN | FORK EXTENSION | LLVM intrinsic | Implemented |
| ASINH | FORK EXTENSION | LLVM intrinsic | Implemented |
| ASM | STATEMENT | PB/Win + PB/CC | Implemented |
| ASMDATA / END ASMDATA | BLOCK | PB/Win + PB/CC | Implemented |
| ATANH | FORK EXTENSION | LLVM intrinsic | Implemented |
| ATN | FUNCTION | LLVM intrinsic | Implemented |
| ATN2 | FORK EXTENSION | codegen builtin | Implemented |
| BEEP | STATEMENT | PB/Win + PB/CC | Implemented |
| BGR | FUNCTION | codegen builtin | Implemented |
| BIN | FUNCTION | codegen builtin | Implemented |
| BIN$ | FUNCTION | Win32 | Implemented |
| BIT | STATEMENT | PB/Win + PB/CC | Implemented |
| BIT CALC | STATEMENT | PB/Win + PB/CC | Implemented |
| BITS | FUNCTION | codegen builtin | Implemented |
| BITS$ | FUNCTION | Win32 | Implemented |
| BITSE | FUNCTION | codegen builtin (lvalue test-and-set) | Implemented |
| BUILD | FUNCTION | codegen builtin | Implemented |
| BUILD$ | FUNCTION | Win32 | Implemented |
| BYTE | FUNCTION | codegen builtin | Implemented |
| CALL | STATEMENT | PB/Win + PB/CC | Implemented |
| CALL DWORD | STATEMENT | PB/Win + PB/CC | Implemented |
| CALLSTK | STATEMENT | PB/Win + PB/CC | Implemented |
| CALLSTK$ | FUNCTION | Win32 | Implemented |
| CALLSTKCOUNT | FUNCTION | codegen builtin | Implemented |
| CB.CTL | FUNCTION | codegen builtin | Implemented |
| CB.CTLMSG | FUNCTION | codegen builtin | Implemented |
| CB.HNDL | FUNCTION | codegen builtin | Implemented |
| CB.LPARAM | FUNCTION | codegen builtin | Implemented |
| CB.MSG | FUNCTION | codegen builtin | Implemented |
| CB.NMCODE | FUNCTION | codegen builtin | Implemented |
| CB.NMHDR | FUNCTION | codegen builtin | Implemented |
| CB.NMHDR$ | FUNCTION | codegen builtin | Implemented |
| CB.NMHWND | FUNCTION | codegen builtin | Implemented |
| CB.NMID | FUNCTION | codegen builtin | Implemented |
| CB.WPARAM | FUNCTION | codegen builtin | Implemented |
| CBOOL | FUNCTION | codegen builtin | Implemented |
| CBRT | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| CBYT | FUNCTION | codegen builtin | Implemented |
| CBYTE | FUNCTION | codegen builtin | Implemented |
| CCUR | FUNCTION | codegen builtin | Implemented |
| CCUX | FUNCTION | codegen builtin | Implemented |
| CDBL | FUNCTION | codegen builtin | Implemented |
| CDWD | FUNCTION | codegen builtin | Implemented |
| CDWORD | FUNCTION | codegen builtin | Implemented |
| CEIL | FUNCTION | LLVM intrinsic | Implemented |
| CEXT | FUNCTION | codegen builtin | Implemented |
| CFLT | FUNCTION | codegen builtin | Implemented |
| CHDIR | STATEMENT | PB/Win + PB/CC | Implemented |
| CHDRIVE | STATEMENT | PB/Win + PB/CC | Implemented |
| CHOOSE | FUNCTION | codegen builtin | Implemented |
| CHR | FUNCTION | codegen builtin | Implemented |
| CHR$ | FUNCTION | Win32 | Implemented |
| CHRBYTES | FUNCTION | codegen builtin | Implemented |
| CHRTOOEM | FUNCTION | codegen builtin | Implemented |
| CHRTOOEM$ | FUNCTION | Win32 | Implemented |
| CHRTOUTF8 | FUNCTION | codegen builtin | Implemented |
| CHRTOUTF8$ | FUNCTION | Win32 | Implemented |
| CINT | FUNCTION | codegen builtin | Implemented |
| CLASS/END CLASS | BLOCK | PB/Win + PB/CC | Implemented |
| CLIP | FUNCTION | codegen builtin | Implemented |
| CLIP$ | FUNCTION | Win32 | Implemented |
| CLIPBOARD | STATEMENT | PB/Win + PB/CC | Implemented |
| CLNG | FUNCTION | codegen builtin | Implemented |
| CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| CLS | STATEMENT | PB/CC only | Implemented |
| CLSID | FUNCTION | codegen builtin | Implemented |
| CODEPTR | FUNCTION | codegen builtin | Implemented |
| COLOR | STATEMENT | PB/CC only | Implemented |
| COMBOBOX ADD | STATEMENT | PB/Win only | Implemented |
| COMBOBOX DELETE | STATEMENT | PB/Win only | Implemented |
| COMBOBOX FIND | STATEMENT | PB/Win only | Implemented |
| COMBOBOX FIND EXACT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX GET COUNT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX GET SELCOUNT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX GET SELECT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX GET STATE | STATEMENT | PB/Win only | Implemented |
| COMBOBOX GET TEXT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX GET USER | STATEMENT | PB/Win only | Implemented |
| COMBOBOX INSERT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX RESET | STATEMENT | PB/Win only | Implemented |
| COMBOBOX SELECT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX SET TEXT | STATEMENT | PB/Win only | Implemented |
| COMBOBOX SET USER | STATEMENT | PB/Win only | Implemented |
| COMBOBOX UNSELECT | STATEMENT | PB/Win only | Implemented |
| COMM | FUNCTION | Win32 | Implemented |
| COMM CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM LINE | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM LINE INPUT | STATEMENT | PB/Win | Implemented |
| COMM OPEN | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM PRINT | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM RECV | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM RESET | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM SEND | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM SET | STATEMENT | PB/Win + PB/CC | Implemented |
| COMM TIMEOUT | STATEMENT | PB/Win + PB/CC | Implemented |
| COMMAND | FUNCTION | codegen builtin | Implemented |
| COMMAND$ | FUNCTION | Win32 | Implemented |
| CONTROL ADD | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD ANIMATE | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD BUTTON | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD CHECK3STATE | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD CHECKBOX | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD COMBOBOX | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD FRAME | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD GRAPHIC | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD HEADER | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD HOTKEY | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD IMAGE | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD IMAGEX | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD IMGBUTTON | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD IMGBUTTONX | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD IPADDRESS | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD LABEL | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD LINE | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD LISTBOX | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD LISTVIEW | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD MONTHCAL | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD OPTION | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD PROGRESSBAR | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD RICHEDIT | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD SCROLLBAR | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD STATUSBAR | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD TAB | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD TEXTBOX | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD TOOLBAR | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD TRACKBAR | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD TREEVIEW | STATEMENT | PB/Win only | Implemented |
| CONTROL ADD UPDOWN | STATEMENT | PB/Win only | Implemented |
| CONTROL DISABLE | STATEMENT | PB/Win only | Implemented |
| CONTROL ENABLE | STATEMENT | PB/Win only | Implemented |
| CONTROL GET CHECK | STATEMENT | PB/Win only | Implemented |
| CONTROL GET CLIENT | STATEMENT | PB/Win only | Implemented |
| CONTROL GET LOC | STATEMENT | PB/Win only | Implemented |
| CONTROL GET SIZE | STATEMENT | PB/Win only | Implemented |
| CONTROL GET TEXT | STATEMENT | PB/Win only | Implemented |
| CONTROL GET USER | STATEMENT | PB/Win only | Implemented |
| CONTROL HANDLE | STATEMENT | PB/Win only | Implemented |
| CONTROL HIDE | STATEMENT | PB/Win only | Implemented |
| CONTROL KILL | STATEMENT | PB/Win only | Implemented |
| CONTROL NORMALIZE | STATEMENT | PB/Win only | Implemented |
| CONTROL POST | STATEMENT | PB/Win only | Implemented |
| CONTROL REDRAW | STATEMENT | PB/Win only | Implemented |
| CONTROL SEND | STATEMENT | PB/Win only | Implemented |
| CONTROL SET CHECK | STATEMENT | PB/Win only | Implemented |
| CONTROL SET CLIENT | STATEMENT | PB/Win only | Implemented |
| CONTROL SET COLOR | STATEMENT | PB/Win only | Implemented |
| CONTROL SET FOCUS | STATEMENT | PB/Win only | Implemented |
| CONTROL SET FONT | STATEMENT | PB/Win only | Implemented |
| CONTROL SET IMAGE | STATEMENT | PB/Win only | Implemented |
| CONTROL SET IMAGEX | STATEMENT | PB/Win only | Implemented |
| CONTROL SET IMGBUTTON | STATEMENT | PB/Win only | Implemented |
| CONTROL SET IMGBUTTONX | STATEMENT | PB/Win only | Implemented |
| CONTROL SET LOC | STATEMENT | PB/Win only | Implemented |
| CONTROL SET OPTION | STATEMENT | PB/Win only | Implemented |
| CONTROL SET SIZE | STATEMENT | PB/Win only | Implemented |
| CONTROL SET TEXT | STATEMENT | PB/Win only | Implemented |
| CONTROL SET USER | STATEMENT | PB/Win only | Implemented |
| CONTROL SHOW STATE | STATEMENT | PB/Win only | Implemented |
| COS | FUNCTION | LLVM intrinsic | Implemented |
| COSH | FORK EXTENSION | LLVM intrinsic | Implemented |
| COT | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| COTH | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| CQUAD | FUNCTION | codegen builtin | Implemented |
| CQUD | FUNCTION | codegen builtin | Implemented |
| CSC | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| CSCH | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| CSET | STATEMENT | PB/Win + PB/CC | Implemented |
| CSET$ | FUNCTION | Win32 | Implemented |
| CSNG | FUNCTION | codegen builtin | Implemented |
| CSTR | FUNCTION | codegen builtin | Implemented |
| CULNG | FUNCTION | codegen builtin | Implemented |
| CURDIR | FUNCTION | codegen builtin | Implemented |
| CURDIR$ | FUNCTION | Win32 | Implemented |
| CURSORX | FUNCTION | PB/CC + console | Implemented |
| CURSORY | FUNCTION | PB/CC + console | Implemented |
| CVBYT | FUNCTION | codegen builtin | Implemented |
| CVCUR | FUNCTION | codegen builtin | Implemented |
| CVCUX | FUNCTION | codegen builtin | Implemented |
| CVD | FUNCTION | codegen builtin | Implemented |
| CVDWD | FUNCTION | codegen builtin | Implemented |
| CVE | FUNCTION | codegen builtin | Implemented |
| CVI | FUNCTION | codegen builtin | Implemented |
| CVL | FUNCTION | codegen builtin | Implemented |
| CVQ | FUNCTION | codegen builtin | Implemented |
| CVS | FUNCTION | codegen builtin | Implemented |
| CVW | FUNCTION | codegen builtin | Implemented |
| CVWRD | FUNCTION | codegen builtin | Implemented |
| CWORD | FUNCTION | codegen builtin | Implemented |
| CWRD | FUNCTION | codegen builtin | Implemented |
| DATA | STATEMENT | PB/Win + PB/CC | Implemented |
| DATACOUNT | FUNCTION | codegen builtin | Implemented |
| DAYNAME | FUNCTION | codegen builtin | Implemented |
| DAYNAME$ | FUNCTION | Win32 | Implemented |
| DEC | FUNCTION | codegen builtin | Implemented |
| DEC$ | FUNCTION | Win32 | Implemented |
| DECLARE | STATEMENT | PB/Win + PB/CC | Implemented |
| DECR | STATEMENT | PB/Win + PB/CC | Implemented |
| DEF | OPERATOR | PB/Win + PB/CC | Implemented |
| DEFBYT | STATEMENT | PB/Win only | Implemented |
| DEFCUR | STATEMENT | PB/Win only | Implemented |
| DEFCUX | STATEMENT | PB/Win only | Implemented |
| DEFDBL | STATEMENT | PB/Win only | Implemented |
| DEFDWD | STATEMENT | PB/Win only | Implemented |
| DEFEXT | STATEMENT | PB/Win only | Implemented |
| DEFINT | STATEMENT | PB/Win only | Implemented |
| DEFLNG | STATEMENT | PB/Win only | Implemented |
| DEFQUD | STATEMENT | PB/Win only | Implemented |
| DEFSNG | STATEMENT | PB/Win only | Implemented |
| DEFSTR | STATEMENT | PB/Win only | Implemented |
| DEFWRD | STATEMENT | PB/Win only | Implemented |
| DESKTOP GET CLIENT | STATEMENT | PB/Win + PB/CC | Implemented |
| DESKTOP GET LOC | STATEMENT | PB/Win + PB/CC | Implemented |
| DESKTOP GET PPI | STATEMENT | PB/Win + PB/CC | Implemented |
| DESKTOP GET SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| DIALOG CENTER | FORK EXTENSION | PB/Win only | Implemented |
| DIALOG DEFAULT FONT | STATEMENT | PB/Win only | Implemented |
| DIALOG DISABLE | STATEMENT | PB/Win only | Implemented |
| DIALOG DOEVENTS | STATEMENT | PB/Win only | Implemented |
| DIALOG ENABLE | STATEMENT | PB/Win only | Implemented |
| DIALOG END | STATEMENT | PB/Win only | Implemented |
| DIALOG GET CLIENT | STATEMENT | PB/Win only | Implemented |
| DIALOG GET LOC | STATEMENT | PB/Win only | Implemented |
| DIALOG GET SIZE | STATEMENT | PB/Win only | Implemented |
| DIALOG GET TEXT | STATEMENT | PB/Win only | Implemented |
| DIALOG GET USER | STATEMENT | PB/Win only | Implemented |
| DIALOG HIDE | STATEMENT | PB/Win only | Implemented |
| DIALOG MAXIMIZE | STATEMENT | PB/Win only | Implemented |
| DIALOG MINIMIZE | STATEMENT | PB/Win only | Implemented |
| DIALOG NEW | STATEMENT | PB/Win only | Implemented |
| DIALOG NONSTABLE | STATEMENT | PB/Win only | Implemented |
| DIALOG NORMALIZE | STATEMENT | PB/Win only | Implemented |
| DIALOG PIXELS | STATEMENT | PB/Win only | Implemented |
| DIALOG POST | STATEMENT | PB/Win only | Implemented |
| DIALOG REDRAW | STATEMENT | PB/Win only | Implemented |
| DIALOG SEND | STATEMENT | PB/Win only | Implemented |
| DIALOG SET CLIENT | STATEMENT | PB/Win only | Implemented |
| DIALOG SET COLOR | STATEMENT | PB/Win only | Implemented |
| DIALOG SET ICON | STATEMENT | PB/Win only | Implemented |
| DIALOG SET LOC | STATEMENT | PB/Win only | Implemented |
| DIALOG SET SIZE | STATEMENT | PB/Win only | Implemented |
| DIALOG SET TEXT | STATEMENT | PB/Win only | Implemented |
| DIALOG SET USER | STATEMENT | PB/Win only | Implemented |
| DIALOG SHOW MODAL | STATEMENT | PB/Win only | Implemented |
| DIALOG SHOW MODELESS | STATEMENT | PB/Win only | Implemented |
| DIALOG SHOW STATE | STATEMENT | PB/Win only | Implemented |
| DIALOG STABILIZE | STATEMENT | PB/Win only | Implemented |
| DIALOG UNITS | STATEMENT | PB/Win only | Implemented |
| DIM | STATEMENT | PB/Win + PB/CC | Implemented |
| DIR | FUNCTION | codegen builtin | Implemented |
| DIR CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| DIR$ | FUNCTION | PB/Win + PB/CC | Implemented |
| DISKFREE | FUNCTION | codegen builtin | Implemented |
| DISKSIZE | FUNCTION | codegen builtin | Implemented |
| DISPLAY BROWSE | STATEMENT | PB/Win only | Implemented |
| DISPLAY COLOR | STATEMENT | PB/Win only | Implemented |
| DISPLAY FONT | STATEMENT | PB/Win only | Implemented |
| DISPLAY OPENFILE | STATEMENT | PB/Win only | Implemented |
| DISPLAY SAVEFILE | STATEMENT | PB/Win only | Implemented |
| DLLMAIN | FUNCTION | PB/Win only | Implemented |
| DOUBLE | FUNCTION | codegen builtin | Implemented |
| END | STATEMENT | PB/Win + PB/CC | Implemented |
| ENUM | BLOCK | PB/Win only | Implemented |
| ENVIRON | STATEMENT | PB/Win + PB/CC | Implemented |
| ENVIRON$ | FUNCTION | Win32 | Implemented |
| EOF | FUNCTION | codegen builtin | Implemented |
| EQV | FUNCTION | PB/Win + PB/CC | Implemented |
| ERASE | STATEMENT | PB/Win + PB/CC | Implemented |
| ERF | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| ERL | FUNCTION | codegen builtin | Implemented |
| ERL$ | FUNCTION | Win32 | Implemented |
| ERR | FUNCTION | codegen builtin | Implemented |
| ERRCLEAR | FUNCTION | codegen builtin | Implemented |
| ERROR | STATEMENT | PB/Win + PB/CC | Implemented |
| ERROR$ | FUNCTION | Win32 | Implemented |
| EVENT SOURCE | STATEMENT | PB/Win + PB/CC | Implemented |
| EVENTS | STATEMENT | PB/Win + PB/CC | Implemented |
| EXE | FUNCTION | codegen builtin | Implemented |
| EXIST | FUNCTION | codegen builtin | Implemented |
| EXIT | STATEMENT | PB/Win + PB/CC | Implemented |
| EXP | FUNCTION | LLVM intrinsic | Implemented |
| EXP10 | FUNCTION | LLVM intrinsic | Implemented |
| EXP2 | FUNCTION | LLVM intrinsic | Implemented |
| EXPM1 | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| EXPORT | STATEMENT | PB/Win only | Implemented |
| OBJEXTERN | FORK EXTENSION | external COFF object symbol | Implemented |
| EXTRACT | FUNCTION | codegen builtin | Implemented |
| EXTRACT$ | FUNCTION | Win32 | Implemented |
| FASTPROC | STATEMENT | PB/Win only | Implemented |
| FIELD | STATEMENT | PB/Win + PB/CC | Implemented |
| FILEATTR | FUNCTION | codegen builtin | Implemented |
| FILECOPY | STATEMENT | PB/Win + PB/CC | Implemented |
| FILENAME | FUNCTION | codegen builtin | Implemented |
| FILENAME$ | FUNCTION | Win32 | Implemented |
| FILESCAN | STATEMENT | PB/Win + PB/CC | Implemented |
| FIX | FUNCTION | codegen builtin | Implemented |
| FLOOR | FORK EXTENSION | LLVM intrinsic | Implemented |
| FLUSH | STATEMENT | PB/Win + PB/CC | Implemented |
| FONT END | STATEMENT | PB/Win + PB/CC | Implemented |
| FONT NEW | STATEMENT | PB/Win + PB/CC | Implemented |
| FOR / NEXT | STATEMENT | PB/Win + PB/CC | Implemented |
| FOR EACH / NEXT | STATEMENT | PB/Win only | Implemented |
| FORMAT | FUNCTION | codegen builtin | Implemented |
| FORMAT$ | FUNCTION | Win32 | Implemented |
| FRAC | FUNCTION | codegen builtin | Implemented |
| FRE | FUNCTION | codegen builtin | Implemented |
| FREEFILE | FUNCTION | codegen builtin | Implemented |
| FUNCNAME | FUNCTION | PB/Win + PB/CC | Implemented |
| FUNCNAME$ | FUNCTION | codegen builtin (current_fn_name) | Implemented |
| FUNCTION / END FUNCTION | STATEMENT | PB/Win + PB/CC | Implemented |
| GET | STATEMENT | PB/Win + PB/CC | Implemented |
| GET$ | STATEMENT | PB/Win + PB/CC | Implemented |
| GET$$ | STATEMENT | PB/Win + PB/CC | Implemented |
| GETATTR | FUNCTION | codegen builtin | Implemented |
| GETCOM | STATEMENT | PB/Win only | Implemented |
| GET_STR | FUNCTION | codegen builtin | Implemented |
| GET_WSTR | FUNCTION | codegen builtin | Implemented |
| GLOBAL | STATEMENT | PB/Win + PB/CC | Implemented |
| GLOBALMEM | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC ARC | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC ATTACH | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC BITMAP CAPTURE | FORK EXTENSION | PB/Win + PB/CC | Implemented |
| GRAPHIC BITMAP END | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC BITMAP LOAD | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC BITMAP NEW | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC BOX | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC CELL | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC CELL SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC CHR SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC CLEAR | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC COLOR | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC COPY | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC DETACH | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC ELLIPSE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET BITS | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET CANVAS | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET CAPTION | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET CLIENT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET CLIP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET DC | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET LINES | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET LOC | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET MIX | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET OVERLAP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET PIXEL | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET POS | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET PPI | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET SCALE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET SCROLLTEXT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET STRETCHMODE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET TEXTALIGN | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET VIEW | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET WORDWRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC GET WRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC IMAGELIST | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC INKEY$ | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC INPUT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC INPUT FLUSH | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC INSTAT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC LINE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC LINE INPUT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC PAINT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC PIE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC POLYGON | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC POLYLINE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC PRINT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC REDRAW | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC RENDER | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SAVE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SCALE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET AUTOSIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET BITS | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET CAPTION | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET CLIENT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET CLIP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET FIXED | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET FOCUS | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET FONT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET LOC | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET MIX | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET OVERLAP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET PIXEL | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET POS | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET SCROLLTEXT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET STRETCHMODE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET TEXTALIGN | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET VIEW | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET VIRTUAL | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET WORDWRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SET WRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC SPLIT | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC STRETCH | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC STYLE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC TEXT SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WAITKEY$ | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WIDTH | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW CLICK | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW END | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW HIDE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW MINIMIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW NONSTABLE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW NORMALIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC WINDOW STABILIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| GRAPHIC_CIRCLE | FUNCTION | codegen builtin | Implemented |
| GRAPHIC_SCALE_PIXELS | FUNCTION | codegen builtin | Implemented |
| GUID | FUNCTION | codegen builtin | Implemented |
| GUIDTXT | FUNCTION | codegen builtin | Implemented |
| HEADER GET COUNT | STATEMENT | PB/Win only | Implemented |
| HEADER GET ITEM | STATEMENT | PB/Win only | Implemented |
| HEADER SEND | STATEMENT | PB/Win only | Implemented |
| HEADER SET ITEM | STATEMENT | PB/Win only | Implemented |
| HEX | FUNCTION | codegen builtin | Implemented |
| HEX$ | FUNCTION | Win32 | Implemented |
| HI | FUNCTION | Win32 | Implemented |
| HIINT | FUNCTION | codegen builtin | Implemented |
| HIWRD | FUNCTION | codegen builtin | Implemented |
| HOST ADDR | STATEMENT | PB/Win + PB/CC | Implemented |
| HOST NAME | STATEMENT | PB/Win + PB/CC | Implemented |
| HYPOT | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| IF | STATEMENT | PB/Win + PB/CC | Implemented |
| IF/END IF | BLOCK | PB/Win + PB/CC | Implemented |
| IIF | FUNCTION | codegen builtin | Implemented |
| IMAGELIST ADD BITMAP | STATEMENT | PB/Win only | Implemented |
| IMAGELIST ADD ICON | STATEMENT | PB/Win only | Implemented |
| IMAGELIST ADD MASKED | STATEMENT | PB/Win only | Implemented |
| IMAGELIST GET COUNT | STATEMENT | PB/Win only | Implemented |
| IMAGELIST KILL | STATEMENT | PB/Win only | Implemented |
| IMAGELIST NEW BITMAP | STATEMENT | PB/Win only | Implemented |
| IMAGELIST NEW ICON | STATEMENT | PB/Win only | Implemented |
| IMAGELIST SET OVERLAY | STATEMENT | PB/Win only | Implemented |
| IMAGELIST_COUNT | FUNCTION | codegen builtin | Implemented |
| IMAGELIST_NEW | FUNCTION | codegen builtin | Implemented |
| IMP | FUNCTION | PB/Win + PB/CC | Implemented |
| IMPORT | STATEMENT | PB/Win + PB/CC | Implemented |
| INCR | STATEMENT | PB/Win + PB/CC | Implemented |
| INPUT FLUSH | STATEMENT | PB/CC only | Implemented |
| INPUT# | STATEMENT | PB/CC only | Implemented |
| INSTANCE | STATEMENT | PB/Win + PB/CC | Implemented |
| INSTR | FUNCTION | codegen builtin | Implemented |
| INT | FUNCTION | codegen builtin | Implemented |
| INTEGER | FUNCTION | codegen builtin | Implemented |
| INTERFACE / END INTERFACE (DIRECT) | BLOCK | PB/Win + PB/CC | Established |
| INTERFACE/END INTERFACE (IDBIND) | BLOCK | PB/Win + PB/CC | Established |
| ISEVEN | FORK EXTENSION | codegen builtin | Implemented |
| ISFALSE | FUNCTION | codegen builtin | Implemented |
| ISFILE | FUNCTION | codegen builtin | Implemented |
| ISFOLDER | FUNCTION | codegen builtin | Implemented |
| ISINFINITE | STATEMENT | PB/Win + PB/CC | Implemented |
| ISINTERFACE | FUNCTION | codegen builtin | Implemented |
| ISMISSING | FUNCTION | codegen builtin | Implemented |
| ISNORMAL | STATEMENT | PB/Win + PB/CC | Implemented |
| ISNOTHING | FUNCTION | codegen builtin | Implemented |
| ISNOTNULL | FUNCTION | codegen builtin | Implemented |
| ISNULL | FUNCTION | codegen builtin | Implemented |
| ISODD | FORK EXTENSION | codegen builtin | Implemented |
| ISTRUE | FUNCTION | codegen builtin | Implemented |
| ISWIN | FUNCTION | Win32 (IsWindow/GetDlgItem) | Implemented |
| ITERATE | STATEMENT | PB/Win + PB/CC | Implemented |
| JOIN$ | FUNCTION | Win32 | Implemented |
| KILL | STATEMENT | PB/Win + PB/CC | Implemented |
| Keyword | Kind | Platform | Status |
| LCASE | FUNCTION | codegen builtin | Implemented |
| LCASE$ | FUNCTION | Win32 | Implemented |
| LEFT | FUNCTION | codegen builtin | Implemented |
| LEFT$ | FUNCTION | Win32 | Implemented |
| LEN | FUNCTION | codegen builtin | Implemented |
| LET | STATEMENT | PB/Win + PB/CC | Implemented |
| LET *(WITH OBJECTS)* | STATEMENT | PB/Win + PB/CC | Implemented |
| LET *(WITH TYPES)* | STATEMENT | PB/Win + PB/CC | Implemented |
| LET *(WITH VARIANTS)* | STATEMENT | PB/Win + PB/CC | Implemented |
| LIBMAIN | FUNCTION | PB/Win only | Implemented |
| LINE INPUT# | STATEMENT | PB/Win + PB/CC | Implemented |
| LISTBOX ADD | STATEMENT | PB/Win only | Implemented |
| LISTBOX DELETE | STATEMENT | PB/Win only | Implemented |
| LISTBOX FIND | STATEMENT | PB/Win only | Implemented |
| LISTBOX FIND EXACT | STATEMENT | PB/Win only | Implemented |
| LISTBOX GET COUNT | STATEMENT | PB/Win only | Implemented |
| LISTBOX GET SELCOUNT | STATEMENT | PB/Win only | Implemented |
| LISTBOX GET SELECT | STATEMENT | PB/Win only | Implemented |
| LISTBOX GET STATE | STATEMENT | PB/Win only | Implemented |
| LISTBOX GET TEXT | STATEMENT | PB/Win only | Implemented |
| LISTBOX GET USER | STATEMENT | PB/Win only | Implemented |
| LISTBOX INSERT | STATEMENT | PB/Win only | Implemented |
| LISTBOX RESET | STATEMENT | PB/Win only | Implemented |
| LISTBOX SELECT | STATEMENT | PB/Win only | Implemented |
| LISTBOX SET TEXT | STATEMENT | PB/Win only | Implemented |
| LISTBOX SET USER | STATEMENT | PB/Win only | Implemented |
| LISTBOX UNSELECT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW DELETE COLUMN | STATEMENT | PB/Win only | Implemented |
| LISTVIEW DELETE ITEM | STATEMENT | PB/Win only | Implemented |
| LISTVIEW FIND | STATEMENT | PB/Win only | Implemented |
| LISTVIEW FIND EXACT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW FIT CONTENT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW FIT HEADER | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET COLUMN | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET COUNT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET HEADER | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET HEADERID | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET MODE | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET SELCOUNT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET SELECT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET STATE | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET STYLEXX | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET TEXT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW GET USER | STATEMENT | PB/Win only | Implemented |
| LISTVIEW INSERT COLUMN | STATEMENT | PB/Win only | Implemented |
| LISTVIEW INSERT ITEM | STATEMENT | PB/Win only | Implemented |
| LISTVIEW RESET | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SELECT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET COLUMN | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET HEADER | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET IMAGE | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET IMAGE2 | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET IMAGELIST | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET MODE | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET OVERLAY | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET STYLEXX | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET TEXT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SET USER | STATEMENT | PB/Win only | Implemented |
| LISTVIEW SORT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW UNSELECT | STATEMENT | PB/Win only | Implemented |
| LISTVIEW VISIBLE | STATEMENT | PB/Win only | Implemented |
| LO | FUNCTION | codegen builtin | Implemented |
| LOC | FUNCTION | Win32 | Implemented |
| LOCAL | STATEMENT | PB/Win + PB/CC | Implemented |
| LOCATE | STATEMENT | PB/CC only | Implemented |
| LOCK | STATEMENT | PB/Win + PB/CC | Implemented |
| LOF | FUNCTION | Win32 | Implemented |
| LOG | FUNCTION | LLVM intrinsic | Implemented |
| LOG10 | FUNCTION | LLVM intrinsic | Implemented |
| LOG1P | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| LOG2 | FUNCTION | LLVM intrinsic | Implemented |
| LOINT | FUNCTION | codegen builtin | Implemented |
| LONG | FUNCTION | codegen builtin | Implemented |
| LOWRD | FUNCTION | codegen builtin | Implemented |
| LPRINT | STATEMENT | PB/Win + PB/CC | Implemented |
| LPRINT ATTACH | STATEMENT | PB/Win + PB/CC | Implemented |
| LPRINT CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| LPRINT FLUSH | STATEMENT | PB/Win + PB/CC | Implemented |
| LPRINT FORMFEED | STATEMENT | PB/Win + PB/CC | Implemented |
| LPRINT$ | FUNCTION | Win32 | Implemented |
| LSET | STATEMENT | PB/Win + PB/CC | Implemented |
| LSET$ | FUNCTION | Win32 | Implemented |
| LTRIM | FUNCTION | codegen builtin | Implemented |
| LTRIM$ | FUNCTION | Win32 | Implemented |
| MACRO/END MACRO | BLOCK | PB/Win + PB/CC | Implemented |
| MAK | FUNCTION | codegen builtin | Implemented |
| MAT | STATEMENT | PB/Win + PB/CC | Implemented |
| MAX | FUNCTION | codegen builtin | Implemented |
| MCASE | FUNCTION | PB/Win + PB/CC | Implemented |
| MCASE$ | FUNCTION | runtime pb_mcase_string | Implemented |
| ME | FUNCTION | PB/Win only | Implemented |
| MEMORY | STATEMENT | PB/Win + PB/CC | Implemented |
| MEMORY_FILL | FUNCTION | codegen builtin | Implemented |
| MEMORY_FILLS | FUNCTION | codegen builtin | Implemented |
| MENU ADD POPUP | STATEMENT | PB/Win only | Implemented |
| MENU ADD STRING | STATEMENT | PB/Win only | Implemented |
| MENU ATTACH | STATEMENT | PB/Win only | Implemented |
| MENU CONTEXT | STATEMENT | PB/Win only | Implemented |
| MENU DELETE | STATEMENT | PB/Win only | Implemented |
| MENU DRAW BAR | STATEMENT | PB/Win only | Implemented |
| MENU GET STATE | STATEMENT | PB/Win only | Implemented |
| MENU GET TEXT | STATEMENT | PB/Win only | Implemented |
| MENU NEW BAR | STATEMENT | PB/Win only | Implemented |
| MENU NEW POPUP | STATEMENT | PB/Win only | Implemented |
| MENU SET STATE | STATEMENT | PB/Win only | Implemented |
| MENU SET TEXT | STATEMENT | PB/Win only | Implemented |
| METHOD / END METHOD | STATEMENT | PB/Win + PB/CC | Implemented |
| METRICS | FUNCTION | Win32 | Implemented |
| MID | FUNCTION | codegen builtin | Implemented |
| MID$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MIN | FUNCTION | codegen builtin | Implemented |
| MKBYT | FUNCTION | codegen builtin | Implemented |
| MKBYT$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKCUR$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKCUX | FUNCTION | codegen builtin | Implemented |
| MKCUX$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKD$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKDIR | STATEMENT | PB/Win + PB/CC | Implemented |
| MKDWD | FUNCTION | codegen builtin | Implemented |
| MKDWD$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKE | FUNCTION | codegen builtin | Implemented |
| MKE$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKI$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKL$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKQ$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKS | FUNCTION | codegen builtin | Implemented |
| MKS$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MKWRD | FUNCTION | codegen builtin | Implemented |
| MKWRD$ | STATEMENT | PB/Win + PB/CC | Implemented |
| MOD | FUNCTION | codegen builtin | Implemented |
| MONTHNAME | FUNCTION | codegen builtin | Implemented |
| MONTHNAME$ | FUNCTION | Win32 | Implemented |
| MOUSEPTR | STATEMENT | PB/CC only | Implemented |
| MSGBOX | STATEMENT | PB/Win only | Implemented |
| MYBASE | FUNCTION | PB/Win only | Implemented |
| NAME | STATEMENT | PB/Win + PB/CC | Implemented |
| NEWCOM | STATEMENT | PB/Win only | Implemented |
| NOT | OPERATOR | PB/Win + PB/CC | Implemented |
| NUL | FORK EXTENSION | PB/Win + PB/CC | Implemented |
| NUL$ | FUNCTION | Win32 | Implemented |
| OBJACTIVE | FUNCTION | PB/Win only | Implemented |
| OBJECT | STATEMENT | PB/Win + PB/CC | Implemented |
| OBJEQUAL | FUNCTION | PB/Win only | Implemented |
| OBJRESULT$ | FUNCTION | PB/Win only | Implemented |
| OCT | FUNCTION | codegen builtin | Implemented |
| OCT$ | FUNCTION | Win32 | Implemented |
| OEMTOCHR | FUNCTION | codegen builtin | Implemented |
| OEMTOCHR$ | FUNCTION | Win32 | Implemented |
| ON CALL | STATEMENT | FORK EXTENSION | Implemented |
| ON ERROR | STATEMENT | PB/Win + PB/CC | Implemented |
| ON GOSUB | STATEMENT | PB/Win + PB/CC | Implemented |
| ON GOTO | STATEMENT | PB/Win + PB/CC | Implemented |
| OPEN | STATEMENT | PB/Win + PB/CC | Implemented |
| OPTION EXPLICIT | STATEMENT | PB/Win + PB/CC | Implemented |
| OR | OPERATOR | PB/Win + PB/CC | Implemented |
| PARSE | STATEMENT | PB/Win + PB/CC | Implemented |
| PARSE$ | FUNCTION | Win32 | Implemented |
| PARSECOUNT | FUNCTION | codegen builtin | Implemented |
| PATHNAME | FUNCTION | codegen builtin | Implemented |
| PATHNAME$ | FUNCTION | Win32 | Implemented |
| PATHSCAN | FUNCTION | codegen builtin | Implemented |
| PATHSCAN$ | FUNCTION | Win32 | Implemented |
| PBLIBMAIN | FUNCTION | PB/Win only | Implemented |
| PEEK | FUNCTION | codegen builtin | Implemented |
| PLAY | FUNCTION | Win32 | Implemented |
| PLAY SOUND | STATEMENT | PB/Win + PB/CC | Implemented |
| PLAY WAVE | STATEMENT | PB/Win + PB/CC | Implemented |
| POKE | FUNCTION | codegen builtin | Implemented |
| PREFIX | BLOCK | PB/Win + PB/CC | Implemented |
| PRINT# | STATEMENT | PB/Win + PB/CC | Implemented |
| PRINT AT | FORK EXTENSION | PB/CC only | Implemented |
| PRINTER$ | FUNCTION | Win32 | Implemented |
| PRINTERCOUNT | FUNCTION | codegen builtin | Implemented |
| PROCESS GET PRIORITY | STATEMENT | PB/Win + PB/CC | Implemented |
| PROCESS SET PRIORITY | STATEMENT | PB/Win + PB/CC | Implemented |
| PROFILE | STATEMENT | PB/Win + PB/CC | Implemented |
| PROGID$ | FUNCTION | PB/Win only | Implemented |
| PROGRESSBAR GET POS | STATEMENT | PB/Win only | Implemented |
| PROGRESSBAR GET RANGE | STATEMENT | PB/Win only | Implemented |
| PROGRESSBAR SET POS | STATEMENT | PB/Win only | Implemented |
| PROGRESSBAR SET RANGE | STATEMENT | PB/Win only | Implemented |
| PROGRESSBAR SET STEP | STATEMENT | PB/Win only | Implemented |
| PROGRESSBAR STEP | STATEMENT | PB/Win only | Implemented |
| PROPERTY GET / SET / END PROPERTY | STATEMENT | PB/Win only | Implemented |
| PUT | STATEMENT | PB/Win + PB/CC | Implemented |
| PUT$ | STATEMENT | PB/Win + PB/CC | Implemented |
| PUT$$ | STATEMENT | PB/Win + PB/CC | Implemented |
| PUT_STR | FUNCTION | codegen builtin | Implemented |
| PUT_WSTR | FUNCTION | codegen builtin | Implemented |
| QUAD | FUNCTION | codegen builtin | Implemented |
| RAISEEVENT | STATEMENT | PB/Win + PB/CC | Implemented |
| RANDOMIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| READ | STATEMENT | PB/Win + PB/CC | Implemented |
| READ$ | FUNCTION | Win32 | Implemented |
| REDIM | STATEMENT | PB/Win + PB/CC | Implemented |
| REGEXPR | STATEMENT | PB/Win + PB/CC | Implemented |
| REGISTER | STATEMENT | PB/Win + PB/CC | Implemented |
| REGREPL | STATEMENT | PB/Win + PB/CC | Implemented |
| REM | STATEMENT | PB/Win + PB/CC | Implemented |
| REMAIN | FUNCTION | codegen builtin | Implemented |
| REMAIN$ | FUNCTION | Win32 | Implemented |
| REMOVE | FUNCTION | codegen builtin | Implemented |
| REMOVE$ | FUNCTION | Win32 | Implemented |
| REPEAT | FUNCTION | codegen builtin | Implemented |
| REPEAT$ | FUNCTION | Win32 | Implemented |
| REPLACE | STATEMENT | PB/Win + PB/CC | Implemented |
| RESET | STATEMENT | PB/Win + PB/CC | Implemented |
| RESOURCE SAVE FILE | FORK EXTENSION | PB/Win + PB/CC | Implemented |
| RESOURCE$ | FUNCTION | Win32 | Implemented |
| RESUME | STATEMENT | PB/Win + PB/CC | Implemented |
| RETAIN | FUNCTION | codegen builtin | Implemented |
| RETAIN$ | FUNCTION | Win32 | Implemented |
| RETURN | STATEMENT | PB/Win + PB/CC | Implemented |
| RGB | FUNCTION | Win32 | Implemented |
| RIGHT | FUNCTION | codegen builtin | Implemented |
| RIGHT$ | FUNCTION | Win32 | Implemented |
| RMDIR | STATEMENT | PB/Win + PB/CC | Implemented |
| RND | FUNCTION | codegen builtin | Implemented |
| ROTATE | STATEMENT | PB/Win + PB/CC | Implemented |
| ROUND | FUNCTION | LLVM intrinsic | Implemented |
| RSET | STATEMENT | PB/Win + PB/CC | Implemented |
| RSET$ | FUNCTION | Win32 | Implemented |
| RTRIM | FUNCTION | codegen builtin | Implemented |
| RTRIM$ | FUNCTION | Win32 | Implemented |
| SCROLLBAR GET PAGESIZE | STATEMENT | PB/Win only | Implemented |
| SCROLLBAR GET POS | STATEMENT | PB/Win only | Implemented |
| SCROLLBAR GET RANGE | STATEMENT | PB/Win only | Implemented |
| SCROLLBAR GET TRACKPOS | STATEMENT | PB/Win only | Implemented |
| SCROLLBAR SET PAGESIZE | STATEMENT | PB/Win only | Implemented |
| SCROLLBAR SET POS | STATEMENT | PB/Win only | Implemented |
| SCROLLBAR SET RANGE | STATEMENT | PB/Win only | Implemented |
| SEC | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| SECH | FORK EXTENSION | C runtime (MSVCRT) | Implemented |
| SEEK | STATEMENT | PB/Win + PB/CC | Implemented |
| SELECT CASE/END SELECT | BLOCK | PB/Win + PB/CC | Implemented |
| SETATTR | STATEMENT | PB/Win + PB/CC | Implemented |
| SETEOF | STATEMENT | PB/Win + PB/CC | Implemented |
| SGN | FUNCTION | codegen builtin | Implemented |
| SHELL | STATEMENT | PB/Win + PB/CC | Implemented |
| SHIFT | STATEMENT | PB/Win + PB/CC | Implemented |
| SHRINK | FUNCTION | codegen builtin | Implemented |
| SHRINK$ | FUNCTION | Win32 | Implemented |
| SIN | FUNCTION | LLVM intrinsic | Implemented |
| SINGLE | TYPE KEYWORD | CHW DIM type (conversion builtin is CSNG; no SINGLE() function) | Implemented |
| SINH | FORK EXTENSION | LLVM intrinsic | Implemented |
| SIZEOF | FUNCTION | codegen builtin | Implemented |
| SLEEP | STATEMENT | PB/Win + PB/CC | Implemented |
| SPACE | FUNCTION | codegen builtin | Implemented |
| SPACE$ | FUNCTION | Win32 | Implemented |
| SPLIT | STATEMENT | PB/Win + PB/CC | Implemented |
| SQR | FUNCTION | LLVM intrinsic | Implemented |
| STATIC | STATEMENT | PB/Win + PB/CC | Implemented |
| STATUSBAR SET PARTS | STATEMENT | PB/Win + PB/CC | Implemented |
| STATUSBAR SET TEXT | STATEMENT | PB/Win + PB/CC | Implemented |
| STR | FUNCTION | codegen builtin | Implemented |
| STR$ | FUNCTION | Win32 | Implemented |
| STRDELETE | FUNCTION | codegen builtin | Implemented |
| STRDELETE$ | FUNCTION | Win32 | Implemented |
| STRING | FUNCTION | codegen builtin | Implemented |
| STRINSERT | FUNCTION | codegen builtin | Implemented |
| STRINSERT$ | FUNCTION | Win32 | Implemented |
| STRPTR | FUNCTION | codegen builtin | Implemented |
| STRREVERSE | FUNCTION | codegen builtin | Implemented |
| STRREVERSE$ | FUNCTION | Win32 | Implemented |
| SWAP | STATEMENT | PB/Win + PB/CC | Implemented |
| SWITCH | FUNCTION | Win32 | Implemented |
| SWITCH$ | FUNCTION | codegen builtin | Implemented |
| TAB DELETE | STATEMENT | PB/Win only | Implemented |
| TAB GET COUNT | STATEMENT | PB/Win only | Implemented |
| TAB GET DIALOG | STATEMENT | PB/Win only | Implemented |
| TAB GET IMAGE | STATEMENT | PB/Win only | Implemented |
| TAB GET PAGE | STATEMENT | PB/Win only | Implemented |
| TAB GET SELECT | STATEMENT | PB/Win only | Implemented |
| TAB GET TEXT | STATEMENT | PB/Win only | Implemented |
| TAB INSERT PAGE | STATEMENT | PB/Win only | Implemented |
| TAB RESET | STATEMENT | PB/Win only | Implemented |
| TAB SELECT | STATEMENT | PB/Win only | Implemented |
| TAB SET IMAGE | STATEMENT | PB/Win only | Implemented |
| TAB SET IMAGELIST | STATEMENT | PB/Win only | Implemented |
| TAB SET TEXT | STATEMENT | PB/Win only | Implemented |
| TAB$ | FUNCTION | Win32 | Implemented |
| TALLY | FUNCTION | codegen builtin | Implemented |
| TAN | FUNCTION | LLVM intrinsic | Implemented |
| TANH | FORK EXTENSION | LLVM intrinsic | Implemented |
| TCP ACCEPT | STATEMENT | PB/Win + PB/CC | Implemented |
| TCP CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| TCP LINE INPUT | STATEMENT | PB/Win + PB/CC | Implemented |
| TCP NOTIFY | STATEMENT | PB/Win + PB/CC | Implemented |
| TCP OPEN | STATEMENT | PB/Win + PB/CC | Implemented |
| TCP PRINT | STATEMENT | PB/Win + PB/CC | Implemented |
| TCP RECV | STATEMENT | PB/Win + PB/CC | Implemented |
| TCP SEND | STATEMENT | PB/Win + PB/CC | Implemented |
| THREAD CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| THREAD CREATE | STATEMENT | PB/Win + PB/CC | Implemented |
| THREAD GET PRIORITY | STATEMENT | PB/Win + PB/CC | Implemented |
| THREAD RESUME | STATEMENT | PB/Win + PB/CC | Implemented |
| THREAD SET PRIORITY | STATEMENT | PB/Win + PB/CC | Implemented |
| THREAD STATUS | STATEMENT | PB/Win + PB/CC | Implemented |
| THREAD SUSPEND | STATEMENT | PB/Win + PB/CC | Implemented |
| THREADCOUNT | FUNCTION | codegen builtin | Implemented |
| THREADED | STATEMENT | PB/Win + PB/CC | Implemented |
| THREADID | FUNCTION | Win32 | Implemented |
| TIMER | FUNCTION | codegen builtin | Implemented |
| TIX | STATEMENT | PB/Win + PB/CC | Implemented |
| TOOLBAR ADD BUTTON | STATEMENT | PB/Win only | Implemented |
| TOOLBAR ADD SEPARATOR | STATEMENT | PB/Win only | Implemented |
| TOOLBAR DELETE BUTTON | STATEMENT | PB/Win only | Implemented |
| TOOLBAR GET COUNT | STATEMENT | PB/Win only | Implemented |
| TOOLBAR GET STATE | STATEMENT | PB/Win only | Implemented |
| TOOLBAR SET IMAGELIST | STATEMENT | PB/Win only | Implemented |
| TOOLBAR SET STATE | STATEMENT | PB/Win only | Implemented |
| TRACE | STATEMENT | PB/Win + PB/CC | Implemented |
| TREEVIEW DELETE | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET BOLD | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET CHECK | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET CHILD | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET COUNT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET EXPANDED | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET NEXT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET PARENT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET PREVIOUS | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET ROOT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET SELECT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET TEXT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW GET USER | STATEMENT | PB/Win only | Implemented |
| TREEVIEW INSERT ITEM | STATEMENT | PB/Win only | Implemented |
| TREEVIEW RESET | STATEMENT | PB/Win only | Implemented |
| TREEVIEW SELECT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW SET BOLD | STATEMENT | PB/Win only | Implemented |
| TREEVIEW SET CHECK | STATEMENT | PB/Win only | Implemented |
| TREEVIEW SET EXPANDED | STATEMENT | PB/Win only | Implemented |
| TREEVIEW SET IMAGELIST | STATEMENT | PB/Win only | Implemented |
| TREEVIEW SET TEXT | STATEMENT | PB/Win only | Implemented |
| TREEVIEW SET USER | STATEMENT | PB/Win only | Implemented |
| TREEVIEW UNSELECT | STATEMENT | PB/Win only | Implemented |
| TRIM | FUNCTION | codegen builtin | Implemented |
| TRIM$ | FUNCTION | Win32 | Implemented |
| TRUNC | FORK EXTENSION | LLVM intrinsic | Implemented |
| TRY/END TRY | BLOCK | PB/Win + PB/CC | Implemented |
| TYPE SET | STATEMENT | PB/Win + PB/CC | Implemented |
| TYPE/END TYPE | BLOCK | PB/Win + PB/CC | Implemented |
| UCASE | FUNCTION | codegen builtin | Implemented |
| UCASE$ | FUNCTION | Win32 | Implemented |
| UCODE$ | FUNCTION | Win32 | Implemented |
| UCODEPAGE | STATEMENT | PB/Win + PB/CC | Implemented |
| UDP CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| UDP NOTIFY | STATEMENT | PB/Win + PB/CC | Implemented |
| UDP OPEN | STATEMENT | PB/Win + PB/CC | Implemented |
| UDP RECV | STATEMENT | PB/Win + PB/CC | Implemented |
| UDP SEND | STATEMENT | PB/Win + PB/CC | Implemented |
| UNION | BLOCK | PB/Win only | Implemented |
| UNLOCK | STATEMENT | PB/Win + PB/CC | Implemented |
| UNWRAP | FUNCTION | codegen builtin | Implemented |
| UNWRAP$ | FUNCTION | Win32 | Implemented |
| USING | FUNCTION | codegen builtin | Implemented |
| USING$ | FUNCTION | Win32 | Implemented |
| UTF8TOCHR | FUNCTION | codegen builtin | Implemented |
| UTF8TOCHR$ | FUNCTION | Win32 | Implemented |
| VAL | STATEMENT | PB/Win + PB/CC | Implemented |
| VARIANT# | FUNCTION | PB/Win only | Implemented |
| VARIANT$ | FUNCTION | PB/Win only | Implemented |
| VARIANT$$ | FUNCTION | PB/Win only | Implemented |
| VARIANTVT | FUNCTION | PB/Win only | Implemented |
| VARPTR | FUNCTION | codegen builtin | Implemented |
| VERIFY | FUNCTION | codegen builtin | Implemented |
| VERSION$ | FORK EXTENSION | codegen builtin (compile-time env) | Implemented |
| WAITKEY | FUNCTION | codegen builtin | Implemented |
| WAITKEY$ | FUNCTION | PB/CC + console | Implemented |
| WINDOW GET | STATEMENT | PB/Win only | Implemented |
| WINDOW SET | STATEMENT | PB/Win only | Implemented |
| WINMAIN | FUNCTION | PB/Win only | Implemented |
| WORD | FUNCTION | codegen builtin | Implemented |
| WRAP | FUNCTION | codegen builtin | Implemented |
| WRAP$ | FUNCTION | Win32 | Implemented |
| WRITE | FUNCTION | codegen builtin | Implemented |
| WRITE# | STATEMENT | PB/Win + PB/CC | Implemented |
| XOR | OPERATOR | PB/Win + PB/CC | Implemented |
| XPRINT ARC | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT ATTACH | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT BOX | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT CANCEL | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT CELL | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT CELL SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT CHR SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT CLOSE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT COLOR | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT COPY | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT ELLIPSE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT FORMFEED | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET ATTACH | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET CANVAS | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET CLIENT | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET CLIP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET COLLATE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET COLORMODE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET COPIES | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET DC | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET DUPLEX | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET LINES | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET MARGIN | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET MIX | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET ORIENTATION | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET OVERLAP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET PAGES | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET PAPER | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET PAPERS | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET PIXEL | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET POS | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET PPI | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET QUALITY | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET SCALE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET SELECTION | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET STRETCHMODE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET TEXTALIGN | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET TRAY | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET TRAYS | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET WORDWRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT GET WRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT IMAGELIST | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT LINE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT PIE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT POLYGON | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT POLYLINE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT PREVIEW | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT PRINT | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT RENDER | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SCALE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET CLIP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET COLLATE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET COLORMODE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET COPIES | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET DUPLEX | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET FONT | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET MIX | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET ORIENTATION | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET OVERLAP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET PAGES | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET PAPER | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET PIXEL | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET POS | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET QUALITY | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET STRETCHMODE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET TEXTALIGN | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET TRAY | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET WORDWRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SET WRAP | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT SPLIT | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT STRETCH | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT STYLE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT TEXT SIZE | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT WIDTH | STATEMENT | PB/Win + PB/CC | Implemented |
| XPRINT_GET_COLOR | FUNCTION | codegen builtin | Implemented |
| XPRINT_SET_COLOR | FUNCTION | codegen builtin | Implemented |

| DATE | FUNCTION | PB/Win + PB/CC | Implemented |
| DO_LOOP | BLOCK | PB/Win + PB/CC | Implemented |
| INPUTBOX$ | FUNCTION | PB/Win only | Implemented |
| ISOBJECT | FUNCTION | codegen builtin | Implemented |
| LBOUND | FUNCTION | PB/Win + PB/CC | Implemented |
| OBJPTR | FUNCTION | codegen builtin | Implemented |
| OBJRESULT | FUNCTION | codegen builtin | Implemented |
| PBMAIN | FUNCTION | PB/Win + PB/CC | Implemented |
| TIME | FUNCTION | PB/Win + PB/CC | Implemented |
| UBOUND | FUNCTION | PB/Win + PB/CC | Implemented |
| WHILE_WEND | BLOCK | PB/Win + PB/CC | Implemented |

