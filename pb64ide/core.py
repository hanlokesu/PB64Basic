"""Pure helpers for PB64Basic IDE.  This module has no GUI dependencies."""
from __future__ import annotations

import os
import re
import tempfile
from dataclasses import dataclass
from pathlib import Path

SOURCE_EXTENSIONS = {".bas", ".pb", ".pba", ".inc", ".bi", ".rc", ".jkb"}

KEYWORDS = tuple(sorted(set("""
FUNCTION SUB END IF THEN ELSE ELSEIF ENDIF FOR NEXT WHILE WEND DO LOOP SELECT CASE
DIM LOCAL GLOBAL STATIC CONST AS LONG INTEGER BYTE WORD DWORD QUAD SINGLE DOUBLE EXT STRING WSTRING
ASCIIZ WSTRINGZ STRINGZ VARIANT GUID IUNKNOWN IDISPATCH CLASS INSTANCE INTERFACE INHERIT
PRINT MSGBOX WAITKEY WAITKEY$ RETURN EXIT CALL DECLARE TYPE UNION MAP USE INCLUDE LINK COMPILE
WINDOW DIALOG CONTROL BUTTON EDIT LISTBOX COMBO LABEL GROUPBOX CHECKBOX RADIOBUTTON
MENU SHOW CENTER NEW ADD GET SET TEXT TRUE FALSE NULL TO BYVAL BYREF OPTIONAL MODULE
PROPERTY METHOD EVENT RAISEEVENT THREAD CREATE CLOSE READ WRITE OPEN INPUT OUTPUT APPEND BINARY RANDOM
LOCK UNLOCK SEEK EOF LOF LOC FILEATTR DIR$ CHDIR MKDIR RMDIR KILL NAME FILES COPY
AND OR XOR NOT EQV IMP MOD SHL SHR IS ISFALSE ISTRUE IIF IIF$ CHOOSE CHOOSE$
MACRO MACROEND TEMP REGISTER PREFIX ENDPREFIX TRY CATCH FINALLY ENDTRY
GRAPHIC CONSOLE FONT RGB POINT ICON IMAGE CANVAS STRETCH ATTACH PRINT DC LOCATE ROW COL
ARRAY SCAN SORT DELETE INSERT RESET ERASE REDIM PRESERVE LBOUND UBOUND ARRAYATTR USIZE
ASM ALIGN CPU DB DW DD DQ DT RESB RESW RESD RESQ
""".split()), key=len, reverse=True))
KEYWORD_RE = re.compile(r"(?<![A-Za-z0-9_$%&!#@])(?:" + "|".join(re.escape(k.strip("$")) for k in KEYWORDS) + r")\$?(?![A-Za-z0-9_$%&!#@])", re.I)
NUMBER_RE = re.compile(r"(?i)(?<![A-Za-z0-9_])(?:&H[0-9A-F]+|&B[01]+|&O[0-7]+|(?:\d+(?:\.\d*)?|\.\d+)(?:E[+-]?\d+)?)(?![A-Za-z0-9_])")
SYMBOL_RE = re.compile(
    r"^\s*(?:(?:GLOBAL|STATIC|THREADED|PRIVATE|PUBLIC|EXPORT|COMMON)\s+)*"
    r"(?P<kind>FUNCTION|SUB|METHOD|PROPERTY|CLASS\s+METHOD|CLASS|TYPE|UNION|INTERFACE|MACRO)\s+"
    r"(?P<name>[A-Za-z_$][A-Za-z0-9_$%&!#@]*)(?P<signature>[^\r\n]*)", re.I | re.M)
TODO_RE = re.compile(r"(?:'|//)\s*(TODO|FIXME|NOTE|TEST)\b\s*:?[ \t]*(.*)$", re.I)


def normalize_path(path: str | os.PathLike[str]) -> str:
    return os.path.normcase(os.path.normpath(os.path.abspath(os.fspath(path))))


def increment_version_text(text):
    """Increment the fourth VERSIONINFO component without touching other text."""
    numeric = re.compile(r"(?im)^(\s*(?:(?:#RESOURCE)\s+)?(?:FILEVERSION|PRODUCTVERSION)\s+)(\d+),(\d+),(\d+),(\d+)")
    quoted = re.compile(r'(?im)((?:VALUE|#RESOURCE\s+VERSION\$)\s+"(?:FileVersion|ProductVersion)"\s*,\s*")(\d+)\.(\d+)\.(\d+)\.(\d+)(")')

    quoted3 = re.compile(r'(?im)((?:VALUE|#RESOURCE\s+VERSION\$)\s+"(?:FileVersion|ProductVersion)"\s*,\s*")(\d+)\.(\d+)\.(\d+)(")')

    def bump(match, separator):
        parts = []
        for i in range(2, 6):
            raw = match.group(i)
            value = str(int(raw) + (1 if i == 5 else 0)).zfill(len(raw))
            parts.append(value)
        return match.group(1) + separator.join(parts) + (match.group(6) if match.lastindex >= 6 else "")

    def bump3(match):
        parts = []
        for i in range(2, 5):
            raw = match.group(i)
            parts.append(str(int(raw) + (1 if i == 4 else 0)).zfill(len(raw)))
        return match.group(1) + ".".join(parts) + match.group(5)

    text, first = numeric.subn(lambda m: bump(m, ","), text)
    text, second = quoted.subn(lambda m: bump(m, "."), text)
    text, third = quoted3.subn(bump3, text)
    return text, first + second + third


def decode_bytes(data: bytes, path: str = "") -> tuple[str, str]:
    """Decode PowerBASIC source without silently changing its encoding."""
    if data.startswith(b"\xef\xbb\xbf"):
        return data.decode("utf-8-sig"), "utf-8-sig"
    if data.startswith((b"\xff\xfe", b"\xfe\xff")):
        return data.decode("utf-16"), "utf-16"
    name = path.lower()
    if name.endswith((".json", ".md", ".py", ".ps1", ".toml", ".yml", ".yaml")):
        for enc in ("utf-8", "gbk"):
            try:
                return data.decode(enc), enc
            except UnicodeDecodeError:
                pass
    for enc in ("gbk", "utf-8"):
        try:
            return data.decode(enc), enc
        except UnicodeDecodeError:
            pass
    return data.decode("mbcs", errors="replace"), "mbcs"


def read_text(path: str | os.PathLike[str]) -> tuple[str, str, str]:
    raw = Path(path).read_bytes()
    text, encoding = decode_bytes(raw, os.fspath(path))
    newline = "\r\n" if b"\r\n" in raw else "\n"
    return text.replace("\r\n", "\n").replace("\r", "\n"), encoding, newline


def atomic_write_text(path: str | os.PathLike[str], text: str, encoding: str = "gbk", newline: str = "\r\n") -> None:
    target = Path(path)
    target.parent.mkdir(parents=True, exist_ok=True)
    payload = text.replace("\r\n", "\n").replace("\r", "\n").replace("\n", newline).encode(encoding)
    fd, tmp = tempfile.mkstemp(prefix=target.name + ".", suffix=".tmp", dir=target.parent)
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(payload)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, target)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


@dataclass(frozen=True)
class SourceSymbol:
    kind: str
    name: str
    line: int
    signature: str


def source_symbols(text: str) -> list[SourceSymbol]:
    result: list[SourceSymbol] = []
    for m in SYMBOL_RE.finditer(text):
        # Do not mistake a comment for a declaration.
        prefix = text[text.rfind("\n", 0, m.start()) + 1:m.start()]
        if "'" in prefix:
            continue
        result.append(SourceSymbol(m.group("kind").upper(), m.group("name"),
                                   text.count("\n", 0, m.start()) + 1,
                                   (m.group("kind") + " " + m.group("name") + m.group("signature")).strip()))
    return result


def todos(text: str) -> list[tuple[int, str, str]]:
    found = []
    for n, line in enumerate(text.splitlines(), 1):
        m = TODO_RE.search(line)
        if m:
            found.append((n, m.group(1).upper(), m.group(2).strip()))
    return found


def output_path_for(source: str, target: str, text: str = "") -> str:
    """Match the existing addon: explicit #COMPILE wins, otherwise add ABI suffix."""
    m = re.search(r'^\s*#COMPILE\s+(?:EXE|DLL|SLL)\s+"([^"\r\n]+)"', text, re.I | re.M)
    src = Path(source)
    if m:
        name = m.group(1)
        out = Path(name) if os.path.isabs(name) else src.parent / name
    else:
        suffix = {"x64": "_x64", "x86": "_x86", "pbwin": "", "pbx": "_pbx"}.get(target, "")
        if re.search(r'^\s*#COMPILE\s+DLL\b', text, re.I | re.M):
            ext = ".dll"
        elif re.search(r'^\s*#COMPILE\s+SLL\b', text, re.I | re.M):
            ext = ".sll"
        else:
            ext = ".exe"
        out = src.with_name(src.stem + suffix + ext)
    return str(out)


@dataclass(frozen=True)
class CompileError:
    line: int | None
    column: int | None
    token: str | None
    message: str


def first_compile_error(lines: list[str]) -> CompileError | None:
    for text in lines:
        low = text.lower()
        if not any(k in low for k in ("error", "fatal", "unresolved", "did you mean")):
            continue
        line = column = token = None
        m = re.search(r'\((\d+):(\d+)\)', text)
        if m:
            line, column = int(m.group(1)), int(m.group(2))
        else:
            m = re.search(r'\bline\s+(\d+)(?::(\d+))?', text, re.I)
            if m:
                line = int(m.group(1))
                column = int(m.group(2)) if m.group(2) else None
        for pattern in (r'`([^`]+)`', r'Identifier\("([^"]+)"\)', r'required:\s*([A-Za-z_$%&!#@][A-Za-z0-9_$%&!#@]*)'):
            tm = re.search(pattern, text)
            if tm:
                token = tm.group(1)
                break
        if line or "error" in low or "fatal" in low:
            return CompileError(line, column, token, text.strip())
    for text in lines:
        m = re.match(r'^\s*Line\s+(\d+):', text, re.I)
        if m:
            return CompileError(int(m.group(1)), None, None, text.strip())
    return None


def output_has_error(lines: list[str]) -> bool:
    for text in lines:
        low = text.lower()
        if ("error:" in low or "parse error" in low or "fatal error" in low or
                "did you mean" in low or "unresolved external" in low or
                re.search(r'\berror\s+\d+\s+in\b', low)):
            return True
    return False


def split_dropped_paths(data: str) -> list[str]:
    """Handle Explorer and tkinterdnd2 drop formats."""
    import tkinter as tk
    try:
        root = tk._get_default_root()
        if root is not None:
            return [os.fspath(x) for x in root.tk.splitlist(data)]
    except Exception:
        pass
    return [x.strip('"') for x in re.findall(r'\{[^}]+\}|"[^"]+"|\S+', data)]
