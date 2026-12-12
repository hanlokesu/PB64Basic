#CONSOLE ON
' batch 459 self-check: v0.2.244 is the packaging release that puts the
' rebuilt JK-IDE userdll.dll inside the official zip.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF LEFT$(VERSION$(), 5) <> "v0.2." OR VAL(MID$(VERSION$(), 6)) < 269 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch459 fails="; fails
    FUNCTION = fails
END FUNCTION
