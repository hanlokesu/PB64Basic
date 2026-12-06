' =====================================================================
' PB64Basic Enhanced - batch 443 - COLOR identifier and x64 pointers
'   Regression for the batch 10 fixes:
'   1. A variable named Color must still be assignable: "Color = 12345"
'      used to be parsed as the console COLOR statement (0217).
'   2. A Quad local is 8 bytes on x64, the storage used for HTREEITEM
'      handles and GDI/GL pointers in 0127/1221/0696.
'   Expected: color=12345 quad=8 fails=0 / exit code 0
' =====================================================================
#COMPILE EXE
#CONSOLE ON
#DIM ALL
#INCLUDE "Win32Api.inc"

FUNCTION PBMAIN () AS LONG
    LOCAL fails AS LONG
    LOCAL Color AS LONG
    LOCAL p     AS QUAD

    fails = 0
    Color = 12345
    IF Color <> 12345 THEN fails = fails + 1

#IF %DEF(%PB64_TARGET_64)
    IF SizeOf(p) <> 8 THEN fails = fails + 1
#ELSE
    IF SizeOf(p) <> 8 THEN fails = fails + 1
#ENDIF

    PRINT "color="; Color; " quad="; SizeOf(p); " fails="; fails
    IF fails = 0 THEN PRINT "=== FAILURES: 0"
    FUNCTION = fails
END FUNCTION
