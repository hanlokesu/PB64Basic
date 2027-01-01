#COMPILE EXE
#CONSOLE ON

FUNCTION PBMAIN() AS LONG
    LOCAL failures AS LONG
    LOCAL answer AS STRING
    LOCAL value AS EXT

    ' Compile the ordinary console LINE INPUT comma-prompt form without
    ' executing it in this headless test. Interactive IDE runs are covered by
    ' the separate x64/i686 GUI integration tests with piped input.
    IF 0 THEN
        LINE INPUT "Name? ", answer
    END IF

    ' Exercise the EXT square-root path on both x87 Windows targets. The same
    ' source is also used by the Android build checks, where EXT uses double.
    value = SQR(9##)
    IF ABS(value - 3##) > 0.000000000001## THEN failures = failures + 1
    IF LEFT$(VERSION$, 1) <> "v" THEN failures = failures + 1

    IF failures = 0 THEN
        PRINT "BATCH529=ok FAILURES:0"
    ELSE
        PRINT "BATCH529=bad FAILURES:"; failures
    END IF
END FUNCTION
