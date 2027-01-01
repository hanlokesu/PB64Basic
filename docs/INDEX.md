# PB64Basic documentation map

The main [README](../README.md) is the authoritative changelog and reference.
Use this page when you need one task-specific entry point.

## Start here

- [Download the latest release](https://github.com/hanlokesu/PB64Basic/releases/latest)
- [Getting Started](../README.md#getting-started-new-users)
- [Setup troubleshooting](../SETUP.md)
- [Latest changes](https://github.com/hanlokesu/PB64Basic/releases)

## Compiler and targets

- [Build targets: x64 and x86](TARGETS.md)
- [Build from source](../README.md#build)
- [Usage and command-line examples](../README.md#usage)
- [Statement coverage matrix](statement-coverage.md)

## Charts

- [RMChart with PB64Basic](../README.md#rmchart-with-pb64basic) — clean-room 64-bit `RMCHART.dll` exporting all 186 `RMC_*` functions declared in the original `rmchart.inc`, bundled in `rmchart\`; x64 uses the replacement DLL, i686 uses the original 32-bit DLL, existing source compiles unchanged.

## Grids

- [MLG with PB64Basic](../README.md#mlg-with-pb64basic) — clean-room 64-bit MyLittleGrid (`MYLITTLEGRID`) as both `MLG.dll` and static `MLG.SLL`, bundled in `mlg\`; all 201 message/notification constants of `MLG.INC` handled, existing source compiles unchanged with its own `MLG.INC`, plus the original GSFSoftware and forum example links.

## Database

- [SQLite with PB64Basic](../README.md#sqlite-with-pb64basic) — bundled SQLite 3.55.0 for x64 and i686: dynamic `sqlite3.dll` and static `sqlite3.obj` routes, 20-function API subset, 11-step probe verified in all four x64/i686 × dynamic/static combinations, plus the original GSFSoftware SQLite tutorial and PowerBASIC forum example links.

## Spinners and splash screens

- [zSpinPB10 with PB64Basic](../README.md#zspinpb10-with-pb64basic) — clean-room 64-bit static `zSpinPB10.sll` implementing `ZSPINNERINIT` and `ZSPINNERCLOSE`, bundled in `zspin\` with a synthetic `demo.ski`; bare `#LINK "zSpinPB10.sll"` is redirected on x64, existing GSFSoftware splash-screen tutorials compile unchanged, plus original tutorial links.

## Dialogs and message boxes

- [PBUtils with PB64Basic](../README.md#pbutils-with-pb64basic) — clean-room 64-bit static `PBUtils.sll` implementing `PBMsgbox` and `PBRemoveString`, bundled in `pbutils\`; bare `#LINK "PBUtils.SLL"` is redirected on x64, existing GSFSoftware `Projects_MsgBox_part3` tutorial compiles unchanged, plus original tutorial links.

## IDE and help

- [PB64Basic IDE](../pb64basic_ide/README.md) — independent frozen editor, project workflow, interactive Output, x64/i686/PBWin/Android builds, tools and visual DDT designer.
- [IDE and JK-IDE workflow matrix](../pb64basic_ide/JKIDE-COMPATIBILITY.md)
- [IDE downloads and useful links](../pb64basic_ide/USEFUL-LINKS.md)
- [JK-IDE integration](../jkide/README-jkide.md)
- [JK-IDE integration summary](../README.md#jk-ide-integration-and-pb64basic-help)
- [PB64Basic CHM help file](../jkide/PB64Basic.chm)
- [Help installation details](../jkide/README-jkide.md#help-integration)

## Platforms

- [PB/CC console support](PBCC.md)
- [Android APK builder](../PB64Basic-Android/README.md)
- [Android build path in JK-IDE](../README.md#jk-ide-integration-and-pb64basic-help)

## More

- [Examples](../examples)
- [Releases](https://github.com/hanlokesu/PB64Basic/releases)
- [Discussions](https://github.com/hanlokesu/PB64Basic/discussions)
- [Issues](https://github.com/hanlokesu/PB64Basic/issues)
