#CONSOLE ON
' batch 452 self-check: VERSION must report the release built from VERSION.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF VERSION$ <> "v0.2.266" THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch452 fails="; fails
    FUNCTION = fails
END FUNCTION
