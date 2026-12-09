' batch470: release smoke for DIM ... AT absolute arrays after the v0.2.255
' wrapper change.  The compiler and ABI are unchanged, so this guards the
' DIM AT path that broke in the earlier wrapper/version mismatch.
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

    OPEN "batch470_out.txt" FOR OUTPUT AS #1
    PRINT #1, "FAILURES:"; fails
    CLOSE #1
    FUNCTION = fails
END FUNCTION
