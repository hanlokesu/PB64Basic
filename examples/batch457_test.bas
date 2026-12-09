#CONSOLE ON
' batch 457 self-check: VERSION must report the release built from VERSION.
' This batch changes JK-IDE help deployment and setup wording, not the compiler.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF VERSION$ <> "v0.2.253" THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch457 fails="; fails
    FUNCTION = fails
END FUNCTION