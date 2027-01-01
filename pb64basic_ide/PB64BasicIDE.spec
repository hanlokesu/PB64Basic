# Build a self-contained Windows GUI executable; Python is not required at run time.
from pathlib import Path
from PyInstaller.utils.hooks import collect_data_files

ROOT = Path(SPECPATH).resolve().parent

a = Analysis(
    [str(ROOT / "pb64basic_ide" / "PB64BasicIDE.py")],
    pathex=[str(ROOT)],
    binaries=[],
    datas=collect_data_files("tkinterdnd2"),
    hiddenimports=["tkinterdnd2", "tkinterdnd2.TkinterDnD"],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=1,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.datas,
    [],
    name="PB64BasicIDE",
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
)
