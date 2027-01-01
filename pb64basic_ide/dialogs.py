"""Reusable dialogs for PB64Basic IDE."""
from __future__ import annotations

import difflib
import fnmatch
import os
import platform
import queue
import re
import threading
import tkinter as tk
from pathlib import Path
from tkinter import filedialog, messagebox, scrolledtext, ttk

from .core import SOURCE_EXTENSIONS, read_text


def center(win, parent=None, width=None, height=None):
    win.update_idletasks()
    w = width or win.winfo_reqwidth()
    h = height or win.winfo_reqheight()
    if parent:
        x = parent.winfo_rootx() + max(0, (parent.winfo_width() - w) // 2)
        y = parent.winfo_rooty() + max(0, (parent.winfo_height() - h) // 2)
    else:
        x = max(0, (win.winfo_screenwidth() - w) // 2)
        y = max(0, (win.winfo_screenheight() - h) // 2)
    size = f"{w}x{h}" if width or height else ""
    win.geometry(f"{size}+{x}+{y}")


def ask_string(parent, title, label, initial="", width=60):
    dlg = tk.Toplevel(parent)
    dlg.title(title)
    dlg.transient(parent)
    dlg.resizable(False, False)
    result = {"value": None}
    frm = ttk.Frame(dlg, padding=12)
    frm.pack(fill=tk.BOTH, expand=True)
    ttk.Label(frm, text=label).pack(anchor=tk.W)
    var = tk.StringVar(value=initial)
    entry = ttk.Entry(frm, textvariable=var, width=width)
    entry.pack(fill=tk.X, pady=(6, 12))
    row = ttk.Frame(frm)
    row.pack()
    def ok():
        result["value"] = var.get()
        dlg.destroy()
    ttk.Button(row, text="OK", command=ok).pack(side=tk.LEFT, padx=5)
    ttk.Button(row, text="Cancel", command=dlg.destroy).pack(side=tk.LEFT, padx=5)
    dlg.bind("<Return>", lambda e: ok())
    dlg.bind("<Escape>", lambda e: dlg.destroy())
    dlg.protocol("WM_DELETE_WINDOW", dlg.destroy)
    entry.focus_set()
    entry.selection_range(0, tk.END)
    center(dlg, parent)
    dlg.grab_set()
    parent.wait_window(dlg)
    return result["value"]


class SnippetDialog(tk.Toplevel):
    def __init__(self, app, name="", content=""):
        super().__init__(app.root)
        self.result = None
        self.title("Code Library Snippet")
        self.transient(app.root)
        self.name = tk.StringVar(value=name)
        ttk.Label(self, text="Name").pack(anchor=tk.W, padx=10, pady=(10, 2))
        ttk.Entry(self, textvariable=self.name, width=60).pack(fill=tk.X, padx=10)
        ttk.Label(self, text="Code").pack(anchor=tk.W, padx=10, pady=(8, 2))
        self.text = scrolledtext.ScrolledText(self, width=80, height=18,
                                              font=(app.font_family, app.font_size))
        self.text.pack(fill=tk.BOTH, expand=True, padx=10)
        self.text.insert("1.0", content)
        row = ttk.Frame(self)
        row.pack(fill=tk.X, pady=10)
        ttk.Button(row, text="OK", command=self.accept).pack(side=tk.LEFT, padx=10)
        ttk.Button(row, text="Cancel", command=self.destroy).pack(side=tk.LEFT)
        center(self, app.root, 720, 460)
        self.grab_set()
        self.wait_window()

    def accept(self):
        name = self.name.get().strip()
        if not name:
            messagebox.showwarning("Code Library", "A snippet name is required.", parent=self)
            return
        self.result = name, self.text.get("1.0", "end-1c")
        self.destroy()


class FindInFilesWindow(tk.Toplevel):
    """Non-blocking recursive source search with a cancellable worker."""
    def __init__(self, app):
        super().__init__(app.root)
        self.app = app
        self.title("Find in Files")
        self.geometry("1050x600")
        self._messages = queue.Queue()
        self._cancel = threading.Event()
        self._worker = None
        initial_dir = str(Path(app.current_file()).parent) if app.current_file() else str(Path.home())
        self.folder = tk.StringVar(value=initial_dir)
        self.needle = tk.StringVar(value=app.last_search)
        self.patterns = tk.StringVar(value="*.bas;*.inc;*.pb;*.pba;*.bi")
        self.case = tk.BooleanVar(value=False)
        self.regex = tk.BooleanVar(value=False)
        self.whole = tk.BooleanVar(value=False)
        self.recursive = tk.BooleanVar(value=True)
        self.status = tk.StringVar(value="Ready")
        form = ttk.Frame(self, padding=8)
        form.pack(fill=tk.X)
        ttk.Label(form, text="Find what").grid(row=0, column=0, sticky=tk.W)
        entry = ttk.Entry(form, textvariable=self.needle)
        entry.grid(row=0, column=1, columnspan=3, sticky=tk.EW, padx=4, pady=2)
        ttk.Label(form, text="Folder").grid(row=1, column=0, sticky=tk.W)
        ttk.Entry(form, textvariable=self.folder).grid(row=1, column=1, columnspan=2, sticky=tk.EW, padx=4, pady=2)
        ttk.Button(form, text="Browse…", command=self.browse).grid(row=1, column=3, sticky=tk.EW)
        ttk.Label(form, text="File types").grid(row=2, column=0, sticky=tk.W)
        ttk.Entry(form, textvariable=self.patterns).grid(row=2, column=1, columnspan=3, sticky=tk.EW, padx=4, pady=2)
        flags = ttk.Frame(form)
        flags.grid(row=3, column=1, columnspan=3, sticky=tk.W)
        for text, var in (("Match case", self.case), ("Whole word", self.whole),
                          ("Regular expression", self.regex), ("Include subfolders", self.recursive)):
            ttk.Checkbutton(flags, text=text, variable=var).pack(side=tk.LEFT, padx=4)
        form.columnconfigure(1, weight=1)
        columns = ("line", "text")
        self.tree = ttk.Treeview(self, columns=columns, show="tree headings", selectmode="browse")
        self.tree.heading("#0", text="File")
        self.tree.heading("line", text="Line")
        self.tree.heading("text", text="Matching text")
        self.tree.column("#0", width=430)
        self.tree.column("line", width=60, anchor=tk.E)
        self.tree.pack(fill=tk.BOTH, expand=True, padx=8, pady=4)
        self.tree.bind("<Double-Button-1>", lambda e: self.open_selected())
        self.tree.bind("<Return>", lambda e: self.open_selected())
        row = ttk.Frame(self, padding=8)
        row.pack(fill=tk.X)
        self.search_button = ttk.Button(row, text="Search", command=self.start)
        self.search_button.pack(side=tk.LEFT, padx=3)
        ttk.Button(row, text="Stop", command=self._cancel.set).pack(side=tk.LEFT, padx=3)
        ttk.Button(row, text="Open", command=self.open_selected).pack(side=tk.LEFT, padx=3)
        ttk.Button(row, text="Close", command=self.close).pack(side=tk.LEFT, padx=3)
        ttk.Label(row, textvariable=self.status).pack(side=tk.LEFT, padx=12)
        self.protocol("WM_DELETE_WINDOW", self.close)
        self.bind("<Escape>", lambda e: self.close())
        self.bind("<Control-f>", lambda e: (entry.focus_set(), entry.selection_range(0, tk.END)))
        entry.focus_set()
        entry.selection_range(0, tk.END)
        center(self, app.root, 1050, 600)

    def browse(self):
        folder = filedialog.askdirectory(parent=self, initialdir=self.folder.get())
        if folder:
            self.folder.set(folder)

    def start(self):
        if self._worker and self._worker.is_alive():
            self._cancel.set()
            return
        needle = self.needle.get()
        root = Path(self.folder.get())
        if not needle or not root.is_dir():
            messagebox.showwarning("Find in Files", "Enter search text and an existing folder.", parent=self)
            return
        try:
            pattern = needle if self.regex.get() else re.escape(needle)
            if self.whole.get():
                pattern = r"\b(?:" + pattern + r")\b"
            rx = re.compile(pattern, 0 if self.case.get() else re.I)
        except re.error as exc:
            messagebox.showerror("Find in Files", str(exc), parent=self)
            return
        self.app.last_search = needle
        self.tree.delete(*self.tree.get_children())
        self._cancel = threading.Event()
        self.search_button.configure(state=tk.DISABLED)
        self.status.set("Searching…")
        patterns = [item.strip().lower() for item in self.patterns.get().split(";") if item.strip()]
        self._worker = threading.Thread(target=self._search, args=(root, rx, patterns, self.recursive.get()),
                                        name="PB64BasicIDE-FindFiles", daemon=True)
        self._worker.start()
        self.after(60, self._poll)

    def _search(self, root, rx, patterns, recursive):
        count = 0
        try:
            iterator = root.rglob("*") if recursive else root.glob("*")
            for path in iterator:
                if self._cancel.is_set() or count >= 10000:
                    break
                if not path.is_file() or not any(fnmatch.fnmatch(path.name.lower(), p) for p in patterns):
                    continue
                try:
                    text, _, _ = read_text(path)
                    if "\0" in text:
                        continue
                    for line_number, line in enumerate(text.splitlines(), 1):
                        if rx.search(line):
                            self._messages.put(("match", str(path), line_number, line.strip()))
                            count += 1
                            if count >= 10000 or self._cancel.is_set():
                                break
                except (OSError, UnicodeError):
                    continue
        except OSError as exc:
            self._messages.put(("error", str(exc)))
        self._messages.put(("done", count, self._cancel.is_set()))

    def _poll(self):
        if not self.winfo_exists():
            return
        done = False
        while True:
            try:
                message = self._messages.get_nowait()
            except queue.Empty:
                break
            if message[0] == "match":
                _, path, line, text = message
                self.tree.insert("", tk.END, text=path, values=(line, text))
            elif message[0] == "error":
                self.status.set(message[1])
            else:
                _, count, cancelled = message
                suffix = " (stopped)" if cancelled else ""
                if count >= 10000:
                    suffix += " (result limit reached)"
                self.status.set(f"{count} matches{suffix}")
                done = True
        if done:
            self.search_button.configure(state=tk.NORMAL)
        elif self._worker and self._worker.is_alive():
            self.after(60, self._poll)
        else:
            self.search_button.configure(state=tk.NORMAL)

    def open_selected(self):
        selection = self.tree.selection()
        if not selection:
            return
        item = self.tree.item(selection[0])
        self.app.open_file(item["text"])
        if self.app.current_tab():
            self.app.current_tab().goto_line(int(item["values"][0]))

    def close(self):
        self._cancel.set()
        self.destroy()


class FindDialog(tk.Toplevel):
    def __init__(self, app, replace=False):
        super().__init__(app.root)
        self.app = app
        self.replace_mode = replace
        self.title("Find and Replace" if replace else "Find")
        self.transient(app.root)
        self.resizable(False, False)
        frm = ttk.Frame(self, padding=10)
        frm.pack(fill=tk.BOTH, expand=True)
        self.find_var = tk.StringVar(value=app.last_search)
        self.replace_var = tk.StringVar(value=app.last_replace)
        self.case_var = tk.BooleanVar(value=False)
        self.whole_var = tk.BooleanVar(value=False)
        self.regex_var = tk.BooleanVar(value=False)
        self.back_var = tk.BooleanVar(value=False)
        ttk.Label(frm, text="Find what:").grid(row=0, column=0, sticky=tk.W)
        find = ttk.Entry(frm, textvariable=self.find_var, width=48)
        find.grid(row=0, column=1, columnspan=3, sticky=tk.EW, pady=3)
        if replace:
            ttk.Label(frm, text="Replace with:").grid(row=1, column=0, sticky=tk.W)
            ttk.Entry(frm, textvariable=self.replace_var, width=48).grid(row=1, column=1, columnspan=3, sticky=tk.EW, pady=3)
        flags = ttk.Frame(frm)
        flags.grid(row=2, column=0, columnspan=4, sticky=tk.W, pady=5)
        ttk.Checkbutton(flags, text="Match case", variable=self.case_var).pack(side=tk.LEFT)
        ttk.Checkbutton(flags, text="Whole word", variable=self.whole_var).pack(side=tk.LEFT)
        ttk.Checkbutton(flags, text="Regex", variable=self.regex_var).pack(side=tk.LEFT)
        ttk.Checkbutton(flags, text="Backwards", variable=self.back_var).pack(side=tk.LEFT)
        buttons = ttk.Frame(frm)
        buttons.grid(row=3, column=0, columnspan=4, sticky=tk.E)
        ttk.Button(buttons, text="Find Next", command=self.find_next).pack(side=tk.LEFT, padx=3)
        if replace:
            ttk.Button(buttons, text="Replace", command=self.replace_one).pack(side=tk.LEFT, padx=3)
            ttk.Button(buttons, text="Replace All", command=self.replace_all).pack(side=tk.LEFT, padx=3)
        ttk.Button(buttons, text="Close", command=self.destroy).pack(side=tk.LEFT, padx=3)
        self.bind("<Return>", lambda e: self.find_next())
        self.bind("<Escape>", lambda e: self.destroy())
        find.focus_set()
        find.selection_range(0, tk.END)
        center(self, app.root)

    def _save(self):
        self.app.last_search = self.find_var.get()
        self.app.last_replace = self.replace_var.get()

    def find_next(self):
        self._save()
        found = self.app.find_in_editor(self.find_var.get(), backwards=self.back_var.get(),
                                        case=self.case_var.get(), whole=self.whole_var.get(), regex=self.regex_var.get())
        if not found:
            self.app.set_status("Not found: " + self.find_var.get())
        return "break"

    def replace_one(self):
        self._save()
        tab = self.app.current_tab()
        if not tab:
            return
        try:
            selected = tab.editor.get(tk.SEL_FIRST, tk.SEL_LAST)
        except tk.TclError:
            selected = None
        if selected is None:
            self.find_next()
            return
        import re
        flags = 0 if self.case_var.get() else re.I
        pattern = self.find_var.get() if self.regex_var.get() else re.escape(self.find_var.get())
        if self.whole_var.get():
            pattern = r"\b(?:" + pattern + r")\b"
        try:
            if re.fullmatch(pattern, selected, flags):
                replacement = self.replace_var.get()
                if self.regex_var.get():
                    replacement = re.sub(pattern, replacement, selected, count=1, flags=flags)
                tab.editor.delete(tk.SEL_FIRST, tk.SEL_LAST)
                tab.editor.insert(tk.INSERT, replacement)
            self.find_next()
        except re.error as exc:
            messagebox.showerror("Invalid regular expression", str(exc), parent=self)

    def replace_all(self):
        self._save()
        tab = self.app.current_tab()
        if not tab:
            return
        import re
        flags = 0 if self.case_var.get() else re.I
        pattern = self.find_var.get() if self.regex_var.get() else re.escape(self.find_var.get())
        if self.whole_var.get():
            pattern = r"\b(?:" + pattern + r")\b"
        try:
            text = tab.get_text()
            new, count = re.subn(pattern, self.replace_var.get(), text, flags=flags)
        except re.error as exc:
            messagebox.showerror("Invalid regular expression", str(exc), parent=self)
            return
        if count:
            tab.set_text(new, mark_modified=True)
            self.app.refresh_tab(tab)
        self.app.set_status(f"Replaced {count} occurrence(s)")


class ResultsWindow(tk.Toplevel):
    def __init__(self, app, title, columns=("line", "text"), on_open=None, width=850, height=420):
        super().__init__(app.root)
        self.app = app
        self.on_open = on_open
        self.title(title)
        self.geometry(f"{width}x{height}")
        self.tree = ttk.Treeview(self, columns=columns, show="tree headings", selectmode="browse")
        self.tree.heading("#0", text="Item")
        self.tree.column("#0", width=260)
        for col in columns:
            self.tree.heading(col, text=col.title())
            self.tree.column(col, width=90 if col == "line" else 550)
        y = ttk.Scrollbar(self, orient=tk.VERTICAL, command=self.tree.yview)
        self.tree.configure(yscrollcommand=y.set)
        self.tree.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        y.pack(side=tk.RIGHT, fill=tk.Y)
        self.tree.bind("<Double-Button-1>", self.open_selected)
        self.tree.bind("<Return>", self.open_selected)
        self.bind("<Escape>", lambda e: self.destroy())
        center(self, app.root)

    def add(self, label, values=(), payload=None):
        item = self.tree.insert("", tk.END, text=label, values=values)
        if payload is not None:
            self.tree.set(item, "line", payload.get("line", "")) if "line" in self.tree["columns"] else None
            self.tree.item(item, tags=(str(payload),))
        return item

    def open_selected(self, event=None):
        selected = self.tree.selection()
        if selected and self.on_open:
            self.on_open(selected[0], self.tree.item(selected[0]))
        return "break"


class SettingsDialog(tk.Toplevel):
    def __init__(self, app):
        super().__init__(app.root)
        self.app = app
        self.title("PB64Basic IDE Options")
        width = min(850, max(640, self.winfo_screenwidth() - 60))
        height = min(650, max(420, self.winfo_screenheight() - 100))
        self.geometry(f"{width}x{height}")
        self.minsize(640, 400)
        self.settings = dict(app.settings)
        nb = ttk.Notebook(self)
        nb.pack(fill=tk.BOTH, expand=True, padx=8, pady=8)
        self.vars = {}
        self._editor_tab(nb)
        self._compiler_tab(nb)
        self._paths_tab(nb)
        row = ttk.Frame(self)
        row.pack(fill=tk.X, padx=8, pady=(0, 8))
        ttk.Button(row, text="OK", command=self.save).pack(side=tk.RIGHT, padx=4)
        ttk.Button(row, text="Cancel", command=self.destroy).pack(side=tk.RIGHT, padx=4)
        ttk.Button(row, text="Edit INI", command=lambda: app.open_file(str(app.config_path))).pack(side=tk.LEFT)
        center(self, app.root)

    def _add_entry(self, parent, row, key, label, browse=None):
        label_widget = ttk.Label(parent, text=label)
        label_widget.grid(row=row, column=0, sticky=tk.W, padx=5, pady=3)
        var = tk.StringVar(value=self.settings.get(key, ""))
        self.vars[key] = var
        entry = ttk.Entry(parent, textvariable=var, width=82)
        entry.grid(row=row, column=1, sticky=tk.EW, padx=5, pady=3)
        self._register_scroll(parent, label_widget)
        self._register_scroll(parent, entry)
        if browse:
            def choose():
                if browse == "dir":
                    value = filedialog.askdirectory(parent=self, initialdir=var.get() or None)
                else:
                    value = filedialog.askopenfilename(parent=self, initialdir=str(Path(var.get()).parent) if var.get() else None)
                if value:
                    var.set(value)
            button = ttk.Button(parent, text="...", width=4, command=choose)
            button.grid(row=row, column=2, padx=3)
            self._register_scroll(parent, button)
        parent.columnconfigure(1, weight=1)

    @staticmethod
    def _register_scroll(parent, widget):
        tag = getattr(parent, "_scroll_tag", None)
        if tag:
            widget.bindtags((tag,) + widget.bindtags())

    def _scroll_tab(self, nb, text):
        outer = ttk.Frame(nb)
        nb.add(outer, text=text)
        canvas = tk.Canvas(outer, highlightthickness=0, borderwidth=0)
        scroll = ttk.Scrollbar(outer, orient=tk.VERTICAL, command=canvas.yview)
        canvas.configure(yscrollcommand=scroll.set)
        canvas.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        scroll.pack(side=tk.RIGHT, fill=tk.Y)
        inner = ttk.Frame(canvas, padding=8)
        window = canvas.create_window((0, 0), window=inner, anchor=tk.NW)
        inner.bind("<Configure>", lambda e: canvas.configure(scrollregion=canvas.bbox("all")))
        canvas.bind("<Configure>", lambda e: canvas.itemconfigure(window, width=e.width))
        def wheel(event):
            if canvas.bbox("all") and canvas.bbox("all")[3] > canvas.winfo_height():
                canvas.yview_scroll(-1 if event.delta > 0 else 1, "units")
            return "break"
        tag = "PB64Scroll" + str(id(canvas))
        inner._scroll_tag = tag
        canvas.bind_class(tag, "<MouseWheel>", wheel)
        for widget in (canvas, inner):
            widget.bindtags((tag,) + widget.bindtags())
        return inner

    def _editor_tab(self, nb):
        tab = self._scroll_tab(nb, "Editor")
        for row, (key, label) in enumerate((("FontFamily", "Font family"), ("FontSize", "Font size"), ("Theme", "Theme (Light / Dark / High Contrast)"),
                                            ("OutputHeight", "Output rows"), ("IndentWidth", "Indent width"), ("RightMargin", "Right margin column (0=off)"))):
            self._add_entry(tab, row, key, label)
        for i, (key, label) in enumerate((("ShowLineNumbers", "Line numbers"), ("ShowWhitespace", "Whitespace"), ("ShowEOL", "End-of-line marks"),
                                          ("AutoIndent", "Auto indentation"), ("BraceHighlight", "Brace highlighting"), ("UseTabs", "Use tabs"),
                                          ("RestoreSession", "Restore previous session"), ("AutoSaveBeforeBuild", "Save before build")), 7):
            self._add_entry(tab, i, key, label + " (1/0)")

    def _compiler_tab(self, nb):
        tab = self._scroll_tab(nb, "Compilers")
        fields = (("Pb64Exe", "PB64Basic.exe"), ("Pb64Wrapper", "CHK_CONSOLE.EXE"), ("Pb64Cwd", "PB64Basic working directory"),
                  ("Pb64Runtime", "x64 runtime object"), ("Pb64RuntimeX86", "i686 runtime object"), ("Pb64PortTool", "pbabi64 port tool"),
                  ("PbwinExe", "PBWin.exe"), ("PbwinCwd", "PBWin working directory"), ("PbwinInc", "PowerBASIC include directory"),
                  ("Pbxb64Exe", "PBXB64.exe (optional)"), ("Pbxb64Cwd", "PBXB64 working directory"),
                  ("AndroidBuildScript", "Android build_apk.ps1"), ("AndroidPb64Exe", "Android PB64Basic.exe"),
                  ("AndroidRoot", "Android toolchain root"), ("AndroidSdk", "Android SDK"), ("AndroidNdk", "Android NDK"),
                  ("AndroidJdk", "Android JDK"), ("AndroidGradle", "gradle.bat"), ("AndroidBaseline", "Android runtime cache"),
                  ("Pb64PortEnabled", "Port x64 ABI automatically (1/0; keep 1)"),
                  ("Pb64Options", "PB64Basic extra compiler options"),
                  ("PbwinOptions", "PBWin extra compiler options"), ("PbxOptions", "PBXB64 extra compiler options"))
        directories = {"Pb64Cwd", "PbwinCwd", "PbwinInc", "Pbxb64Cwd", "AndroidRoot", "AndroidSdk", "AndroidNdk", "AndroidJdk", "AndroidBaseline"}
        plain = {"Pb64PortEnabled", "Pb64Options", "PbwinOptions", "PbxOptions"}
        for row, (key, label) in enumerate(fields):
            browse = None if key in plain else "dir" if key in directories else "file"
            self._add_entry(tab, row, key, label, browse)

    def _paths_tab(self, nb):
        tab = self._scroll_tab(nb, "Paths and tools")
        for row, (key, label) in enumerate((("JkIdeExe", "Optional JK-IDE.exe"), ("VisualDesigner", "Optional visual designer"),
                                            ("Pb64Help", "PB64Basic.chm"), ("PbwinHelp", "PBWin.chm"),
                                            ("SignTool", "signtool.exe"), ("SignArguments", "Signing arguments ({file})"))):
            self._add_entry(tab, row, key, label, "file" if key != "SignArguments" else None)

    def save(self):
        for key, var in self.vars.items():
            self.settings[key] = var.get().strip()
        self.app.apply_settings(self.settings)
        self.destroy()


class FileCompareWindow(tk.Toplevel):
    def __init__(self, app, left_path, left_text, right_path, right_text):
        super().__init__(app.root)
        self.title("File Compare")
        self.geometry("1100x700")
        paned = ttk.Panedwindow(self, orient=tk.HORIZONTAL)
        paned.pack(fill=tk.BOTH, expand=True)
        widgets = []
        for label, text in ((left_path, left_text), (right_path, right_text)):
            frame = ttk.LabelFrame(paned, text=label)
            widget = tk.Text(frame, wrap=tk.NONE, font=("Consolas", 10), undo=False)
            widget.insert("1.0", text)
            widget.configure(state=tk.DISABLED)
            widget.pack(fill=tk.BOTH, expand=True)
            paned.add(frame, weight=1)
            widgets.append(widget)
        for widget in widgets:
            widget.tag_configure("added", background="#b7f0b7")
            widget.tag_configure("removed", background="#ffb7b7")
            widget.tag_configure("changed", background="#fff0a0")
        sm = difflib.SequenceMatcher(None, left_text.splitlines(), right_text.splitlines())
        for tag, i1, i2, j1, j2 in sm.get_opcodes():
            if tag == "equal":
                continue
            kind = "removed" if tag == "delete" else "added" if tag == "insert" else "changed"
            if i1 != i2:
                widgets[0].tag_add("removed" if tag != "replace" else "changed", f"{i1+1}.0", f"{i2}.end+1c")
            if j1 != j2:
                widgets[1].tag_add("added" if tag != "replace" else "changed", f"{j1+1}.0", f"{j2}.end+1c")
        center(self, app.root)


def show_file_properties(parent, path):
    p = Path(path)
    if not p.exists():
        messagebox.showinfo("File Properties", "File does not exist: " + path, parent=parent)
        return
    st = p.stat()
    import datetime
    text = (f"Full path: {p.resolve()}\nName: {p.name}\nFolder: {p.parent}\nSize: {st.st_size:,} bytes\n"
            f"Modified: {datetime.datetime.fromtimestamp(st.st_mtime)}\nCreated: {datetime.datetime.fromtimestamp(st.st_ctime)}\n"
            f"Extension: {p.suffix}\nRead-only: {not os.access(p, os.W_OK)}")
    messagebox.showinfo("File Properties", text, parent=parent)


def show_system_information(parent):
    import sys
    messagebox.showinfo("System Information", f"OS: {platform.platform()}\nComputer: {platform.node()}\nProcessor: {platform.processor()}\nPython build: {platform.python_version()}\nExecutable: {sys.executable}", parent=parent)
