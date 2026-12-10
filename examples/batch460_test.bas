#CONSOLE ON
' batch 460 self-check: v0.2.245 is the CHM index-order packaging release.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF VERSION$ <> "v0.2.257" THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch460 fails="; fails
    FUNCTION = fails
END FUNCTION
