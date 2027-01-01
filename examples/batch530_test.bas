#COMPILE EXE
#CONSOLE ON

FUNCTION PBMAIN() AS LONG
    LOCAL failures AS LONG
    LOCAL v AS STRING

    v = VERSION$()
    IF LEN(v) < 7 THEN failures = failures + 1
    IF LEFT$(v, 1) <> "v" THEN failures = failures + 1
    IF SQR(16##) <> 4## THEN failures = failures + 1

    IF failures = 0 THEN
        PRINT "BATCH530=ok FAILURES:0"
    ELSE
        PRINT "BATCH530=bad FAILURES:"; failures
    END IF
END FUNCTION
