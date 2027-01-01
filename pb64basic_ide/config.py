"""Portable, version-independent PB64Basic IDE configuration."""
from __future__ import annotations

import configparser
import json
import os
import re
import sys
from pathlib import Path

APP_NAME = "PB64Basic IDE"
APP_ID = "PB64BasicIDE"
SOURCE_DIR = Path(__file__).resolve().parent
APP_DIR = Path(sys.executable).resolve().parent if getattr(sys, "frozen", False) else SOURCE_DIR
PACKAGE_ROOT = APP_DIR.parent
DATA_DIR = Path(os.environ["PB64BasicIDE_DATA_DIR"]).expanduser().resolve() if os.environ.get("PB64BasicIDE_DATA_DIR") else (
    Path(os.environ.get("LOCALAPPDATA", str(Path.home() / "AppData" / "Local"))) / "PB64Basic" / "IDE")
DATA_DIR.mkdir(parents=True, exist_ok=True)
CONFIG_PATH = DATA_DIR / "PB64BasicIDE.ini"
SESSION_PATH = DATA_DIR / "session.json"
RECENT_PATH = DATA_DIR / "recent.json"
PROJECT_RECENT_PATH = DATA_DIR / "recent-projects.json"
TOOLS_PATH = DATA_DIR / "tools.json"
SNIPPETS_PATH = DATA_DIR / "snippets.json"
GUIDES_PATH = DATA_DIR / "guides.json"


def first_existing(candidates):
    for value in candidates:
        if value and Path(value).is_file():
            return str(Path(value).resolve())
    return ""


def first_dir(candidates):
    for value in candidates:
        if value and Path(value).is_dir():
            return str(Path(value).resolve())
    return ""


def version_key(path: str):
    nums = [int(x) for x in re.findall(r"\d+", Path(path).name)]
    return nums or [0]


def discover_pb64() -> str:
    candidates = [PACKAGE_ROOT / "PB64Basic.exe", PACKAGE_ROOT / "target" / "release" / "PB64Basic.exe"]
    # Dynamic discovery: no release version is ever part of a stored path template.
    for drive in ("C:/", "D:/"):
        root = Path(drive)
        if root.is_dir():
            try:
                candidates.extend(sorted(root.glob("PB64Basic-*/PB64Basic.exe"), key=lambda p: version_key(str(p)), reverse=True))
            except OSError:
                pass
    return first_existing(candidates)


def discover_pbwin() -> str:
    candidates = [Path(os.environ.get("PBWIN_BIN", "")) / "PBWin.exe" if os.environ.get("PBWIN_BIN") else "",
                  r"C:\PBWin10\bin\PBWin.exe", r"C:\Program Files\PBWin10\bin\PBWin.exe",
                  r"C:\Program Files (x86)\PBWin10\bin\PBWin.exe"]
    try:
        import winreg
        for root in (winreg.HKEY_CURRENT_USER, winreg.HKEY_LOCAL_MACHINE):
            with winreg.OpenKey(root, r"SOFTWARE\PowerBASIC") as base:
                for i in range(winreg.QueryInfoKey(base)[0]):
                    try:
                        with winreg.OpenKey(base, winreg.EnumKey(base, i)) as product:
                            for j in range(winreg.QueryInfoKey(product)[0]):
                                try:
                                    with winreg.OpenKey(product, winreg.EnumKey(product, j)) as ver:
                                        value, _ = winreg.QueryValueEx(ver, "Compiler")
                                        candidates.append(value)
                                except OSError:
                                    pass
                    except OSError:
                        pass
    except (OSError, ImportError):
        pass
    return first_existing(candidates)


def discover_jk_values() -> dict[str, str]:
    values = {}
    roots = [Path(r"D:\JK-IDE"), Path(r"C:\JK-IDE"), Path(r"C:\PBWin10\JK-IDE")]
    for root in roots:
        ini = root / "JKIDE.ini"
        if not ini.is_file():
            continue
        cp = configparser.ConfigParser(interpolation=None)
        try:
            cp.read(ini, encoding="utf-8")
            if cp.has_section("Compilers"):
                values.update({k: v for k, v in cp.items("Compilers") if v})
        except (OSError, configparser.Error):
            pass
    return values


def discover_android(pb64exe: str) -> dict[str, str]:
    roots = []
    if os.environ.get("PB64_ANDROID_HOME"):
        roots.append(Path(os.environ["PB64_ANDROID_HOME"]))
    roots.extend(PACKAGE_ROOT / "PB64Basic-Android" / "tools" / ".." / ".." / ".." / n for n in [])
    for drive in ("C:/", "D:/"):
        roots.extend(Path(drive) / n for n in ("AndroidToolchain", "Android", "Software/AndroidToolchain", "Software/Android", "Tools/AndroidToolchain", "Tools/Android"))
    root = first_dir([r for r in roots if (r / "Sdk").is_dir() and (r / "Ndk").is_dir()])
    script = first_existing([PACKAGE_ROOT / "PB64Basic-Android" / "tools" / "build_apk.ps1"])
    result = {"AndroidRoot": root, "AndroidBuildScript": script, "AndroidPb64Exe": pb64exe}
    if root:
        rp = Path(root)
        jdk_candidates = [rp / "jdk"]
        if (rp / "jdk").is_dir():
            jdk_candidates = sorted((p for p in (rp / "jdk").iterdir() if p.is_dir()), reverse=True) + jdk_candidates
        jdk = next((str(p) for p in jdk_candidates if (p / "bin" / "java.exe").is_file()), "")
        gradle_candidates = [rp / "gradle" / "bin" / "gradle.bat"]
        if (rp / "gradle").is_dir():
            gradle_candidates += sorted((rp / "gradle").glob("*/bin/gradle.bat"), reverse=True)
        result.update({
            "AndroidSdk": first_dir([rp / "Sdk"]),
            "AndroidNdk": first_dir(sorted((rp / "Ndk").glob("*"), reverse=True)) if (rp / "Ndk").is_dir() else "",
            "AndroidJdk": jdk,
            "AndroidGradle": first_existing(gradle_candidates),
            "AndroidBaseline": first_dir([rp / "baseline"]),
        })
    return result


def default_settings() -> dict[str, str]:
    pb64 = discover_pb64()
    pbwin = discover_pbwin()
    jk = discover_jk_values()
    root = Path(pb64).parent if pb64 else PACKAGE_ROOT
    pbx = jk.get("pbxb64exe", "")
    settings = {
        "Pb64Exe": pb64,
        "Pb64Wrapper": first_existing([root / "CHK_CONSOLE.EXE"]) or pb64,
        "Pb64Cwd": str(root),
        "Pb64Runtime": str(root / "pb_runtime_x64.obj"),
        "Pb64RuntimeX86": str(root / "pb_runtime_x86.obj"),
        "Pb64PortTool": first_existing([root / "tools" / "pbabi64.exe", root / "pbabi64.exe",
                                        PACKAGE_ROOT / "tools" / "pbabi64.exe"]),
        "Pb64PortEnabled": "1",
        "PbwinExe": pbwin,
        "PbwinCwd": str(Path(pbwin).parent) if pbwin else "",
        "PbwinInc": first_dir([Path(pbwin).parent.parent / "WINAPI" if pbwin else "", PACKAGE_ROOT / "include" / "WINAPI-III-3.1.07"]),
        "Pbxb64Exe": pbx,
        "Pbxb64Cwd": jk.get("pbxb64cwd", str(Path(pbx).parent) if pbx else ""),
        "DefaultTarget": "x64",
        "FontFamily": "Consolas",
        "FontSize": "12",
        "Theme": "Light",
        "OutputHeight": "15",
        "ShowLineNumbers": "1",
        "ShowWhitespace": "0",
        "ShowEOL": "0",
        "AutoIndent": "1",
        "BraceHighlight": "1",
        "UseTabs": "0",
        "IndentWidth": "4",
        "RightMargin": "0",
        "RestoreSession": "1",
        "AutoSaveBeforeBuild": "1",
        "CloseOnSuccess": "0",
        "Encoding": "GBK",
        "JkIdeExe": first_existing([Path(r"D:\JK-IDE\JK-IDE.exe"), Path(r"C:\JK-IDE\JK-IDE.exe")]),
        "Pb64Help": first_existing([PACKAGE_ROOT / "jkide" / "PB64Basic.chm", PACKAGE_ROOT / "PB64Basic.chm"]),
        "PbwinHelp": first_existing([Path(pbwin).parent / "PBWin.chm" if pbwin else "", PACKAGE_ROOT / "PBWin.chm"]),
        "VisualDesigner": first_existing([Path(r"D:\JK-IDE\JK_VD.exe"), Path(r"C:\JK-IDE\JK_VD.exe")]),
        "SignTool": "",
        "SignArguments": "sign /fd SHA256 {file}",
    }
    settings.update(discover_android(pb64))
    return settings


def load_settings() -> dict[str, str]:
    settings = default_settings()
    cp = configparser.ConfigParser(interpolation=None)
    if CONFIG_PATH.is_file():
        try:
            cp.read(CONFIG_PATH, encoding="utf-8-sig")
            for section in ("Paths", "Compilers", "Editor"):
                if cp.has_section(section):
                    for key, value in cp.items(section):
                        canonical = next((k for k in settings if k.lower() == key.lower()), key)
                        # Keep previous working values when a new install cannot find an old tool.
                        if value or canonical not in settings or not settings[canonical]:
                            settings[canonical] = value.strip()
        except (OSError, configparser.Error):
            pass
    jdk = settings.get("AndroidJdk", "")
    if jdk and not (Path(jdk) / "bin" / "java.exe").is_file():
        fallback = default_settings().get("AndroidJdk", "")
        if fallback and (Path(fallback) / "bin" / "java.exe").is_file():
            settings["AndroidJdk"] = fallback
    return settings


def save_settings(settings: dict[str, str]) -> None:
    cp = configparser.ConfigParser(interpolation=None)
    cp.optionxform = str
    compiler_keys = {"Pb64Exe", "Pb64Wrapper", "Pb64Cwd", "Pb64Runtime", "Pb64RuntimeX86", "Pb64PortTool", "Pb64PortEnabled",
                     "PbwinExe", "PbwinCwd", "PbwinInc", "Pbxb64Exe", "Pbxb64Cwd", "DefaultTarget",
                     "AndroidRoot", "AndroidBuildScript", "AndroidPb64Exe", "AndroidSdk", "AndroidNdk", "AndroidJdk",
                     "AndroidGradle", "AndroidBaseline", "SignTool", "SignArguments"}
    editor_keys = {"FontFamily", "FontSize", "Theme", "OutputHeight", "ShowLineNumbers", "ShowWhitespace", "ShowEOL",
                   "AutoIndent", "BraceHighlight", "UseTabs", "IndentWidth", "RightMargin", "RestoreSession",
                   "AutoSaveBeforeBuild", "CloseOnSuccess", "Encoding"}
    cp["Paths"] = {k: v for k, v in settings.items() if k not in compiler_keys | editor_keys}
    cp["Compilers"] = {k: settings[k] for k in sorted(compiler_keys) if k in settings}
    cp["Editor"] = {k: settings[k] for k in sorted(editor_keys) if k in settings}
    with CONFIG_PATH.open("w", encoding="utf-8", newline="\n") as f:
        cp.write(f)


def load_json(path: Path, default):
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
        return value
    except (OSError, ValueError, TypeError):
        return default


def save_json(path: Path, value) -> None:
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")
    os.replace(tmp, path)


SETTINGS = load_settings()
