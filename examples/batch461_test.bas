#CONSOLE ON
' batch 461 self-check: DIM ... AT and REDIM ... AT absolute arrays.
' The original .BAS is not modified by either compiler or the CHK_CONSOLE wrapper.
FUNCTION PBMAIN() AS LONG
    LOCAL s AS STRING*44
    LOCAL s2 AS STRING*44
    LOCAL i AS LONG
    LOCAL fails AS LONG
    DIM m(10) AS DWORD AT VARPTR(s)
    FOR i = 0 TO 10
        MID$(s, 4 * i + 1, 4) = MKL$(i)
    NEXT
    FOR i = 0 TO 10
        IF m(i) <> i THEN fails = fails + 1
    NEXT
    LOCAL d() AS DWORD
    REDIM d(10) AS DWORD AT VARPTR(s2)
    FOR i = 0 TO 10
        MID$(s2, 4 * i + 1, 4) = MKL$(100 + i)
    NEXT
    FOR i = 0 TO 10
        IF d(i) <> 100 + i THEN fails = fails + 1
    NEXT
    PRINT "dim-at m(0)="; m(0); " m(10)="; m(10)
    PRINT "redim-at d(0)="; d(0); " d(10)="; d(10)
    PRINT "FAILURES:"; fails
    FUNCTION = fails
END FUNCTION
