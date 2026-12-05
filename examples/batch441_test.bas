' =====================================================================
' PB64Basic Enhanced - batch 441 - i64 CV arguments + non-constant STATIC bounds
'   Batch 441 closes the two batch 9 leftovers:
'   0433 Cvl(bmp$, x): pb_cv_int declares (ptr, i64, i64, i64), but the
'   codegen emitted i32 arguments.  Under x86 cdecl the merged stack slot
'   produced n = 0x0000000100000004 and the byte loop read an unmapped
'   page.  Dim Mask(1 To w*h/8) As Static Byte also baked a zero-length
'   array because the bound is not a compile-time constant, raising Error 9
'   on the first Bit Reset.
'   Expected: cvl>0 / mask=254 / dyn=7 / fails=0 / exit code 0
' =====================================================================
#COMPILE EXE
#CONSOLE ON
#DIM ALL

FUNCTION PBMAIN () AS LONG
    LOCAL fails AS LONG
    LOCAL n     AS LONG
    LOCAL w     AS LONG
    LOCAL h     AS LONG
    LOCAL s     AS STRING

    fails = 0
    w = 16
    h = 8
    s = STRING$(w*h\8, 0)
    MID$(s, 1) = CHR$(0, 0, 255, 0, 0, 0, 0, 0)

    n = CVL(s, 1)
    IF n <= 0 THEN fails = fails + 1

    DIM Mask(1 TO w*h/8) AS STATIC BYTE
    MASK(1) = 255
    BIT RESET MASK(1), 0
    IF MASK(1) <> 254 THEN fails = fails + 1

    DIM Dyn(1 TO w*h\8) AS BYTE
    DYN(1) = 7
    IF DYN(1) <> 7 THEN fails = fails + 1

    OPEN "batch441_result.txt" FOR OUTPUT AS #1
    PRINT #1, "cvl="; n
    PRINT #1, "mask="; MASK(1)
    PRINT #1, "dyn="; DYN(1)
    PRINT #1, "fails="; fails
    CLOSE #1

    IF fails = 0 THEN PRINT "=== FAILURES: 0"
    FUNCTION = fails
END FUNCTION
