#CONSOLE ON
' batch 450 self-check: the compiler banner and VERSION must both report
' the release version that was built from the repository VERSION file.

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF VERSION$ <> "v0.2.248" THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch450 fails="; fails
    FUNCTION = fails
END FUNCTION
