# PB64Basic IDE

PB64Basic IDE is an independent Windows development environment for PowerBASIC source. It is included with PB64Basic and does not require Python on the user's computer.

The IDE was renamed to PB64Basic IDE in v0.2.323 to avoid confusion with the separate PBasic64 project.

It provides a multi-tab editor, projects, compiler output, interactive console input, external tools, an OutputDebugString viewer, and an independent DDT visual designer. It can drive PB64Basic x64, PB64Basic i686, an installed PowerBASIC for Windows compiler, optional PBXB64, and the PB64Basic Android builder.

PB64Basic IDE is not a copy, patch, or renamed build of JK-IDE. JK-IDE and JK_VD remain their author's separate closed-source products. The IDE also does not include a private JK-BASIC/JKB compiler.

See [JKIDE-COMPATIBILITY.md](JKIDE-COMPATIBILITY.md) for the detailed JK-IDE workflow comparison and [USEFUL-LINKS.md](USEFUL-LINKS.md) for downloads, examples, documentation and support URLs.

## Install and start

1. Download and extract the complete PB64Basic release package.
2. Run `setup.bat` as a user and allow the optional **PB64Basic IDE** installation step.
3. Start **PB64Basic IDE** from the Start menu, the desktop shortcut, or `<install-root>\pb64basic_ide\PB64BasicIDE.exe`.
4. Open a `.bas` file, choose **Run → PB64Basic x64**, or press **F7** to compile.
5. Press **F5** or **F9** to compile and run. Compiler messages and program output appear in the Output pane.

The IDE discovers the compiler, runtime, tools, documentation, and bundled libraries relative to its own package folder. It does not contain a hard-coded release-version folder such as `PB64Basic-Enhanced-v0.2.xxx-x64`.

For a manual installation without shortcuts, keep `pb64basic_ide\PB64BasicIDE.exe` directly below the extracted package root and run it there. Moving only the EXE away from the package prevents compiler discovery.

User settings, recent files, sessions, snippets, guides, and tools are stored under `%LOCALAPPDATA%\PB64Basic\IDE`, not inside the installation directory.

## Compiler setup

Open **Options → Settings** to review detected paths.

| Target | Requirement | Output |
|---|---|---|
| PB64Basic x64 | `PB64Basic.exe`, matching runtime, `pbabi64.exe`, LLVM tools | Native 64-bit EXE/DLL/SLL |
| PB64Basic i686 | Same package, i686 runtime and LLVM tools | Native 32-bit EXE/DLL/SLL |
| Original PowerBASIC | A licensed PB/Win installation; `PBWIN.EXE` and include folder | PB/Win output |
| PBXB64 | Optional separately installed compiler and runtime | Compiler-dependent |
| Android ARM64 | PB64Basic Android builder, JDK, Gradle, SDK and NDK | `arm64-v8a` APK |
| Android x86_64 | Same Android toolchain | `x86_64` APK |
| Android both | Same Android toolchain | APK containing both supported ABIs |

PB/Win is not included. PBXB64 is not included. Android SDK, NDK, JDK and Gradle are not silently downloaded by the IDE. Android supports `arm64-v8a` and `x86_64`; this IDE does not claim a 32-bit Android target.

**Build Project Sources: x64 + i686 + PowerBASIC** compiles each source in the current project for all three Windows targets. The Output pane records each result and a final success/failure count. Stop cancels the active build and clears the remaining project queue.

## Output, run and program input

- Builds run in a background thread; the editor remains usable.
- Double-click a recognized compiler error to open the source and line.
- **Run → Stop Build / Program** stops the active compiler or program.
- Console output is streamed into Output, including a prompt that has no trailing newline.
- Type into **Program input** and press Enter or **Send** to answer `INPUT` and `LINE INPUT` in a running PB64Basic console program.
- **Debug String / DBWIN Viewer** captures Windows `OutputDebugString` messages when enabled.
- **Open PB/Win IDE / Debugger** launches the separately installed original environment.

PB64Basic IDE does not yet contain a native source-level PB64Basic debugger. Editor breakpoints are navigation/debug markers; they do not by themselves pause a compiled PB64Basic process.

## Editor and file workflow

- Multiple tabs; middle-click or context menu to close.
- GBK and UTF-8 BOM reading/writing, with CRLF preservation.
- Syntax highlighting, line numbers, folding, zoom, automatic indent, tabs/spaces, right margin, whitespace and EOL display.
- Intelligent PowerBASIC code completion while typing: after two identifier characters a non-focus-stealing popup shows matching keywords, multi-word statements, snippets, document symbols and local identifiers. The vocabulary covers 586 single-token keywords/directives, 514 multi-word statement forms and 13 structured snippets (`FOR...NEXT`, `FOR EACH`, `IF...THEN`, `SELECT CASE`, `WHILE...WEND`, `DO...LOOP`, `FUNCTION`, `SUB`, `PBMAIN`, `TYPE`, `CLASS`, `TRY...CATCH`, `WITH`). Use Up/Down to choose, Enter or Tab to accept, Esc to close; Ctrl+Space opens completion manually. Completion is suppressed inside comments, strings and inline assembly lines.
- Brace highlighting, block comment/uncomment, case conversion, line deletion, file insertion and include-file opening.
- Find, replace, regular expressions, whole-word matching, next/previous, go to line, and asynchronous recursive Find in Files.
- CodeFinder symbols, TODO list, bookmarks, breakpoint markers, jump history and window menu.
- Horizontal or vertical synchronized split view using a Tk peer editor.
- New-file templates for PBMAIN, WINMAIN, DLL, SLL, DDT, SDK window, Android, version information, RC and other common starting points.
- Recent files, session restore, disk-change detection, drag and drop, file-name/path copying, Explorer, Open With, rename, compare, properties and print.
- File associations for PowerBASIC source, project and design files use per-user HKCU registration. Existing associations are backed up before replacement and can be restored.
- New, open, save and save-as for `.pbproj` projects; import a folder or add/remove source files through the project tree.

## Independent DDT visual designer

Open **Tools → DDT Visual Designer**.

1. Select a control in the Toolbox and click the form.
2. Drag a control to move it; drag its lower-right corner to resize.
3. Edit the form or selected-control properties and choose **Apply properties**.
4. Save the editable layout as `.pbdesign` JSON.
5. Generate plain PowerBASIC DDT source into an editor tab or directly to a `.bas` file.

The toolbox contains BUTTON, LABEL, TEXTBOX, CHECKBOX, OPTION, COMBOBOX, LISTBOX, FRAME, PROGRESSBAR, IMAGE and LINE. Delete, Undo and Redo are available. Closing a modified design asks whether to save it.

Generated source is standalone DDT and needs no designer runtime on the customer's computer. The designer is intentionally independent of JK_VD; it does not claim every JK_VD property, wizard, menu/resource editor, or event-generation feature.

A 56-second demo of the designer (11 control types, property editing, move/resize, undo/redo, `.pbdesign` save and source generation) is available as [PB64Basic-IDE-DDT-Designer-demo.mp4](https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.325/PB64Basic-IDE-DDT-Designer-demo.mp4). The IDE-generated `customer_entry.bas` was compiled and launched on x64 through `compile.bat` (ABI port) and on i686 from the unmodified generated source; both showed the `Customer Entry` dialog and exited with code 0.

## Main keyboard shortcuts

| Keys | Action |
|---|---|
| Ctrl+N / Ctrl+O / Ctrl+S | New / Open / Save |
| Ctrl+Shift+S / Ctrl+W | Save As / Close tab |
| Ctrl+F / Ctrl+R / Ctrl+G | Find / Replace / Go to line |
| F3 / Shift+F3 | Find next / previous |
| F7 / Alt+F9 | Compile selected target |
| F5 / F9 | Compile and run |
| Shift+F5 | Stop build or program |
| Ctrl+F9 | Run last output |
| F8 / Ctrl+T | CodeFinder / TODO list |
| Alt+F12 / F12 / Shift+F12 | Toggle bookmark / next / previous |
| Ctrl+F12 / Shift+Alt+F12 | List / delete bookmarks |
| Alt+F11 / Shift+Alt+F11 | Toggle breakpoint / breakpoint state |
| F4 | Toggle split view |
| Shift+F10 | Fold current block |
| Ctrl+K / Ctrl+Shift+K | Comment / uncomment block |
| Ctrl+U / Ctrl+L / Ctrl+M | Upper / lower / mixed case |
| Ctrl+Space | Open code completion manually |
| Ctrl+Mouse wheel or Ctrl +/- | Zoom |
| Ctrl+Shift+C | Copy current full path |
| Ctrl+P / F1 / Ctrl+H | Print / context help / IDE guide |
| F11 | Open external PB/Win debugger |

Additional commands and less common shortcuts are available in the menus.

## Feature boundary and verification scope

PB64Basic IDE implements the everyday JK-IDE-style workflow, but does not claim 100% feature equivalence with every JK-IDE or JK_VD command.

| Area | Status |
|---|---|
| Editing, tabs, search, navigation, sessions and file operations | Implemented |
| Projects and three-target project batch build | Implemented |
| Visible Output, error navigation, run/stop and console input | Implemented |
| PB64Basic x64 and i686 builds | Implemented and exercised end to end |
| Original PB/Win build | Implemented; requires the user's licensed installation |
| Android ARM64/x86_64/both builds | Implemented when the external toolchain is configured; build success is not device-run proof |
| External tools, Guides and Code Library | Implemented |
| Intelligent completion and structured snippets | Implemented for keywords, statements, document symbols and 13 code snippets |
| DDT visual designer | Implemented for the documented control set |
| Native PB64Basic source-level debugger | Not implemented |
| JK-BASIC/JKB compiler and proprietary JK_VD behavior | Not included |
| Exact JK-IDE plug-in/add-on binary compatibility | Not claimed |

## Rebuild from source (maintainers)

End users do not need this section. The release contains the frozen EXE.

From the repository root, use the maintainer Python environment with PyInstaller and tkinterdnd2 installed:

```powershell
& <python> -m pb64basic_ide.tests.test_core
& <python> pb64basic_ide\tests\gui_integration.py
& <python> pb64basic_ide\tests\build_gui_integration.py
& <python> pb64basic_ide\tests\project_build_integration.py
& pb64basic_ide\build_ide.ps1 -PythonExe <python>
```

`build_gui_integration.py` uses maintainer-only fixtures. Set `PB64BasicIDE_VALIDATION_DIR` to a directory containing `interactive.bas`, `pb_runtime_x64.obj` and `pb_runtime_x86.obj`; no user-specific absolute path is embedded in the test.

`build_ide.ps1` runs `PB64BasicIDE.spec`, writes `dist\PB64BasicIDE.exe`, and performs a frozen-GUI smoke test. `install_ide.ps1` is the installer helper used by `setup.bat`; it can also create Start-menu, desktop and documentation shortcuts for an already extracted package.

See [USEFUL-LINKS.md](USEFUL-LINKS.md) for downloads, source examples and reference sites.
