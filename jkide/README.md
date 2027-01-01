# JK-IDE integration

This folder contains the JK-IDE add-on for PB64Basic and the bundled offline
help file:

- [`README-jkide.md`](README-jkide.md) - install, upgrade, Compilers menu, and help integration
- [`PB64Basic.chm`](PB64Basic.chm) - the offline PB64Basic language reference
- `JKIDE.ini`, `User_*.bas`, `userdll.dll`, and the setup helpers

## PB64Basic CHM

[`PB64Basic.chm`](PB64Basic.chm) is the offline help set shipped with PB64Basic.
It contains 986 topic pages plus an index, covering statements and functions,
syntax, remarks, examples, cross-references, and the independent PB64Basic IDE guide.

![PB64Basic CHM open at the PRINT AT topic](../assets/pb64basic-chm-hd.png)

*The bundled help opened at the `PRINT AT` statement page: contents tree on the
left, syntax and remarks on the right.*

To open it, download `PB64Basic.chm` and double-click it. If Windows blocks a
file downloaded from the internet, open **Properties**, select **Unblock**, and
open the file again. `Setup.bat` installs the same help into JK-IDE for native
F1 and the add-on **PB64BASIC.CHM** entry; see
[Help integration](README-jkide.md#help-integration).
