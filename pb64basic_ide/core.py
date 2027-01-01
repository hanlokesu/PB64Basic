"""Pure helpers for PB64Basic IDE.  This module has no GUI dependencies."""
from __future__ import annotations

import os
import re
import tempfile
from dataclasses import dataclass
from pathlib import Path

SOURCE_EXTENSIONS = {".bas", ".pb", ".pba", ".inc", ".bi", ".rc", ".jkb"}

from .vocab import CORE_KEYWORDS, PB_KEYWORDS, PB_STATEMENTS, SNIPPET_DEFS

KEYWORDS = PB_KEYWORDS
_CORE_KEYWORDS = {k.upper() for k in CORE_KEYWORDS}
_KEYWORD_PATTERN = "|".join(
    re.escape(k.strip("$")) for k in sorted(set(PB_KEYWORDS), key=len, reverse=True))
KEYWORD_RE = re.compile(
    r"(?<![A-Za-z0-9_$%&!#@])(?:" + _KEYWORD_PATTERN + r")\$?(?![A-Za-z0-9_$%&!#@])", re.I)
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


@dataclass(frozen=True)
class CompletionItem:
    """One entry in the editor completion popup."""
    display: str
    insert: str
    kind: str = "keyword"  # snippet | keyword | statement | symbol | word


COMPLETION_PREFIX_RE = re.compile(
    r"(?<![A-Za-z0-9_$%&!#@.])[A-Za-z_#][A-Za-z0-9_$%&!#@.]*$")
DOC_IDENTIFIER_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_$%&!#@]*")
COMMENT_REM_RE = re.compile(r"(?i)(?:^|:)\s*REM(?:\s|$)")
SNIPPET_MARKER = "${cursor}"
_VOCAB_UPPER = {k.upper() for k in PB_KEYWORDS} | {s.upper() for s in PB_STATEMENTS}


def completion_prefix(text_before_cursor: str) -> str:
    """Return the identifier being typed at the caret (may include a dot)."""
    match = COMPLETION_PREFIX_RE.search(text_before_cursor)
    return match.group(0) if match else ""


def completion_context_ok(line_before_cursor: str) -> bool:
    """False inside strings, after a comment quote/REM, or in inline ASM."""
    spans: list[tuple[int, int]] = []
    i = 0
    while i < len(line_before_cursor):
        if line_before_cursor[i] == '"':
            j = i + 1
            while j < len(line_before_cursor):
                if line_before_cursor[j] == '"':
                    if j + 1 < len(line_before_cursor) and line_before_cursor[j + 1] == '"':
                        j += 2
                        continue
                    break
                j += 1
            if j >= len(line_before_cursor):
                return False  # caret is inside an unclosed string
            spans.append((i, j + 1))
            i = j + 1
        else:
            i += 1
    code = list(line_before_cursor)
    for start, end in spans:
        for k in range(start, end):
            code[k] = " "
    code_text = "".join(code)
    for k, ch in enumerate(code_text):
        if ch == "'":
            return False
        if ch == "!" and code_text[:k].strip() == "":
            return False
    if COMMENT_REM_RE.search(code_text):
        return False
    return True


def document_words(text: str, min_length: int = 2) -> list[str]:
    """User identifiers in the current document, excluding language vocabulary."""
    found: dict[str, str] = {}
    for match in DOC_IDENTIFIER_RE.finditer(text):
        word = match.group(0)
        key = word.upper()
        if len(word) < min_length or key in _VOCAB_UPPER:
            continue
        found.setdefault(key, word)
    return list(found.values())


def render_snippet(template: str, indent: str = "") -> tuple[str, int]:
    """Expand a ${cursor} snippet for the current line indentation.

    Returns (text, character offset of the caret inside text).
    """
    sentinel = "\x00"
    marked = template.replace(SNIPPET_MARKER, sentinel)
    lines = marked.split("\n")
    for i in range(1, len(lines)):
        if lines[i]:
            lines[i] = indent + lines[i]
    rendered = "\n".join(lines)
    pos = rendered.find(sentinel)
    if pos < 0:
        return rendered, len(rendered)
    return rendered[:pos] + rendered[pos + 1:], pos


def completion_items(prefix: str, document: str = "", limit: int = 200) -> list[CompletionItem]:
    """Ranked completion candidates for a typed prefix."""
    p = (prefix or "").upper()
    ranked: list[tuple[int, str, int, CompletionItem]] = []
    seq = 0

    for trigger, label, template in SNIPPET_DEFS:
        tu = trigger.upper()
        if not p:
            rank = 1
        elif tu == p:
            rank = 0
        elif tu.startswith(p):
            rank = 4
        else:
            continue
        ranked.append((rank, label.upper(), seq, CompletionItem(label, template, "snippet")))
        seq += 1

    keyword_seen: set[str] = set()
    for keyword in PB_KEYWORDS:
        ku = keyword.upper()
        if p and not ku.startswith(p):
            continue
        if ku in keyword_seen:
            continue
        keyword_seen.add(ku)
        if p and ku == p:
            rank = 1
        elif ku in _CORE_KEYWORDS:
            rank = 2
        else:
            rank = 3
        ranked.append((rank, ku, seq, CompletionItem(keyword, keyword, "keyword")))
        seq += 1

    symbol_seen: set[str] = set()
    for symbol in source_symbols(document):
        su = symbol.name.upper()
        if p and not su.startswith(p):
            continue
        if su in keyword_seen or su in symbol_seen:
            continue
        symbol_seen.add(su)
        rank = 1 if su == p else 5
        ranked.append((rank, su, seq, CompletionItem(symbol.name, symbol.name, "symbol")))
        seq += 1

    if p:
        for statement in PB_STATEMENTS:
            su = statement.upper()
            if not su.startswith(p):
                continue
            rank = 1 if su == p else 6
            ranked.append((rank, su, seq, CompletionItem(statement, statement, "statement")))
            seq += 1

        for word in document_words(document):
            wu = word.upper()
            if wu == p or not wu.startswith(p) or wu in keyword_seen or wu in symbol_seen:
                continue
            ranked.append((7, wu, seq, CompletionItem(word, word, "word")))
            seq += 1

    ranked.sort(key=lambda row: (row[0], row[1], row[2]))
    return [row[3] for row in ranked[:max(1, int(limit))]]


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
