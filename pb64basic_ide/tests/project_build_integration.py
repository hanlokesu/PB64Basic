"""Compile every source in a project for x64, i686 and original PB/Win."""
from __future__ import annotations

import sys
import tempfile
import time
import traceback
import tkinter as tk
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from pb64basic_ide.app import PB64BasicIDE

try:
    from tkinterdnd2 import TkinterDnD
    root = TkinterDnD.Tk()
except ImportError:
    root = tk.Tk()

app = PB64BasicIDE(root)
app.settings["RestoreSession"] = "0"
workspace = tempfile.TemporaryDirectory(prefix="pb64basic_ide-project-build-")
folder = Path(workspace.name)
sources = []
for stem in ("alpha", "beta"):
    source = folder / f"{stem}.bas"
    source.write_bytes(("#COMPILE EXE\r\nFUNCTION PBMAIN() AS LONG\r\n"
                        "    FUNCTION = 0\r\nEND FUNCTION\r\n").encode("ascii"))
    sources.append(str(source))
app.project = {"name": "Batch integration", "files": sources}
app.project_path = str(folder / "batch.pbproj")
started = time.monotonic()


def finish(code):
    if code:
        app.build_manager.stop()
    if app._debug_listener:
        app._debug_listener.close()
    root.destroy()
    workspace.cleanup()
    raise SystemExit(code)


def poll():
    try:
        if not app.build_manager.busy and not hasattr(app, "_project_build_queue"):
            text = app.output.get("1.0", tk.END)
            assert text.count("BUILD OK:") == 6, text
            assert "BUILD FAILED" not in text and "BUILD ERROR" not in text, text
            assert "PROJECT BUILD FINISHED: 6/6 succeeded" in text, text
            for source in sources:
                assert Path(source).with_suffix(".exe").is_file()
            print("PROJECT_BUILD_GUI_OK x64=2 x86=2 pbwin=2", flush=True)
            finish(0)
            return
        if time.monotonic() - started > 180:
            raise TimeoutError(app.output.get("1.0", tk.END))
        root.after(150, poll)
    except Exception:
        traceback.print_exc()
        finish(1)


root.after(200, app.compile_project_all)
root.after(300, poll)
root.mainloop()
