"""Exercise the real IDE build/run/Output/input pipeline for x64 and i686."""
from __future__ import annotations

import os
import sys
import time
import traceback
import tkinter as tk
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from pb64basic_ide.app import PB64BasicIDE

ROOT = Path(os.environ.get(
    "PB64BasicIDE_VALIDATION_DIR",
    str(Path(__file__).resolve().parents[4] / "pb64basic_ide_validation"),
))
if not ROOT.is_dir():
    raise SystemExit("Set PB64BasicIDE_VALIDATION_DIR to the IDE validation fixture directory")
try:
    from tkinterdnd2 import TkinterDnD
    root = TkinterDnD.Tk()
except ImportError:
    root = tk.Tk()
app = PB64BasicIDE(root)
app.settings["RestoreSession"] = "0"
app.settings["Pb64Runtime"] = str(ROOT / "pb_runtime_x64.obj")
app.settings["Pb64RuntimeX86"] = str(ROOT / "pb_runtime_x86.obj")
app.build_manager.update_settings(app.settings)
app.open_file(str(ROOT / "interactive.bas"))
state = {"target": "x64", "sent": False, "started": 0.0, "reported": 0.0}


def finish(code):
    if code:
        app.build_manager.stop()
    for tab in app.tabs():
        tab.modified = False
    if app._debug_listener:
        app._debug_listener.close()
    root.destroy()
    raise SystemExit(code)


def clear_output():
    app.output.configure(state=tk.NORMAL)
    app.output.delete("1.0", tk.END)
    app.output.configure(state=tk.DISABLED)


def start_target(target):
    now = time.monotonic()
    state.update(target=target, sent=False, started=now, reported=now)
    print(f"GUI_BUILD_START {target}", flush=True)
    clear_output()
    app.compile_target(target, run_after=True)


def poll():
    try:
        text = app.output.get("1.0", tk.END)
        target = state["target"]
        if "Name?" in text and not state["sent"]:
            state["sent"] = True
            print(f"GUI_SEND_INPUT {target}", flush=True)
            app.program_input.insert(0, "Han")
            app.send_program_input()
        if "RUN EXIT:" in text:
            assert "READYName?" in text.replace("\r", "").replace("\n", "") or "READY" in text
            assert "PROGRAM: HELLO  Han" in text or "PROGRAM: HELLO Han" in text, text
            assert "RUN EXIT: 0" in text, text
            print(f"GUI_BUILD_RUN_INPUT_OK {target}", flush=True)
            if target == "x64":
                root.after(150, lambda: start_target("x86"))
                root.after(250, poll)
            else:
                finish(0)
            return
        now = time.monotonic()
        if now - state["reported"] >= 5:
            state["reported"] = now
            print(f"GUI_WAIT {target} {now - state['started']:.1f}s: {text[-500:]!r}", flush=True)
        if now - state["started"] > 60:
            raise TimeoutError(text)
        root.after(100, poll)
    except Exception:
        traceback.print_exc()
        finish(1)


root.after(200, lambda: start_target("x64"))
root.after(250, poll)
root.mainloop()
