#COMPILE EXE
#CONSOLE ON
#DIM ALL

SUB Rec(BYVAL a AS QUAD, BYVAL b AS QUAD, BYREF p AS QUAD, BYREF q AS QUAD)
    IF b - a = 1 THEN
        p = a
        q = b
        EXIT SUB
    END IF
    LOCAL md AS QUAD
    LOCAL pp, qq AS QUAD
    md = (a + b) \ 2
    Rec a, md, p, q
    Rec md, b, pp, qq
    p = p + pp
    q = q + qq
END SUB

FUNCTION PBMAIN () AS LONG
    LOCAL p, q AS QUAD
    OPEN "batch472_out.txt" FOR OUTPUT AS #1
    Rec 0, 8, p, q
    PRINT #1, p, q
    IF p <> 28 OR q <> 36 THEN
        PRINT #1, "FAIL"
    ELSE
        PRINT #1, "PASS"
    END IF
    CLOSE #1
END FUNCTION
