' =====================================================================
' PB64Basic Enhanced - batch 442 - Win64 pointer fields and LV_COLUMN
'   Regression for the batch 9 fixes:
'   1. BITMAP.bmBits is LPVOID.  WinGDI.inc declares it AS DWORD; the
'      compiler must still lay it out as an 8-byte pointer on x64, so
'      SizeOf(BITMAP) = 32 and GetObjectA can fill bmWidth/bmHeight.
'   2. LV_COLUMNW.pszText is WSTRINGZ PTR.  On x64 LV_COLUMN must be
'      56 bytes with pszText at 16 and cchTextMax at 24 (i686: 44/12/20).
'   Expected: bitmap=32 lv=56 fails=0 / exit code 0
' =====================================================================
#COMPILE EXE
#CONSOLE ON
#DIM ALL
#INCLUDE "Win32Api.inc"
#INCLUDE "CommCtrl.inc"

FUNCTION PBMAIN () AS LONG
    LOCAL fails AS LONG
    LOCAL bm    AS BITMAP
    LOCAL lvc   AS LV_COLUMN
    LOCAL hDC   AS DWORD
    LOCAL hBmp  AS DWORD
    LOCAL r     AS LONG

    fails = 0
    hDC = CreateCompatibleDC(0)
    hBmp = GetCurrentObject(hDC, %OBJ_BITMAP)
    r = GetObject(hBmp, SizeOf(bm), bm)
    IF r <> SizeOf(bm) THEN fails = fails + 1
    IF bm.bmWidth <> 1 THEN fails = fails + 1
    IF bm.bmHeight <> 1 THEN fails = fails + 1

#IF %DEF(%PB64_TARGET_64)
    IF SizeOf(bm) <> 32 THEN fails = fails + 1
    IF SizeOf(lvc) <> 56 THEN fails = fails + 1
#ELSE
    IF SizeOf(bm) <> 24 THEN fails = fails + 1
    IF SizeOf(lvc) <> 44 THEN fails = fails + 1
#ENDIF

    PRINT "bitmap="; SizeOf(bm); " lv="; SizeOf(lvc); " width="; bm.bmWidth; " height="; bm.bmHeight; " fails="; fails
    IF fails = 0 THEN PRINT "=== FAILURES: 0"
    IF hBmp THEN DeleteObject(hBmp)
    IF hDC THEN DeleteDC(hDC)
    FUNCTION = fails
END FUNCTION
