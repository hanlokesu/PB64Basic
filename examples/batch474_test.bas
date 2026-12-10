#CONSOLE ON
' batch 474 self-check: target-aware fixtures and the CQUD widening fix
' must hold on both the 64-bit and the 32-bit target.

#DIM ALL

TYPE SigData
    aSig(0 TO 6) AS DWORD
END TYPE

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL l AS LONG
    LOCAL q AS QUAD
    DIM F AS SigData

    fails = 0

    F.aSig(6) = &HFC45BD66
    IF CQUD(F.aSig(6)) <> 4232428902 THEN fails = fails + 1

#IF %TARGET_32
    PRINT "target=i686"
#ELSE
    PRINT "target=x64"
#ENDIF

    IF SIZEOF(l) <> 4 THEN fails = fails + 1
    IF SIZEOF(q) <> 8 THEN fails = fails + 1

    PRINT "batch474 fails="; fails
    FUNCTION = fails
END FUNCTION
