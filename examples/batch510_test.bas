#CONSOLE ON
' batch 510 self-check: GRAPHIC GET CLIENT on a memory bitmap returns 0x0
' like PB/Win 10 (no window client area). GRAPHIC GET CANVAS still reports
' the bitmap dimensions. Sample 1101 relies on imgX/imgY staying 0 so its
' zero-size GRAPHIC RENDER draws a 1x1 marker instead of a 48x48 smear.
#DIM ALL

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL sFile AS STRING
    LOCAL hBmp AS DWORD
    LOCAL cw AS LONG, ch AS LONG
    LOCAL vw AS LONG, vh AS LONG

    sFile = "examples\batch499_test.bmp"
    IF LEN(DIR$(sFile)) = 0 THEN sFile = "batch499_test.bmp"
    IF LEN(DIR$(sFile)) = 0 THEN
        PRINT "BMP fixture missing"
        FUNCTION = 99
        EXIT FUNCTION
    END IF

    GRAPHIC BITMAP LOAD sFile, 4, 4 TO hBmp
    IF hBmp = 0 THEN
        PRINT "BMP load failed"
        FUNCTION = 98
        EXIT FUNCTION
    END IF
    GRAPHIC ATTACH hBmp, 0
    GRAPHIC GET CLIENT TO cw, ch
    GRAPHIC GET CANVAS TO vw, vh
    GRAPHIC BITMAP END

    IF cw <> 0 OR ch <> 0 THEN fails = fails + 1
    IF vw <> 4 OR vh <> 4 THEN fails = fails + 2

    PRINT "CLIENT="; cw; "x"; ch; " CANVAS="; vw; "x"; vh; " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION