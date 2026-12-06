#CONSOLE ON
' batch 444 self-check: the compiler's native-width rules for GDI+ tokens and
' callback fields.  The x64 GdiplusStartupInput layout is 24 bytes:
'   GdiplusVersion (4) + pad (4) + DebugEventCallback (8) + two LONGs (8).
TYPE GDIINPUT
    GdiplusVersion AS DWORD
    DebugEventCallback AS DWORD
    SuppressBackgroundThread AS LONG
    SuppressExternalCodecs AS LONG
END TYPE

GLOBAL gToken AS DWORD

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF SIZEOF(GDIINPUT) <> 24 THEN fails = fails + 1
    IF SIZEOF(gToken) <> 8 THEN fails = fails + 1
    PRINT "SIZEOF(GDIINPUT)="; SIZEOF(GDIINPUT)
    PRINT "SIZEOF(gToken)="; SIZEOF(gToken)
    PRINT "batch444 fails="; fails
    FUNCTION = fails
END FUNCTION
