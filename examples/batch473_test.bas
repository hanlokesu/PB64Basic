#COMPILE EXE
#CONSOLE ON
#DIM ALL

TYPE SigData
    aSig(0 TO 6) AS DWORD
END TYPE

FUNCTION LoDword(BYVAL q AS QUAD) AS DWORD
    FUNCTION = q AND &HFFFFFFFF
END FUNCTION

FUNCTION HiDword(BYVAL q AS QUAD) AS DWORD
    FUNCTION = (q \ 4294967296) AND &HFFFFFFFF
END FUNCTION

SUB SigInc(F AS SigData, overflow AS LONG)
    LOCAL i AS LONG
    LOCAL carry AS DWORD
    LOCAL t AS QUAD

    carry = 1
    FOR i = 6 TO 0 STEP -1
        t = CQUD(F.aSig(i)) + carry
        F.aSig(i) = LoDword(t)
        carry = HiDword(t)
        IF carry = 0 THEN EXIT FOR
    NEXT
    overflow = carry
END SUB

FUNCTION PBMAIN () AS LONG
    LOCAL f AS SigData
    LOCAL i AS LONG
    LOCAL q AS QUAD
    LOCAL overflow AS LONG
    LOCAL bad AS LONG

    f.aSig(0) = &HFC45BD66
    q = CQUD(f.aSig(0))
    IF q <> 4232428902 THEN
        PRINT "CQUD value wrong:"; q
        bad = bad + 1
    END IF

    FOR i = 0 TO 6
        f.aSig(i) = &HFFFFFFFF
    NEXT
    SigInc f, overflow
    IF overflow <> 1 THEN
        PRINT "carry overflow not detected"
        bad = bad + 1
    END IF
    FOR i = 0 TO 6
        IF f.aSig(i) <> 0 THEN
            PRINT "limb"; i; "not zero:"; f.aSig(i)
            bad = bad + 1
        END IF
    NEXT

    IF bad = 0 THEN
        PRINT "PASS"
    ELSE
        PRINT "FAILURES:"; bad
    END IF
END FUNCTION
