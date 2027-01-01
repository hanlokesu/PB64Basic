#COMPILE EXE
#CONSOLE ON

FUNCTION PBMAIN() AS LONG
    LOCAL failures AS LONG
    LOCAL v AS STRING

    v = VERSION$()
    IF LEN(v) < 7 THEN failures = failures + 1
    IF LEFT$(v, 1) <> "v" THEN failures = failures + 1
    IF UCASE$("ddt") <> "DDT" THEN failures = failures + 1
    IF 11 * 11 <> 121 THEN failures = failures + 1
    IF SQR(144##) <> 12## THEN failures = failures + 1

    IF failures = 0 THEN
        PRINT "BATCH532=ok FAILURES:0"
    ELSE
        PRINT "BATCH532=bad FAILURES:"; failures
    END IF
END FUNCTION