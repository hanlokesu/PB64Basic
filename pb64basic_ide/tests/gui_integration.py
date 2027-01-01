"""Real Tk integration smoke; exits automatically and never prompts for save."""
from __future__ import annotations

import tempfile
import traceback
from pathlib import Path
import sys
import tkinter as tk

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from pb64basic_ide.app import PB64BasicIDE
from pb64basic_ide.dialogs import FindInFilesWindow, SettingsDialog

try:
    from tkinterdnd2 import TkinterDnD
    root = TkinterDnD.Tk()
except ImportError:
    root = tk.Tk()

app = PB64BasicIDE(root)
app.settings["RestoreSession"] = "0"
failures = []


def finish(code=0):
    for tab in app.tabs():
        tab.modified = False
    if app._debug_listener:
        app._debug_listener.close()
    root.destroy()
    raise SystemExit(code)


def guarded(function):
    try:
        function()
    except Exception:
        failures.append(traceback.format_exc())
        traceback.print_exc()
        finish(1)


def run():
    tab = app.add_tab(content="FUNCTION PBMAIN() AS LONG\n    PRINT \"GUI_TEST\"\nEND FUNCTION\n")
    app.notebook.select(tab)
    tab.editor.mark_set(tk.INSERT, "2.4")
    tab.toggle_bookmark(2)
    assert 2 in tab.bookmarks
    tab.toggle_breakpoint(2)
    assert 2 in tab.breakpoints
    tab.fold_all()
    assert tab.folded_ranges
    tab.unfold_all()
    assert not tab.folded_ranges

    app.toggle_split()
    assert app.split_widget is not None
    app.split_widget.insert(tk.END, "' PEER_EDIT\n")
    assert "PEER_EDIT" in tab.get_text()
    app.toggle_split(tk.HORIZONTAL)
    assert app.split_widget is not None and app._split_orient == tk.HORIZONTAL
    app.close_split()
    assert app.split_widget is None and app.notebook.winfo_manager()

    options = SettingsDialog(app)
    options.update_idletasks()
    assert "Pb64Exe" in options.vars and "AndroidNdk" in options.vars
    options.destroy()

    search_folder = tempfile.TemporaryDirectory()
    folder = Path(search_folder.name)
    (folder / "one.bas").write_text("PRINT \"GUI_SEARCH_NEEDLE\"\n", encoding="ascii")
    (folder / "two.inc").write_text("' GUI_SEARCH_NEEDLE\n", encoding="ascii")
    finder = FindInFilesWindow(app)
    finder.folder.set(str(folder))
    finder.needle.set("GUI_SEARCH_NEEDLE")
    finder.start()
    app._test_search = (finder, search_folder)
    root.after(100, check_search)


def check_search():
    finder, search_folder = app._test_search
    if finder._worker and finder._worker.is_alive():
        root.after(100, check_search)
        return
    assert len(finder.tree.get_children()) == 2
    finder.close()
    search_folder.cleanup()

    designer = app.open_designer()
    control = designer.add_control(20, 20)
    assert control["name"] == "cmd1"
    designer.property_vars["text"].set("Run")
    designer.apply_properties()
    assert designer.selected["text"] == "Run"
    designer.undo()
    assert designer.design["controls"][0]["text"] == "Button"
    designer.redo()
    assert designer.design["controls"][0]["text"] == "Run"
    with tempfile.TemporaryDirectory() as design_folder:
        designer.filename = str(Path(design_folder) / "gui-test.pbdesign")
        designer.save_design()
        assert Path(designer.filename).is_file()
    designer_module = __import__("pb64basic_ide.designer", fromlist=["generate_ddt"])
    source = designer_module.generate_ddt(designer.design)
    assert "CONTROL ADD BUTTON" in source and "%IDC_CMD1" in source
    designer.dirty = True
    original_prompt = designer_module.messagebox.askyesnocancel
    try:
        designer_module.messagebox.askyesnocancel = lambda *args, **kwargs: None
        designer.close()
        assert designer.winfo_exists(), "Cancel must keep an unsaved design open"
        designer_module.messagebox.askyesnocancel = lambda *args, **kwargs: False
        designer.close()
        assert not designer.winfo_exists(), "Discard must close the design"
    finally:
        designer_module.messagebox.askyesnocancel = original_prompt
    print("GUI_INTEGRATION_OK", flush=True)
    finish(0)


root.after(150, lambda: guarded(run))
root.mainloop()
