# -*- coding: utf-8 -*-
"""PB64Basic x64 one-click port + build (windowed, no console).

Double-click this file (opened by pythonw.exe) to start.
You can also drag a .bas file onto this file or its shortcut.

Command line (debug only):
    python pbabi64_gui.pyw --cli <bas> [outdir] [--run]
"""
import os
import re
import sys
import subprocess
import threading
import tkinter as tk
from tkinter import filedialog, messagebox, ttk
from tkinter.scrolledtext import ScrolledText

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOL = os.path.join(BASE, "tools", "pbabi64.py")
PB64 = os.path.join(BASE, "PB64Basic.exe")
if not os.path.exists(PB64):
    PB64 = os.path.join(BASE, "target", "release", "PB64Basic.exe")
RT = os.path.join(BASE, "pb_runtime_x64.obj")
INC_DIR = r"C:\PBWin10\WINAPI"
NO_WINDOW = 0x08000000 if os.name == "nt" else 0


def find_local_include(bas_path):
    """Only accept an .inc that exists next to the .bas; never treat system includes as GDI+."""
    try:
        text = open(bas_path, "r", encoding="latin-1").read()
    except Exception:
        return None
    for m in re.finditer(r'#INCLUDE\s+"([^"]+\.inc)"', text, re.I):
        name = m.group(1)
        cand = os.path.join(os.path.dirname(bas_path), name)
        if os.path.isfile(cand):
            return cand
    return None


def run_cmd(cmd):
    p = subprocess.run(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8",
        errors="replace",
        creationflags=NO_WINDOW,
    )
    return p.returncode, p.stdout or ""


def parse_port_report(report_path):
    """Parse the pbabi64 port report into change/keep/mixed details."""
    if not os.path.isfile(report_path):
        return None
    info = {"changes": [], "pads": [], "change": 0, "keep": 0, "mixed": 0,
            "report": report_path}
    section = ""
    rx_dec = re.compile(r"^\s+(CHANGE|KEEP|MIXED)\s+L(\d+)\s+(\S+)\s+(.*)$")
    try:
        with open(report_path, "r", encoding="utf-8", errors="replace") as fh:
            for raw in fh:
                line = raw.rstrip("\r\n")
                m = re.match(r"^==\s+(.*?)\s+==$", line)
                if m:
                    section = m.group(1)
                    continue
                m = rx_dec.match(line)
                if m:
                    action, lineno, symbol, rule = m.groups()
                    if action == "CHANGE":
                        info["changes"].append({
                            "file": section,
                            "line": int(lineno),
                            "symbol": symbol,
                            "rule": rule,
                        })
                    continue
                m = re.match(r"^summary:\s+change=(\d+)\s+keep=(\d+)\s+mixed=(\d+)$", line)
                if m:
                    info["change"], info["keep"], info["mixed"] = (int(x) for x in m.groups())
                    continue
                m = re.match(r"^\s+INSERT\s+(\S+)\s+before\s+L(\d+):\s+(\S+)\s+AS\s+DWORD$", line)
                if m:
                    info["pads"].append({
                        "file": m.group(1),
                        "line": int(m.group(2)),
                        "name": m.group(3),
                    })
    except OSError as exc:
        info["error"] = str(exc)
    return info


def format_port_details(report_path):
    """Turn the port report into readable log lines."""
    info = parse_port_report(report_path)
    if info is None:
        return "[PORT] Port report not found: " + report_path, None
    lines = []
    changes = info["changes"]
    count = info["change"]
    if count > 0:
        lines.append("[PORT] Auto-changed %d declaration(s) "
                     "(line numbers refer to the original file; "
                     "the original is untouched; changes are in the copy):" % count)
        for it in changes:
            lines.append("  - %s L%d  %s  AS DWORD -> AS QUAD  (%s)"
                         % (it["file"], it["line"], it["symbol"], it["rule"]))
        if len(changes) != count:
            lines.append("  [WARN] Report summary=%d, detail=%d; check the report."
                         % (count, len(changes)))
    else:
        lines.append("[PORT] No declarations need changing (change=0); "
                     "the copy is equivalent to the original.")
    if info["mixed"]:
        lines.append("[PORT][WARN] %d MIXED line(s) were not auto-changed; "
                     "review the report manually." % info["mixed"])
    for p in info["pads"]:
        lines.append("[PORT] Struct alignment patch: insert %s AS DWORD before %s L%d"
                     % (p["name"], p["file"], p["line"]))
    lines.append("[PORT] Summary: change=%d keep=%d mixed=%d"
                 % (info["change"], info["keep"], info["mixed"]))
    lines.append("[PORT] Detailed report: " + report_path)
    return "\n".join(lines), info


def format_port_brief(info):
    """One-line summary after build so the full list does not scroll out of view."""
    if not info:
        return "[PORT] No port report for this run."
    n = info.get("change", 0)
    if n == 0:
        return "[PORT] No declarations changed (change=0)."
    items = info.get("changes", [])
    names = ["%s L%d %s" % (it["file"], it["line"], it["symbol"]) for it in items]
    if len(names) > 8:
        shown = "; ".join(names[:8]) + "; ... %d more" % (len(names) - 8)
    else:
        shown = "; ".join(names)
    return "[PORT] Changed %d declaration(s): %s (full report: %s)" % (
        n, shown, info.get("report", ""))


def pipeline(bas_path, out_dir, do_run, log):
    bas_path = os.path.abspath(bas_path)
    if not os.path.isfile(bas_path):
        log("BAS not found: " + bas_path)
        return False, None, None
    for label, path in (("tool", TOOL), ("compiler", PB64), ("runtime", RT)):
        if not os.path.isfile(path):
            log("Missing %s: %s" % (label, path))
            return False, None, None

    os.makedirs(out_dir, exist_ok=True)
    inc = find_local_include(bas_path)

    cmd = [sys.executable, TOOL, "port", bas_path, "--out-dir", out_dir]
    if inc:
        cmd += ["--include", inc]
        log("Detected local include: " + inc)
    log("$ " + " ".join(('"%s"' % c) if " " in c else c for c in cmd))
    rc, out = run_cmd(cmd)
    log(out.rstrip())
    if rc != 0:
        log("port failed, exit=%d" % rc)
        return False, None, None

    stem, ext = os.path.splitext(os.path.basename(bas_path))
    report = os.path.join(out_dir, stem + ".abi64-report.txt")
    details, port_info = format_port_details(report)
    log(details)
    ported = os.path.join(out_dir, stem + ".pb64" + ext)
    if not os.path.isfile(ported):
        log("Not generated: " + ported)
        return False, None, None

    exe = os.path.join(out_dir, stem + "_x64.exe")
    cmd = [
        PB64, "build", ported, "-o", exe, "--exe",
        "--target", "x86_64-pc-windows-msvc",
        "--runtime-lib", RT,
        "--include-dir", INC_DIR,
        "--include-dir", os.path.dirname(bas_path),
    ]
    log("$ " + " ".join(('"%s"' % c) if " " in c else c for c in cmd))
    rc, out = run_cmd(cmd)
    log(out.rstrip())
    if rc != 0 or not os.path.isfile(exe):
        log("build failed, exit=%d" % rc)
        return False, exe, None

    log(format_port_brief(port_info))
    log("Build succeeded: " + exe)
    if do_run:
        try:
            os.startfile(exe)
            log("Started: " + exe)
        except Exception as exc:
            log("Launch failed: " + str(exc))
    return True, exe, port_info


class App:
    def __init__(self, root):
        self.root = root
        root.title("PB64Basic x64 Port + Build")
        root.geometry("880x640")
        root.minsize(720, 480)
        try:
            ttk.Style().theme_use("vista")
        except Exception:
            pass

        frm = ttk.Frame(root, padding=12)
        frm.pack(fill="both", expand=True)
        frm.columnconfigure(1, weight=1)
        frm.rowconfigure(4, weight=1)

        ui_font = ("Microsoft YaHei UI", 10)
        log_font = ("Consolas", 9)

        ttk.Label(frm, text="BAS file", font=ui_font).grid(row=0, column=0, sticky="w", pady=4)
        self.bas_var = tk.StringVar()
        ttk.Entry(frm, textvariable=self.bas_var, font=ui_font).grid(row=0, column=1, sticky="we", padx=6)
        ttk.Button(frm, text="Browse...", command=self.pick_bas).grid(row=0, column=2, sticky="e")

        ttk.Label(frm, text="Output folder", font=ui_font).grid(row=1, column=0, sticky="w", pady=4)
        self.out_var = tk.StringVar()
        ttk.Entry(frm, textvariable=self.out_var, font=ui_font).grid(row=1, column=1, sticky="we", padx=6)
        ttk.Button(frm, text="Browse...", command=self.pick_out).grid(row=1, column=2, sticky="e")

        self.inc_var = tk.StringVar(value="Local include: not detected")
        ttk.Label(frm, textvariable=self.inc_var, font=("Microsoft YaHei UI", 9), foreground="#555").grid(
            row=2, column=0, columnspan=2, sticky="w", pady=(2, 4)
        )
        self.run_var = tk.BooleanVar(value=True)
        ttk.Checkbutton(frm, text="Run after successful build", variable=self.run_var).grid(row=2, column=2, sticky="e")

        self.btn = ttk.Button(frm, text="Start Port + Build", command=self.start)
        self.btn.grid(row=3, column=0, columnspan=3, sticky="we", pady=(2, 8), ipady=6)

        self.txt = ScrolledText(frm, font=log_font, wrap="word", state="disabled", height=22)
        self.txt.grid(row=4, column=0, columnspan=3, sticky="nsew")

        self.status = tk.StringVar(value="Ready")
        ttk.Label(frm, textvariable=self.status, font=("Microsoft YaHei UI", 9)).grid(
            row=5, column=0, columnspan=3, sticky="w", pady=(6, 0)
        )

    def append_log(self, msg):
        self.txt.configure(state="normal")
        self.txt.insert("end", msg + "\n")
        self.txt.configure(state="disabled")
        self.txt.update_idletasks()
        self.txt.see("end")
        self.txt.yview_moveto(1.0)

    def log_threadsafe(self, msg):
        self.root.after(0, self.append_log, msg)

    def load_bas(self, path):
        self.bas_var.set(path)
        self.out_var.set(os.path.join(os.path.dirname(path), "pb64_build"))
        inc = find_local_include(path)
        self.inc_var.set("Local include: " + (inc if inc else "none (system includes only)"))

    def pick_bas(self):
        path = filedialog.askopenfilename(
            title="Select a BAS file to port",
            filetypes=[("PowerBASIC", "*.bas"), ("All files", "*.*")],
        )
        if path:
            self.load_bas(path)

    def pick_out(self):
        path = filedialog.askdirectory(title="Select output folder")
        if path:
            self.out_var.set(path)

    def start(self):
        bas = self.bas_var.get().strip()
        if not bas or not os.path.isfile(bas):
            messagebox.showwarning("Notice", "Please select an existing .bas file first.")
            return
        out = self.out_var.get().strip() or os.path.join(os.path.dirname(bas), "pb64_build")
        self.btn.configure(state="disabled")
        self.txt.configure(state="normal")
        self.txt.delete("1.0", "end")
        self.txt.configure(state="disabled")
        self.status.set("Working...")
        t = threading.Thread(target=self.worker, args=(bas, out, self.run_var.get()), daemon=True)
        t.start()

    def worker(self, bas, out, do_run):
        ok, exe, port_info = pipeline(bas, out, do_run, self.log_threadsafe)
        self.root.after(0, self.done, ok, exe, port_info)

    def done(self, ok, exe, port_info=None):
        self.btn.configure(state="normal")
        if ok:
            if port_info:
                n = port_info.get("change", 0)
                self.status.set("Success (port changed %d)" % n)
            else:
                self.status.set("Success")
            # No modal popup on success: it blocks the log from scrolling to the end.
        else:
            self.status.set("Failed")
            messagebox.showerror("Failed", "Not completed. Check the log below.")


def main():
    argv = sys.argv[1:]
    if argv and argv[0] == "--cli":
        argv = argv[1:]
        do_run = "--run" in argv
        argv = [a for a in argv if a != "--run"]
        if not argv:
            print("usage: pbabi64_gui.pyw --cli <bas> [outdir] [--run]")
            return 2
        bas = argv[0]
        outdir = argv[1] if len(argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(bas)), "pb64_build")
        ok, exe, _ = pipeline(bas, outdir, do_run, print)
        return 0 if ok else 1

    root = tk.Tk()
    app = App(root)
    if argv and os.path.isfile(argv[0]):
        app.load_bas(argv[0])
    root.mainloop()
    return 0


if __name__ == "__main__":
    sys.exit(main())
