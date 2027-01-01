"""Background compiler pipelines for PB64Basic IDE."""
from __future__ import annotations

import hashlib
import os
import queue
import re
import shutil
import subprocess
import tempfile
import threading
import time
from dataclasses import dataclass
from pathlib import Path

from .core import first_compile_error, output_has_error, output_path_for, read_text

CREATE_NO_WINDOW = 0x08000000
CREATE_NEW_PROCESS_GROUP = 0x00000200


@dataclass
class BuildResult:
    success: bool
    target: str
    source: str
    output: str
    lines: list[str]
    returncode: int
    error: object = None
    run_after: bool = False


class BuildManager:
    def __init__(self, settings, on_line, on_done):
        self.settings = settings
        self.on_line = on_line
        self.on_done = on_done
        self.process = None
        self.run_process = None
        self.cancelled = False
        self.busy = False
        self.last_outputs = {}
        self.lock = threading.Lock()

    def update_settings(self, settings):
        self.settings = settings

    def _emit(self, line):
        self.on_line(str(line).rstrip("\r\n"))

    def _run(self, argv, cwd, lines, env=None, timeout=None):
        display = subprocess.list2cmdline([str(x) for x in argv])
        self._emit("CMD: " + display)
        with self.lock:
            if self.cancelled:
                raise RuntimeError("Build cancelled")
            self.process = subprocess.Popen(
                [str(x) for x in argv], cwd=str(cwd), stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT, text=True, encoding="gbk", errors="replace",
                bufsize=1, env=env, creationflags=CREATE_NO_WINDOW | CREATE_NEW_PROCESS_GROUP)
            proc = self.process
        try:
            for line in proc.stdout:
                line = line.rstrip("\r\n")
                lines.append(line)
                self._emit(line)
            return proc.wait(timeout=timeout)
        finally:
            if proc.stdout:
                proc.stdout.close()
            with self.lock:
                if self.process is proc:
                    self.process = None

    def _env(self):
        env = os.environ.copy()
        llvm = r"C:\Program Files\LLVM\bin"
        if Path(llvm).is_dir():
            env["PATH"] = llvm + os.pathsep + env.get("PATH", "")
        env["PB64_NO_PAUSE"] = "1"
        return env

    def start(self, source, target="x64", run_after=False, extra_args=None):
        with self.lock:
            if self.busy:
                self._emit("A build is already running. Stop it before starting another.")
                return False
            self.busy = True
            self.cancelled = False
        thread = threading.Thread(target=self._build_entry, args=(source, target, run_after, list(extra_args or [])), daemon=True)
        thread.start()
        return True

    def _build_entry(self, source, target, run_after, extra_args=None):
        lines = []
        output = ""
        rc = -1
        try:
            self._emit("=" * 72)
            self._emit(f"BUILD {target} | {time.strftime('%H:%M:%S')} | {source}")
            output, rc = self._build(source, target, lines, extra_args or [])
            error = first_compile_error(lines) if (rc or output_has_error(lines)) else None
            exists = bool(output) and Path(output).is_file()
            if target.startswith("android"):
                exists = exists or any("apk" in line.lower() and ("done" in line.lower() or "output" in line.lower()) for line in lines)
            success = rc == 0 and exists and not output_has_error(lines)
            if success:
                self.last_outputs[target] = output
                self._emit(f"BUILD OK: {output}")
            else:
                self._emit(f"BUILD FAILED: exit={rc}; output={output or '(not produced)'}")
            self.on_done(BuildResult(success, target, source, output, lines, rc, error, run_after))
        except Exception as exc:
            lines.append(str(exc))
            self._emit("BUILD ERROR: " + str(exc))
            self.on_done(BuildResult(False, target, source, output, lines, rc,
                                     first_compile_error(lines), run_after))
        finally:
            with self.lock:
                self.busy = False
                self.process = None

    def _build(self, source, target, lines, extra_args=None):
        source = str(Path(source).resolve())
        text, _, _ = read_text(source)
        if target in ("x64", "x86"):
            return self._build_pb64(source, target, text, lines, extra_args)
        if target == "pbwin":
            return self._build_pbwin(source, text, lines, extra_args)
        if target == "pbx":
            return self._build_pbx(source, text, lines, extra_args)
        if target.startswith("android"):
            return self._build_android(source, target, lines)
        raise ValueError("Unknown build target: " + target)

    def _build_pb64(self, source, target, text, lines, extra_args=None):
        exe = self.settings.get("Pb64Wrapper") or self.settings.get("Pb64Exe")
        if not exe or not Path(exe).is_file():
            raise FileNotFoundError("PB64Basic compiler not found. Configure Compilers > Paths.")
        cwd = self.settings.get("Pb64Cwd") or str(Path(exe).parent)
        runtime_key = "Pb64Runtime" if target == "x64" else "Pb64RuntimeX86"
        runtime = self.settings.get(runtime_key) or str(Path(cwd) / Path("pb_runtime_x64.obj" if target == "x64" else "pb_runtime_x86.obj"))
        if not Path(runtime).is_file() and not os.path.isabs(runtime):
            runtime = str(Path(cwd) / runtime)
        output = output_path_for(source, target, text)
        self._remove_stale(output)
        build_source = source
        include_dirs = [str(Path(source).parent)]
        if target == "x64" and self.settings.get("Pb64PortEnabled", "1") != "0":
            port_tool = self.settings.get("Pb64PortTool", "")
            if not port_tool or not Path(port_tool).is_file():
                raise FileNotFoundError("The x64 ABI port tool is missing; refusing an unsafe unported x64 build.")
            digest = hashlib.sha256(os.path.normcase(source).encode("utf-8")).hexdigest()[:8]
            port_dir = Path(tempfile.gettempdir()) / "pb64_port" / (Path(source).stem + "_" + digest)
            if port_dir.exists():
                shutil.rmtree(port_dir)
            port_dir.mkdir(parents=True)
            self._run([port_tool, "port", source, "--out-dir", str(port_dir)], cwd, lines, self._env())
            candidates = list(port_dir.glob("*.pb64.bas"))
            if not candidates:
                raise RuntimeError("ABI port did not produce a .pb64.bas file")
            build_source = str(candidates[0])
            include_dirs.insert(0, str(port_dir))
            self._emit("PORT: original source unchanged; copy=" + build_source)
        include = self.settings.get("PbwinInc", "")
        if include:
            include_dirs.append(include)
        overlay = Path(cwd) / "include" / "PB64Basic"
        if overlay.is_dir():
            include_dirs.append(str(overlay))
        triple = "x86_64-pc-windows-msvc" if target == "x64" else "i686-pc-windows-msvc"
        is_dll = bool(re.search(r"(?im)^\s*#COMPILE\s+DLL\b", text))
        is_sll = bool(re.search(r"(?im)^\s*#COMPILE\s+SLL\b", text))
        mode = "--dll" if is_dll else "--obj-only" if is_sll else "--exe"
        # SLL archiving is driven by the source directive; --obj-only prevents
        # an unwanted EXE link while PB64Basic still writes the .SLL archive.
        argv = [exe, "build", build_source, "-o", output, mode, "--target", triple, "--runtime-lib", runtime]
        console_directive = re.search(r"(?im)^\s*#CONSOLE\s+(ON|OFF)\b", text)
        needs_console = bool(console_directive and console_directive.group(1).upper() == "ON")
        if not console_directive and re.search(r"(?im)^\s*(?:PRINT|STDOUT|CONSOLE\.PRINT)\b", text):
            needs_console = True
        if needs_console and "--console" not in argv:
            argv.append("--console")
        for directory in dict.fromkeys(include_dirs):
            if directory:
                argv += ["--include-dir", directory]
        argv += list(extra_args or [])
        rc = self._run(argv, cwd, lines, self._env())
        return output, rc

    def _build_pbwin(self, source, text, lines, extra_args=None):
        exe = self.settings.get("PbwinExe", "")
        if not exe or not Path(exe).is_file():
            raise FileNotFoundError("PBWin.exe not found. Install licensed PowerBASIC or configure its path.")
        cwd = self.settings.get("PbwinCwd") or str(Path(exe).parent)
        output = output_path_for(source, "pbwin", text)
        self._remove_stale(output)
        log = str(Path(source).with_suffix(".log"))
        for path in (log, str(Path(source).with_suffix(".lst"))):
            self._remove_stale(path, quiet=True)
        argv = [exe]
        include = self.settings.get("PbwinInc", "")
        if include:
            argv.append("/I" + include)
        argv += list(extra_args or [])
        argv += ["/L", "/Q", source]
        rc = self._run(argv, str(Path(source).parent), lines, self._env())
        # PBWin is a GUI compiler and can return before the output is complete.
        deadline = time.time() + 15
        while time.time() < deadline and not Path(output).is_file() and not Path(log).is_file():
            time.sleep(0.1)
        if Path(log).is_file():
            content, _, _ = read_text(log)
            for line in content.splitlines():
                lines.append(line)
                self._emit("PBWIN: " + line)
        return output, rc

    def _build_pbx(self, source, text, lines, extra_args=None):
        exe = self.settings.get("Pbxb64Exe", "")
        if not exe or not Path(exe).is_file():
            raise FileNotFoundError("PBXB64.exe not found. Configure the optional PBXB64 path.")
        cwd = self.settings.get("Pbxb64Cwd") or str(Path(exe).parent)
        output = output_path_for(source, "pbx", text)
        self._remove_stale(output)
        rc = self._run([exe, "--gui", "-O3"] + list(extra_args or []) + ["-o", output, source], cwd, lines, self._env())
        return output, rc

    def _build_android(self, source, target, lines):
        script = self.settings.get("AndroidBuildScript", "")
        if not script or not Path(script).is_file():
            raise FileNotFoundError("Android build_apk.ps1 is missing from this package.")
        abi = {"android-arm64": "arm64-v8a", "android-x86_64": "x86_64", "android-both": "both", "android-install": "x86_64"}[target]
        out_dir = Path(source).parent / "android-out"
        output = str(out_dir / (Path(source).stem + "-debug.apk"))
        self._remove_stale(output, quiet=True)
        shell = shutil.which("pwsh.exe") or shutil.which("powershell.exe") or "powershell.exe"
        argv = [shell, "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", script,
                "-Source", source, "-Abi", abi, "-OutputDir", str(out_dir)]
        mapping = [("AndroidPb64Exe", "-PB64Basic"), ("AndroidNdk", "-Ndk"), ("AndroidGradle", "-Gradle"),
                   ("AndroidJdk", "-JavaHome"), ("AndroidSdk", "-AndroidSdk"), ("AndroidBaseline", "-RuntimeCache")]
        for key, flag in mapping:
            value = self.settings.get(key, "")
            if value:
                argv += [flag, value]
        if target == "android-install":
            argv += ["-Install", "-Run"]
        rc = self._run(argv, self.settings.get("Pb64Cwd") or str(Path(script).parent), lines, self._env())
        if not Path(output).is_file():
            candidates = sorted(out_dir.glob("*.apk"), key=lambda p: p.stat().st_mtime, reverse=True) if out_dir.is_dir() else []
            if candidates:
                output = str(candidates[0])
        return output, rc

    def _remove_stale(self, output, quiet=False):
        path = Path(output)
        if not path.is_file():
            return
        try:
            path.unlink()
            if not quiet:
                self._emit("Removed stale output: " + str(path))
        except OSError as exc:
            raise RuntimeError(f"Cannot replace {path}. Close the running program first. {exc}")

    def run_file(self, path, args=None, cwd=None):
        if not path or not Path(path).is_file():
            self._emit("Cannot run; file not found: " + str(path))
            return False
        try:
            argv = [str(path)] + list(args or [])
            proc = subprocess.Popen(
                argv, cwd=str(Path(cwd or Path(path).parent)), stdin=subprocess.PIPE,
                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                text=True, encoding="gbk", errors="replace", bufsize=1,
                creationflags=CREATE_NO_WINDOW | CREATE_NEW_PROCESS_GROUP)
            with self.lock:
                self.run_process = proc
            self._emit("RUN: " + subprocess.list2cmdline(argv))
            thread = threading.Thread(target=self._collect_run_output, args=(proc,), daemon=True)
            thread.start()
            return True
        except OSError as exc:
            self._emit("RUN ERROR: " + str(exc))
            return False

    def _collect_run_output(self, proc):
        chunks = queue.Queue()

        def reader():
            try:
                stream = getattr(proc.stdout, "buffer", proc.stdout)
                while True:
                    data = stream.read1(4096) if hasattr(stream, "read1") else stream.read(4096)
                    if not data:
                        break
                    if isinstance(data, bytes):
                        data = data.decode("gbk", errors="replace")
                    chunks.put(data)
            except (OSError, ValueError) as exc:
                chunks.put("\n[output reader: " + str(exc) + "]\n")
            finally:
                chunks.put(None)

        thread = threading.Thread(target=reader, daemon=True)
        thread.start()
        pending = ""
        try:
            while True:
                try:
                    data = chunks.get(timeout=0.15)
                except queue.Empty:
                    # A prompt such as INPUT "Name? " has no newline.  Flush it
                    # after a short idle period instead of hiding it until exit.
                    if pending:
                        self._emit("PROGRAM: " + pending.rstrip("\r\n"))
                        pending = ""
                    if not thread.is_alive():
                        break
                    continue
                if data is None:
                    break
                pending += data
                while "\n" in pending:
                    line, pending = pending.split("\n", 1)
                    self._emit("PROGRAM: " + line.rstrip("\r"))
            if pending:
                self._emit("PROGRAM: " + pending.rstrip("\r\n"))
            rc = proc.wait()
            self._emit(f"RUN EXIT: {rc}")
        except (OSError, ValueError) as exc:
            self._emit("RUN OUTPUT ERROR: " + str(exc))
        finally:
            if proc.stdout:
                proc.stdout.close()
            if proc.stdin:
                proc.stdin.close()
            with self.lock:
                if self.run_process is proc:
                    self.run_process = None

    def send_input(self, text):
        with self.lock:
            proc = self.run_process
        if not proc or proc.poll() is not None or not proc.stdin:
            self._emit("INPUT ERROR: no running program is accepting input")
            return False
        try:
            proc.stdin.write(str(text) + "\n")
            proc.stdin.flush()
            self._emit("INPUT: " + str(text))
            return True
        except (OSError, ValueError) as exc:
            self._emit("INPUT ERROR: " + str(exc))
            return False

    def stop(self):
        self.cancelled = True
        for proc in (self.process, self.run_process):
            if proc and proc.poll() is None:
                try:
                    subprocess.run(["taskkill", "/PID", str(proc.pid), "/T", "/F"],
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                                   creationflags=CREATE_NO_WINDOW, timeout=5)
                    self._emit(f"Stopped process tree {proc.pid}")
                except (OSError, subprocess.SubprocessError) as exc:
                    self._emit("Stop failed: " + str(exc))
        self.run_process = None
