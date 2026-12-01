' =====================================================================
' PB64Basic Enhanced - batch 432 - CHR$(13,10) string concatenation
'   Regression for examples/hello.bas console output: a string built with
'   string concatenation and CHR$(13, 10) must be exactly two bytes longer.
'   Expected output: crlf-len= 3
'   === FAILURES: 0
' =====================================================================
FUNCTION PBMAIN () AS LONG
    LOCAL s AS STRING
    LOCAL fails AS LONG
    fails = 0
    s = "A" & CHR$(13, 10)
    IF LEN(s) <> 3 THEN fails = fails + 1
    IF ASC(MID$(s, 2, 1)) <> 13 THEN fails = fails + 1
    IF ASC(MID$(s, 3, 1)) <> 10 THEN fails = fails + 1
    OPEN "batch432_out.txt" FOR OUTPUT AS #1
    PRINT #1, "crlf-len= " & STR$(LEN(s))
    IF fails = 0 THEN
        PRINT #1, "=== FAILURES: 0"
        FUNCTION = 0
    ELSE
        PRINT #1, "=== FAILURES: " & STR$(fails)
        FUNCTION = 1
    END IF
    CLOSE #1
END FUNCTION
