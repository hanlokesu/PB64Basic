#CONSOLE ON
' batch 493 self-check: two-dimensional dynamic array with an explicit 0 lower
' bound (`REDIM d(0 TO n1, 0 TO n2)`), as Gary Beene 1534 does before writing
' distances(i1, 0).  PB64 v0.2.285 raised "Error 9: Subscript/Pointer out of
' range" on the very first element write.

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL n1 AS LONG, n2 AS LONG
    LOCAL i AS LONG, j AS LONG
    LOCAL d() AS LONG
    fails = 0
    n1 = 2
    n2 = 3
    REDIM d(0 TO n1, 0 TO n2)
    FOR i = 0 TO n1
        d(i, 0) = i + 100
    NEXT i
    FOR j = 0 TO n2
        d(0, j) = j + 200
    NEXT j
    d(n1, n2) = 999
    IF d(0, 0) <> 200 THEN fails = fails + 1
    IF d(2, 0) <> 102 THEN fails = fails + 1
    IF d(0, 3) <> 203 THEN fails = fails + 1
    IF d(2, 3) <> 999 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch493 fails="; fails
    FUNCTION = fails
END FUNCTION