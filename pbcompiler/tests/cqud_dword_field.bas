#CONSOLE ON

' Regression: CQUD of a DWORD member-array element must zero-extend.
' Before the fix, `CQUD(F.aSig(i))` sign-extended 0xFC45BD66 to
' 0xFFFFFFFFFC45BD66, which corrupted SigRoundIncrement's carry chain.

TYPE BF7
    aSig(0 TO 6) AS DWORD
END TYPE

FUNCTION QLo(BYVAL q AS QUAD) AS DWORD
    LOCAL p AS DWORD PTR
    p = VARPTR(q)
    FUNCTION = @p
END FUNCTION

FUNCTION QHi(BYVAL q AS QUAD) AS DWORD
    LOCAL p AS DWORD PTR
    p = VARPTR(q)
    FUNCTION = @p[1]
END FUNCTION

SUB SigRoundIncrement(F AS BF7)
    LOCAL i AS LONG
    LOCAL carry AS DWORD
    LOCAL t AS QUAD

    carry = 1
    FOR i = 6 TO 0 STEP -1
        t = CQUD(F.aSig(i)) + carry
        F.aSig(i) = QLo(t)
        carry = QHi(t)
        IF carry = 0 THEN EXIT FOR
    NEXT
END SUB

FUNCTION PBMAIN() AS LONG
    DIM f AS BF7

    f.aSig(0) = 3749886433
    f.aSig(1) = 831860818
    f.aSig(2) = 452003163
    f.aSig(3) = 41546362
    f.aSig(4) = 2634073193
    f.aSig(5) = 1993628886
    f.aSig(6) = 4232428902

    SigRoundIncrement f

    IF f.aSig(6) <> 4232428903 THEN PBMAIN = 1 : EXIT FUNCTION
    IF f.aSig(5) <> 1993628886 THEN PBMAIN = 1 : EXIT FUNCTION
    IF f.aSig(4) <> 2634073193 THEN PBMAIN = 1 : EXIT FUNCTION
    IF f.aSig(3) <> 41546362 THEN PBMAIN = 1 : EXIT FUNCTION
    IF f.aSig(2) <> 452003163 THEN PBMAIN = 1 : EXIT FUNCTION
    IF f.aSig(1) <> 831860818 THEN PBMAIN = 1 : EXIT FUNCTION
    IF f.aSig(0) <> 3749886433 THEN PBMAIN = 1 : EXIT FUNCTION

    PRINT "PASS"
    PBMAIN = 0
END FUNCTION
