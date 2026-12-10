#CONSOLE ON
' batch471: pointer-dereference assignment and DIM ... AT regression.
FUNCTION PBMAIN () AS LONG
    LOCAL s AS STRING*44
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL q AS QUAD
    LOCAL d AS DOUBLE
    LOCAL p AS LONG PTR
    LOCAL pq AS QUAD PTR
    LOCAL pd AS DWORD PTR
    LOCAL fnum AS LONG

    DIM m(10) AS DWORD AT VARPTR(s)
    FOR i = 0 TO 10
        MID$(s, 4 * i + 1, 4) = MKL$(i)
    NEXT

    fnum = FREEFILE
    OPEN "batch471_out.txt" FOR OUTPUT AS #fnum
    FOR i = 0 TO 10
        PRINT #fnum, i; ","; m(i)
    NEXT

    n = 0
    p = VARPTR(n)
    @p = 123
    PRINT #fnum, "long="; n

    q = 0
    pq = VARPTR(q)
    @pq = 456
    PRINT #fnum, "quad="; q

    d = 0
    pd = VARPTR(d)
    @pd = &H00000000
    @pd[1] = &H40200000
    PRINT #fnum, "double="; d
    CLOSE #fnum
END FUNCTION
