"""PB64Basic IDE entry point.  The release EXE is frozen with PyInstaller."""
from pathlib import Path
import sys

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from pb64basic_ide.app import run

if __name__ == "__main__":
    raise SystemExit(run())
