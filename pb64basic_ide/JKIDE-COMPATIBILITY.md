# PB64Basic IDE and JK-IDE workflow coverage

This matrix compares the public JK-IDE menu workflow with the independent
PB64Basic IDE. It does not claim binary, plugin, JK-BASIC/JKB, or proprietary
JK_VD compatibility. JK-IDE remains a separate closed-source application and is
not modified or redistributed.

Status meanings:

- **Native** - implemented inside PB64Basic IDE.
- **External** - deliberately opens the installed original tool.
- **Different** - a useful independent equivalent, not the same UI or file format.
- **Not implemented** - no claim of completion.

## File, project, and session

| JK-IDE workflow | PB64Basic IDE | Status |
| --- | --- | --- |
| New, open, insert, save, save as, save all | File menu and toolbar | Native |
| PBMAIN, WINMAIN, DLL, SLL, DDT, SDK, RC, text, version templates | New As template menu | Native |
| Recent files and recent projects | Persistent recent menus with Clear Recent | Native |
| Close one/all and unsaved-change confirmation | File and Window menus | Native |
| Session restore and disk-change detection | Automatic on startup and focus return | Native |
| New/import/open/save/close project | `.pbproj` JSON project workflow | Different format |
| Create project from folder | Project menu | Native |
| Add, add and open, remove, remove all, open all | Project menu and project tree | Native |
| Open project folder and change to source folder | Project/File menus | Native |
| Copy path, name, or file object | File menu and editor context menu | Native |
| Open With, Explorer, rename, properties | File menu and editor context menu | Native |
| File compare and system information | Built-in dialogs | Native |
| Command Prompt and Run dialog | File/Run/Tools menus | External shell |
| Horizontal/vertical split and synchronized scrolling | Window menu | Native |
| Multiple top-level windows | New IDE Window | Native |
| Tab switching and restore main window size | Window menu | Native |
| MDI cascade/tile/arrange icons | Tabbed interface and split views instead | Different |

## Editing and navigation

| JK-IDE workflow | PB64Basic IDE | Status |
| --- | --- | --- |
| Undo/redo, cut/copy/paste, select all | Edit menu and standard shortcuts | Native |
| Delete line, clear selection/all | Edit menu | Native |
| Indent/unindent, comment/uncomment, tabulate | Block Operations | Native |
| Upper/lower/mixed case and format code | Edit menu | Native |
| Insert GUID | Edit menu | Native |
| Find, next/backwards, replace, go to line | Search menu | Native |
| Find in Files | Asynchronous searchable results | Native |
| Windows Find | Search menu | External shell |
| Codefinder and symbol navigation | Search menu and navigation panel | Native |
| TODO list | Edit menu | Native |
| Bookmarks: toggle/next/previous/show/delete | Search menu | Native |
| Jump history and Clear Jump History | Navigation and Edit menu | Native |
| Syntax highlighting and line numbers | Editor and View menu | Native |
| Current fold, fold all, unfold all | View menu | Native |
| Toggle current and every nested fold below | Fold All/Unfold All available; exact command absent | Not implemented |
| Zoom in/out/reset | View menu and shortcuts | Native |
| Auto indent, brace highlight, tabs, whitespace, EOL | View menu | Native |
| Keyboard completion and structured code snippets | Automatic popup while typing, Ctrl+Space, PowerBASIC keyword/statement vocabulary, document symbols, and FOR/IF/SELECT/FUNCTION-style templates | Native |
| Right margin column | View menu | Native |
| Separate indentation-guide and edge-mode options | Not yet independent settings | Not implemented |
| Print file or selection | Edit menu | Native |
| Prepare Source for JKB | Proprietary JK-BASIC conversion is not reproduced | Not implemented |

## Build, run, and debug

| JK-IDE workflow | PB64Basic IDE | Status |
| --- | --- | --- |
| Compile only / compile and run | Separate commands for each target | Native |
| PB64Basic x64 and i686 | Run menu, with separate output names | Native |
| Original PowerBASIC | Uses installed PBWin compiler and reads its log | External compiler |
| PBXB64 | Optional configured compiler | External compiler |
| Build every Windows target for current source | Build All Windows Targets | Native |
| Build all project sources for x64, i686, PBWin | Project batch build with visible per-file results | Native |
| Extra command-line options and run arguments | Options and Run dialogs | Native |
| Update resource version and compile | Run menu; RC and #RESOURCE forms supported | Native |
| Execute last compiled and stop process | Run menu | Native |
| Android arm64-v8a, x86_64, both ABIs | Android APK submenu | Native build integration |
| Android build/install/run | x86_64 command through configured ADB | External toolchain |
| 32-bit Android ABI | PB64Basic Android does not provide one | Not available |
| Compile Error/GPF/OllyDbg/Trace/Messages modes | JK-BASIC instrumentation is not reproduced | Not implemented |
| Compile JK-BASIC/JKB 32/64 bit | Proprietary JK-BASIC compiler is not included | Not implemented |
| PB64Basic source breakpoints/step into/step out/run to caret | Breakpoint markers exist, but no native source debugger | Not implemented |
| Original PBWin debugger | Debug menu opens the current source in PBWin | External |
| OutputDebugString/DBWIN viewer | Tools and Debug menus | Native |
| Interactive Output pane | Build log, streaming stdout/stderr, Send input, error navigation | Native |

## Visual designer, tools, options, and help

| JK-IDE workflow | PB64Basic IDE | Status |
| --- | --- | --- |
| Visual DDT designer | Independent designer with 11 control types, undo/redo, properties, save/open and source generation | Different |
| JK_VD file and project compatibility | Uses `.pbdesign`; does not read or write proprietary JK_VD files | Not implemented |
| Tools Manager and configurable external tools | Persistent tools menu and manager | Native |
| External code library and snippet insertion | Persistent code library | Native |
| Guides Manager and configurable guide links | Persistent Guides menu | Native |
| Explorer, Calculator, Notepad, Paint, Task Manager | Tools menu | External tools |
| ShowKey and bitmask helper | Tools menu | Native |
| Editor/compiler/path options | Options dialog with dynamic path discovery | Native |
| Colors, fonts, and folding options | Options menu | Native |
| Register file extensions with restore | HKCU registration and previous-association backup | Native |
| Digital signing command configuration | Options menu | External signing tool |
| PB64Basic help for current word | F1 and bundled CHM | External help viewer |
| PBWin, Microsoft Learn, Win32, Android help | Help menu and configurable paths/URLs | External help |
| IDE guide and hotkeys | Help menu | Native |
| Check for updates and What's New | Help menu | Native links |
| PBCC/ASM/RC/SDK specialized offline help | Not bundled by PB64Basic IDE | Not implemented |
| JK-IDE online update and JK-IDE About | PB64Basic releases and PB64Basic IDE About instead | Different |

## Verification boundary

The IDE has automated core and GUI integration tests, real x64/i686 compile-run
and interactive-input tests, a three-target project build test, and real ARM64,
x86_64, and dual-ABI APK build checks. Android device execution, every possible
mouse gesture in the designer, and native PB64Basic source debugging are not
claimed as verified features.
