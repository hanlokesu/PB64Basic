#CONSOLE ON
' batch 455 self-check: VERSION must report the release built from VERSION.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF VERSION$ <> "v0.2.256" THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch455 fails="; fails
    FUNCTION = fails
END FUNCTION
