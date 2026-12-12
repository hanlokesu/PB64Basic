#CONSOLE ON
' batch 458 self-check: VERSION must report the release built from VERSION.
' This batch adds the Unicode TEXTOUT wrapper, wide TRIM$ handling and the
' caption-less popup non-client fix from the batch 12 Gary Beene run.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF LEFT$(VERSION$(), 5) <> "v0.2." OR VAL(MID$(VERSION$(), 6)) < 269 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch458 fails="; fails
    FUNCTION = fails
END FUNCTION
