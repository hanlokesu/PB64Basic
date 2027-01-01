"""PowerBASIC editor widgets: gutter, highlighting, folding and completion."""
from __future__ import annotations

import os
import re
import tkinter as tk
import tkinter.font as tkfont
from tkinter import ttk

from .core import (
    KEYWORDS, KEYWORD_RE, NUMBER_RE, CompletionItem,
    completion_context_ok, completion_items, completion_prefix, render_snippet, source_symbols,
)

THEMES = {
    "Light": {"bg": "#fffef5", "fg": "#101010", "gutter": "#f0f0f0", "gutter_fg": "#555555",
              "current": "#fff2b3", "keyword": "#0645ad", "comment": "#087b28", "string": "#a31515",
              "number": "#8b2aaf", "select": "#b8d6ff", "margin": "#d0d0d0"},
    "Dark": {"bg": "#1e1e1e", "fg": "#e8e8e8", "gutter": "#252526", "gutter_fg": "#aaaaaa",
             "current": "#30363b", "keyword": "#6cb6ff", "comment": "#6a9955", "string": "#ce9178",
             "number": "#b5cea8", "select": "#264f78", "margin": "#555555"},
    "High Contrast": {"bg": "#000000", "fg": "#ffffff", "gutter": "#101010", "gutter_fg": "#ffff00",
                      "current": "#202040", "keyword": "#00ffff", "comment": "#00ff00", "string": "#ffff00",
                      "number": "#ff80ff", "select": "#0050a0", "margin": "#ffffff"},
}

BLOCK_START_RE = re.compile(r"^\s*(?:PUBLIC\s+|PRIVATE\s+|GLOBAL\s+|STATIC\s+)?(FUNCTION|SUB|CLASS|INTERFACE|TYPE|UNION|MACRO)\b", re.I)
BLOCK_END_RE = re.compile(r"^\s*END\s+(FUNCTION|SUB|CLASS|INTERFACE|TYPE|UNION|MACRO)\b", re.I)


class Gutter(tk.Canvas):
    def __init__(self, parent, tab):
        super().__init__(parent, width=58, highlightthickness=0, takefocus=0)
        self.tab = tab
        self.bind("<Button-1>", self._toggle_bookmark)
        self.bind("<Button-3>", self._toggle_breakpoint)

    def _line_at(self, y):
        index = self.tab.editor.index(f"@0,{y}")
        return int(index.split(".")[0])

    def _toggle_bookmark(self, event):
        line = self._line_at(event.y)
        self.tab.toggle_bookmark(line)
        return "break"

    def _toggle_breakpoint(self, event):
        line = self._line_at(event.y)
        self.tab.toggle_breakpoint(line)
        return "break"

    def redraw(self):
        self.delete("all")
        ed = self.tab.editor
        theme = THEMES[self.tab.theme]
        self.configure(bg=theme["gutter"])
        try:
            total = int(ed.index("end-1c").split(".")[0])
            digits = max(2, len(str(total)))
            font = tkfont.Font(family=self.tab.font_family, size=max(8, self.tab.font_size - 1))
            extra = 18 if self.tab.bookmarks or self.tab.breakpoints else 0
            self.configure(width=font.measure("9" * digits) + 18 + extra)
            line = int(ed.index("@0,0").split(".")[0])
            height = ed.winfo_height()
            while True:
                info = ed.dlineinfo(f"{line}.0")
                if not info:
                    break
                y = info[1] + 2
                self.create_text(self.winfo_width() - 7, y, text=str(line), anchor="ne",
                                 font=font, fill=theme["gutter_fg"])
                if line in self.tab.bookmarks:
                    self.create_text(8, y, text="◆", anchor="nw", fill="#1670d0", font=font)
                if line in self.tab.breakpoints:
                    self.create_text(8, y, text="●", anchor="nw", fill="#e02020", font=font)
                line += 1
                if info[1] > height + 30:
                    break
        except (tk.TclError, ValueError):
            pass


class CompletionPopup(tk.Toplevel):
    """Non-focus-stealing completion popup driven by the editor's key bindings."""

    def __init__(self, tab, items):
        super().__init__(tab.editor)
        self.tab = tab
        self.items = []
        self.overrideredirect(True)
        self.configure(bg="#808080", padx=1, pady=1)
        self.list = tk.Listbox(self, height=1, width=42,
                               font=(tab.font_family, tab.font_size),
                               activestyle="dotbox", exportselection=False)
        self.list.pack()
        self.list.bind("<ButtonRelease-1>", self._click)
        self.list.bind("<Double-Button-1>", self._click)
        self.list.bind("<Return>", self.accept)
        self.list.bind("<Tab>", self.accept)
        self.list.bind("<Escape>", lambda e: self.tab._close_completion())
        self.set_items(items)

    def set_items(self, items):
        self.items = list(items)
        self.list.delete(0, tk.END)
        for item in self.items:
            self.list.insert(tk.END, item.display)
        self.list.configure(height=min(12, max(1, len(self.items))))
        if self.items:
            self.list.selection_set(0)
            self.list.activate(0)
            self.list.see(0)
        self._place()

    def _place(self):
        try:
            bbox = self.tab.editor.bbox(tk.INSERT)
            if not bbox:
                return
            x = self.tab.editor.winfo_rootx() + bbox[0]
            y = self.tab.editor.winfo_rooty() + bbox[1] + bbox[3]
            max_x = max(0, self.winfo_screenwidth() - 380)
            max_y = max(0, self.winfo_screenheight() - 260)
            self.geometry(f"+{max(0, min(x, max_x))}+{max(0, min(y, max_y))}")
        except tk.TclError:
            pass

    def move(self, delta):
        if not self.items:
            return
        current = self.list.curselection()
        i = current[0] if current else 0
        i = max(0, min(len(self.items) - 1, i + delta))
        self.list.selection_clear(0, tk.END)
        self.list.selection_set(i)
        self.list.activate(i)
        self.list.see(i)

    def selected_item(self):
        selection = self.list.curselection()
        if selection and selection[0] < len(self.items):
            return self.items[selection[0]]
        return None

    def _click(self, event=None):
        if event is not None:
            i = self.list.nearest(event.y)
            if 0 <= i < len(self.items):
                self.list.selection_clear(0, tk.END)
                self.list.selection_set(i)
                self.tab.accept_completion(self.items[i])
        return "break"

    def accept(self, event=None):
        item = self.selected_item()
        if item is not None:
            self.tab.accept_completion(item)
        else:
            self.tab._close_completion()
        return "break"


class EditorTab(ttk.Frame):
    def __init__(self, parent, filepath=None, content="", encoding="gbk", newline="\r\n",
                 font_family="Consolas", font_size=12, theme="Light", on_change=None, on_cursor=None):
        super().__init__(parent)
        self.filepath = filepath
        self.encoding = encoding
        self.newline = newline
        self.modified = False
        self.disk_mtime = self._mtime()
        self.font_family = font_family
        self.font_size = font_size
        self.theme = theme if theme in THEMES else "Light"
        self.on_change = on_change
        self.on_cursor = on_cursor
        self.bookmarks = set()
        self.breakpoints = set()
        self.disabled_breakpoints = set()
        self.folded_ranges = []
        self.show_whitespace = False
        self.show_eol = False
        self.auto_indent = True
        self.use_tabs = False
        self.indent_width = 4
        self.brace_highlight = True
        self.right_margin = 0
        self._highlight_job = None
        self._completion = None
        self._ignore_space_release = False
        self._setting_text = False
        self._last_insert = "1.0"

        self.gutter = Gutter(self, self)
        self.editor = tk.Text(self, wrap=tk.NONE, undo=True, maxundo=-1, autoseparators=True,
                              font=(font_family, font_size), insertwidth=2, padx=5, pady=2,
                              borderwidth=0, highlightthickness=0, tabs=(font_size * 8,))
        yscroll = ttk.Scrollbar(self, orient=tk.VERTICAL, command=self._scroll_y)
        xscroll = ttk.Scrollbar(self, orient=tk.HORIZONTAL, command=self.editor.xview)
        self.editor.configure(xscrollcommand=xscroll.set, yscrollcommand=self._on_yscroll)
        self.gutter.pack(side=tk.LEFT, fill=tk.Y)
        self.editor.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        yscroll.pack(side=tk.RIGHT, fill=tk.Y)
        xscroll.pack(side=tk.BOTTOM, fill=tk.X)
        self._yscroll = yscroll
        self.margin = tk.Frame(self.editor, width=1, background="#d0d0d0", takefocus=0)
        self._configure_tags()
        self._bind_events()
        self.set_text(content, mark_modified=False)
        self.editor.edit_reset()

    def _mtime(self):
        try:
            return os.path.getmtime(self.filepath) if self.filepath else None
        except OSError:
            return None

    @property
    def title(self):
        return ("*" if self.modified else "") + (os.path.basename(self.filepath) if self.filepath else "Untitled")

    def get_text(self):
        return self.editor.get("1.0", "end-1c")

    def set_text(self, text, mark_modified=False):
        self._setting_text = True
        self.editor.delete("1.0", tk.END)
        self.editor.insert("1.0", text)
        self.modified = mark_modified
        self.editor.edit_modified(False)
        self._setting_text = False
        self.highlight_now()
        self.gutter.redraw()

    def _configure_tags(self):
        colors = THEMES[self.theme]
        base = (self.font_family, self.font_size)
        self.editor.configure(bg=colors["bg"], fg=colors["fg"], insertbackground=colors["fg"],
                              selectbackground=colors["select"], font=base,
                              tabs=(tkfont.Font(family=self.font_family, size=self.font_size).measure(" " * self.indent_width),))
        for name, key, weight in (("keyword", "keyword", "bold"), ("comment", "comment", "normal"),
                                  ("string", "string", "normal"), ("number", "number", "normal")):
            self.editor.tag_configure(name, foreground=colors[key], font=(self.font_family, self.font_size, weight))
        self.editor.tag_configure("current_line", background=colors["current"])
        self.editor.tag_configure("search", background="#ffe000", foreground="#000000")
        self.editor.tag_configure("error_line", background="#ffb0b0", foreground="#500000")
        self.editor.tag_configure("brace", background="#80d0ff", foreground="#000000")
        self.editor.tag_configure("whitespace", background="#d8d8d8")
        self.editor.tag_configure("eol", underline=True)
        self.editor.tag_configure("folded", elide=True)
        self.gutter.redraw()

    def _bind_events(self):
        ed = self.editor
        ed.bind("<<Modified>>", self._modified_event)
        ed.bind("<KeyRelease>", self._key_release)
        ed.bind("<ButtonRelease-1>", self._cursor_event)
        ed.bind("<Configure>", lambda e: (self.gutter.redraw(), self._place_margin()))
        ed.bind("<MouseWheel>", lambda e: self.after_idle(self.gutter.redraw))
        ed.bind("<Return>", self._return_key)
        ed.bind("<Tab>", self._tab_key)
        ed.bind("<Up>", lambda e: self._nav_key(-1))
        ed.bind("<Down>", lambda e: self._nav_key(1))
        ed.bind("<Escape>", self._escape_key)
        ed.bind("<Control-space>", self.show_completion)
        ed.bind("<MouseWheel>", self._mouse_wheel_close, add="+")
        ed.bind("<F12>", lambda e: self.next_bookmark())
        self.gutter.bind("<MouseWheel>", lambda e: (ed.yview_scroll(-1 if e.delta > 0 else 1, "units"), self.gutter.redraw()))

    def _scroll_y(self, *args):
        self._close_completion()
        self.editor.yview(*args)
        self.gutter.redraw()

    def _on_yscroll(self, *args):
        self._yscroll.set(*args)
        self.gutter.redraw()

    def _modified_event(self, event=None):
        if self._setting_text:
            self.editor.edit_modified(False)
            return
        if self.editor.edit_modified():
            self.modified = True
            self.editor.edit_modified(False)
            if self.on_change:
                self.on_change(self)
            self.schedule_highlight()

    def _key_release(self, event=None):
        self._cursor_event()
        if event and event.keysym in ("Up", "Down", "Left", "Right", "Prior", "Next", "Home", "End"):
            self._current_line()
        if event and event.keysym not in ("Control_L", "Control_R", "Shift_L", "Shift_R", "Alt_L", "Alt_R"):
            self.schedule_highlight()
        if self._ignore_space_release:
            self._ignore_space_release = False
            if event is not None and event.keysym == "space":
                return
        if event is None or (event.state & 0x0004):
            return
        key = event.keysym
        if key in ("Up", "Down"):
            return  # popup navigation is handled in _nav_key
        if key in ("Left", "Right", "Home", "End", "Prior", "Next", "Delete"):
            self._close_completion()
            return
        if key == "BackSpace":
            self._update_auto_completion()
        elif event.char and re.match(r"^[A-Za-z0-9_$%#@.]$", event.char):
            self._update_auto_completion()
        elif event.char and event.char not in ("\r", "\n", "\t", "\x1b", "\x08", "\x7f"):
            self._close_completion()

    def _cursor_event(self, event=None):
        if event is not None and getattr(event, "num", None) == 1:
            self._close_completion()
        self._current_line()
        if self.brace_highlight:
            self._match_brace()
        if self.on_cursor:
            self.on_cursor(self)

    def _mouse_wheel_close(self, event=None):
        self._close_completion()
        return None

    def _current_line(self):
        self.editor.tag_remove("current_line", "1.0", tk.END)
        line = self.editor.index(tk.INSERT).split(".")[0]
        self.editor.tag_add("current_line", line + ".0", line + ".end+1c")
        self.editor.tag_lower("current_line")
        self._last_insert = self.editor.index(tk.INSERT)

    def schedule_highlight(self):
        if self._highlight_job:
            self.after_cancel(self._highlight_job)
        self._highlight_job = self.after(120, self.highlight_now)

    def highlight_now(self):
        self._highlight_job = None
        ed = self.editor
        for tag in ("keyword", "comment", "string", "number", "whitespace", "eol"):
            ed.tag_remove(tag, "1.0", tk.END)
        text = self.get_text()
        for number, line in enumerate(text.split("\n"), 1):
            strings = self._string_spans(line)
            comment = None
            for i, char in enumerate(line):
                if char == "'" and not any(a <= i < b for a, b in strings):
                    comment = i
                    break
                if char == "!" and (i == 0 or line[:i].strip() == ""):
                    # PB inline assembly is code, not a comment.
                    continue
            code_end = comment if comment is not None else len(line)
            if comment is not None:
                ed.tag_add("comment", f"{number}.{comment}", f"{number}.end")
            for start, end in strings:
                if start < code_end:
                    ed.tag_add("string", f"{number}.{start}", f"{number}.{end}")
            for match in KEYWORD_RE.finditer(line[:code_end]):
                if any(a <= match.start() < b for a, b in strings):
                    continue
                ed.tag_add("keyword", f"{number}.{match.start()}", f"{number}.{match.end()}")
            for match in NUMBER_RE.finditer(line[:code_end]):
                if any(a <= match.start() < b for a, b in strings):
                    continue
                ed.tag_add("number", f"{number}.{match.start()}", f"{number}.{match.end()}")
            if self.show_whitespace:
                for match in re.finditer(r"[ \t]+", line[:code_end]):
                    ed.tag_add("whitespace", f"{number}.{match.start()}", f"{number}.{match.end()}")
            if self.show_eol and line:
                ed.tag_add("eol", f"{number}.end-1c", f"{number}.end")
        self.gutter.redraw()

    @staticmethod
    def _string_spans(line):
        spans = []
        i = 0
        while i < len(line):
            if line[i] == '"':
                j = i + 1
                while j < len(line):
                    if line[j] == '"':
                        if j + 1 < len(line) and line[j + 1] == '"':
                            j += 2
                            continue
                        break
                    j += 1
                spans.append((i, min(j + 1, len(line))))
                i = j + 1
            else:
                i += 1
        return spans

    def _tab_key(self, event=None):
        if self._completion is not None:
            return self._accept_selected_completion()
        return None

    def _nav_key(self, delta):
        if self._completion is not None:
            self._completion.move(delta)
            return "break"
        return None

    def _escape_key(self, event=None):
        if self._completion is not None:
            self._close_completion()
            return "break"
        return None

    def _return_key(self, event=None):
        if self._completion is not None:
            return self._accept_selected_completion()
        if not self.auto_indent:
            return None
        line = self.editor.get("insert linestart", "insert lineend")
        indent = re.match(r"[ \t]*", line).group(0)
        if not self.use_tabs:
            indent = indent.replace("\t", " " * self.indent_width)
        extra = ""
        if re.search(r"\b(?:THEN|DO|ELSE|FUNCTION|SUB|FOR|WHILE|SELECT\s+CASE|TYPE|CLASS|INTERFACE|MACRO)\s*(?:'.*)?$", line, re.I):
            extra = "\t" if self.use_tabs else " " * self.indent_width
        if re.match(r"\s*END\s+", line, re.I) and len(indent) >= self.indent_width:
            indent = indent[:-self.indent_width]
        self.editor.insert(tk.INSERT, "\n" + indent + extra)
        self.editor.see(tk.INSERT)
        return "break"

    def _match_brace(self):
        ed = self.editor
        ed.tag_remove("brace", "1.0", tk.END)
        pos = ed.index(tk.INSERT)
        char = ed.get(pos + "-1c", pos)
        if char not in "()[]{}":
            char = ed.get(pos, pos + "+1c")
            pos = pos if char in "()[]{}" else pos + "-1c"
        if char not in "()[]{}":
            return
        pairs = {"(": ")", "[": "]", "{": "}", ")": "(", "]": "[", "}": "{"}
        target = pairs[char]
        forward = char in "([{"
        step = "+1c" if forward else "-1c"
        cur = pos + ("+1c" if forward else "-1c")
        depth = 1
        for _ in range(10000):
            if (forward and ed.compare(cur, ">=", tk.END)) or (not forward and ed.compare(cur, "<=", "1.0")):
                return
            c = ed.get(cur)
            if c == char:
                depth += 1
            elif c == target:
                depth -= 1
                if depth == 0:
                    ed.tag_add("brace", pos, pos + "+1c")
                    ed.tag_add("brace", cur, cur + "+1c")
                    return
            cur = cur + step

    def set_font(self, family, size):
        self.font_family = family
        self.font_size = int(size)
        self._configure_tags()
        self.highlight_now()

    def set_theme(self, theme):
        self.theme = theme if theme in THEMES else "Light"
        self._configure_tags()
        self.highlight_now()

    def set_view_options(self, **options):
        for key, value in options.items():
            setattr(self, key, value)
        self.highlight_now()
        self._place_margin()

    def _place_margin(self):
        if self.right_margin and self.right_margin > 0:
            font = tkfont.Font(family=self.font_family, size=self.font_size)
            x = 5 + font.measure("M" * self.right_margin)
            self.margin.place(x=x, y=0, relheight=1.0)
        else:
            self.margin.place_forget()

    def toggle_bookmark(self, line=None):
        line = line or int(self.editor.index(tk.INSERT).split(".")[0])
        if line in self.bookmarks:
            self.bookmarks.remove(line)
        else:
            self.bookmarks.add(line)
        self.gutter.redraw()

    def toggle_breakpoint(self, line=None):
        line = line or int(self.editor.index(tk.INSERT).split(".")[0])
        if line in self.breakpoints:
            self.breakpoints.remove(line)
            self.disabled_breakpoints.discard(line)
        else:
            self.breakpoints.add(line)
        self.gutter.redraw()

    def next_bookmark(self, backwards=False):
        if not self.bookmarks:
            return
        current = int(self.editor.index(tk.INSERT).split(".")[0])
        values = sorted(self.bookmarks, reverse=backwards)
        line = next((x for x in values if (x < current if backwards else x > current)), values[0])
        self.goto_line(line)

    def goto_line(self, line, column=1, token=None):
        line = max(1, min(int(line), int(self.editor.index("end-1c").split(".")[0])))
        col = max(0, int(column or 1) - 1)
        if token:
            text = self.editor.get(f"{line}.0", f"{line}.end")
            found = text.lower().find(token.lower())
            if found >= 0:
                col = found
        index = f"{line}.{col}"
        self.editor.mark_set(tk.INSERT, index)
        self.editor.see(index)
        self.editor.focus_set()
        if token:
            self.editor.tag_remove(tk.SEL, "1.0", tk.END)
            self.editor.tag_add(tk.SEL, index, f"{index}+{len(token)}c")
        self._current_line()

    def mark_error(self, line):
        self.editor.tag_remove("error_line", "1.0", tk.END)
        if line:
            self.editor.tag_add("error_line", f"{line}.0", f"{line}.end+1c")
            self.goto_line(line)

    def find(self, needle, start=None, backwards=False, case=False, whole=False, regex=False):
        if not needle:
            return None
        ed = self.editor
        start = start or ed.index(tk.INSERT)
        flags = 0 if case else re.I
        pattern = needle if regex else re.escape(needle)
        if whole:
            pattern = r"\b(?:" + pattern + r")\b"
        try:
            rx = re.compile(pattern, flags)
        except re.error:
            return None
        if backwards:
            text = ed.get("1.0", start)
            matches = list(rx.finditer(text))
            if not matches:
                return None
            m = matches[-1]
            begin = ed.index("1.0+" + str(m.start()) + "c")
            end = ed.index("1.0+" + str(m.end()) + "c")
        else:
            text = ed.get(start, "end-1c")
            m = rx.search(text)
            if not m:
                return None
            begin = ed.index(start + "+" + str(m.start()) + "c")
            end = ed.index(start + "+" + str(m.end()) + "c")
        ed.tag_remove(tk.SEL, "1.0", tk.END)
        ed.tag_add(tk.SEL, begin, end)
        ed.mark_set(tk.INSERT, end if not backwards else begin)
        ed.see(begin)
        return begin, end

    def _close_completion(self):
        popup = self._completion
        self._completion = None
        if popup is not None:
            try:
                popup.destroy()
            except tk.TclError:
                pass

    def _popup_alive(self):
        popup = self._completion
        if popup is None:
            return False
        try:
            return bool(popup.winfo_exists())
        except tk.TclError:
            self._completion = None
            return False

    def _accept_selected_completion(self):
        popup = self._completion
        item = popup.selected_item() if popup is not None else None
        if item is None:
            self._close_completion()
            return "break"
        self.accept_completion(item)
        return "break"

    def _update_auto_completion(self):
        if self._setting_text:
            return
        try:
            if self.editor.tag_ranges(tk.SEL):
                self._close_completion()
                return
        except tk.TclError:
            pass
        before = self.editor.get("insert linestart", tk.INSERT)
        if not completion_context_ok(before):
            self._close_completion()
            return
        prefix = completion_prefix(before)
        if len(prefix) < 2:
            self._close_completion()
            return
        items = completion_items(prefix, self.get_text(), limit=200)
        if not items:
            self._close_completion()
            return
        if self._popup_alive():
            self._completion.set_items(items)
        else:
            self._completion = CompletionPopup(self, items)

    def show_completion(self, event=None):
        self._close_completion()
        before = self.editor.get("insert linestart", tk.INSERT)
        if not completion_context_ok(before):
            return "break"
        prefix = completion_prefix(before)
        items = completion_items(prefix, self.get_text(), limit=250)
        if not items:
            return "break"
        self._ignore_space_release = event is not None
        self._completion = CompletionPopup(self, items)
        return "break"

    def accept_completion(self, item):
        if isinstance(item, str):
            item = CompletionItem(item, item)
        self._close_completion()
        before = self.editor.get("insert linestart", tk.INSERT)
        prefix = completion_prefix(before)
        if prefix:
            self.editor.delete(f"insert-{len(prefix)}c", tk.INSERT)
        if item.kind == "snippet":
            indent = re.match(r"[ \t]*", before).group(0)
            text, offset = render_snippet(item.insert, indent)
            start = self.editor.index(tk.INSERT)
            self.editor.insert(tk.INSERT, text)
            self.editor.mark_set(tk.INSERT, self.editor.index(f"{start}+{offset}c"))
        else:
            self.editor.insert(tk.INSERT, item.insert)
        self.editor.focus_set()
        self.editor.see(tk.INSERT)

    def fold_current(self):
        line = int(self.editor.index(tk.INSERT).split(".")[0])
        lines = self.get_text().splitlines()
        start = None
        for i in range(line - 1, -1, -1):
            if BLOCK_START_RE.match(lines[i]):
                start = i + 1
                kind = BLOCK_START_RE.match(lines[i]).group(1).upper()
                break
        if start is None:
            return
        depth = 0
        for i in range(start - 1, len(lines)):
            if BLOCK_START_RE.match(lines[i]):
                depth += 1
            if BLOCK_END_RE.match(lines[i]):
                depth -= 1
                if depth == 0 and i + 1 > start:
                    self._fold(start + 1, i + 1)
                    return

    def _fold(self, first, last):
        self.editor.tag_add("folded", f"{first}.0", f"{last}.end+1c")
        self.folded_ranges.append((first, last))
        self.gutter.redraw()

    def fold_all(self):
        self.unfold_all()
        lines = self.get_text().splitlines()
        for i, line in enumerate(lines):
            if BLOCK_START_RE.match(line):
                self.editor.mark_set(tk.INSERT, f"{i + 1}.0")
                self.fold_current()

    def unfold_all(self):
        self.editor.tag_remove("folded", "1.0", tk.END)
        self.folded_ranges.clear()
        self.gutter.redraw()

    def selected_line_range(self):
        try:
            first = int(self.editor.index(tk.SEL_FIRST).split(".")[0])
            last = int(self.editor.index(tk.SEL_LAST + "-1c").split(".")[0])
        except tk.TclError:
            first = last = int(self.editor.index(tk.INSERT).split(".")[0])
        return first, last

    def transform_lines(self, transform):
        first, last = self.selected_line_range()
        for line in range(first, last + 1):
            old = self.editor.get(f"{line}.0", f"{line}.end")
            new = transform(old)
            if new != old:
                self.editor.delete(f"{line}.0", f"{line}.end")
                self.editor.insert(f"{line}.0", new)

    def indent(self, unindent=False):
        unit = "\t" if self.use_tabs else " " * self.indent_width
        if unindent:
            self.transform_lines(lambda s: s[len(unit):] if s.startswith(unit) else s.lstrip(" \t") if s[:1] in (" ", "\t") else s)
        else:
            self.transform_lines(lambda s: unit + s if s else s)

    def comment(self, uncomment=False):
        if uncomment:
            self.transform_lines(lambda s: re.sub(r"^(\s*)'\s?", r"\1", s))
        else:
            self.transform_lines(lambda s: re.sub(r"^(\s*)", r"\1' ", s))

    def change_case(self, mode):
        try:
            text = self.editor.get(tk.SEL_FIRST, tk.SEL_LAST)
        except tk.TclError:
            return
        new = text.upper() if mode == "upper" else text.lower() if mode == "lower" else text.title()
        self.editor.delete(tk.SEL_FIRST, tk.SEL_LAST)
        self.editor.insert(tk.INSERT, new)

    def format_code(self):
        # Conservative formatter: trim trailing whitespace and normalize block indentation.
        level = 0
        unit = "\t" if self.use_tabs else " " * self.indent_width
        lines = self.get_text().splitlines()
        out = []
        for raw in lines:
            stripped = raw.strip()
            if re.match(r"(?:END\s+|ELSE\b|ELSEIF\b|CASE\b|NEXT\b|LOOP\b|WEND\b)", stripped, re.I):
                level = max(0, level - 1)
            out.append(unit * level + stripped.rstrip() if stripped else "")
            if re.search(r"\b(?:THEN|DO)\s*(?:'.*)?$", stripped, re.I) or re.match(r"(?:FUNCTION|SUB|FOR\b(?!.*\bNEXT\b)|WHILE|SELECT\s+CASE|TYPE|UNION|CLASS|INTERFACE|MACRO)\b", stripped, re.I):
                level += 1
            if re.match(r"(?:ELSE|ELSEIF|CASE)\b", stripped, re.I):
                level += 1
        self.set_text("\n".join(out) + ("\n" if self.get_text().endswith("\n") else ""), mark_modified=True)
