#CONSOLE ON
' batch 494 self-check: FOR loop control variables narrower than LONG, and
' ARRAY SCAN on a 0-based array.  v0.2.287 kept Integer loop variables in an
' i16 slot but loaded/stored them as i32 (loop stuck/overran), and used a raw
' source start subscript where the runtime expects 1..total.

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL i AS INTEGER
    LOCAL b AS BYTE
    LOCAL w AS WORD
    LOCAL total AS LONG
    LOCAL s(0 TO 5) AS STRING
    LOCAL r0 AS LONG, r1 AS LONG, rDefault AS LONG
    fails = 0
    total = 0
    FOR i = 1 TO 3
        total = total + i
    NEXT i
    IF total <> 6 THEN fails = fails + 1
    PRINT "integer-for="; total
    total = 0
    FOR b = 1 TO 3
        total = total + b
    NEXT b
    IF total <> 6 THEN fails = fails + 1
    PRINT "byte-for="; total
    total = 0
    FOR w = 1 TO 3
        total = total + w
    NEXT w
    IF total <> 6 THEN fails = fails + 1
    PRINT "word-for="; total
    s(0) = "zero": s(1) = "one": s(2) = "two"
    ARRAY SCAN s(0), = "two", TO r0
    ARRAY SCAN s(1), = "two", TO r1
    ARRAY SCAN s(), = "two", TO rDefault
    PRINT "scan0="; r0; " scan1="; r1; " scanDefault="; rDefault
    IF r0 <> 3 THEN fails = fails + 1
    IF r1 <> 2 THEN fails = fails + 1
    IF rDefault <> 3 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch494 fails="; fails
    FUNCTION = fails
END FUNCTION