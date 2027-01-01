# PB64Basic IDE — useful downloads, examples and references

These links are starting points, not a claim that every third-party example is already 64-bit compatible. Keep original PowerBASIC source unchanged when testing compatibility. A 32-bit DLL cannot be loaded into a 64-bit process; use a real 64-bit build or a compatible replacement.

## PB64Basic

- Project and source: https://github.com/hanlokesu/PB64Basic
- Latest release: https://github.com/hanlokesu/PB64Basic/releases/latest
- All releases and evidence videos: https://github.com/hanlokesu/PB64Basic/releases
- Issues and bug reports: https://github.com/hanlokesu/PB64Basic/issues
- Community forum: https://bbs.pb64basic.com/
- IDE request/discussion: https://bbs.pb64basic.com/viewtopic.php?t=30
- Original PowerBasilisk upstream: https://github.com/benstopics/powerbasilisk

## PowerBASIC and IDE references

- PowerBASIC home: https://www.powerbasic.com/
- PowerBASIC peer-support forums: https://forum.powerbasic.com/
- PUMP PowerBASIC forum: https://pump.richheimer.de/
- JK-IDE download/setup discussion: http://pump.richheimer.de/showthread.php?tid=120
- IT-Berater PowerBASIC forum: https://forum.it-berater.org/
- Gary Beene's PowerBASIC information and examples: https://www.garybeene.com/
- GSFSoftware tutorial repository: https://github.com/gsfsoftware/Tutorials
- GSFSoftware tutorial downloads: https://www.gsfsoftware.co.uk/PBTutorials/
- Third-party tutorial packages: https://www.gsfsoftware.co.uk/PBTutorials/Win%203rd%20Party.htm

JK-IDE and JK_VD are separate copyrighted products. PB64Basic IDE does not redistribute them. The links above are provided for users who independently hold or obtain those tools.

## Bundled 64-bit compatibility libraries

### RMChart for PB64Basic

- PB64Basic RMChart source and package folders: https://github.com/hanlokesu/PB64Basic/tree/main/rmchart
- Original RMChart package mirror supplied as a release asset: https://github.com/hanlokesu/PB64Basic/releases/download/v0.2.318/RMCHART.zip
- Chart tutorial index: https://gsfsoftware.co.uk/PBTutorials/Keywords/CHARTS.html
- RMChart introduction: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart.zip
- Pie-chart example: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart_PieChart.zip
- Bar-chart example: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart_BarChart.zip
- Active-chart application: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/ThirdParty_RMChart_ActiveChart.zip
- Dashboard example: https://gsfsoftware.co.uk/PBTutorials/TutorialFiles/RMCHART.zip

### MLG for PB64Basic

- PB64Basic MLG source and package folders: https://github.com/hanlokesu/PB64Basic/tree/main/mlg
- Grid/MLG tutorial index: https://gsfsoftware.co.uk/PBTutorials/Keywords/GRID.html
- All third-party tutorial packages: https://www.gsfsoftware.co.uk/PBTutorials/Win%203rd%20Party.htm
- MLG demonstrations in the GSFSoftware repository: https://github.com/gsfsoftware/Tutorials
- MLG-related PlanetSquires discussions: https://www.planetsquires.com/protect/forum/index.php?topic=3375.0 and https://www.planetsquires.com/protect/forum/index.php?topic=3687.0

The main PB64Basic README lists the individual MLG, CDEF, MLG Lite, CSV and SQL-backed grid example archives and browser-readable source pages.

### SQLite

- SQLite official site: https://www.sqlite.org/
- SQLite C API introduction: https://www.sqlite.org/cintro.html
- SQLite download page: https://www.sqlite.org/download.html
- SQL tutorial category: https://www.gsfsoftware.co.uk/PBTutorials/Keywords/SQL.html
- GSFSoftware SQLite part 1 source: https://github.com/gsfsoftware/Tutorials/tree/master/ThirdParty_SQLlite_part1
- GSFSoftware SQLite part 2 source: https://github.com/gsfsoftware/Tutorials/tree/master/ThirdParty_SQLlite_part2
- SQLite callback example discussion: https://forum.powerbasic.com/forum/user-to-user-discussions/powerbasic-for-windows/37810-sqlite-query-with-callback
- PowerBASIC SQLite wrapper discussion: https://stackoverflow.com/questions/65300501/create-bstr-from-asciiz-ptr-in-powerbasic-sqlite3-wrapper

PB64Basic's dynamic and static SQLite routes, verified matrix, and bundled architecture-specific folders are documented in the main README. Never mix x64 and i686 SQLite binaries.

## Android build tools

Use versions compatible with the PB64Basic Android builder and record the selected paths in **Options → Settings**.

- Android SDK command-line tools: https://developer.android.com/studio#command-line-tools-only
- Android NDK downloads: https://developer.android.com/ndk/downloads
- Android NDK ABI guidance: https://developer.android.com/ndk/guides/abis
- Gradle releases: https://gradle.org/releases/
- Eclipse Temurin JDK downloads: https://adoptium.net/temurin/releases/
- Android application fundamentals: https://developer.android.com/guide/components/fundamentals

The IDE currently exposes ARM64, x86_64 and dual-ABI Android builds. It does not expose an unsupported 32-bit Android ABI.

## Maintainers only

End users do not need Python or these packages to run the frozen `PB64BasicIDE.exe`.

- Python: https://www.python.org/downloads/windows/
- Tk documentation: https://docs.python.org/3/library/tkinter.html
- PyInstaller: https://pyinstaller.org/
- tkinterdnd2: https://github.com/pmgagne/tkinterdnd2
- LLVM releases: https://github.com/llvm/llvm-project/releases
- Rust: https://www.rust-lang.org/tools/install
