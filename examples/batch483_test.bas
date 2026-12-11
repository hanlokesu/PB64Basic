' batch483_test.bas - P1 CALLSTK auto-scan positive path
' Verifies that a program which really uses CALLSTK$ keeps the frame
' instrumentation and that the argument snapshot has no PRINT-style
' leading space: CALLEE(7,"hello"), not CALLEE( 7,"hello").
#COMPILE EXE
#CONSOLE ON
#DIM ALL

DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION WriteFile LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

GLOBAL failures AS LONG

SUB ConPrint(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle(-11)
    IF h = 0 THEN
        IF AttachConsole(-1) = 0 THEN AllocConsole
        h = GetStdHandle(-11)
    END IF
    IF h <> 0 THEN
        WriteFile h, BYVAL STRPTR(s), LEN(s), n, 0
    END IF
END SUB

SUB Callee(x AS LONG, y AS STRING)
    LOCAL s AS STRING
    s = CALLSTK$(1)
    IF s <> "CALLEE(7," & CHR$(34) & "hello" & CHR$(34) & ")" THEN
        ConPrint "FAIL: CALLSTK$(1)=" & s
        failures = failures + 1
    END IF
    IF CALLSTKCOUNT <> 2 THEN
        ConPrint "FAIL: depth=" & STR$(CALLSTKCOUNT)
        failures = failures + 1
    END IF
END SUB

FUNCTION PBMAIN() AS LONG
    CALL Callee(7, "hello")
    IF failures = 0 THEN ConPrint "batch483 PASS" ELSE ConPrint "batch483 FAIL"
    ConPrint "=== FAILURES:" & STR$(failures) & " ==="
    FUNCTION = failures
END FUNCTION
