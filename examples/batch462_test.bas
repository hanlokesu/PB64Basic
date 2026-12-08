#CONSOLE ON
' batch 462 self-check: IF expr GOTO/GOSUB shorthand and DIM ... AT comma continuation.
DECLARE SUB KerPlunk(INTEGER ARRAY, DOUBLE)
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL s AS STRING*44
    LOCAL i AS LONG
    LOCAL fnum AS LONG
    LOCAL got_goto AS LONG
    LOCAL got_gosub AS LONG

    ' Sentinel: if the parser swallows the rest of the DIM line after AT,
    ' sentinel(0) is undeclared and this fails to compile/link.
    DIM m(10) AS DWORD AT VARPTR(s), sentinel(0) AS LONG
    sentinel(0) = 1
    IF sentinel(0) <> 1 THEN fails = fails + 1
    FOR i = 0 TO 10
        MID$(s, 4 * i + 1, 4) = MKL$(i)
    NEXT
    FOR i = 0 TO 10
        IF m(i) <> i THEN fails = fails + 1
    NEXT

    ' Official IF_statement.htm shorthand: IF EOF(1) GOTO GotFile.
    OPEN ENVIRON$("TEMP") + "\batch462_empty.txt" FOR OUTPUT AS #1
    CLOSE #1
    OPEN ENVIRON$("TEMP") + "\batch462_empty.txt" FOR INPUT AS #1
    IF EOF(1) GOTO GotFile
    PRINT "GOTO branch: NOT TAKEN"
    GOTO AfterGoto
GotFile:
    got_goto = 1
    PRINT "GOTO branch: OK"
AfterGoto:
    CLOSE #1

    ' Same shorthand with GOSUB.
    IF 1 GOSUB SubLabel
    GOTO AfterGosub
SubLabel:
    got_gosub = 1
    PRINT "GOSUB branch: OK"
    RETURN
AfterGosub:

    ' Normal THEN form must keep working.
    IF 1 THEN
        PRINT "THEN branch: OK"
    ELSE
        fails = fails + 1
    END IF

    IF got_goto <> 1 THEN fails = fails + 1
    IF got_gosub <> 1 THEN fails = fails + 1
    PRINT "FAILURES:"; fails
    FUNCTION = fails
END FUNCTION
