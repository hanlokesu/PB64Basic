' =====================================================================
' PB64Basic Enhanced - batch 433 - x64 auto-widen a pointer return
'   A function declared AS DWORD that returns a PTR-typed local must
'   return the full 64-bit address on x64, without editing the source to
'   AS QUAD.  The global's image address has a non-zero high 32 bits, so a
'   truncated return cannot compare equal to VARPTR(g).
'   Expected output: ptr-match= 0
'   === FAILURES: 0
' =====================================================================
#COMPILE EXE
#DIM ALL

GLOBAL g_probe AS LONG

FUNCTION MyPtr() AS DWORD
    LOCAL p AS LONG PTR
    p = VARPTR(g_probe)
    FUNCTION = p
END FUNCTION

' Genuine 32-bit numeric result must keep DWORD width.
FUNCTION NumericDword() AS DWORD
    LOCAL n AS DWORD
    n = 123
    FUNCTION = n
END FUNCTION

FUNCTION PBMAIN() AS LONG
    LOCAL p AS LONG PTR
    LOCAL n AS DWORD
    LOCAL fails AS LONG

    fails = 0
    p = MyPtr()
    IF p <> VARPTR(g_probe) THEN fails = fails + 1
    n = NumericDword()
    IF n <> 123 THEN fails = fails + 1

    OPEN "batch433_out.txt" FOR OUTPUT AS #1
    PRINT #1, "ptr-match= " & STR$(fails)
    IF fails = 0 THEN
        PRINT #1, "=== FAILURES: 0"
        FUNCTION = 0
    ELSE
        PRINT #1, "=== FAILURES: " & STR$(fails)
        FUNCTION = 1
    END IF
    CLOSE #1
END FUNCTION
