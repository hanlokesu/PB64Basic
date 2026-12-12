#CONSOLE ON
' batch 457 self-check: VERSION must report the release built from VERSION.
' This batch changes JK-IDE help deployment and setup wording, not the compiler.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF LEFT$(VERSION$(), 5) <> "v0.2." OR VAL(MID$(VERSION$(), 6)) < 269 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch457 fails="; fails
    FUNCTION = fails
END FUNCTION