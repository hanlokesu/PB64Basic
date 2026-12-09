' batch469: DIM ... AT absolute array regression.
' The user sample stores 0..10 as MKL$() in a 44-byte STRING and reads them back
' through DIM m(10) AS DWORD AT VARPTR(s).  A wrong wrapper or ABI width made all
' eleven values print as zero.  This headless test fails if any value is wrong.
#COMPILE EXE
#DIM ALL

FUNCTION PBMAIN () AS LONG
    LOCAL s AS STRING*44
    LOCAL i AS LONG
    LOCAL fails AS LONG
    DIM m(10) AS DWORD AT VARPTR(s)

    FOR i = 0 TO 10
        MID$(s, 4 * i + 1, 4) = MKL$(i)
    NEXT

    FOR i = 0 TO 10
        IF m(i) <> i THEN INCR fails
    NEXT

    OPEN "batch469_out.txt" FOR OUTPUT AS #1
    PRINT #1, "FAILURES:"; fails
    CLOSE #1
    FUNCTION = fails
END FUNCTION
