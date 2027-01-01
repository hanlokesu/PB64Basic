"""PB64Basic IDE main application."""
from __future__ import annotations

import datetime
import difflib
import json
import os
import queue
import re
import shlex
import shutil
import subprocess
import sys
import time
import traceback
import uuid
import webbrowser
import tkinter as tk
import tkinter.font as tkfont
from pathlib import Path
from tkinter import filedialog, messagebox, simpledialog, ttk, scrolledtext

from .build import BuildManager, CREATE_NO_WINDOW
from .config import (APP_DIR, APP_NAME, CONFIG_PATH, DATA_DIR, GUIDES_PATH, PACKAGE_ROOT, PROJECT_RECENT_PATH,
                     RECENT_PATH, SESSION_PATH, SNIPPETS_PATH, TOOLS_PATH, SETTINGS,
                     load_json, save_json, save_settings)
from .debugview import DebugStringListener
from .core import (SOURCE_EXTENSIONS, atomic_write_text, first_compile_error, increment_version_text,
                   normalize_path, read_text, source_symbols, todos)
from .dialogs import (FileCompareWindow, FindDialog, FindInFilesWindow, ResultsWindow, SettingsDialog, SnippetDialog,
                      ask_string, center, show_file_properties, show_system_information)
from .editor import EditorTab, THEMES
from .designer import DesignerWindow, generate_ddt

FILE_TYPES = [("PowerBASIC source", "*.bas *.pb *.pba *.inc *.bi *.jkb"), ("Resource files", "*.rc"), ("All files", "*.*")]
URLS = {
    "PB64Basic project": "https://github.com/hanlokesu/PB64Basic",
    "PB64Basic BBS": "https://bbs.pb64basic.com/",
    "PB64Basic IDE guide": "https://github.com/hanlokesu/PB64Basic#pb64basic-ide",
    "PowerBASIC forum": "https://forum.powerbasic.com/",
    "Microsoft Learn": "https://learn.microsoft.com/",
    "Win32 API": "https://learn.microsoft.com/windows/win32/api/",
    "Android developers": "https://developer.android.com/",
    "Releases": "https://github.com/hanlokesu/PB64Basic/releases",
    "Issues": "https://github.com/hanlokesu/PB64Basic/issues",
    "RMChart": "https://github.com/hanlokesu/PB64Basic#rmchart-with-pb64basic",
    "MLG": "https://github.com/hanlokesu/PB64Basic#mlg-with-pb64basic",
    "SQLite": "https://github.com/hanlokesu/PB64Basic#sqlite-with-pb64basic",
}

TEMPLATES = {
    "PBMAIN": "#CONSOLE ON\n\nFUNCTION PBMAIN () AS LONG\n    PRINT \"Hello from PB64Basic\"\n    WAITKEY$\nEND FUNCTION\n",
    "WINMAIN": "#COMPILE EXE\n\nFUNCTION WINMAIN (BYVAL hInstance AS DWORD, BYVAL hPrevInstance AS DWORD, BYVAL lpCmdLine AS ASCIIZ PTR, BYVAL nCmdShow AS LONG) AS LONG\n    MSGBOX \"Hello from PB64Basic\"\nEND FUNCTION\n",
    "DLL": "#COMPILE DLL\n\nFUNCTION LIBMAIN (BYVAL hInstance AS DWORD, BYVAL fwdReason AS DWORD, BYVAL lpvReserved AS DWORD) AS LONG\n    FUNCTION = 1\nEND FUNCTION\n",
    "SLL": "#COMPILE SLL\n\nFUNCTION HelloWorld () AS STRING\n    FUNCTION = \"Hello from a PowerBASIC SLL\"\nEND FUNCTION\n",
    "DDT DIALOG": "#DIM ALL\n#INCLUDE ONCE \"WIN32API.INC\"\n\nFUNCTION PBMAIN () AS LONG\n    LOCAL hDlg AS DWORD\n    DIALOG NEW 0, \"PB64Basic\", , , 240, 120 TO hDlg\n    CONTROL ADD LABEL, hDlg, 100, \"Hello from PB64Basic\", 20, 20, 200, 14\n    DIALOG SHOW MODAL hDlg\nEND FUNCTION\n",
    "SDK WINDOW": "#DIM ALL\n#INCLUDE ONCE \"WIN32API.INC\"\n\nFUNCTION PBMAIN () AS LONG\n    MSGBOX \"Use the PowerBASIC Win32 API examples in the package examples folder.\"\nEND FUNCTION\n",
    "ANDROID": "#CONSOLE ON\n\nFUNCTION PBMAIN () AS LONG\n    PRINT \"Hello from PB64Basic for Android\"\nEND FUNCTION\n",
    "DEFAULT": "#COMPILE EXE\n#DIM ALL\n\nFUNCTION PBMAIN () AS LONG\n    ' Add your program here.\nEND FUNCTION\n",
    "DIALOG": "#DIM ALL\n#INCLUDE ONCE \"WIN32API.INC\"\n\nFUNCTION PBMAIN () AS LONG\n    LOCAL hDlg AS DWORD\n    DIALOG NEW 0, \"Dialog\", , , 260, 120 TO hDlg\n    CONTROL ADD BUTTON, hDlg, 1, \"Close\", 90, 80, 80, 24\n    DIALOG SHOW MODAL hDlg\nEND FUNCTION\n",
    "TESTWINDOW": "#DIM ALL\n#INCLUDE ONCE \"WIN32API.INC\"\n%IDC_BUTTON = 1001\n\nCALLBACK FUNCTION DialogCallback() AS LONG\n    SELECT CASE CB.MSG\n        CASE %WM_COMMAND\n            IF CB.CTL = %IDC_BUTTON THEN MSGBOX \"Button clicked\"\n        CASE %WM_CLOSE\n            DIALOG END CB.HNDL\n    END SELECT\nEND FUNCTION\n\nFUNCTION PBMAIN () AS LONG\n    LOCAL hDlg AS DWORD\n    DIALOG NEW 0, \"Test Window\", , , 300, 140 TO hDlg\n    CONTROL ADD BUTTON, hDlg, %IDC_BUTTON, \"Test\", 100, 70, 100, 28\n    DIALOG SHOW MODAL hDlg, CALL DialogCallback\nEND FUNCTION\n",
    "VERSIONINFO": "#RESOURCE VERSIONINFO\n#RESOURCE FILEVERSION 1, 0, 0, 0\n#RESOURCE PRODUCTVERSION 1, 0, 0, 0\n#RESOURCE STRINGINFO \"0409\", \"04B0\"\n#RESOURCE VERSION$ \"CompanyName\", \"Your Company\"\n#RESOURCE VERSION$ \"FileDescription\", \"Your Application\"\n#RESOURCE VERSION$ \"FileVersion\", \"1.0.0.0\"\n#RESOURCE VERSION$ \"InternalName\", \"YourApp\"\n#RESOURCE VERSION$ \"OriginalFilename\", \"YourApp.exe\"\n#RESOURCE VERSION$ \"ProductName\", \"Your Application\"\n#RESOURCE VERSION$ \"ProductVersion\", \"1.0.0.0\"\n",
    "TEXT": "",
    "RC": "// Resource script\n// Add icons, manifests, dialogs and version information here.\n",
}


def split_arguments(text):
    if not text or not text.strip():
        return []
    if os.name != "nt":
        return shlex.split(text)
    import ctypes
    shell32 = ctypes.windll.shell32
    shell32.CommandLineToArgvW.argtypes = [ctypes.c_wchar_p, ctypes.POINTER(ctypes.c_int)]
    shell32.CommandLineToArgvW.restype = ctypes.POINTER(ctypes.c_wchar_p)
    count = ctypes.c_int()
    pointer = shell32.CommandLineToArgvW(text, ctypes.byref(count))
    if not pointer:
        raise ValueError("Windows could not parse the argument string")
    try:
        return [pointer[i] for i in range(count.value)]
    finally:
        kernel32 = ctypes.windll.kernel32
        kernel32.LocalFree.argtypes = [ctypes.c_void_p]
        kernel32.LocalFree.restype = ctypes.c_void_p
        kernel32.LocalFree(pointer)


def quote_argument(value):
    return subprocess.list2cmdline([str(value)])


class PB64BasicIDE:
    def __init__(self, root):
        self.root = root
        self.settings = dict(SETTINGS)
        self.config_path = CONFIG_PATH
        self.recent_files = [p for p in load_json(RECENT_PATH, []) if isinstance(p, str)]
        self.recent_projects = [p for p in load_json(PROJECT_RECENT_PATH, []) if isinstance(p, str)]
        self.tools = load_json(TOOLS_PATH, [])
        self.snippets = load_json(SNIPPETS_PATH, {"Hello": "MSGBOX \"Hello\"\n", "TODO": "' TODO: \n"})
        self.guides = load_json(GUIDES_PATH, [
            {"name": "PB64Basic reference", "url": URLS["PB64Basic project"]},
            {"name": "Win32 API reference", "url": URLS["Win32 API"]},
            {"name": "Android developers", "url": URLS["Android developers"]},
        ])
        self._debug_listener = None
        self._debug_window = None
        self._designer_windows = []
        self.last_search = ""
        self.last_replace = ""
        self.project = None
        self.project_path = None
        self.project_modified = False
        self.jump_history = []
        self.last_output = ""
        self.last_target = "x64"
        self.split_widget = None
        self._closing = False
        self._suspend_disk = False
        self._hover_job = None
        self._tooltip = None
        self._find_dialog = None
        self._build_error = None
        self._build_menu_target = tk.StringVar(value=self.settings.get("DefaultTarget", "x64"))
        self._line_var = tk.StringVar(value="Ln 1, Col 1")
        self._status_var = tk.StringVar(value="Ready")
        self._target_var = tk.StringVar(value="PB64Basic x64")
        self.font_family = self.settings.get("FontFamily", "Consolas")
        self.font_size = self._int_setting("FontSize", 12)
        self.theme = self.settings.get("Theme", "Light")
        self.root.title(APP_NAME)
        self.root.geometry("1280x820")
        self.root.minsize(850, 550)
        self._configure_ttk()
        self.build_menu()
        self.build_toolbar()
        self.build_main()
        self.build_statusbar()
        self.bind_shortcuts()
        self.root.protocol("WM_DELETE_WINDOW", self.on_close)
        self.root.after(700, self.poll_disk)
        self.root.after(100, self.restore_session)
        self.build_manager = BuildManager(self.settings, self.build_line, self.build_done_dispatch)

    @staticmethod
    def _int_value(value, default):
        try:
            return int(value)
        except (TypeError, ValueError):
            return default

    def _int_setting(self, key, default):
        return self._int_value(self.settings.get(key), default)

    def _bool(self, key, default=True):
        value = self.settings.get(key)
        if value is None:
            return default
        return str(value).lower() not in ("0", "false", "no", "off")

    def _configure_ttk(self):
        style = ttk.Style(self.root)
        if "vista" in style.theme_names():
            style.theme_use("vista")
        style.configure("TNotebook.Tab", padding=(12, 5), font=("Segoe UI", 10))
        style.configure("Toolbar.TButton", padding=(7, 4))
        style.configure("Treeview", rowheight=23, font=("Segoe UI", 10))

    def menu_command(self, parent, label, command, accelerator=None):
        parent.add_command(label=label, command=command, accelerator=accelerator)

    def build_menu(self):
        bar = tk.Menu(self.root)
        self.menubar = bar
        filem = tk.Menu(bar, tearoff=0)
        self.file_menu = filem
        self.menu_command(filem, "New", self.new_file, "Ctrl+N")
        templates = tk.Menu(filem, tearoff=0)
        for name in TEMPLATES:
            self.menu_command(templates, name, lambda n=name: self.new_from_template(n))
        filem.add_cascade(label="New As", menu=templates)
        self.menu_command(filem, "Visual DDT Designer...", self.open_designer)
        self.menu_command(filem, "Open...", self.open_file, "Ctrl+O")
        self.menu_command(filem, "Open Include File...", self.open_include, "Alt+F3")
        self.recent_menu = tk.Menu(filem, tearoff=0)
        filem.add_cascade(label="Recent Files", menu=self.recent_menu)
        self.menu_command(filem, "Insert File...", self.insert_file, "Ctrl+I")
        filem.add_separator()
        self.menu_command(filem, "Save", self.save_file, "Ctrl+S / F2")
        self.menu_command(filem, "Save As...", self.save_as, "Ctrl+Shift+S")
        self.menu_command(filem, "Save All", self.save_all)
        self.menu_command(filem, "Close", self.close_tab, "Ctrl+W")
        self.menu_command(filem, "Close All Files", self.close_all)
        filem.add_separator()
        self.menu_command(filem, "Copy Full Path", self.copy_current_path, "Ctrl+Shift+C")
        self.menu_command(filem, "Copy File Name", self.copy_current_filename)
        self.menu_command(filem, "Copy File Object", self.copy_current_file)
        self.menu_command(filem, "Open with...", self.open_with)
        self.menu_command(filem, "Open in Explorer", self.open_in_explorer)
        self.menu_command(filem, "Rename...", self.rename_file)
        self.menu_command(filem, "ChDir to File Path", self.chdir_to_file)
        self.menu_command(filem, "File Compare...", self.compare_files)
        self.menu_command(filem, "File Properties", self.file_properties)
        self.menu_command(filem, "System Information", lambda: show_system_information(self.root))
        self.menu_command(filem, "Command Prompt", self.command_prompt)
        filem.add_separator()
        self.menu_command(filem, "Exit", self.on_close, "Alt+F4")
        bar.add_cascade(label="File", menu=filem, underline=0)

        project = tk.Menu(bar, tearoff=0)
        self.project_menu = project
        self.menu_command(project, "New Empty Project", self.new_project)
        self.menu_command(project, "New Project + Main Code File", lambda: self.new_project(with_main=True))
        self.menu_command(project, "New Project with DDT Visual Designer", lambda: self.new_project(with_designer=True))
        self.menu_command(project, "Create Project from Folder...", self.project_from_folder)
        self.menu_command(project, "Import PowerBASIC Project...", self.import_project)
        self.menu_command(project, "Open...", self.open_project)
        self.project_recent_menu = tk.Menu(project, tearoff=0)
        project.add_cascade(label="Recent", menu=self.project_recent_menu)
        self.menu_command(project, "Close", self.close_project)
        self.menu_command(project, "Save", self.save_project, "Shift+F2")
        self.menu_command(project, "Save As...", lambda: self.save_project(save_as=True))
        self.menu_command(project, "Open All Project Files", self.open_all_project)
        self.menu_command(project, "Add File to Project", self.add_project_file)
        self.menu_command(project, "Add File and Open", lambda: self.add_project_file(open_after=True))
        self.menu_command(project, "Remove Selected File", self.remove_project_file)
        self.menu_command(project, "Remove All Files", self.remove_all_project_files)
        self.menu_command(project, "Open Project Folder", self.open_project_folder)
        bar.add_cascade(label="Project", menu=project, underline=0)

        edit = tk.Menu(bar, tearoff=0)
        for label, virtual, accel in (("Undo", "<<Undo>>", "Ctrl+Z"), ("Redo", "<<Redo>>", "Ctrl+Shift+Z")):
            self.menu_command(edit, label, lambda v=virtual: self.editor_event(v), accel)
        edit.add_separator()
        self.menu_command(edit, "Delete Line", self.delete_line, "Ctrl+Y")
        self.menu_command(edit, "Clear Selection", lambda: self.editor_operation("delete", tk.SEL_FIRST, tk.SEL_LAST))
        self.menu_command(edit, "Clear All", lambda: self.editor_operation("delete", "1.0", tk.END))
        for label, virtual, accel in (("Cut", "<<Cut>>", "Ctrl+X"), ("Copy", "<<Copy>>", "Ctrl+C"), ("Paste", "<<Paste>>", "Ctrl+V")):
            self.menu_command(edit, label, lambda v=virtual: self.editor_event(v), accel)
        self.menu_command(edit, "Select All", self.select_all, "Ctrl+A")
        self.menu_command(edit, "Insert GUID", self.insert_guid)
        block = tk.Menu(edit, tearoff=0)
        self.menu_command(block, "Indent", lambda: self.tab_operation("indent", False))
        self.menu_command(block, "Unindent", lambda: self.tab_operation("indent", True))
        self.menu_command(block, "Block Comment", lambda: self.tab_operation("comment", False), "Ctrl+K")
        self.menu_command(block, "Block Uncomment", lambda: self.tab_operation("comment", True), "Ctrl+Shift+K")
        self.menu_command(block, "Tabulate Text", self.tabulate_text)
        edit.add_cascade(label="Block Operations", menu=block)
        cases = tk.Menu(edit, tearoff=0)
        self.menu_command(cases, "Upper Case", lambda: self.tab_operation("change_case", "upper"), "Ctrl+U")
        self.menu_command(cases, "Lower Case", lambda: self.tab_operation("change_case", "lower"), "Ctrl+L")
        self.menu_command(cases, "Mixed Case", lambda: self.tab_operation("change_case", "mixed"), "Ctrl+M")
        edit.add_cascade(label="Case Conversions", menu=cases)
        self.menu_command(edit, "Format Code", self.format_code)
        self.menu_command(edit, "Clear Jump History", self.clear_jump_history, "Ctrl+F6")
        self.menu_command(edit, "Show ToDo List", self.show_todos, "Ctrl+T")
        self.menu_command(edit, "Print File/Selection", self.print_file, "Ctrl+P")
        bar.add_cascade(label="Edit", menu=edit, underline=0)

        search = tk.Menu(bar, tearoff=0)
        self.menu_command(search, "Find...", self.show_find, "Ctrl+F")
        self.menu_command(search, "Find Next", self.find_next, "F3")
        self.menu_command(search, "Find Backwards", self.find_previous, "Shift+F3")
        self.menu_command(search, "Find and Replace...", self.show_replace, "Ctrl+R")
        self.menu_command(search, "Go to Line...", self.goto_line, "Ctrl+G")
        self.menu_command(search, "Codefinder...", self.show_codefinder, "F8")
        search.add_separator()
        self.menu_command(search, "Toggle Bookmark", self.toggle_bookmark, "Alt+F12")
        self.menu_command(search, "Next Bookmark", lambda: self.bookmark_next(False), "F12")
        self.menu_command(search, "Previous Bookmark", lambda: self.bookmark_next(True), "Shift+F12")
        self.menu_command(search, "Show Bookmarks", self.show_bookmarks, "Ctrl+F12")
        self.menu_command(search, "Delete Bookmarks", self.delete_bookmarks, "Shift+Alt+F12")
        search.add_separator()
        self.menu_command(search, "Find in Files...", self.find_in_files)
        self.menu_command(search, "Windows Find...", lambda: self.launch("explorer.exe", ["ms-search:query:"]))
        bar.add_cascade(label="Search", menu=search, underline=0)

        run = tk.Menu(bar, tearoff=0)
        self.menu_command(run, "Compile PB64Basic x64", lambda: self.compile_target("x64"), "F7")
        self.menu_command(run, "Compile and Run PB64Basic x64", lambda: self.compile_target("x64", True), "F5")
        self.menu_command(run, "Compile PB64Basic i686", lambda: self.compile_target("x86"))
        self.menu_command(run, "Compile and Run PB64Basic i686", lambda: self.compile_target("x86", True))
        self.menu_command(run, "Compile Original PowerBASIC", lambda: self.compile_target("pbwin"))
        self.menu_command(run, "Compile and Run Original PowerBASIC", lambda: self.compile_target("pbwin", True))
        self.menu_command(run, "Compile PBXB64 (optional)", lambda: self.compile_target("pbx"))
        self.menu_command(run, "Compile for Release", self.compile_selected)
        self.menu_command(run, "Compile with Configured Extra Options", lambda: self.compile_selected(extra=True))
        self.menu_command(run, "Update Version and Compile", self.update_version_and_compile)
        self.menu_command(run, "Build All Windows Targets", self.compile_all_windows)
        self.menu_command(run, "Build Project Sources: x64 + i686 + PowerBASIC", self.compile_project_all)
        android = tk.Menu(run, tearoff=0)
        self.menu_command(android, "Compile APK (arm64-v8a)", lambda: self.compile_target("android-arm64"))
        self.menu_command(android, "Compile APK (x86_64)", lambda: self.compile_target("android-x86_64"))
        self.menu_command(android, "Compile APK (both ABIs)", lambda: self.compile_target("android-both"))
        self.menu_command(android, "Build + Install + Run (x86_64)", lambda: self.compile_target("android-install"))
        run.add_cascade(label="Android APK", menu=android)
        run.add_separator()
        self.menu_command(run, "Execute Last Compiled", self.execute_last, "Ctrl+F9")
        self.menu_command(run, "Stop Build / Running Program", self.stop_build, "Shift+F5")
        self.menu_command(run, "Command Line Arguments...", self.set_run_arguments)
        self.menu_command(run, "Run File Dialog...", self.run_file_dialog)
        bar.add_cascade(label="Run", menu=run, underline=0)

        debug = tk.Menu(bar, tearoff=0)
        self.menu_command(debug, "Open Current File in PBWin IDE / Debugger", self.open_pbwin_debugger, "F11")
        self.menu_command(debug, "Debug String Viewer", self.debug_string_viewer)
        self.menu_command(debug, "Toggle Breakpoint", self.toggle_breakpoint, "Alt+F11")
        self.menu_command(debug, "Toggle Breakpoint Status", self.toggle_breakpoint_status, "Shift+Alt+F11")
        self.menu_command(debug, "Clear Breakpoints (this File)", self.clear_breakpoints)
        self.menu_command(debug, "Show Breakpoints", self.show_breakpoints)
        debug.add_separator()
        self.menu_command(debug, "Stop Running Program", self.stop_build)
        bar.add_cascade(label="Debug", menu=debug, underline=0)

        view = tk.Menu(bar, tearoff=0)
        self.menu_command(view, "Toggle Current Fold Point", lambda: self.tab_operation("fold_current"), "Shift+F10")
        self.menu_command(view, "Fold All", lambda: self.tab_operation("fold_all"))
        self.menu_command(view, "Unfold All", lambda: self.tab_operation("unfold_all"))
        view.add_separator()
        self.menu_command(view, "Zoom In", self.zoom_in, "Ctrl++")
        self.menu_command(view, "Zoom Out", self.zoom_out, "Ctrl+-")
        self.menu_command(view, "Reset Zoom", self.zoom_reset, "Ctrl+0")
        view.add_separator()
        for key, label in (("AutoIndent", "Auto Indentation"), ("BraceHighlight", "Brace Highlighting"),
                           ("UseTabs", "Use Tabs"), ("ShowLineNumbers", "Line Numbers"),
                           ("ShowWhitespace", "Whitespace"), ("ShowEOL", "End of Line")):
            self.menu_command(view, label, lambda k=key: self.toggle_view_option(k))
        self.menu_command(view, "Right Margin Column...", self.set_margin)
        self.menu_command(view, "Toggle Output Panel", self.toggle_output)
        self.menu_command(view, "Toggle Navigation Panel", self.toggle_navigation)
        self.window_menu = tk.Menu(view, tearoff=0)
        view.add_cascade(label="Open Files", menu=self.window_menu)
        bar.add_cascade(label="View", menu=view, underline=0)

        window = tk.Menu(bar, tearoff=0)
        self.menu_command(window, "New IDE Window", self.new_ide_window)
        self.menu_command(window, "Toggle Split View", self.toggle_split, "F4")
        self.menu_command(window, "Horizontal Split", lambda: self.toggle_split(orient=tk.HORIZONTAL))
        self.menu_command(window, "Vertical Split", lambda: self.toggle_split(orient=tk.VERTICAL))
        self.menu_command(window, "Close Split", self.close_split)
        window.add_separator()
        self.menu_command(window, "Next Tab", lambda: self.cycle_tab(1), "Ctrl+Tab")
        self.menu_command(window, "Previous Tab", lambda: self.cycle_tab(-1), "Ctrl+Shift+Tab")
        self.menu_command(window, "Close", self.close_tab, "Ctrl+F4")
        self.menu_command(window, "Close All", self.close_all)
        self.menu_command(window, "Restore Main Window Size", lambda: self.root.geometry("1280x820"))
        self.menu_command(window, "Show Navigation Window", self.toggle_navigation, "Alt+F7")
        self.menu_command(window, "Test Window", self.test_window, "Ctrl+Shift+T")
        bar.add_cascade(label="Window", menu=window, underline=0)

        options = tk.Menu(bar, tearoff=0)
        self.menu_command(options, "Editor / Compiler / Paths...", self.show_options)
        self.menu_command(options, "Colors and Fonts...", self.choose_font)
        self.menu_command(options, "Folding Options...", self.folding_options)
        self.menu_command(options, "Register File Extensions...", self.register_extensions)
        self.menu_command(options, "Digital Signing...", self.digital_signing)
        self.menu_command(options, "Open Configuration Folder", lambda: os.startfile(DATA_DIR))
        bar.add_cascade(label="Options", menu=options, underline=0)

        tools = tk.Menu(bar, tearoff=0)
        self.tools_menu = tools
        self.menu_command(tools, "Tools Manager", self.tools_manager)
        self.custom_tools_menu = tk.Menu(tools, tearoff=0)
        tools.add_cascade(label="Configured Tools", menu=self.custom_tools_menu)
        self.menu_command(tools, "External Code Library", self.code_library)
        self.menu_command(tools, "Library Mode: Insert Snippet", lambda: self.code_library(insert=True))
        tools.add_separator()
        for label, exe in (("Explorer", "explorer.exe"), ("Calculator", "calc.exe"), ("Notepad", "notepad.exe"), ("Paint", "mspaint.exe"), ("Task Manager", "taskmgr.exe"), ("Character Map", "charmap.exe")):
            self.menu_command(tools, label, lambda x=exe: self.launch(x))
        self.menu_command(tools, "Run File Dialog...", self.run_file_dialog)
        self.menu_command(tools, "ShowKey", self.show_key)
        self.menu_command(tools, "Bitmask Viewer", self.bitmask_viewer)
        self.menu_command(tools, "Debug String Viewer", self.debug_string_viewer)
        bar.add_cascade(label="Tools", menu=tools, underline=0)

        guides = tk.Menu(bar, tearoff=0)
        self.guides_menu = guides
        self.menu_command(guides, "Guides Manager", self.guides_manager)
        self.guide_links_menu = tk.Menu(guides, tearoff=0)
        guides.add_cascade(label="Configured Guides", menu=self.guide_links_menu)
        bar.add_cascade(label="Guides", menu=guides, underline=0)

        helpm = tk.Menu(bar, tearoff=0)
        self.menu_command(helpm, "PB64Basic Help for Current Word", self.context_help, "F1")
        self.menu_command(helpm, "PB64Basic Help Contents", lambda: self.open_chm(self.settings.get("Pb64Help")))
        self.menu_command(helpm, "Original PBWin Help", lambda: self.open_chm(self.settings.get("PbwinHelp")))
        self.menu_command(helpm, "IDE Guide and Hotkeys", self.show_ide_help, "Ctrl+H")
        helpm.add_separator()
        for name in ("PB64Basic project", "PB64Basic BBS", "Releases", "Issues", "RMChart", "MLG", "SQLite",
                     "PowerBASIC forum", "Microsoft Learn", "Win32 API", "Android developers"):
            self.menu_command(helpm, name, lambda n=name: webbrowser.open(URLS[n]))
        self.menu_command(helpm, "Search Current Word on Microsoft Learn", self.search_mslearn)
        helpm.add_separator()
        self.menu_command(helpm, "Check for Updates", lambda: webbrowser.open(URLS["Releases"]))
        self.menu_command(helpm, "What's New", self.show_whats_new)
        self.menu_command(helpm, "About PB64Basic IDE", self.about)
        bar.add_cascade(label="Help", menu=helpm, underline=0)
        self.root.configure(menu=bar)
        self.rebuild_recent_menu()
        self.rebuild_project_recent_menu()
        self.rebuild_tools_menu()
        self.rebuild_guides_menu()

    def build_toolbar(self):
        bar = ttk.Frame(self.root, padding=(4, 3))
        bar.pack(side=tk.TOP, fill=tk.X)
        for text, command in (("New", self.new_file), ("Open", self.open_file), ("Save", self.save_file),
                              ("Find", self.show_find), ("Output", self.toggle_output)):
            ttk.Button(bar, text=text, style="Toolbar.TButton", command=command).pack(side=tk.LEFT, padx=2)
        ttk.Separator(bar, orient=tk.VERTICAL).pack(side=tk.LEFT, fill=tk.Y, padx=5)
        targets = {"PB64Basic x64": "x64", "PB64Basic i686": "x86", "Original PowerBASIC": "pbwin", "PBXB64": "pbx"}
        self.target_map = targets
        combo = ttk.Combobox(bar, textvariable=self._target_var, values=list(targets), state="readonly", width=23)
        combo.pack(side=tk.LEFT, padx=3)
        combo.bind("<<ComboboxSelected>>", lambda e: self._build_menu_target.set(self.target_map[self._target_var.get()]))
        ttk.Button(bar, text="Compile  F7", style="Toolbar.TButton", command=self.compile_selected).pack(side=tk.LEFT, padx=2)
        ttk.Button(bar, text="Compile + Run  F5", style="Toolbar.TButton", command=lambda: self.compile_selected(True)).pack(side=tk.LEFT, padx=2)
        ttk.Button(bar, text="Run Last", style="Toolbar.TButton", command=self.execute_last).pack(side=tk.LEFT, padx=2)
        ttk.Button(bar, text="Stop", style="Toolbar.TButton", command=self.stop_build).pack(side=tk.LEFT, padx=2)
        ttk.Button(bar, text="PB64 Help", style="Toolbar.TButton", command=self.context_help).pack(side=tk.RIGHT, padx=2)

    def build_main(self):
        self.main_paned = ttk.Panedwindow(self.root, orient=tk.HORIZONTAL)
        self.main_paned.pack(fill=tk.BOTH, expand=True)
        self.nav_frame = ttk.LabelFrame(self.main_paned, text="Project / Navigation", padding=3)
        self.project_tree = ttk.Treeview(self.nav_frame, show="tree", selectmode="browse")
        self.project_tree.pack(fill=tk.BOTH, expand=True)
        self.project_tree.bind("<Double-Button-1>", self.project_open_selected)
        self.project_tree.bind("<Return>", self.project_open_selected)
        self.project_tree.bind("<Button-3>", self.project_context)
        self.main_paned.add(self.nav_frame, weight=1)
        self.right_paned = ttk.Panedwindow(self.main_paned, orient=tk.VERTICAL)
        self.main_paned.add(self.right_paned, weight=5)
        self.editor_frame = ttk.Frame(self.right_paned)
        self.notebook = ttk.Notebook(self.editor_frame)
        self.notebook.pack(fill=tk.BOTH, expand=True)
        self.notebook.bind("<<NotebookTabChanged>>", self.tab_changed)
        self.notebook.bind("<Button-2>", self.tab_middle_click)
        self.notebook.bind("<Button-3>", self.tab_context)
        self.notebook.bind("<Motion>", self.tab_hover)
        self.notebook.bind("<Leave>", lambda e: self.hide_tooltip())
        self.right_paned.add(self.editor_frame, weight=4)
        self.output_frame = ttk.LabelFrame(self.right_paned, text="Output  (double-click an error to jump)")
        self.output = scrolledtext.ScrolledText(self.output_frame, height=self._int_setting("OutputHeight", 15),
                                                wrap=tk.NONE, font=(self.font_family, 10), bg="#101418", fg="#e4e9ed")
        self.output.pack(fill=tk.BOTH, expand=True)
        self.output.configure(state=tk.DISABLED)
        self.output.tag_configure("error", foreground="#ff7070")
        self.output.tag_configure("ok", foreground="#70e080")
        self.output.tag_configure("info", foreground="#70b0ff")
        self.output.bind("<Double-Button-1>", self.output_jump)
        input_bar = ttk.Frame(self.output_frame, padding=(3, 3))
        input_bar.pack(fill=tk.X)
        ttk.Label(input_bar, text="Program input:").pack(side=tk.LEFT)
        self.program_input = ttk.Entry(input_bar)
        self.program_input.pack(side=tk.LEFT, fill=tk.X, expand=True, padx=5)
        self.program_input.bind("<Return>", self.send_program_input)
        ttk.Button(input_bar, text="Send", command=self.send_program_input).pack(side=tk.RIGHT)
        self.right_paned.add(self.output_frame, weight=1)
        self.refresh_project_tree()
        try:
            self.root.drop_target_register("DND_Files")
            self.root.dnd_bind("<<Drop>>", self.on_drop)
        except (AttributeError, tk.TclError):
            pass

    def build_statusbar(self):
        frame = ttk.Frame(self.root, relief=tk.SUNKEN)
        frame.pack(side=tk.BOTTOM, fill=tk.X)
        ttk.Label(frame, textvariable=self._status_var, anchor=tk.W).pack(side=tk.LEFT, fill=tk.X, expand=True, padx=6)
        self.encoding_label = ttk.Label(frame, text="GBK")
        self.encoding_label.pack(side=tk.RIGHT, padx=8)
        ttk.Label(frame, textvariable=self._line_var).pack(side=tk.RIGHT, padx=8)

    def bind_shortcuts(self):
        bindings = {
            "<Control-n>": self.new_file, "<Control-o>": self.open_file, "<Control-s>": self.save_file,
            "<Control-Shift-S>": self.save_as, "<Control-w>": self.close_tab, "<Control-F4>": self.close_tab,
            "<F2>": self.save_file, "<F3>": self.find_next, "<Shift-F3>": self.find_previous,
            "<Control-f>": self.show_find, "<Control-r>": self.show_replace, "<Control-g>": self.goto_line,
            "<F7>": self.compile_selected, "<F5>": lambda: self.compile_selected(True), "<Shift-F5>": self.stop_build,
            "<Control-F9>": self.execute_last, "<F8>": self.show_codefinder, "<Control-t>": self.show_todos,
            "<Control-p>": self.print_file, "<Control-h>": self.show_ide_help, "<F1>": self.context_help,
            "<F12>": lambda: self.bookmark_next(False), "<Shift-F12>": lambda: self.bookmark_next(True),
            "<Alt-F12>": self.toggle_bookmark, "<Control-F12>": self.show_bookmarks,
            "<Alt-F11>": self.toggle_breakpoint, "<Control-a>": self.select_all,
            "<Control-k>": lambda: self.tab_operation("comment", False),
            "<Control-Shift-K>": lambda: self.tab_operation("comment", True),
            "<Control-u>": lambda: self.tab_operation("change_case", "upper"),
            "<Control-l>": lambda: self.tab_operation("change_case", "lower"),
            "<Control-Tab>": lambda: self.cycle_tab(1), "<Control-Shift-Tab>": lambda: self.cycle_tab(-1),
            "<Control-F4>": self.close_tab, "<F4>": self.toggle_split, "<Shift-F10>": lambda: self.tab_operation("fold_current"),
            "<Control-plus>": self.zoom_in, "<Control-equal>": self.zoom_in, "<Control-minus>": self.zoom_out,
            "<Control-KP_Add>": self.zoom_in, "<Control-KP_Subtract>": self.zoom_out, "<Control-0>": self.zoom_reset,
            "<Control-Shift-C>": self.copy_current_path, "<Control-y>": self.delete_line,
            "<Control-Shift-Z>": lambda: self.editor_event("<<Redo>>"),
            "<Control-m>": lambda: self.tab_operation("change_case", "mixed"),
            "<Control-F6>": self.clear_jump_history,
            "<Shift-Alt-F11>": self.toggle_breakpoint_status,
            "<Shift-Alt-F12>": self.delete_bookmarks,
            "<F9>": lambda: self.compile_selected(True), "<Alt-F9>": self.compile_selected,
            "<F11>": self.open_pbwin_debugger, "<Alt-F7>": self.toggle_navigation,
            "<Control-Shift-T>": self.test_window,
            "<Control-i>": self.insert_file, "<Alt-F3>": self.open_include,
        }
        for sequence, command in bindings.items():
            self.root.bind(sequence, self._event_command(command))
        self.root.bind("<Control-MouseWheel>", lambda e: self.zoom(1 if e.delta > 0 else -1))
        self.root.bind("<FocusIn>", lambda e: self.check_missing_files())

    @staticmethod
    def _event_command(command):
        return lambda event=None: command() or "break"

    # ----- tabs and files -------------------------------------------------
    def tabs(self):
        ids = self.notebook.tabs()
        by_id = {str(t): t for t in self.notebook.winfo_children() if isinstance(t, EditorTab)}
        return [by_id[i] for i in ids if i in by_id]

    def current_tab(self):
        try:
            selected = self.notebook.select()
            return self.notebook.nametowidget(selected) if selected else None
        except tk.TclError:
            return None

    def current_editor(self):
        tab = self.current_tab()
        return tab.editor if tab else None

    def current_file(self):
        tab = self.current_tab()
        return tab.filepath if tab else None

    def add_tab(self, path=None, content="", encoding="gbk", newline="\r\n", select=True):
        tab = EditorTab(self.notebook, path, content, encoding, newline, self.font_family, self.font_size,
                        self.theme, on_change=self.editor_changed, on_cursor=self.cursor_changed)
        self.apply_tab_options(tab)
        self.notebook.add(tab, text=tab.title)
        if select:
            self.notebook.select(tab)
        self.bind_editor(tab)
        self.refresh_tab(tab)
        return tab

    def bind_editor(self, tab):
        tab.editor.bind("<Button-3>", self.editor_context)

    def apply_tab_options(self, tab):
        tab.set_view_options(show_whitespace=self._bool("ShowWhitespace", False), show_eol=self._bool("ShowEOL", False),
                             auto_indent=self._bool("AutoIndent"), use_tabs=self._bool("UseTabs", False),
                             indent_width=self._int_setting("IndentWidth", 4), brace_highlight=self._bool("BraceHighlight"),
                             right_margin=self._int_setting("RightMargin", 0))
        tab.gutter.pack_forget()
        if self._bool("ShowLineNumbers"):
            tab.gutter.pack(side=tk.LEFT, fill=tk.Y, before=tab.editor)

    def editor_changed(self, tab):
        self.refresh_tab(tab)
        self.rebuild_window_menu()

    def cursor_changed(self, tab):
        if tab != self.current_tab():
            return
        line, col = tab.editor.index(tk.INSERT).split(".")
        self._line_var.set(f"Ln {line}, Col {int(col)+1}")

    def refresh_tab(self, tab):
        try:
            self.notebook.tab(tab, text=tab.title)
        except tk.TclError:
            pass
        if tab == self.current_tab():
            title = APP_NAME + " — " + (tab.filepath or tab.title)
            if self.project:
                title += "  [" + self.project.get("name", "Project") + "]"
            self.root.title(title)
            self.encoding_label.text = tab.encoding.upper()
            self.encoding_label.configure(text=tab.encoding.upper())
            self.rebuild_window_menu()

    def tab_changed(self, event=None):
        self.refresh_tab(self.current_tab()) if self.current_tab() else self.root.title(APP_NAME)
        self.rebuild_window_menu()

    def new_file(self):
        self.add_tab()
        self.set_status("New file")

    def new_from_template(self, name):
        tab = self.add_tab(content=TEMPLATES.get(name, ""))
        tab.modified = True
        self.refresh_tab(tab)

    def open_file(self, filename=None):
        if isinstance(filename, tk.Event):
            filename = None
        if not filename:
            filename = filedialog.askopenfilename(title="Open PowerBASIC source", filetypes=FILE_TYPES)
        if not filename:
            return
        path = str(Path(filename).resolve())
        if not Path(path).is_file():
            messagebox.showwarning("File not found", path, parent=self.root)
            self.recent_files = [p for p in self.recent_files if normalize_path(p) != normalize_path(path)]
            self.rebuild_recent_menu()
            return
        for tab in self.tabs():
            if tab.filepath and normalize_path(tab.filepath) == normalize_path(path):
                self.notebook.select(tab)
                return
        try:
            text, encoding, newline = read_text(path)
            self.add_tab(path, text, encoding, newline)
            self.add_recent(path)
            self.log("Opened: " + path, "info")
            self.set_status("Opened: " + path)
        except OSError as exc:
            messagebox.showerror("Open failed", str(exc), parent=self.root)

    def open_include(self):
        tab = self.current_tab()
        if not tab:
            return
        line = tab.editor.get("insert linestart", "insert lineend")
        match = re.search(r'#INCLUDE(?:\s+ONCE)?\s+"([^"]+)"', line, re.I)
        if not match:
            word = self.current_word()
            if word:
                match = re.match(r"(.+)", word + ".INC")
        if not match:
            filedialog.askopenfilename
            return self.open_file()
        name = match.group(1)
        candidates = [Path(tab.filepath).parent / name if tab.filepath else Path(name)]
        for key in ("PbwinInc", "Pb64Cwd"):
            base = self.settings.get(key, "")
            if base:
                candidates.extend([Path(base) / name, Path(base) / "include" / "PB64Basic" / name])
        for candidate in candidates:
            if candidate.is_file():
                return self.open_file(str(candidate))
        self.set_status("Include not found: " + name)

    def insert_file(self):
        path = filedialog.askopenfilename(title="Insert file at caret", filetypes=FILE_TYPES)
        if path and self.current_editor():
            text, _, _ = read_text(path)
            self.current_editor().insert(tk.INSERT, text)

    def save_file(self):
        tab = self.current_tab()
        return self.save_tab(tab) if tab else False

    def save_tab(self, tab):
        if not tab.filepath:
            return self.save_as(tab)
        try:
            atomic_write_text(tab.filepath, tab.get_text(), tab.encoding, tab.newline)
            tab.modified = False
            tab.disk_mtime = tab._mtime()
            self.refresh_tab(tab)
            self.log("Saved: " + tab.filepath, "info")
            return True
        except (OSError, UnicodeError) as exc:
            messagebox.showerror("Save failed", str(exc), parent=self.root)
            return False

    def save_as(self, tab=None):
        tab = tab or self.current_tab()
        if not tab:
            return False
        path = filedialog.asksaveasfilename(title="Save source as", defaultextension=".bas", filetypes=FILE_TYPES,
                                            initialfile=os.path.basename(tab.filepath) if tab.filepath else "main.bas")
        if not path:
            return False
        tab.filepath = str(Path(path).resolve())
        if Path(path).suffix.lower() in SOURCE_EXTENSIONS:
            tab.encoding = self.settings.get("Encoding", "GBK").lower().replace("-sig", "-sig")
            if tab.encoding not in ("gbk", "utf-8", "utf-8-sig", "utf-16"):
                tab.encoding = "gbk"
        tab.newline = "\r\n"
        if self.save_tab(tab):
            self.add_recent(tab.filepath)
            if self.project and normalize_path(tab.filepath) not in [normalize_path(p) for p in self.project["files"]]:
                self.project["files"].append(tab.filepath)
                self.project_modified = True
                self.refresh_project_tree()
            return True
        return False

    def save_all(self):
        for tab in self.tabs():
            if tab.modified and not self.save_tab(tab):
                return False
        return True

    def close_tab(self, idx=None):
        tab = self.current_tab() if idx is None else self.tabs()[idx]
        if not tab:
            return
        if tab.modified:
            answer = messagebox.askyesnocancel("Unsaved changes", f"Save changes to {tab.title.lstrip('*')}?", parent=self.root)
            if answer is None:
                return
            if answer and not self.save_tab(tab):
                return
        if self.split_widget:
            self.close_split()
        self.notebook.forget(tab)
        tab.destroy()
        self.rebuild_window_menu()
        self.set_status("Closed tab")

    def close_all(self):
        for tab in list(self.tabs()):
            self.notebook.select(tab)
            before = len(self.tabs())
            self.close_tab()
            if len(self.tabs()) == before:
                return

    def add_recent(self, path):
        self.recent_files = [p for p in self.recent_files if normalize_path(p) != normalize_path(path)]
        self.recent_files.insert(0, path)
        self.recent_files = self.recent_files[:20]
        save_json(RECENT_PATH, self.recent_files)
        self.rebuild_recent_menu()

    def rebuild_recent_menu(self):
        self.recent_menu.delete(0, tk.END)
        for path in self.recent_files:
            self.recent_menu.add_command(label=os.path.basename(path) + " — " + os.path.dirname(path),
                                         command=lambda p=path: self.open_file(p))
        self.recent_menu.add_separator()
        self.recent_menu.add_command(label="Clear Recent", command=self.clear_recent)

    def clear_recent(self):
        self.recent_files = []
        save_json(RECENT_PATH, [])
        self.rebuild_recent_menu()

    def rebuild_window_menu(self):
        self.window_menu.delete(0, tk.END)
        for tab in self.tabs():
            self.window_menu.add_command(label=tab.title + (" — " + tab.filepath if tab.filepath else ""),
                                         command=lambda t=tab: self.notebook.select(t))

    def cycle_tab(self, step):
        tabs = self.tabs()
        if not tabs:
            return
        current = self.current_tab()
        i = tabs.index(current) if current in tabs else 0
        self.notebook.select(tabs[(i + step) % len(tabs)])

    def tab_index_at(self, x, y):
        try:
            return self.notebook.index(f"@{x},{y}")
        except tk.TclError:
            return None

    def tab_middle_click(self, event):
        idx = self.tab_index_at(event.x, event.y)
        if idx is not None:
            self.close_tab(idx)

    def tab_context(self, event):
        idx = self.tab_index_at(event.x, event.y)
        if idx is None:
            return
        self.notebook.select(idx)
        menu = tk.Menu(self.root, tearoff=0)
        for label, command in (("Copy Path", self.copy_current_path), ("Copy File Name", self.copy_current_filename),
                               ("Copy File Object", self.copy_current_file), ("Open with...", self.open_with),
                               ("Open in Explorer", self.open_in_explorer), ("Rename...", self.rename_file),
                               ("File Properties", self.file_properties), ("Close Tab", self.close_tab)):
            menu.add_command(label=label, command=command)
        menu.tk_popup(event.x_root, event.y_root)

    def editor_context(self, event):
        menu = tk.Menu(self.root, tearoff=0)
        for label, command in (("Cut", lambda: self.editor_event("<<Cut>>")), ("Copy", lambda: self.editor_event("<<Copy>>")),
                               ("Paste", lambda: self.editor_event("<<Paste>>")), ("Select All", self.select_all),
                               ("Find", self.show_find), ("Go to Line", self.goto_line),
                               ("Toggle Bookmark", self.toggle_bookmark), ("Toggle Breakpoint", self.toggle_breakpoint),
                               ("Code Completion", lambda: self.current_tab().show_completion() if self.current_tab() else None)):
            menu.add_command(label=label, command=command)
        menu.tk_popup(event.x_root, event.y_root)
        return "break"

    def tab_hover(self, event):
        self.hide_tooltip()
        idx = self.tab_index_at(event.x, event.y)
        if idx is None:
            return
        tab = self.tabs()[idx]
        if tab.filepath:
            self._hover_job = self.root.after(500, lambda: self.show_tooltip(tab.filepath, event.x_root, event.y_root))

    def show_tooltip(self, text, x, y):
        tip = tk.Toplevel(self.root)
        tip.overrideredirect(True)
        tip.geometry(f"+{x+12}+{y+18}")
        tk.Label(tip, text=text, bg="#ffffdf", relief=tk.SOLID, borderwidth=1, padx=6, pady=3).pack()
        self._tooltip = tip

    def hide_tooltip(self):
        if self._hover_job:
            self.root.after_cancel(self._hover_job)
            self._hover_job = None
        if self._tooltip:
            self._tooltip.destroy()
            self._tooltip = None

    # ----- shell/file context --------------------------------------------
    def copy_text(self, text):
        self.root.clipboard_clear()
        self.root.clipboard_append(text)
        self.set_status("Copied: " + text)

    def copy_current_path(self):
        if self.current_file():
            self.copy_text(self.current_file())

    def copy_current_filename(self):
        if self.current_file():
            self.copy_text(os.path.basename(self.current_file()))

    def copy_current_file(self):
        tab = self.current_tab()
        if not tab or not tab.filepath:
            return
        if tab.modified and not self.save_tab(tab):
            return
        # PowerShell's Set-Clipboard -LiteralPath produces a real file drop object.
        cmd = ["powershell.exe", "-NoProfile", "-Command", "Set-Clipboard -LiteralPath $env:PB64_COPY_FILE"]
        env = os.environ.copy()
        env["PB64_COPY_FILE"] = tab.filepath
        try:
            subprocess.run(cmd, env=env, creationflags=CREATE_NO_WINDOW, check=True, timeout=8)
            self.set_status("Copied file object: " + tab.filepath)
        except (OSError, subprocess.SubprocessError) as exc:
            self.set_status("Copy file failed: " + str(exc))

    def open_with(self):
        tab = self.current_tab()
        if tab and tab.filepath and (not tab.modified or self.save_tab(tab)):
            self.launch("rundll32.exe", ["shell32.dll,OpenAs_RunDLL", tab.filepath])

    def open_in_explorer(self, path=None):
        path = path or self.current_file()
        if path:
            self.launch("explorer.exe", ["/select," + os.path.normpath(path)])

    def rename_file(self):
        tab = self.current_tab()
        if not tab or not tab.filepath:
            return
        old = tab.filepath
        name = ask_string(self.root, "Rename file", "New file name:", os.path.basename(old))
        if not name or name == os.path.basename(old):
            return
        if any(c in name for c in '\\/:*?"<>|'):
            messagebox.showerror("Rename", "Invalid file name", parent=self.root)
            return
        new = str(Path(old).parent / name)
        if Path(new).exists():
            messagebox.showerror("Rename", "A file with that name already exists", parent=self.root)
            return
        try:
            os.rename(old, new)
            tab.filepath = new
            self.recent_files = [new if normalize_path(p) == normalize_path(old) else p for p in self.recent_files]
            save_json(RECENT_PATH, self.recent_files)
            if self.project:
                self.project["files"] = [new if normalize_path(p) == normalize_path(old) else p for p in self.project["files"]]
                self.project_modified = True
                self.refresh_project_tree()
            self.refresh_tab(tab)
            self.rebuild_recent_menu()
        except OSError as exc:
            messagebox.showerror("Rename failed", str(exc), parent=self.root)

    def chdir_to_file(self):
        if self.current_file():
            os.chdir(Path(self.current_file()).parent)
            self.set_status("Working directory: " + os.getcwd())

    def file_properties(self):
        if self.current_file():
            show_file_properties(self.root, self.current_file())

    def command_prompt(self):
        cwd = Path(self.current_file()).parent if self.current_file() else PACKAGE_ROOT
        self.launch("cmd.exe", ["/K", "cd /d " + str(cwd)])

    def compare_files(self):
        tab = self.current_tab()
        if not tab:
            return
        other = filedialog.askopenfilename(title="Compare current file with", filetypes=FILE_TYPES)
        if not other:
            return
        text, _, _ = read_text(other)
        FileCompareWindow(self, tab.filepath or tab.title, tab.get_text(), other, text)

    def print_file(self):
        tab = self.current_tab()
        if not tab:
            return
        try:
            text = tab.editor.get(tk.SEL_FIRST, tk.SEL_LAST)
        except tk.TclError:
            text = tab.get_text()
        directory = DATA_DIR / "print"
        directory.mkdir(parents=True, exist_ok=True)
        path = directory / ("PB64BasicIDE-print-" + datetime.datetime.now().strftime("%Y%m%d-%H%M%S") + ".txt")
        path.write_text(text, encoding="utf-8-sig", newline="\r\n")
        self.launch("notepad.exe", ["/p", str(path)])
        self.set_status("Sent to the default printer: " + tab.title)

    def launch(self, exe, args=None, cwd=None):
        try:
            return subprocess.Popen([exe] + list(args or []), cwd=cwd)
        except OSError as exc:
            self.set_status(f"Cannot start {exe}: {exc}")
            return None

    def on_drop(self, event):
        try:
            paths = self.root.tk.splitlist(event.data)
        except tk.TclError:
            paths = [event.data]
        for path in paths:
            if Path(path).is_dir():
                self.create_project_from_path(path)
            else:
                self.open_file(path)

    # ----- project --------------------------------------------------------
    def new_project(self, with_main=False, with_designer=False):
        folder = filedialog.askdirectory(title="Choose project folder")
        if not folder:
            return
        name = ask_string(self.root, "New Project", "Project name:", Path(folder).name)
        if not name:
            return
        self.project = {"version": 1, "name": name, "files": [], "main": "", "target": "x64", "arguments": ""}
        self.project_path = str(Path(folder) / (name + ".pbproj"))
        if with_main or with_designer:
            main = Path(folder) / "main.bas"
            if not main.exists():
                atomic_write_text(main, TEMPLATES["PBMAIN"], "gbk")
            self.project["files"] = [str(main)]
            self.project["main"] = str(main)
            self.open_file(str(main))
        if with_designer:
            design = DesignerWindow.new_design()
            design["controls"].append({"type": "BUTTON", "name": "cmdOK", "id": 1001, "text": "OK",
                                       "x": 180, "y": 250, "width": 110, "height": 30, "items": []})
            design_path = Path(folder) / "main.pbdesign"
            atomic_write_text(design_path, json.dumps(design, indent=2), "utf-8")
            atomic_write_text(main, generate_ddt(design), "gbk")
            self.open_file(str(main))
            win = DesignerWindow(self, design)
            win.filename = str(design_path)
            self._designer_windows.append(win)
        self.save_project()
        self.refresh_project_tree()

    def create_project_from_path(self, folder):
        files = [str(p) for ext in SOURCE_EXTENSIONS for p in Path(folder).rglob("*" + ext)]
        self.project = {"version": 1, "name": Path(folder).name, "files": sorted(set(files)),
                        "main": next((p for p in files if Path(p).stem.lower() in ("main", "pbmain")), files[0] if files else ""),
                        "target": "x64", "arguments": ""}
        self.project_path = str(Path(folder) / (Path(folder).name + ".pbproj"))
        self.save_project()
        self.refresh_project_tree()

    def project_from_folder(self):
        folder = filedialog.askdirectory(title="Create project from folder")
        if folder:
            self.create_project_from_path(folder)

    def import_project(self):
        path = filedialog.askopenfilename(title="Import project", filetypes=[("Projects", "*.pbp *.pbproj *.json"), ("All files", "*.*")])
        if not path:
            return
        if path.lower().endswith(".pbproj"):
            return self.load_project(path)
        text, _, _ = read_text(path)
        base = Path(path).parent
        found = re.findall(r'(?im)([A-Za-z]:\\[^"\r\n]+?\.(?:bas|inc|pb)|[^"\r\n=]+?\.(?:bas|inc|pb))', text)
        files = []
        for item in found:
            p = Path(item.strip()) if os.path.isabs(item.strip()) else base / item.strip()
            if p.is_file():
                files.append(str(p.resolve()))
        if not files:
            files = [str(p) for p in base.glob("*.bas")]
        self.project = {"version": 1, "name": base.name, "files": sorted(set(files)), "main": files[0] if files else "", "target": "x64", "arguments": ""}
        self.project_path = str(base / (base.name + ".pbproj"))
        self.save_project()

    def open_project(self, path=None):
        path = path or filedialog.askopenfilename(title="Open PB64Basic project", filetypes=[("PB64Basic project", "*.pbproj"), ("All files", "*.*")])
        if path:
            self.load_project(path)

    def load_project(self, path):
        data = load_json(Path(path), None)
        if not isinstance(data, dict) or not isinstance(data.get("files"), list):
            messagebox.showerror("Project", "Invalid project file: " + path, parent=self.root)
            return
        self.project = data
        self.project_path = str(Path(path).resolve())
        self.project.setdefault("name", Path(path).stem)
        self.project.setdefault("target", "x64")
        self.project.setdefault("arguments", "")
        self.project_modified = False
        self.recent_projects = [p for p in self.recent_projects if normalize_path(p) != normalize_path(path)]
        self.recent_projects.insert(0, self.project_path)
        self.recent_projects = self.recent_projects[:12]
        save_json(PROJECT_RECENT_PATH, self.recent_projects)
        self.rebuild_project_recent_menu()
        self.refresh_project_tree()
        if self.project.get("main"):
            self.open_file(self.project["main"])

    def save_project(self, save_as=False):
        if not self.project:
            return False
        if save_as or not self.project_path:
            path = filedialog.asksaveasfilename(defaultextension=".pbproj", filetypes=[("PB64Basic project", "*.pbproj")])
            if not path:
                return False
            self.project_path = path
        save_json(Path(self.project_path), self.project)
        self.project_modified = False
        self.refresh_project_tree()
        self.set_status("Project saved: " + self.project_path)
        return True

    def close_project(self):
        if self.project_modified:
            self.save_project()
        self.project = None
        self.project_path = None
        self.refresh_project_tree()

    def add_project_file(self, open_after=False):
        if not self.project:
            self.new_project()
        if not self.project:
            return
        paths = filedialog.askopenfilenames(title="Add source files", filetypes=FILE_TYPES)
        for path in paths:
            if normalize_path(path) not in [normalize_path(p) for p in self.project["files"]]:
                self.project["files"].append(path)
        self.project_modified = True
        self.refresh_project_tree()
        if open_after and paths:
            self.open_file(paths[0])

    def remove_all_project_files(self):
        if self.project:
            self.project["files"] = []
            self.project_modified = True
            self.refresh_project_tree()

    def remove_project_file(self):
        selected = self.project_tree.selection()
        if not selected or not self.project:
            return
        path = self.project_tree.item(selected[0], "text")
        if not Path(path).is_absolute():
            return
        self.project["files"] = [p for p in self.project["files"] if normalize_path(p) != normalize_path(path)]
        self.project_modified = True
        self.refresh_project_tree()

    def open_all_project(self):
        if self.project:
            for path in self.project["files"]:
                if Path(path).is_file():
                    self.open_file(path)

    def open_project_folder(self):
        if self.project_path:
            os.startfile(Path(self.project_path).parent)

    def refresh_project_tree(self):
        self.project_tree.delete(*self.project_tree.get_children())
        if not self.project:
            self.project_tree.insert("", tk.END, text="No project — open files or create a project")
            return
        root = self.project_tree.insert("", tk.END, text=self.project.get("name", "Project") + " — " + (self.project_path or ""), open=True)
        main = normalize_path(self.project.get("main", "")) if self.project.get("main") else ""
        for path in self.project.get("files", []):
            label = path + ("  [main]" if normalize_path(path) == main else "")
            self.project_tree.insert(root, tk.END, text=label)

    def project_open_selected(self, event=None):
        selected = self.project_tree.selection()
        if selected:
            path = self.project_tree.item(selected[0], "text").replace("  [main]", "")
            if Path(path).is_file():
                self.open_file(path)

    def project_context(self, event):
        item = self.project_tree.identify_row(event.y)
        if item:
            self.project_tree.selection_set(item)
        menu = tk.Menu(self.root, tearoff=0)
        menu.add_command(label="Open", command=self.project_open_selected)
        menu.add_command(label="Add File", command=self.add_project_file)
        menu.add_command(label="Remove from Project", command=self.remove_project_file)
        menu.add_command(label="Open Project Folder", command=self.open_project_folder)
        menu.tk_popup(event.x_root, event.y_root)

    def rebuild_project_recent_menu(self):
        self.project_recent_menu.delete(0, tk.END)
        for path in self.recent_projects:
            self.project_recent_menu.add_command(label=path, command=lambda p=path: self.open_project(p))
        self.project_recent_menu.add_separator()
        self.project_recent_menu.add_command(label="Clear Recent", command=self.clear_project_recent)

    def clear_project_recent(self):
        self.recent_projects = []
        save_json(PROJECT_RECENT_PATH, [])
        self.rebuild_project_recent_menu()

    # ----- editor operations ---------------------------------------------
    def editor_event(self, virtual):
        if self.current_editor():
            self.current_editor().event_generate(virtual)

    def editor_operation(self, method, *args):
        if self.current_editor():
            try:
                getattr(self.current_editor(), method)(*args)
            except tk.TclError:
                pass

    def tab_operation(self, method, *args):
        tab = self.current_tab()
        if tab:
            getattr(tab, method)(*args)
            self.refresh_tab(tab)

    def select_all(self):
        if self.current_editor():
            self.current_editor().tag_add(tk.SEL, "1.0", "end-1c")
            self.current_editor().mark_set(tk.INSERT, "1.0")
            self.current_editor().see(tk.INSERT)
        return "break"

    def delete_line(self):
        if self.current_editor():
            self.current_editor().delete("insert linestart", "insert lineend+1c")

    def insert_guid(self):
        if self.current_editor():
            self.current_editor().insert(tk.INSERT, str(uuid.uuid4()).upper())

    def tabulate_text(self):
        self.tab_operation("transform_lines", lambda s: s.replace("\t", " " * self._int_setting("IndentWidth", 4)))

    def format_code(self):
        self.tab_operation("format_code")

    def clear_jump_history(self):
        self.jump_history.clear()
        self.set_status("Jump history cleared")

    def goto_line(self):
        if not self.current_tab():
            return
        line = ask_string(self.root, "Go to Line", "Line number:", str(int(self.current_editor().index(tk.INSERT).split(".")[0])), 20)
        if line and line.isdigit():
            self.current_tab().goto_line(int(line))

    def zoom(self, delta):
        self.font_size = max(7, min(36, self.font_size + delta))
        for tab in self.tabs():
            tab.set_font(self.font_family, self.font_size)
        self.settings["FontSize"] = str(self.font_size)
        self.set_status(f"Font size: {self.font_size}")

    def zoom_in(self):
        self.zoom(1)

    def zoom_out(self):
        self.zoom(-1)

    def zoom_reset(self):
        self.zoom(12 - self.font_size)

    def toggle_view_option(self, key):
        self.settings[key] = "0" if self._bool(key) else "1"
        for tab in self.tabs():
            self.apply_tab_options(tab)
        save_settings(self.settings)

    def set_margin(self):
        value = ask_string(self.root, "Right Margin", "Column (0 = disabled):", str(self._int_setting("RightMargin", 0)), 12)
        if value is not None and value.isdigit():
            self.settings["RightMargin"] = value
            for tab in self.tabs():
                self.apply_tab_options(tab)

    # ----- search, symbols and bookmarks ---------------------------------
    def show_find(self):
        FindDialog(self, replace=False)

    def show_replace(self):
        FindDialog(self, replace=True)

    def find_in_editor(self, needle, backwards=False, case=False, whole=False, regex=False):
        tab = self.current_tab()
        if not tab:
            return None
        start = tab.editor.index(tk.INSERT)
        found = tab.find(needle, start=start, backwards=backwards, case=case, whole=whole, regex=regex)
        if not found:
            found = tab.find(needle, start="end-1c" if backwards else "1.0", backwards=backwards, case=case, whole=whole, regex=regex)
        return found

    def find_next(self):
        if self.last_search:
            self.find_in_editor(self.last_search)
        else:
            self.show_find()

    def find_previous(self):
        if self.last_search:
            self.find_in_editor(self.last_search, backwards=True)
        else:
            self.show_find()

    def show_codefinder(self):
        tab = self.current_tab()
        if not tab:
            return
        symbols = source_symbols(tab.get_text())
        win = ResultsWindow(self, "Codefinder — " + tab.title, ("line", "signature"))
        for symbol in symbols:
            item = win.tree.insert("", tk.END, text=symbol.kind + " " + symbol.name, values=(symbol.line, symbol.signature))
        def open_item(item, values):
            selected = win.tree.item(item)
            win.app.current_tab().goto_line(int(selected["values"][0]))
        win.on_open = open_item
        win.tree.bind("<Double-Button-1>", win.open_selected)

    def show_todos(self):
        tab = self.current_tab()
        if not tab:
            return
        win = ResultsWindow(self, "ToDo / Test List", ("line", "text"))
        for line, kind, text in todos(tab.get_text()):
            win.tree.insert("", tk.END, text=kind, values=(line, text))
        def open_item(item, values):
            tab.goto_line(int(win.tree.item(item)["values"][0]))
        win.on_open = open_item

    def toggle_bookmark(self):
        self.tab_operation("toggle_bookmark")

    def bookmark_next(self, backwards):
        self.tab_operation("next_bookmark", backwards)

    def show_bookmarks(self):
        tab = self.current_tab()
        if not tab:
            return
        win = ResultsWindow(self, "Bookmarks", ("line", "text"))
        for line in sorted(tab.bookmarks):
            text = tab.editor.get(f"{line}.0", f"{line}.end")
            win.tree.insert("", tk.END, text=tab.title, values=(line, text))
        win.on_open = lambda item, values: tab.goto_line(int(win.tree.item(item)["values"][0]))

    def delete_bookmarks(self):
        tab = self.current_tab()
        if tab:
            tab.bookmarks.clear()
            tab.gutter.redraw()

    def find_in_files(self):
        FindInFilesWindow(self)

    # ----- build and run --------------------------------------------------
    def update_version_and_compile(self):
        tab = self.current_tab()
        if not tab:
            return
        updated, count = increment_version_text(tab.get_text())
        if not count:
            messagebox.showinfo("Update Version", "No four-part FILEVERSION, PRODUCTVERSION, FileVersion or ProductVersion value was found in this file.", parent=self.root)
            return
        tab.set_text(updated, mark_modified=True)
        if not self.save_tab(tab):
            return
        self.log(f"VERSIONINFO updated ({count} values)")
        self.compile_selected()

    def compile_selected(self, run_after=False, extra=False):
        target = self.target_map.get(self._target_var.get(), "x64")
        self.compile_target(target, run_after, extra=extra)

    def compile_target(self, target, run_after=False, extra=False):
        tab = self.current_tab()
        if not tab:
            messagebox.showinfo("Compile", "Open a .bas file first", parent=self.root)
            return
        if not tab.filepath and not self.save_tab(tab):
            return
        if tab.modified and self._bool("AutoSaveBeforeBuild") and not self.save_tab(tab):
            return
        self.last_target = target
        self._build_error = None
        self.build_manager.update_settings(self.settings)
        option_key = {"x64": "Pb64Options", "x86": "Pb64Options", "pbwin": "PbwinOptions", "pbx": "PbxOptions"}.get(target, "")
        extra_args = split_arguments(self.settings.get(option_key, "")) if extra and option_key else []
        if self.build_manager.start(tab.filepath, target, run_after, extra_args):
            self.set_status("Building " + target + (" with extra options" if extra_args else "") + "...")

    def compile_all_windows(self):
        # Queue explicitly; never run old outputs after a failed build.
        tab = self.current_tab()
        if not tab or not tab.filepath:
            return
        self._all_windows_queue = ["x64", "x86", "pbwin"]
        self._all_windows_results = []
        self.compile_target(self._all_windows_queue.pop(0))

    def compile_project_all(self):
        if not self.project:
            messagebox.showinfo("Build Project", "Open or create a project first.", parent=self.root)
            return
        if not self.save_all():
            return
        extensions = {".bas", ".pb", ".pba", ".jkb"}
        sources = [str(Path(p).resolve()) for p in self.project.get("files", [])
                   if Path(p).suffix.lower() in extensions and Path(p).is_file()]
        if not sources:
            messagebox.showinfo("Build Project", "The project has no buildable source files.", parent=self.root)
            return
        self._project_build_queue = [(source, target) for source in sources
                                     for target in ("x64", "x86", "pbwin")]
        self._project_build_results = []
        self.log(f"PROJECT BUILD: {len(sources)} source file(s), {len(self._project_build_queue)} target builds")
        self._compile_next_project_source()

    def _compile_next_project_source(self):
        if not self._project_build_queue:
            return
        source, target = self._project_build_queue.pop(0)
        self.open_file(source)
        self.compile_target(target)

    def build_line(self, line):
        self.root.after(0, self.log, line)

    def build_done_dispatch(self, result):
        self.root.after(0, self.build_done, result)

    def build_done(self, result):
        self.log(f"Finished {result.target}: {'OK' if result.success else 'FAILED'}", "ok" if result.success else "error")
        if result.success:
            self.last_output = result.output
            self.last_target = result.target
            self.set_status("Build OK: " + result.output)
            if result.run_after:
                if result.target.startswith("android"):
                    self.log("Android package built; use Build + Install + Run for a configured emulator.", "info")
                elif Path(result.output).suffix.lower() == ".exe":
                    args = split_arguments(self.project.get("arguments", "")) if self.project else []
                    self.build_manager.run_file(result.output, args)
                else:
                    self.log("Library built successfully; there is no standalone program to run.", "info")
        else:
            self._build_error = result.error or first_compile_error(result.lines)
            self.set_status("Build failed; see Output")
            if self._build_error and self._build_error.line:
                self.open_file(result.source)
                if self.current_tab():
                    self.current_tab().mark_error(self._build_error.line)
                    if self._build_error.token:
                        self.current_tab().goto_line(self._build_error.line, self._build_error.column or 1, self._build_error.token)
        if hasattr(self, "_project_build_queue"):
            self._project_build_results.append((result.source, result.target, result.success, result.output))
            if self._project_build_queue:
                self.root.after(100, self._compile_next_project_source)
            else:
                passed = sum(1 for item in self._project_build_results if item[2])
                total = len(self._project_build_results)
                self.log(f"PROJECT BUILD FINISHED: {passed}/{total} succeeded",
                         "ok" if passed == total else "error")
                for source, target, success, output in self._project_build_results:
                    self.log(f"  {'OK' if success else 'FAILED'} {target}: {source} -> {output or '(no output)'}",
                             "ok" if success else "error")
                del self._project_build_queue
        if hasattr(self, "_all_windows_queue"):
            self._all_windows_results.append(result.success)
            if self._all_windows_queue:
                next_target = self._all_windows_queue.pop(0)
                self.root.after(100, lambda: self.compile_target(next_target))
            else:
                self.log("All Windows targets finished: " + str(self._all_windows_results), "info")
                del self._all_windows_queue

    def execute_last(self):
        if not self.last_output and self.current_tab() and self.current_file():
            text, _, _ = read_text(self.current_file())
            from .core import output_path_for
            self.last_output = output_path_for(self.current_file(), self.last_target, text)
        self.build_manager.run_file(self.last_output, split_arguments(self.project.get("arguments", "")) if self.project else [])

    def send_program_input(self, event=None):
        text = self.program_input.get()
        if self.build_manager.send_input(text):
            self.program_input.delete(0, tk.END)
        return "break"

    def stop_build(self):
        if hasattr(self, "_project_build_queue"):
            self._project_build_queue = []
        if hasattr(self, "_all_windows_queue"):
            self._all_windows_queue = []
        self.build_manager.stop()
        self.set_status("Stop requested")

    def set_run_arguments(self):
        if not self.project:
            self.new_project()
        if self.project:
            value = ask_string(self.root, "Command Line", "Arguments for Run:", self.project.get("arguments", ""))
            if value is not None:
                self.project["arguments"] = value
                self.project_modified = True

    def run_file_dialog(self):
        path = filedialog.askopenfilename(title="Run program", filetypes=[("Programs", "*.exe *.bat *.cmd *.com"), ("All files", "*.*")])
        if path:
            self.launch(path, cwd=str(Path(path).parent))

    def output_jump(self, event=None):
        if self._build_error and self._build_error.line and self.current_tab():
            self.current_tab().goto_line(self._build_error.line, self._build_error.column or 1, self._build_error.token)

    # ----- debug ----------------------------------------------------------
    def open_pbwin_debugger(self):
        exe = self.settings.get("PbwinExe", "")
        if not exe or not Path(exe).is_file():
            self.set_status("Original PBWin IDE is not installed/configured")
            return
        if self.current_file():
            if self.current_tab().modified:
                self.save_file()
            self.launch(exe, [self.current_file()])

    def toggle_breakpoint(self):
        self.tab_operation("toggle_breakpoint")

    def toggle_breakpoint_status(self):
        tab = self.current_tab()
        if not tab:
            return
        line = int(tab.editor.index(tk.INSERT).split(".")[0])
        if line in tab.disabled_breakpoints:
            tab.disabled_breakpoints.remove(line)
        else:
            tab.disabled_breakpoints.add(line)
        tab.gutter.redraw()

    def clear_breakpoints(self):
        tab = self.current_tab()
        if tab:
            tab.breakpoints.clear()
            tab.disabled_breakpoints.clear()
            tab.gutter.redraw()

    def show_breakpoints(self):
        tab = self.current_tab()
        if not tab:
            return
        win = ResultsWindow(self, "Breakpoints", ("line", "text"))
        for line in sorted(tab.breakpoints):
            status = "disabled" if line in tab.disabled_breakpoints else "enabled"
            win.tree.insert("", tk.END, text=status, values=(line, tab.editor.get(f"{line}.0", f"{line}.end")))
        win.on_open = lambda item, values: tab.goto_line(int(win.tree.item(item)["values"][0]))

    def open_designer(self):
        win = DesignerWindow(self)
        self._designer_windows = [w for w in self._designer_windows if w.winfo_exists()]
        self._designer_windows.append(win)
        return win

    def debug_string_viewer(self):
        if self._debug_window and self._debug_window.winfo_exists():
            self._debug_window.lift()
            return
        win = tk.Toplevel(self.root)
        self._debug_window = win
        win.title("Debug String / OutputDebugString Viewer")
        win.geometry("900x470")
        text = scrolledtext.ScrolledText(win, font=(self.font_family, 10), wrap=tk.NONE)
        text.pack(fill=tk.BOTH, expand=True)
        text.configure(state=tk.DISABLED)
        status = tk.StringVar(value="Starting system-wide DBWIN listener…")
        paused = tk.BooleanVar(value=False)

        def append(message):
            text.configure(state=tk.NORMAL)
            text.insert(tk.END, message + "\n")
            text.see(tk.END)
            text.configure(state=tk.DISABLED)

        def clear():
            text.configure(state=tk.NORMAL)
            text.delete("1.0", tk.END)
            text.configure(state=tk.DISABLED)

        def save():
            path = filedialog.asksaveasfilename(parent=win, title="Save debug output", defaultextension=".log",
                                                filetypes=[("Debug log", "*.log *.txt"), ("All files", "*.*")])
            if path:
                Path(path).write_text(text.get("1.0", "end-1c"), encoding="utf-8-sig", newline="\r\n")

        def send_test():
            try:
                import ctypes
                ctypes.windll.kernel32.OutputDebugStringW("PB64Basic IDE OutputDebugString test")
                status.set("Test message sent; it should appear above.")
            except (OSError, AttributeError) as exc:
                status.set("Cannot send test message: " + str(exc))

        row = ttk.Frame(win, padding=4)
        row.pack(fill=tk.X)
        ttk.Checkbutton(row, text="Pause", variable=paused).pack(side=tk.LEFT, padx=4)
        ttk.Button(row, text="Clear", command=clear).pack(side=tk.LEFT, padx=4)
        ttk.Button(row, text="Save…", command=save).pack(side=tk.LEFT, padx=4)
        ttk.Button(row, text="Send Test Message", command=send_test).pack(side=tk.LEFT, padx=4)
        ttk.Label(row, textvariable=status).pack(side=tk.LEFT, padx=10)
        listener = DebugStringListener()
        self._debug_listener = listener
        if listener.start():
            status.set("Listening for OutputDebugString from local processes")
        else:
            append("DBWIN listener failed: " + listener.error)
            status.set("Listener unavailable")

        def poll():
            if not win.winfo_exists():
                return
            if not paused.get():
                while True:
                    try:
                        pid, message = listener.get_nowait()
                    except queue.Empty:
                        break
                    append(f"[{time.strftime('%H:%M:%S')}] [PID {pid}] {message}")
            self._debug_poll = win.after(100, poll)

        def close():
            if hasattr(self, "_debug_poll"):
                try:
                    win.after_cancel(self._debug_poll)
                except tk.TclError:
                    pass
            listener.close()
            self._debug_listener = None
            self._debug_window = None
            win.destroy()

        win.protocol("WM_DELETE_WINDOW", close)
        self._debug_poll = win.after(100, poll)
        center(win, self.root)

    # ----- view/window/options -------------------------------------------
    def toggle_output(self):
        panes = [str(x) for x in self.right_paned.panes()]
        if str(self.output_frame) in panes:
            self.right_paned.forget(self.output_frame)
        else:
            self.right_paned.add(self.output_frame, weight=1)

    def toggle_navigation(self):
        panes = [str(x) for x in self.main_paned.panes()]
        if str(self.nav_frame) in panes:
            self.main_paned.forget(self.nav_frame)
        else:
            self.main_paned.insert(0, self.nav_frame, weight=1)

    def toggle_split(self, orient=None):
        if self.split_widget:
            if orient is None or orient == self._split_orient:
                self.close_split()
                return
            self.close_split()
        tab = self.current_tab()
        if not tab:
            return
        orient = orient or tk.VERTICAL
        self._split_orient = orient
        container = ttk.Frame(self.editor_frame)
        # A Text peer shares the same underlying buffer, edits and syntax tags.
        peer = tk.Text(container, name="pb64peer", wrap=tk.NONE, undo=True,
                       font=(self.font_family, self.font_size),
                       bg=THEMES[self.theme]["bg"], fg=THEMES[self.theme]["fg"])
        peer_path = str(peer)
        # Tk's peer command requires a new pathname; the Python wrapper can
        # continue to address that pathname after the temporary widget is replaced.
        peer.destroy()
        tab.editor.peer_create(peer_path)
        yscroll = ttk.Scrollbar(container, orient=tk.VERTICAL, command=peer.yview)
        xscroll = ttk.Scrollbar(container, orient=tk.HORIZONTAL, command=peer.xview)
        peer.configure(yscrollcommand=yscroll.set, xscrollcommand=xscroll.set)
        peer.grid(row=0, column=0, sticky=tk.NSEW)
        yscroll.grid(row=0, column=1, sticky=tk.NS)
        xscroll.grid(row=1, column=0, sticky=tk.EW)
        container.rowconfigure(0, weight=1)
        container.columnconfigure(0, weight=1)
        self.notebook.pack_forget()
        self.split_container = container
        self.split_widget = peer
        paned = ttk.Panedwindow(self.editor_frame, orient=orient)
        paned.pack(fill=tk.BOTH, expand=True)
        paned.add(self.notebook, weight=1)
        paned.add(container, weight=1)
        self.split_paned = paned
        peer.focus_set()

    def close_split(self):
        if self.split_widget:
            self.split_paned.destroy()
            self.split_container.destroy()
            self.split_widget = None
            self.split_container = None
            self.notebook.pack(fill=tk.BOTH, expand=True)

    def new_ide_window(self):
        exe = sys.executable if getattr(sys, "frozen", False) else str(PACKAGE_ROOT / "pb64basic_ide" / "PB64BasicIDE.py")
        args = [self.current_file()] if self.current_file() else []
        if getattr(sys, "frozen", False):
            self.launch(exe, args)
        else:
            self.launch(sys.executable, [exe] + args)

    def test_window(self):
        win = tk.Toplevel(self.root)
        win.title("PB64Basic IDE Test Window")
        win.geometry("650x400")
        text = scrolledtext.ScrolledText(win, font=(self.font_family, 11))
        text.pack(fill=tk.BOTH, expand=True)
        text.insert(tk.END, "PB64Basic IDE test window\n\nCurrent file: " + str(self.current_file()) + "\nProject: " + str(self.project_path) + "\nCompiler: " + self.settings.get("Pb64Exe", "") + "\n")
        center(win, self.root)

    def show_options(self):
        SettingsDialog(self)

    def apply_settings(self, settings):
        self.settings.update(settings)
        save_settings(self.settings)
        self.font_family = self.settings.get("FontFamily", self.font_family)
        self.font_size = self._int_setting("FontSize", self.font_size)
        self.theme = self.settings.get("Theme", self.theme)
        for tab in self.tabs():
            tab.set_font(self.font_family, self.font_size)
            tab.set_theme(self.theme)
            self.apply_tab_options(tab)
        if self.split_widget:
            self.split_widget.configure(font=(self.font_family, self.font_size),
                                        bg=THEMES[self.theme]["bg"], fg=THEMES[self.theme]["fg"])
        self.build_manager.update_settings(self.settings)
        self.set_status("Options saved")

    def choose_font(self):
        families = sorted(tkfont.families(self.root))
        family = ask_string(self.root, "Font", "Font family (for example Consolas):", self.font_family)
        if family:
            self.font_family = family
        size = ask_string(self.root, "Font Size", "Font size:", str(self.font_size), 10)
        if size and size.isdigit():
            self.font_size = int(size)
        theme = ask_string(self.root, "Theme", "Light, Dark, or High Contrast:", self.theme)
        if theme in THEMES:
            self.theme = theme
        self.apply_settings({**self.settings, "FontFamily": self.font_family, "FontSize": str(self.font_size), "Theme": self.theme})

    def folding_options(self):
        messagebox.showinfo("Folding", "Procedures, classes, interfaces, types, unions and macros can be folded.\nUse View > Fold All or Shift+F10 at a declaration.", parent=self.root)

    def register_extensions(self):
        from .system_integration import (SUPPORTED_EXTENSIONS, association_status,
                                         register_file_associations, unregister_file_associations)
        win = tk.Toplevel(self.root)
        win.title("Register File Extensions (current user)")
        win.resizable(False, False)
        frame = ttk.Frame(win, padding=14)
        frame.pack(fill=tk.BOTH, expand=True)
        ttk.Label(frame, text="Open selected PowerBASIC file types with PB64Basic IDE.\n"
                              "Only the current user's associations are changed; no administrator rights are needed.",
                  justify=tk.LEFT).grid(row=0, column=0, columnspan=2, sticky=tk.W, pady=(0, 10))
        status = association_status()
        variables = {}
        for row, ext in enumerate(SUPPORTED_EXTENSIONS, 1):
            var = tk.BooleanVar(value=status.get(ext, False) or ext in (".bas", ".inc", ".pbproj"))
            variables[ext] = var
            suffix = " (currently PB64Basic IDE)" if status.get(ext) else ""
            ttk.Checkbutton(frame, text=ext + suffix, variable=var).grid(row=row, column=0, columnspan=2, sticky=tk.W)
        result = tk.StringVar(value="")
        ttk.Label(frame, textvariable=result, wraplength=520).grid(row=len(SUPPORTED_EXTENSIONS) + 1,
                                                                   column=0, columnspan=2, sticky=tk.W, pady=8)

        def exe_and_args():
            if getattr(sys, "frozen", False):
                return sys.executable, []
            return sys.executable, [str(PACKAGE_ROOT / "pb64basic_ide" / "PB64BasicIDE.py")]

        def apply():
            selected = [ext for ext, var in variables.items() if var.get()]
            if not selected:
                result.set("Select at least one extension.")
                return
            try:
                exe, args = exe_and_args()
                written = register_file_associations(exe, selected, args)
                result.set("Registered for this user: " + ", ".join(written))
            except OSError as exc:
                result.set("Registration failed: " + str(exc))

        def remove():
            try:
                restored = unregister_file_associations(list(variables))
                result.set("Restored previous associations: " + (", ".join(restored) if restored else "none owned by PB64Basic IDE"))
                for var in variables.values():
                    var.set(False)
            except OSError as exc:
                result.set("Restore failed: " + str(exc))

        buttons = ttk.Frame(frame)
        buttons.grid(row=len(SUPPORTED_EXTENSIONS) + 2, column=0, columnspan=2, pady=(8, 0))
        ttk.Button(buttons, text="Apply", command=apply).pack(side=tk.LEFT, padx=4)
        ttk.Button(buttons, text="Restore Previous", command=remove).pack(side=tk.LEFT, padx=4)
        ttk.Button(buttons, text="Close", command=win.destroy).pack(side=tk.LEFT, padx=4)
        center(win, self.root)

    def digital_signing(self):
        tool = self.settings.get("SignTool", "")
        if not tool or not Path(tool).is_file():
            tool = filedialog.askopenfilename(title="Locate signtool.exe", filetypes=[("signtool", "signtool.exe"), ("Programs", "*.exe")])
            if not tool:
                return
            self.settings["SignTool"] = tool
            save_settings(self.settings)
        path = filedialog.askopenfilename(title="File to sign", filetypes=[("Programs", "*.exe *.dll"), ("All files", "*.*")])
        if path:
            args = self.settings.get("SignArguments", "sign /fd SHA256 {file}").replace("{file}", quote_argument(path))
            self.launch(tool, split_arguments(args), cwd=str(Path(path).parent))

    # ----- tools ----------------------------------------------------------
    def rebuild_tools_menu(self):
        self.custom_tools_menu.delete(0, tk.END)
        if not self.tools:
            self.custom_tools_menu.add_command(label="(No configured tools)", state=tk.DISABLED)
            return
        for index, tool in enumerate(self.tools):
            self.custom_tools_menu.add_command(label=tool.get("name") or tool.get("command", "Tool"),
                                               command=lambda i=index: self.run_custom_tool(self.tools[i]))

    def tools_manager(self):
        win = tk.Toplevel(self.root)
        win.title("External Tools Manager")
        win.geometry("900x500")
        tree = ttk.Treeview(win, columns=("command", "arguments"), show="tree headings")
        tree.heading("#0", text="Name")
        tree.heading("command", text="Command")
        tree.heading("arguments", text="Arguments")
        tree.column("#0", width=160)
        tree.column("command", width=350)
        tree.pack(fill=tk.BOTH, expand=True, padx=6, pady=6)
        form = ttk.Frame(win, padding=6)
        form.pack(fill=tk.X)
        entries = {}
        for row, (key, label) in enumerate((("name", "Name"), ("command", "Executable"),
                                            ("arguments", "Arguments"), ("working_dir", "Working directory"))):
            ttk.Label(form, text=label).grid(row=row, column=0, sticky=tk.W, padx=4, pady=2)
            var = tk.StringVar()
            entries[key] = var
            ttk.Entry(form, textvariable=var).grid(row=row, column=1, sticky=tk.EW, padx=4, pady=2)
        form.columnconfigure(1, weight=1)
        capture = tk.BooleanVar(value=True)
        ttk.Checkbutton(form, text="Capture output in IDE", variable=capture).grid(row=4, column=1, sticky=tk.W)
        ttk.Label(form, text="Macros: {file} {dir} {line} {word} {args}").grid(row=5, column=1, sticky=tk.W)

        def reload(select=None):
            tree.delete(*tree.get_children())
            for tool in self.tools:
                tree.insert("", tk.END, text=tool.get("name", ""), values=(tool.get("command", ""), tool.get("arguments", "")))
            self.rebuild_tools_menu()
            if select is not None and tree.get_children():
                item = tree.get_children()[max(0, min(select, len(tree.get_children()) - 1))]
                tree.selection_set(item)

        def persist():
            save_json(TOOLS_PATH, self.tools)
            reload()

        def selected_index():
            selection = tree.selection()
            return tree.index(selection[0]) if selection else None

        def choose(_event=None):
            index = selected_index()
            if index is None:
                return
            tool = self.tools[index]
            for key, var in entries.items():
                var.set(tool.get(key, ""))
            capture.set(bool(tool.get("capture", True)))

        def browse():
            path = filedialog.askopenfilename(parent=win, title="Tool executable")
            if path:
                entries["command"].set(path)

        def save_tool():
            index = selected_index()
            data = {key: var.get().strip() for key, var in entries.items()}
            data["capture"] = capture.get()
            if not data["name"] or not data["command"]:
                messagebox.showwarning("Tool", "Name and executable are required.", parent=win)
                return
            if index is None:
                self.tools.append(data)
                index = len(self.tools) - 1
            else:
                self.tools[index] = data
            save_json(TOOLS_PATH, self.tools)
            reload(index)

        def new_tool():
            tree.selection_remove(tree.selection())
            for var in entries.values():
                var.set("")
            entries["name"].set("New Tool")
            entries["arguments"].set("{file}")
            capture.set(True)

        def remove():
            for item in reversed(tree.selection()):
                del self.tools[tree.index(item)]
            persist()

        def move(delta):
            index = selected_index()
            target = index + delta if index is not None else -1
            if index is None or not 0 <= target < len(self.tools):
                return
            self.tools[index], self.tools[target] = self.tools[target], self.tools[index]
            save_json(TOOLS_PATH, self.tools)
            reload(target)

        def run():
            index = selected_index()
            if index is not None:
                self.run_custom_tool(self.tools[index])

        tree.bind("<<TreeviewSelect>>", choose)
        row = ttk.Frame(win)
        row.pack(fill=tk.X)
        for text, command in (("New", new_tool), ("Save Tool", save_tool), ("Browse…", browse),
                              ("Remove", remove), ("Move Up", lambda: move(-1)), ("Move Down", lambda: move(1)),
                              ("Run", run), ("Close", win.destroy)):
            ttk.Button(row, text=text, command=command).pack(side=tk.LEFT, padx=4, pady=5)
        reload(0 if self.tools else None)
        choose()
        center(win, self.root)

    def run_custom_tool(self, tool):
        file = self.current_file() or ""
        editor = self.current_editor()
        values = {"{file}": file, "{dir}": str(Path(file).parent) if file else "",
                  "{line}": editor.index(tk.INSERT).split(".")[0] if editor else "1",
                  "{word}": self.current_word(), "{args}": self.settings.get("RunArguments", "")}
        try:
            raw_args = split_arguments(tool.get("arguments", ""))
        except ValueError as exc:
            self.log("TOOL ARGUMENTS: " + str(exc))
            return
        args = []
        for token in raw_args:
            if token == "{args}":
                args.extend(split_arguments(values[token]))
                continue
            for key, value in values.items():
                token = token.replace(key, value)
            args.append(token)
        command = tool.get("command", "")
        for key, value in values.items():
            command = command.replace(key, value)
        cwd = tool.get("working_dir", "")
        for key, value in values.items():
            cwd = cwd.replace(key, value)
        cwd = cwd or values["{dir}"] or None
        if tool.get("capture", True):
            self.build_manager.run_file(command, args, cwd=cwd)
        else:
            self.launch(command, args, cwd=cwd)

    def rebuild_guides_menu(self):
        self.guide_links_menu.delete(0, tk.END)
        if not self.guides:
            self.guide_links_menu.add_command(label="(No configured guides)", state=tk.DISABLED)
            return
        for index, guide in enumerate(self.guides):
            self.guide_links_menu.add_command(label=guide.get("name", "Guide"),
                                              command=lambda i=index: self.open_guide(self.guides[i]))

    def open_guide(self, guide):
        url = guide.get("url", "")
        if url:
            webbrowser.open(url)
        elif guide.get("path"):
            path = guide["path"]
            if Path(path).suffix.lower() == ".chm":
                self.open_chm(path)
            else:
                self.launch(path)

    def guides_manager(self):
        win = tk.Toplevel(self.root)
        win.title("Guides Manager")
        win.geometry("760x420")
        tree = ttk.Treeview(win, columns=("url",), show="tree headings")
        tree.heading("#0", text="Name")
        tree.heading("url", text="URL or executable")
        tree.column("#0", width=220)
        tree.pack(fill=tk.BOTH, expand=True, padx=6, pady=6)
        form = ttk.Frame(win, padding=6)
        form.pack(fill=tk.X)
        name, target = tk.StringVar(), tk.StringVar()
        ttk.Label(form, text="Name").grid(row=0, column=0, sticky=tk.W)
        ttk.Entry(form, textvariable=name).grid(row=0, column=1, sticky=tk.EW)
        ttk.Label(form, text="URL or executable").grid(row=1, column=0, sticky=tk.W)
        ttk.Entry(form, textvariable=target).grid(row=1, column=1, sticky=tk.EW)
        form.columnconfigure(1, weight=1)

        def reload():
            tree.delete(*tree.get_children())
            for guide in self.guides:
                tree.insert("", tk.END, text=guide.get("name", ""), values=(guide.get("url") or guide.get("path", ""),))
            self.rebuild_guides_menu()

        def choose(_event=None):
            if not tree.selection():
                return
            guide = self.guides[tree.index(tree.selection()[0])]
            name.set(guide.get("name", ""))
            target.set(guide.get("url") or guide.get("path", ""))

        def save_guide():
            if not name.get().strip() or not target.get().strip():
                return
            value = target.get().strip()
            data = {"name": name.get().strip()}
            data["url" if re.match(r"^https?://", value, re.I) else "path"] = value
            index = tree.index(tree.selection()[0]) if tree.selection() else None
            if index is None:
                self.guides.append(data)
            else:
                self.guides[index] = data
            save_json(GUIDES_PATH, self.guides)
            reload()

        def remove():
            for item in reversed(tree.selection()):
                del self.guides[tree.index(item)]
            save_json(GUIDES_PATH, self.guides)
            reload()

        def open_selected():
            if tree.selection():
                self.open_guide(self.guides[tree.index(tree.selection()[0])])

        tree.bind("<<TreeviewSelect>>", choose)
        row = ttk.Frame(win)
        row.pack(fill=tk.X)
        for text, command in (("Save Guide", save_guide), ("Remove", remove), ("Open", open_selected), ("Close", win.destroy)):
            ttk.Button(row, text=text, command=command).pack(side=tk.LEFT, padx=5, pady=5)
        reload()
        center(win, self.root)

    def code_library(self, insert=False):
        win = ResultsWindow(self, "External Code Library", ("text",))

        def reload():
            win.tree.delete(*win.tree.get_children())
            for name, text in self.snippets.items():
                win.tree.insert("", tk.END, text=name, values=(text[:200],))

        def choose(item, values):
            name = win.tree.item(item, "text")
            if insert and self.current_editor():
                self.current_editor().insert(tk.INSERT, self.snippets[name])
                win.destroy()
            else:
                messagebox.showinfo(name, self.snippets[name], parent=win)

        def add():
            dialog = SnippetDialog(self)
            if dialog.result:
                name, text = dialog.result
                self.snippets[name] = text
                save_json(SNIPPETS_PATH, self.snippets)
                reload()

        def edit():
            if not win.tree.selection():
                return
            old_name = win.tree.item(win.tree.selection()[0], "text")
            dialog = SnippetDialog(self, old_name, self.snippets[old_name])
            if dialog.result:
                name, text = dialog.result
                if name != old_name:
                    del self.snippets[old_name]
                self.snippets[name] = text
                save_json(SNIPPETS_PATH, self.snippets)
                reload()

        def remove():
            for item in win.tree.selection():
                del self.snippets[win.tree.item(item, "text")]
            save_json(SNIPPETS_PATH, self.snippets)
            reload()

        ttk.Button(win.buttons, text="New", command=add).pack(side=tk.LEFT, padx=4)
        ttk.Button(win.buttons, text="Edit", command=edit).pack(side=tk.LEFT, padx=4)
        ttk.Button(win.buttons, text="Delete", command=remove).pack(side=tk.LEFT, padx=4)
        win.on_open = choose
        reload()

    def show_key(self):
        win = tk.Toplevel(self.root)
        win.title("ShowKey — press a key")
        label = ttk.Label(win, text="Click here, then press a key", font=("Segoe UI", 14), padding=20)
        label.pack(fill=tk.BOTH, expand=True)
        def key(event):
            label.configure(text=f"keysym={event.keysym}\nkeycode={event.keycode}\nchar={event.char!r}\nstate={event.state}")
        win.bind("<Key>", key)
        center(win, self.root)

    def bitmask_viewer(self):
        value = ask_string(self.root, "Bitmask Viewer", "Decimal or &H hexadecimal value:", "0")
        if not value:
            return
        try:
            number = int(value.replace("&H", "0x").replace("&h", "0x"), 0)
        except ValueError:
            return
        bits = "\n".join(f"Bit {i:2d}: {(number >> i) & 1}  value={1 << i}" for i in range(63, -1, -1) if (number >> i) & 1)
        messagebox.showinfo("Bitmask Viewer", f"Decimal: {number}\nHex: 0x{number:X}\nBinary: {number:b}\n\n{bits or 'No bits set'}", parent=self.root)

    # ----- help -----------------------------------------------------------
    def current_word(self):
        ed = self.current_editor()
        if not ed:
            return ""
        line = ed.get("insert linestart", "insert lineend")
        col = int(ed.index(tk.INSERT).split(".")[1])
        for match in re.finditer(r"[A-Za-z_#$%&!@][A-Za-z0-9_#$%&!@]*", line):
            if match.start() <= col <= match.end():
                return match.group(0)
        return ""

    def context_help(self):
        chm = self.settings.get("Pb64Help", "")
        word = self.current_word()
        map_path = Path(chm).with_suffix(".map") if chm else None
        if chm and map_path and map_path.is_file():
            try:
                for line in map_path.read_text(encoding="utf-8", errors="replace").splitlines():
                    if "=" in line:
                        key, topic = line.split("=", 1)
                        if key.strip().lower() == word.lower():
                            return self.launch("hh.exe", [f"{chm}::/{topic.strip()}"])
            except OSError:
                pass
        self.open_chm(chm)

    def open_chm(self, path):
        if path and Path(path).is_file():
            # Use the native 64-bit viewer; the old WOW64 route could hang
            # this CHM when its index filter was edited.
            hh = Path(os.environ.get("SystemRoot", r"C:\Windows")) / "System32" / "hh.exe"
            if not hh.is_file():
                hh = Path(os.environ.get("SystemRoot", r"C:\Windows")) / "hh.exe"
            self.launch(str(hh), [path])
        else:
            webbrowser.open(URLS["PB64Basic project"])

    def search_mslearn(self):
        word = self.current_word() or "PowerBASIC"
        webbrowser.open("https://learn.microsoft.com/search/?terms=" + __import__("urllib.parse", fromlist=["quote"]).quote(word))

    def show_ide_help(self):
        readme = PACKAGE_ROOT / "pb64basic_ide" / "README.md"
        if readme.is_file():
            webbrowser.open(readme.as_uri())
        else:
            self.about()

    def show_whats_new(self):
        changelog = PACKAGE_ROOT / "CHANGELOG.md"
        if changelog.is_file():
            self.open_file(str(changelog))
        else:
            webbrowser.open(URLS["Releases"])

    def about(self):
        messagebox.showinfo("About PB64Basic IDE",
                            "PB64Basic IDE\nIndependent open-source IDE for PB64Basic and PowerBASIC.\n\n"
                            "Builds: PB64Basic x64 / i686, original PBWin, optional PBXB64, Android APK.\n"
                            "No Python installation is required by the packaged EXE.\n\n"
                            "JK-IDE is a separate closed-source product by Juergen Kuehlwein.\n"
                            "PB64Basic IDE does not contain or rename JK-IDE.\n\n"
                            + URLS["PB64Basic project"], parent=self.root)

    # ----- output, session and shutdown ----------------------------------
    def log(self, message, tag=None):
        self.output.configure(state=tk.NORMAL)
        start = self.output.index("end-1c")
        self.output.insert(tk.END, str(message) + "\n")
        end = self.output.index("end-1c")
        low = str(message).lower()
        actual = tag or ("error" if any(k in low for k in ("error", "failed", "cannot")) else "ok" if "build ok" in low else None)
        if actual:
            self.output.tag_add(actual, start, end)
        self.output.see(tk.END)
        self.output.configure(state=tk.DISABLED)

    def set_status(self, text):
        self._status_var.set(str(text))

    def restore_session(self):
        if not self._bool("RestoreSession"):
            return
        data = load_json(SESSION_PATH, {})
        if isinstance(data, dict):
            geometry = data.get("geometry")
            if geometry:
                try:
                    self.root.geometry(geometry)
                except tk.TclError:
                    pass
            for path in data.get("files", []):
                if Path(path).is_file():
                    self.open_file(path)
            active = data.get("active")
            if active:
                for tab in self.tabs():
                    if tab.filepath and normalize_path(tab.filepath) == normalize_path(active):
                        self.notebook.select(tab)
                        break
            project = data.get("project")
            if project and Path(project).is_file() and not self.project:
                self.load_project(project)
            for path, marks in data.get("bookmarks", {}).items():
                for tab in self.tabs():
                    if tab.filepath and normalize_path(tab.filepath) == normalize_path(path):
                        tab.bookmarks = set(marks)
                        tab.gutter.redraw()
        if not self.tabs() and not sys.argv[1:]:
            self.new_from_template("PBMAIN")

    def save_session(self):
        data = {"geometry": self.root.geometry(), "files": [t.filepath for t in self.tabs() if t.filepath],
                "active": self.current_file(), "project": self.project_path,
                "bookmarks": {t.filepath: sorted(t.bookmarks) for t in self.tabs() if t.filepath and t.bookmarks}}
        save_json(SESSION_PATH, data)
        self.settings["FontFamily"] = self.font_family
        self.settings["FontSize"] = str(self.font_size)
        self.settings["Theme"] = self.theme
        save_settings(self.settings)

    def poll_disk(self):
        if self._closing:
            return
        for tab in self.tabs():
            if not tab.filepath:
                continue
            try:
                mtime = os.path.getmtime(tab.filepath)
            except OSError:
                continue
            if tab.disk_mtime and mtime != tab.disk_mtime and not tab.modified:
                try:
                    text, encoding, newline = read_text(tab.filepath)
                    view = tab.editor.yview()
                    tab.set_text(text, False)
                    tab.encoding, tab.newline = encoding, newline
                    tab.disk_mtime = mtime
                    tab.editor.yview_moveto(view[0])
                    self.refresh_tab(tab)
                    self.log("Reloaded from disk: " + tab.filepath, "info")
                except OSError:
                    pass
        self.root.after(1200, self.poll_disk)

    def check_missing_files(self):
        missing = [t.title for t in self.tabs() if t.filepath and not Path(t.filepath).exists()]
        if missing:
            self.set_status("Missing on disk: " + ", ".join(missing[:3]))

    def on_close(self):
        if self._closing:
            return
        for tab in self.tabs():
            if tab.modified:
                self.notebook.select(tab)
                answer = messagebox.askyesnocancel("Unsaved changes", f"Save changes to {tab.title.lstrip('*')}?", parent=self.root)
                if answer is None:
                    return
                if answer and not self.save_tab(tab):
                    return
        for designer in list(self._designer_windows):
            if designer.winfo_exists() and not designer.confirm_discard():
                return
        self._closing = True
        if self._debug_listener:
            self._debug_listener.close()
            self._debug_listener = None
        self.build_manager.stop()
        self.save_session()
        if self.project_modified:
            self.save_project()
        self.root.destroy()


def run(argv=None):
    arguments = list(argv if argv is not None else sys.argv[1:])
    smoke = "--smoke-test" in arguments
    arguments = [item for item in arguments if item != "--smoke-test"]
    try:
        from tkinterdnd2 import TkinterDnD
        root = TkinterDnD.Tk()
    except ImportError:
        root = tk.Tk()
    app = PB64BasicIDE(root)
    for path in arguments:
        if Path(path).is_file():
            app.open_file(path)
    smoke_errors = []
    if smoke:
        def finish_smoke():
            try:
                assert app.notebook.winfo_exists() and app.output.winfo_exists()
                assert app.tools_menu.winfo_exists() and app.guides_menu.winfo_exists()
                # Exercise the frozen EXE's bundled vocabulary and snippet engine.
                smoke_tab = app.add_tab(content="")
                app.notebook.select(smoke_tab)
                smoke_ed = smoke_tab.editor
                smoke_ed.mark_set(tk.INSERT, "1.0")
                smoke_ed.insert(tk.INSERT, "fu")
                smoke_tab._update_auto_completion()
                assert smoke_tab._completion is not None
                assert smoke_tab._completion.items[0].display == "FUNCTION"
                assert smoke_tab._return_key() == "break"
                assert smoke_tab.get_text() == "FUNCTION", smoke_tab.get_text()
                smoke_tab.set_text("")
                smoke_ed.mark_set(tk.INSERT, "1.0")
                smoke_ed.insert(tk.INSERT, "for")
                smoke_tab._update_auto_completion()
                assert smoke_tab._completion is not None
                assert smoke_tab._completion.items[0].kind == "snippet"
                assert smoke_tab._return_key() == "break"
                assert smoke_tab.get_text() == "FOR i = 1 TO 10\n    \nNEXT i", smoke_tab.get_text()
                assert smoke_ed.index(tk.INSERT) == "2.4", smoke_ed.index(tk.INSERT)
                smoke_tab.modified = False
            except Exception:
                smoke_errors.append(traceback.format_exc())
            finally:
                # Destroy the GUI before writing to stdout.  PyInstaller's
                # windowed bootloader sets sys.stdout/sys.stderr to None; an
                # unguarded print here raised before root.destroy() and left a
                # hidden "Unhandled exception in script" dialog running.
                root.destroy()
        root.after(2000, finish_smoke)
    root.mainloop()
    if smoke_errors:
        if sys.stderr is not None:
            sys.stderr.write("\n".join(smoke_errors))
        return 1
    if smoke and sys.stdout is not None:
        print("GUI_SMOKE_OK", flush=True)
    return 0
