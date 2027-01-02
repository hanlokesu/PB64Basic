#COMPILE EXE
#CONSOLE ON

FUNCTION PBMAIN() AS LONG
    LOCAL failures AS LONG
    LOCAL v AS STRING

    v = VERSION$()
    IF LEN(v) < 7 THEN failures = failures + 1
    IF LEFT$(v, 1) <> "v" THEN failures = failures + 1
    IF UCASE$("mlg") <> "MLG" THEN failures = failures + 1
    IF 38 * 38 <> 1444 THEN failures = failures + 1
    IF SQR(169##) <> 13## THEN failures = failures + 1

    IF failures = 0 THEN
        PRINT "BATCH533=ok FAILURES:0"
    ELSE
        PRINT "BATCH533=bad FAILURES:"; failures
    END IF
END FUNCTION