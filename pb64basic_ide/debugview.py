"""Small Windows OutputDebugString listener used by the IDE debug viewer.

The protocol is the public DBWIN shared-memory convention: a process id followed
by a 4096-byte message buffer.  No third-party debugger or redistribution is
required.  Only one system-wide DBWIN listener should run at a time.
"""
from __future__ import annotations

import ctypes
from ctypes import wintypes
import queue
import threading


class DebugStringListener:
    def __init__(self):
        self.messages = queue.Queue()
        self._stop = threading.Event()
        self._thread = None
        self._handles = []
        self.error = ""

    def start(self):
        if self._thread and self._thread.is_alive():
            return True
        try:
            self._open_protocol()
        except OSError as exc:
            self.error = str(exc)
            self.close()
            return False
        self._stop.clear()
        self._thread = threading.Thread(target=self._listen, name="PB64BasicIDE-DBWIN", daemon=True)
        self._thread.start()
        return True

    def _handle(self, value):
        if not value or value == ctypes.c_void_p(-1).value:
            raise ctypes.WinError(ctypes.get_last_error())
        self._handles.append(value)
        return value

    def _event(self, kernel32, name, create=False):
        function = kernel32.CreateEventW if create else kernel32.OpenEventW
        access = 0x001F0003 if create else 0x0002 | 0x00100000
        if create:
            value = function(None, False, False, name)
        else:
            value = function(access, False, name)
        return self._handle(value)

    def _open_protocol(self):
        if not hasattr(ctypes, "windll"):
            raise OSError("OutputDebugString capture is available on Windows only.")
        k = ctypes.WinDLL("kernel32", use_last_error=True)
        k.OpenEventW.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.LPCWSTR]
        k.OpenEventW.restype = wintypes.HANDLE
        k.CreateEventW.argtypes = [wintypes.LPVOID, wintypes.BOOL, wintypes.BOOL, wintypes.LPCWSTR]
        k.CreateEventW.restype = wintypes.HANDLE
        k.OpenFileMappingW.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.LPCWSTR]
        k.OpenFileMappingW.restype = wintypes.HANDLE
        k.CreateFileMappingW.argtypes = [wintypes.HANDLE, wintypes.LPVOID, wintypes.DWORD,
                                        wintypes.DWORD, wintypes.DWORD, wintypes.LPCWSTR]
        k.CreateFileMappingW.restype = wintypes.HANDLE
        k.MapViewOfFile.argtypes = [wintypes.HANDLE, wintypes.DWORD, wintypes.DWORD, wintypes.DWORD, ctypes.c_size_t]
        k.MapViewOfFile.restype = wintypes.LPVOID
        k.UnmapViewOfFile.argtypes = [wintypes.LPCVOID]
        k.UnmapViewOfFile.restype = wintypes.BOOL
        k.SetEvent.argtypes = [wintypes.HANDLE]
        k.ResetEvent.argtypes = [wintypes.HANDLE]
        k.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
        k.WaitForSingleObject.restype = wintypes.DWORD
        k.CloseHandle.argtypes = [wintypes.HANDLE]
        self._k = k
        self._ready = self._data = self._mapping = None
        for prefix in ("Global\\", ""):
            try:
                self._ready = self._event(k, prefix + "DBWIN_BUFFER_READY")
                self._data = self._event(k, prefix + "DBWIN_DATA_READY")
                self._mapping = self._handle(k.OpenFileMappingW(0x0004, False, prefix + "DBWIN_BUFFER"))
                break
            except OSError:
                self.close()
                try:
                    self._ready = self._event(k, prefix + "DBWIN_BUFFER_READY", True)
                    self._data = self._event(k, prefix + "DBWIN_DATA_READY", True)
                    self._mapping = self._handle(k.CreateFileMappingW(wintypes.HANDLE(-1).value, None, 0x04,
                                                                     0, 4100, prefix + "DBWIN_BUFFER"))
                    break
                except OSError:
                    self.close()
        if not self._mapping:
            raise ctypes.WinError(ctypes.get_last_error())

    def _listen(self):
        k = self._k
        k.SetEvent(self._ready)
        while not self._stop.is_set():
            result = k.WaitForSingleObject(self._data, 250)
            if result != 0:  # timeout, failure, or abandoned wait
                continue
            view = k.MapViewOfFile(self._mapping, 0x0004, 0, 0, 4100)
            if view:
                try:
                    raw = ctypes.string_at(view, 4100)
                    pid = int.from_bytes(raw[:4], "little")
                    message = raw[4:].split(b"\0", 1)[0].decode("mbcs", errors="replace")
                    self.messages.put((pid, message))
                finally:
                    k.UnmapViewOfFile(view)
            k.ResetEvent(self._data)
            k.SetEvent(self._ready)

    def get_nowait(self):
        return self.messages.get_nowait()

    def close(self):
        self._stop.set()
        thread = self._thread
        if thread and thread.is_alive() and thread is not threading.current_thread():
            thread.join(timeout=1.0)
        self._thread = None
        k = getattr(self, "_k", None)
        if k:
            for handle in reversed(self._handles):
                try:
                    k.CloseHandle(handle)
                except Exception:
                    pass
        self._handles.clear()
        self._ready = self._data = self._mapping = None
