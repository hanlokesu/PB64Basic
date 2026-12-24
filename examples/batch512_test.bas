#CONSOLE ON
' batch 512 self-check: LOCAL declarations inside a loop initialize once at
' procedure entry (PB/Win semantics), not on every iteration.
FUNCTION PBMAIN() AS LONG
    LOCAL i AS LONG, fails AS LONG
    LOCAL s AS STRING, n AS LONG
    FOR i = 1 TO 3
        LOCAL t AS STRING
        t = t & "x"
        s = s & t & "|"
    NEXT i
    FOR i = 1 TO 3
        LOCAL acc AS LONG
        acc = acc + i
        n = n + acc
    NEXT i
    IF s <> "x|xx|xxx|" THEN fails = fails + 1
    IF n <> 10 THEN fails = fails + 2
    PRINT "LOCAL_LOOP="; s; " N="; n; " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION