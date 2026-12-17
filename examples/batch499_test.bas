#CONSOLE ON
' batch 499 self-check: GRAPHIC BITMAP LOAD with explicit width/height equal
' to the native BMP size must keep the original 24-bit pixels (not 565).
' The fixture is a 4x4 BMP with every channel = 1; 565 rounding gives 0.
#DIM ALL

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL sFile AS STRING
    LOCAL hBmp AS DWORD
    LOCAL px AS DWORD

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
    GRAPHIC GET PIXEL (0, 0) TO px
    IF px <> &H010101 THEN fails = fails + 1
    IF px = &H000000 THEN fails = fails + 2

    PRINT "pixel="; HEX$(px, 6); " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION