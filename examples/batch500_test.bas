#CONSOLE ON
' batch 500 self-check: GRAPHIC POLYGON with a PolyPoints UDT converts
' SINGLE vertex coordinates to LONG with PB/Win's round-to-nearest,
' ties-to-even rule, not C truncation.
' Vertices (4.7,4.7)-(12.7,4.7)-(4.7,12.7) round to (5,5)-(13,5)-(5,13);
' truncation would use (4,4)-(12,4)-(4,12) and paint (4,6) while losing (10,7).
#DIM ALL

TYPE MyPolyPoints
    Count AS LONG
    x1 AS SINGLE : y1 AS SINGLE
    x2 AS SINGLE : y2 AS SINGLE
    x3 AS SINGLE : y3 AS SINGLE
END TYPE

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL hBmp AS LONG
    LOCAL px AS DWORD
    LOCAL p AS MyPolyPoints

    GRAPHIC BITMAP NEW 32, 32 TO hBmp
    IF hBmp = 0 THEN
        PRINT "bitmap alloc failed"
        FUNCTION = 97
        EXIT FUNCTION
    END IF
    GRAPHIC ATTACH hBmp, 0
    GRAPHIC COLOR %Black, %White
    GRAPHIC CLEAR %White

    p.Count = 3
    p.x1 = 4.7 : p.y1 = 4.7
    p.x2 = 12.7 : p.y2 = 4.7
    p.x3 = 4.7 : p.y3 = 12.7
    GRAPHIC POLYGON p, %Red, %Red

    GRAPHIC GET PIXEL (4, 6) TO px
    IF px <> &HFFFFFF THEN fails = fails + 1     ' truncation paints this pixel
    GRAPHIC GET PIXEL (10, 7) TO px
    IF px = &HFFFFFF THEN fails = fails + 2      ' only rounded vertices paint this
    GRAPHIC GET PIXEL (6, 6) TO px
    IF px = &HFFFFFF THEN fails = fails + 4      ' interior must be painted

    PRINT "px(4,6)="; HEX$(px, 6); " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION