"""Per-user Windows shell integration; never requires administrator rights."""
from __future__ import annotations

import os
import subprocess
import sys
import winreg
from pathlib import Path

SUPPORTED_EXTENSIONS = (".bas", ".inc", ".pb", ".pba", ".pbproj")
BACKUP_KEY = r"Software\PB64Basic\IDE\Associations"


def executable_command(exe: str, arguments=None) -> str:
    base = subprocess.list2cmdline([str(Path(exe).resolve())] + list(arguments or []))
    return base + ' "%1"'


def _delete_tree(root, path):
    try:
        with winreg.OpenKey(root, path, 0, winreg.KEY_READ | winreg.KEY_WRITE) as key:
            while True:
                try:
                    child = winreg.EnumKey(key, 0)
                except OSError:
                    break
                _delete_tree(root, path + "\\" + child)
        winreg.DeleteKey(root, path)
    except FileNotFoundError:
        pass


def association_status(extensions=SUPPORTED_EXTENSIONS):
    result = {}
    for ext in extensions:
        progid = "PB64BasicIDE" + ext.lower()
        try:
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Software\\Classes\\" + ext) as key:
                current, _ = winreg.QueryValueEx(key, "")
            result[ext] = current.lower() == progid.lower()
        except OSError:
            result[ext] = False
    return result


def register_file_associations(exe, extensions=SUPPORTED_EXTENSIONS, arguments=None):
    if not Path(exe).is_file():
        raise FileNotFoundError(exe)
    written = []
    for ext in extensions:
        if ext not in SUPPORTED_EXTENSIONS:
            raise ValueError("Unsupported source extension: " + ext)
        ext = ext.lower()
        progid = "PB64BasicIDE" + ext
        ext_key_path = "Software\\Classes\\" + ext
        previous = None
        try:
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, ext_key_path) as key:
                previous, _ = winreg.QueryValueEx(key, "")
        except OSError:
            pass
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, BACKUP_KEY) as backup:
            try:
                winreg.QueryValueEx(backup, ext)
                has_backup = True
            except OSError:
                has_backup = False
            # Re-running registration must not replace the original association
            # with our own ProgID, otherwise unregister would restore a dangling ID.
            if not has_backup or (previous or "").lower() != progid.lower():
                winreg.SetValueEx(backup, ext, 0, winreg.REG_SZ, previous or "")
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, ext_key_path) as key:
            winreg.SetValueEx(key, "", 0, winreg.REG_SZ, progid)
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, "Software\\Classes\\" + progid) as key:
            winreg.SetValueEx(key, "", 0, winreg.REG_SZ, "PowerBASIC source (" + ext + ")")
            with winreg.CreateKey(key, "DefaultIcon") as icon:
                winreg.SetValueEx(icon, "", 0, winreg.REG_SZ, str(Path(exe).resolve()) + ",0")
            with winreg.CreateKey(key, r"shell\open\command") as command:
                winreg.SetValueEx(command, "", 0, winreg.REG_SZ, executable_command(exe, arguments))
        written.append(ext)
    _notify_shell()
    return written


def unregister_file_associations(extensions=SUPPORTED_EXTENSIONS):
    restored = []
    for ext in extensions:
        ext = ext.lower()
        progid = "PB64BasicIDE" + ext
        try:
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, BACKUP_KEY) as backup:
                previous, _ = winreg.QueryValueEx(backup, ext)
        except OSError:
            previous = ""
        # Do not overwrite another application's later association change.
        try:
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Software\\Classes\\" + ext, 0,
                                winreg.KEY_READ | winreg.KEY_SET_VALUE) as key:
                current, _ = winreg.QueryValueEx(key, "")
                if current.lower() != progid.lower():
                    continue
                if previous:
                    winreg.SetValueEx(key, "", 0, winreg.REG_SZ, previous)
                else:
                    winreg.DeleteValue(key, "")
        except OSError:
            pass
        _delete_tree(winreg.HKEY_CURRENT_USER, "Software\\Classes\\" + progid)
        restored.append(ext)
    _notify_shell()
    return restored


def _notify_shell():
    try:
        import ctypes
        ctypes.windll.shell32.SHChangeNotify(0x08000000, 0, None, None)  # SHCNE_ASSOCCHANGED
    except Exception:
        pass
