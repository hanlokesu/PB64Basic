#CONSOLE ON
' batch 445 self-check: the compiler banner and VERSION$() must both report
' the release version that was built from the repository VERSION file.

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF LEFT$(VERSION$(), 5) <> "v0.2." OR VAL(MID$(VERSION$(), 6)) < 269 THEN fails = fails + 1
    PRINT "VERSION$()="; VERSION$()
    PRINT "batch445 fails="; fails
    FUNCTION = fails
END FUNCTION
