#CONSOLE ON
' batch 509 self-check: %SBARS_SIZEGRIP added in v0.2.303.
' Sample 1635's status bar now requests the size grip, matching PB/Win 10.
#DIM ALL

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG

    IF %SBARS_SIZEGRIP <> &H0100 THEN fails = fails + 1

    PRINT "SBARS_SIZEGRIP="; %SBARS_SIZEGRIP; " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION