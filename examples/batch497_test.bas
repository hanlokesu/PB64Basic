#CONSOLE ON
' batch 497 self-check: PB/Win MIX_* built-in equates, column-major 2D arrays
' (first subscript fastest), inline data label range for CODEPTR(End)-CODEPTR(Start),
' and XPRINT COPY / bare XPRINT forms covered by Gary Beene batch 21 samples.
#DIM ALL

SUB CheckLabelRange(BYREF fails AS LONG)
    LOCAL n AS LONG
    n = CODEPTR(EndData) - CODEPTR(StartData)
    IF n <> 4 THEN fails = fails + 1
    PRINT "label range="; n
    EXIT SUB
StartData:
    !db 11, 22, 33, 44
EndData:
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL i, j AS LONG
    DIM a(0 TO 1, 0 TO 1) AS LONG
    DIM flat(0 TO 3) AS LONG AT VARPTR(a(0, 0))

    IF %MIX_BLACKNESS <> 1 THEN fails = fails + 1
    IF %MIX_COPYSRC <> 13 THEN fails = fails + 2
    IF %MIX_MERGESRC <> 15 THEN fails = fails + 4
    IF %MIX_WHITENESS <> 16 THEN fails = fails + 8

    a(0, 0) = 10
    a(0, 1) = 20
    a(1, 0) = 30
    a(1, 1) = 40
    ' PB 2D arrays are column-major: first subscript advances fastest in memory.
    IF flat(0) <> 10 OR flat(1) <> 30 OR flat(2) <> 20 OR flat(3) <> 40 THEN
        fails = fails + 16
    END IF
    FOR i = 0 TO 1
        FOR j = 0 TO 1
            IF flat(i + 2 * j) <> a(i, j) THEN fails = fails + 32
        NEXT j
    NEXT i

    CheckLabelRange fails
    PRINT "mix="; %MIX_BLACKNESS; ","; %MIX_COPYSRC; ","; %MIX_MERGESRC; ","; %MIX_WHITENESS
    PRINT "flat="; flat(0); ","; flat(1); ","; flat(2); ","; flat(3)
    PRINT "VERSION="; VERSION$
    PRINT "batch497 fails="; fails
    FUNCTION = fails
END FUNCTION