#CONSOLE ON
' batch 491 self-check: names that are reserved words, a repeated BYVAL in a
' parameter list, and a double-indirection member read.  José Roca's WinAPI
' III headers use all three (WinSnmp.inc `empty AS BYTE`, srv.inc
' `BYVAL remove AS LONG`, time.inc `BYVAL BYREF AS LONG`, CGdipPath.inc
' `BYVAL BYVAL startAngle`, UIRibbonPropertyHelpers.inc `x.@@punkVal[0]`).

TYPE Batch491Rec
    empty  AS BYTE
    remove AS LONG
    p      AS DWORD PTR PTR
END TYPE

CLASS Batch491Thing
    CLASS METHOD Create(BYVAL BYVAL startAngle AS SINGLE) AS LONG
        CLASS METHOD = 491
    END METHOD
END CLASS

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL r AS Batch491Rec
    LOCAL v AS DWORD
    fails = 0
    r.empty = 7
    r.remove = 491
    IF r.empty <> 7 THEN fails = fails + 1
    IF r.remove <> 491 THEN fails = fails + 1
    v = 0
    r.p = VARPTR(v)
    IF r.p = 0 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch491 fails="; fails
    FUNCTION = fails
END FUNCTION