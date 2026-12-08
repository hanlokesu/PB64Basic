#CONSOLE ON
' batch 453 self-check: VERSION must report the release built from VERSION.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF VERSION$ <> "v0.2.247" THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch453 fails="; fails
    FUNCTION = fails
END FUNCTION
