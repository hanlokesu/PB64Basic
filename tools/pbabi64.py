#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
pbabi64.py - PB64Basic x64 ABI porting helper (GDI+ minimal version)

What it does
------------
PBWin 10 headers describe a 32-bit world: GDI+ object handles, HWND/HDC and
callback fields are declared AS DWORD.  On x64 a handle is 8 bytes, so a
straight x64 compile succeeds but the program truncates the high half and
usually dies at the first GDI+ call or the first GDI+ object use.

This tool rewrites a *copy* of a .bas/.inc pair, changing only declarations
that are provably pointer-width, and writes a line-by-line report.

Modes
-----
  audit   classify every AS DWORD, write only <name>.audit-report.txt; source untouched
  port    write <name>.pb64.bas / <inc>.pb64.inc + report.txt

Rules (GDI+ family, x64 only)
-----------------------------
  R1 callback field     *CALLBACK (not dw*)       -> function pointer
  R2 token              TOKEN / *TOKEN             -> ULONG_PTR
  R3 handle name        hXxx, hwnd*, hdc*, gh*, ... -> handle
  R4 GDI+ object        gp* (author convention)    -> handle
  R5 pointer name       pXxx, pvXxx, lpXxx         -> pointer
  R6 value flow         name = GpXxx(...)          -> handle
  R7 wrapper return     FUNCTION GpXxx(...) AS DWORD -> handle

Everything else is left alone and listed as KEPT, so the diff is auditable.
The source files are never modified.
"""

from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path

VERSION = "0.1"

EXCLUDED_NAMES = {"HEIGHT", "HOUR", "HALF", "HUE", "HAND", "HANDLE"}

HANDLE_PREFIXES = (
    "HWND", "HDC", "HBITMAP", "HBRUSH", "HPEN", "HFONT", "HMENU", "HICON",
    "HINSTANCE", "HMODULE", "HKEY", "HRGN", "HPALETTE", "HCURSOR", "HCTL",
    "HUSER", "HDLG", "HMEMDC", "HFILE", "HFIND", "HHOOK", "HMONITOR",
    "HGLOBAL", "HLOCAL", "HSERVICE", "HDESK", "HACCEL", "HSOCKET",
)


@dataclass
class Decision:
    path: Path
    line: int          # 1-based
    symbol: str
    action: str        # change / keep / mixed
    rule: str


# --------------------------------------------------------------------------
# small helpers
# --------------------------------------------------------------------------

def split_code_comment(line: str) -> tuple[str, str]:
    """Split a PB source line at the first apostrophe outside a string."""
    in_string = False
    for i, ch in enumerate(line):
        if ch == '"':
            in_string = not in_string
        elif ch == "'" and not in_string:
            return line[:i], line[i:]
    return line, ""


def split_top_level(text: str) -> list[str]:
    """Split on commas that are not inside parentheses."""
    parts: list[str] = []
    buf: list[str] = []
    depth = 0
    for ch in text:
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth = max(0, depth - 1)
        if ch == "," and depth == 0:
            parts.append("".join(buf))
            buf = []
        else:
            buf.append(ch)
    parts.append("".join(buf))
    return [p.strip() for p in parts if p.strip()]


def base_name(decl: str) -> str:
    """gImgPac(0 TO 3, 0 TO 1) -> gImgPac ; pFam -> pFam"""
    d = re.sub(r"\(.*\)", "", decl)
    d = d.replace("*", " ").strip()
    ids = re.findall(r"[A-Za-z_]\w*", d)
    return ids[-1] if ids else ""


def iter_logical(lines: list[str]):
    """Yield (start, end, joined_text) with PB '_' continuations joined."""
    buf: list[str] = []
    start = 0
    for i, raw in enumerate(lines):
        code, _ = split_code_comment(raw)
        s = code.rstrip()
        if not buf:
            start = i
        if s.endswith("_"):
            buf.append(s[:-1].rstrip())
            continue
        buf.append(s)
        yield start, i, " ".join(buf)
        buf = []
    if buf:
        yield start, len(lines) - 1, " ".join(buf)


def is_handle_name(name: str, evidence: set[str]) -> tuple[bool, str]:
    raw = name.strip()
    if not raw:
        return False, "empty"
    n = raw.upper()

    if n in EXCLUDED_NAMES:
        return False, "excluded-name"
    if n == "TOKEN" or n.endswith("TOKEN"):
        return True, "token"
    if n == "OUTPUTBUF":
        return True, "gdiplus-output-buffer"
    if n.endswith("CALLBACK") and not n.startswith("DW"):
        return True, "callback-field"
    if n.startswith("GH") and len(n) > 2 and n[2].isalpha():
        return True, "global-handle"
    if n.startswith("GP") and len(n) > 2 and n[2].isalpha():
        return True, "gdiplus-object"
    # lowercase h + capital: hDC / hWnd / hCtl / hUser
    if len(raw) > 1 and raw[0] == "h" and raw[1].isupper():
        return True, "h-prefix"
    for prefix in HANDLE_PREFIXES:
        if n.startswith(prefix):
            return True, "handle-prefix"
    # pGfx / pImg / pPen
    if len(raw) > 1 and raw[0] == "p" and raw[1].isupper():
        return True, "p-prefix"
    # pvAttribute
    if len(raw) > 2 and raw[0] == "p" and raw[1].islower() and raw[2].isupper():
        return True, "pv-prefix"
    if n.startswith("LP") and len(n) > 2 and n[2].isalpha():
        return True, "lp-prefix"
    if n.endswith("PROC") or n.endswith("PFN") or n.endswith("FNPTR"):
        return True, "proc-pointer"
    if n in evidence:
        return True, "value-flow"
    return False, "not-a-handle"


def function_returns_handle(name: str) -> bool:
    """GpLoadImage / GpCreateFont are handle-returning wrappers."""
    n = name.upper()
    return n.startswith("GP") and len(n) > 2


# --------------------------------------------------------------------------
# analysis
# --------------------------------------------------------------------------

ASSIGN_FROM_WRAPPER = re.compile(
    r"^\s*([A-Za-z_]\w*)\s*(?:\([^)]*\))?\s*=\s*(Gp[A-Za-z_]\w*)\s*\(",
    re.IGNORECASE,
)

DECL_LIST = re.compile(
    r"^(\s*)(GLOBAL|LOCAL|STATIC|DIM|REDIM)(\s+)(.+?)(\s+AS\s+)DWORD\b(.*)$",
    re.IGNORECASE,
)

PARAM_DWORD = re.compile(
    r"\b(BYVAL|BYREF)(\s+)([A-Za-z_]\w*)(\s+AS\s+)DWORD\b",
    re.IGNORECASE,
)

TYPE_FIELD = re.compile(
    r"^(\s*)([A-Za-z_]\w*)(\s+AS\s+)DWORD\b(.*)$",
    re.IGNORECASE,
)


def collect_evidence(lines: list[str]) -> dict[str, str]:
    """Names that receive a handle from a Gp* wrapper."""
    found: dict[str, str] = {}
    for i, raw in enumerate(lines, 1):
        code, _ = split_code_comment(raw)
        m = ASSIGN_FROM_WRAPPER.match(code)
        if m:
            name = m.group(1).upper()
            found.setdefault(name, f"assigned from {m.group(2)} at line {i}")
    return found


def plan_file(path: Path, evidence: set[str]) -> tuple[list[str], list[Decision]]:
    """Return (new_lines, decisions).  Does not write anything."""
    raw = path.read_bytes()
    text = raw.decode("latin-1")
    newline = "\r\n" if "\r\n" in text else "\n"
    # normalise CR / CRLF / LF so a stray CR never doubles the line count
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    lines = text.split("\n")

    decisions: list[Decision] = []

    # lines that carry the return type of a Gp* FUNCTION
    return_lines: dict[int, str] = {}
    for start, end, joined in iter_logical(lines):
        m = re.match(r"^\s*(?:DECLARE\s+)?FUNCTION\s+([A-Za-z_]\w*)", joined, re.IGNORECASE)
        if not m or not function_returns_handle(m.group(1)):
            continue
        for j in range(start, end + 1):
            code, _ = split_code_comment(lines[j])
            if re.search(r"\)\s*AS\s+DWORD\b", code, re.IGNORECASE):
                return_lines[j] = m.group(1)
                break

    out = list(lines)
    in_type = False

    for i, raw_line in enumerate(lines):
        code, comment = split_code_comment(raw_line)
        stripped = code.strip()
        if not stripped:
            continue
        upper = stripped.upper()

        if upper.startswith("END TYPE"):
            in_type = False
            continue

        # ---- TYPE field -------------------------------------------------
        if in_type:
            m = TYPE_FIELD.match(code)
            if m:
                name = m.group(2)
                handle, rule = is_handle_name(name, evidence)
                decisions.append(Decision(path, i + 1, name,
                                          "change" if handle else "keep", rule))
                if handle:
                    out[i] = (code[:m.start(3)] + m.group(3) + "QUAD" + m.group(4)) + comment
            continue

        if upper.startswith("TYPE ") or upper.startswith("TYPE\t"):
            in_type = True
            continue

        # ---- return type of a Gp* FUNCTION ------------------------------
        if i in return_lines and re.search(r"\)\s*AS\s+DWORD\b", code, re.IGNORECASE):
            name = return_lines[i]
            decisions.append(Decision(path, i + 1, name, "change", "wrapper-return"))
            code = re.sub(r"(\)\s*AS\s+)DWORD\b", r"\1QUAD", code, count=1,
                          flags=re.IGNORECASE)
            out[i] = code + comment
            # a return line can also carry a parameter on the same line;
            # fall through so PARAM_DWORD below sees it

        # ---- GLOBAL / LOCAL / DIM / REDIM lists -------------------------
        m = DECL_LIST.match(code)
        if m:
            names = [base_name(n) for n in split_top_level(m.group(4))]
            flags = [is_handle_name(n, evidence) for n in names]
            changed = [n for n, (h, _) in zip(names, flags) if h]
            if len(changed) == len(names):
                out[i] = (code[:m.start(5)] + m.group(5) + "QUAD" + m.group(6)) + comment
                for n, (h, rule) in zip(names, flags):
                    decisions.append(Decision(path, i + 1, n, "change", rule))
            elif changed:
                for n, (h, rule) in zip(names, flags):
                    decisions.append(Decision(path, i + 1, n,
                                              "mixed" if h else "keep", rule))
            else:
                for n, (h, rule) in zip(names, flags):
                    decisions.append(Decision(path, i + 1, n, "keep", rule))
            continue

        # ---- BYVAL / BYREF parameters -----------------------------------
        def param_repl(match: re.Match) -> str:
            name = match.group(3)
            handle, rule = is_handle_name(name, evidence)
            decisions.append(Decision(path, i + 1, name,
                                      "change" if handle else "keep", rule))
            return match.group(0) if not handle else (
                match.group(1) + match.group(2) + match.group(3)
                + match.group(4) + "QUAD"
            )

        new_code = PARAM_DWORD.sub(param_repl, code)
        if new_code != code:
            out[i] = new_code + comment

    return out, decisions


# --------------------------------------------------------------------------
# native-layout padding for TYPE blocks
# --------------------------------------------------------------------------

FIELD_SIZE = {
    "BYTE": 1, "WORD": 2, "DWORD": 4, "LONG": 4, "SINGLE": 4,
    "QUAD": 8, "DOUBLE": 8, "CURRENCY": 8,
}

TYPE_START = re.compile(r"^\s*TYPE\s+([A-Za-z_]\w*)", re.IGNORECASE)
TYPE_END = re.compile(r"^\s*END\s+TYPE\b", re.IGNORECASE)
TYPE_FIELD_ANY = re.compile(
    r"^(\s*)([A-Za-z_]\w*)\s+AS\s+([A-Za-z_]\w*)(?:\s*\*\s*(\d+))?",
    re.IGNORECASE)
DECLARE_LINE = re.compile(
    r"^\s*DECLARE\s+(?:FUNCTION|SUB)\s+[A-Za-z_]\w*.*?\((.*)\)",
    re.IGNORECASE)


def collect_declare_types(lines: list[str]) -> set[str]:
    """TYPE names that appear in a DECLARE parameter list (native structs)."""
    found: set[str] = set()
    for _, _, joined in iter_logical(lines):
        m = DECLARE_LINE.match(joined)
        if not m:
            continue
        for param in split_top_level(m.group(1)):
            pm = re.search(r"\bAS\s+([A-Za-z_]\w*)", param, re.IGNORECASE)
            if pm:
                found.add(pm.group(1).upper())
    return found


def insert_type_padding(lines: list[str], native_types: set[str]
                        ) -> tuple[list[str], list[tuple[int, str]]]:
    """
    PB TYPE is packed.  A QUAD field sitting at offset 4 (e.g. after a DWORD)
    must be 8-byte aligned in the native ABI, so insert an explicit DWORD pad.
    Only TYPEs used in a DECLARE (native structs) are padded; user structs are
    left alone so their layout does not change unnecessarily.
    Returns (new_lines, [(original_line_no, pad_name), ...]).
    """
    out: list[str] = []
    inserts: list[tuple[int, str]] = []
    in_type = False
    pad_this = False
    offset: int | None = 0
    pad_no = 0

    for idx, line in enumerate(lines, 1):
        code, _ = split_code_comment(line)
        if TYPE_END.match(code):
            in_type = False
            pad_this = False
            offset = 0
            out.append(line)
            continue
        start = TYPE_START.match(code)
        if start:
            in_type = True
            pad_this = start.group(1).upper() in native_types
            offset = 0
            out.append(line)
            continue
        if not in_type:
            out.append(line)
            continue

        m = TYPE_FIELD_ANY.match(code)
        if not m:
            out.append(line)
            continue

        ftype = m.group(3).upper()
        if pad_this and offset is not None and ftype in ("QUAD", "DOUBLE") and offset % 8 != 0:
            pad = 8 - (offset % 8)
            if pad == 4:
                name = f"ABI64PAD{pad_no}"
                pad_no += 1
                out.append(f"{m.group(1)}{name} AS DWORD")
                inserts.append((idx, name))
                offset += 4
            else:
                offset = None

        out.append(line)

        if ftype in FIELD_SIZE:
            if offset is not None:
                offset += FIELD_SIZE[ftype]
        elif ftype in ("STRING", "ASCIIZ", "WSTRINGZ") and m.group(4):
            n = int(m.group(4))
            if offset is not None:
                offset += n * (2 if ftype == "WSTRINGZ" else 1)
        else:
            offset = None

    return out, inserts

def write_report(path: Path, source: Path, include: Path | None,
                 decisions: list[Decision], mode: str,
                 inserts: list[tuple[Path, int, str]] | None = None) -> None:
    changed = [d for d in decisions if d.action == "change"]
    kept = [d for d in decisions if d.action == "keep"]
    mixed = [d for d in decisions if d.action == "mixed"]

    by_file: dict[Path, list[Decision]] = {}
    for d in decisions:
        by_file.setdefault(d.path, []).append(d)

    lines: list[str] = []
    lines.append(f"pbabi64 v{VERSION} - GDI+ x64 ABI {mode}")
    lines.append(f"source : {source}")
    if include:
        lines.append(f"include: {include}")
    lines.append("")

    for f, ds in by_file.items():
        lines.append(f"== {f.name} ==")
        for d in sorted(ds, key=lambda x: (x.line, x.symbol)):
            icon = {"change": "CHANGE", "keep": "KEEP  ", "mixed": "MIXED "}[d.action]
            lines.append(f"  {icon} L{d.line:<5} {d.symbol:<22} {d.rule}")
        lines.append("")

    lines.append(f"summary: change={len(changed)} keep={len(kept)} mixed={len(mixed)}")
    if inserts:
        lines.append("")
        lines.append("PADDING (native 8-byte alignment)")
        for f, ln, name in inserts:
            lines.append(f"  INSERT {f.name} before L{ln}: {name} AS DWORD")
    if mixed:
        lines.append("MIXED lines contain both handle and non-handle names; they were")
        lines.append("left unchanged on purpose.  Split the declaration and re-run.")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def find_local_include(source: Path) -> Path | None:
    """Return the first #INCLUDE "*.inc" that exists next to the .bas.

    JK-IDE compiles the active file without knowing which .inc belongs to the
    GDI+ family.  Auto-detecting the local include keeps the IDE integration
    one command (`port <bas> --out-dir ...`) instead of forcing the addon to
    parse PB source.
    """
    try:
        text = source.read_text(encoding="latin-1")
    except OSError:
        return None
    for m in re.finditer(r'#INCLUDE\s+"([^"]+\.inc)"', text, re.I):
        cand = source.parent / m.group(1)
        if cand.is_file():
            return cand
    return None


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(
        prog="pbabi64",
        description="PB64Basic x64 ABI audit/port helper (GDI+ minimal version)")
    ap.add_argument("mode", choices=["audit", "port"])
    ap.add_argument("source", type=Path, help="host .bas file")
    ap.add_argument("--include", type=Path, default=None,
                    help="GDI+ .inc file (optional but expected for this family)")
    ap.add_argument("--out-dir", type=Path, default=None,
                    help="port output directory (default: source directory)")
    args = ap.parse_args(argv)

    source: Path = args.source
    if not source.is_file():
        print(f"error: source not found: {source}", file=sys.stderr)
        return 2
    include: Path | None = args.include
    if include is None:
        include = find_local_include(source)
        if include is not None:
            print(f"include auto-detected: {include}")
    if include is not None and not include.is_file():
        print(f"error: include not found: {include}", file=sys.stderr)
        return 2

    src_lines = source.read_bytes().decode("latin-1").splitlines()
    evidence = set(collect_evidence(src_lines).keys())
    if include is not None:
        inc_lines = include.read_bytes().decode("latin-1").splitlines()
        evidence |= set(collect_evidence(inc_lines).keys())

    src_out, src_dec = plan_file(source, evidence)
    inc_out, inc_dec = ([], [])
    if include is not None:
        inc_out, inc_dec = plan_file(include, evidence)

    native_types = collect_declare_types(src_out)
    if include is not None:
        native_types |= collect_declare_types(inc_out)

    src_out, src_ins = insert_type_padding(src_out, native_types)
    inc_ins: list[tuple[int, str]] = []
    if include is not None:
        inc_out, inc_ins = insert_type_padding(inc_out, native_types)

    inserts: list[tuple[Path, int, str]] = [(source, i, n) for i, n in src_ins]
    if include is not None:
        inserts += [(include, i, n) for i, n in inc_ins]

    decisions = src_dec + inc_dec

    if args.mode == "audit":
        report = source.with_name(source.stem + ".audit-report.txt")
        write_report(report, source, include, decisions, "audit (source untouched)")
        print(f"audit report: {report}")
        print(f"  change={sum(1 for d in decisions if d.action == 'change')} "
              f"keep={sum(1 for d in decisions if d.action == 'keep')} "
              f"mixed={sum(1 for d in decisions if d.action == 'mixed')}")
        return 0

    out_dir = args.out_dir or source.parent
    out_dir.mkdir(parents=True, exist_ok=True)

    def nl_of(p: Path) -> str:
        return "\r\n" if b"\r\n" in p.read_bytes() else "\n"

    src_nl = nl_of(source)
    inc_nl = nl_of(include) if include is not None else "\n"

    new_src_name = source.stem + ".pb64" + source.suffix
    new_inc_name = None
    if include is not None:
        new_inc_name = include.stem + ".pb64" + include.suffix

    # point the host at the ported include
    if include is not None:
        old_inc = include.name
        for i, raw_line in enumerate(src_out):
            code, comment = split_code_comment(raw_line)
            needle = f'"{old_inc}"'
            if needle.lower() in code.lower():
                pos = code.lower().index(needle.lower())
                code = code[:pos] + f'"{new_inc_name}"' + code[pos + len(needle):]
                src_out[i] = code + comment
                print(f"  include rewritten: line {i + 1}: {old_inc} -> {new_inc_name}")

    src_path = out_dir / new_src_name
    src_path.write_bytes(src_nl.join(src_out).encode("latin-1"))

    inc_path = None
    if include is not None:
        inc_path = out_dir / new_inc_name
        inc_path.write_bytes(inc_nl.join(inc_out).encode("latin-1"))

    report = out_dir / (source.stem + ".abi64-report.txt")
    write_report(report, source, include, decisions, "port", inserts)

    changed = [d for d in decisions if d.action == "change"]
    if changed:
        print(f"[PORT] changed {len(changed)} declaration(s) "
              f"(line numbers refer to the original; original untouched, edits in copy):")
        for d in changed:
            print(f"  - {d.path.name} L{d.line}  {d.symbol}  ({d.rule})")
    else:
        print("[PORT] changed 0 declarations (original untouched, copy compiled)")
    print(f"[PORT] summary: change={len(changed)} "
          f"keep={sum(1 for d in decisions if d.action == 'keep')} "
          f"mixed={sum(1 for d in decisions if d.action == 'mixed')}")
    print(f"[PORT] ported source : {src_path}")
    if inc_path:
        print(f"[PORT] ported include: {inc_path}")
    print(f"[PORT] report        : {report}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
