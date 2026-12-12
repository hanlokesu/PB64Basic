#CONSOLE ON
' batch 478 self-check: version and batch-16 runtime/parser fixes.
%DC_BRUSH = 18
%DC_PEN = 19
%RGB_SALMON = &H007280FA&

TYPE SortPair
    key AS LONG
END TYPE

FUNCTION SortAsc(a AS SortPair, b AS SortPair) AS LONG
    IF a.key < b.key THEN FUNCTION = -1 : EXIT FUNCTION
    IF a.key > b.key THEN FUNCTION = 1 : EXIT FUNCTION
END FUNCTION

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL i AS LONG
    LOCAL x AS LONG
    LOCAL xMax AS LONG
    LOCAL hit AS LONG
    DIM p(1 TO 3) AS SortPair

    fails = 0
    IF LEFT$(VERSION$(), 5) <> "v0.2." OR VAL(MID$(VERSION$(), 6)) < 269 THEN fails = fails + 1
    IF %DC_BRUSH <> 18 THEN fails = fails + 2
    IF %DC_PEN <> 19 THEN fails = fails + 4
    IF %RGB_SALMON <> &H007280FA& THEN fails = fails + 8

    p(1).key = 30 : p(2).key = 10 : p(3).key = 20
    ARRAY SORT p(1), CALL SortAsc
    IF p(1).key <> 10 OR p(2).key <> 20 OR p(3).key <> 30 THEN fails = fails + 16

    xMax = 5 : x = 3 : hit = 0
    SELECT CASE x
        CASE = xMax
            hit = 1
        CASE ELSE
            hit = 2
    END SELECT
    IF hit <> 2 THEN fails = fails + 32

    PRINT "VERSION="; VERSION$
    PRINT "batch478 fails="; fails
    FUNCTION = fails
END FUNCTION
