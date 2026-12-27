#COMPILE EXE

' batch 515 self-check: batch32 fixes.
'   RESET arr() keeps the array shape and clears every element;
'   HEX$(value, digits) treats digits as exact width; %PB_COMPILETIME
'   yields a positive FILETIME quad; AND/OR short-circuit in IF conditions.
' Headless only: every assertion is counted, output goes through ConPrint,
' no WAITKEY / MSGBOX / dialog.
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

GLOBAL g_calls AS LONG
GLOBAL g_flag AS LONG

FUNCTION Bump() AS LONG
    g_calls = g_calls + 1
    FUNCTION = %TRUE
END FUNCTION

SUB ConPrint(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle(-11)
    IF h = 0 THEN
        IF AttachConsole(-1) = 0 THEN AllocConsole
        h = GetStdHandle(-11)
    END IF
    IF h <> 0 THEN WriteFile h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL a(1 TO 2) AS STRING
    LOCAL q AS QUAD
    a(1) = "x"
    a(2) = "y"
    RESET a()
    IF UBOUND(a) <> 2 THEN fails = fails + 1
    IF a(1) <> "" OR a(2) <> "" THEN fails = fails + 2
    IF HEX$(255, 4) <> "00FF" THEN fails = fails + 4
    q = %PB_COMPILETIME
    IF q <= 0 THEN fails = fails + 8
    IF %FALSE AND Bump() THEN fails = fails + 16
    IF %TRUE OR Bump() THEN
        g_flag = 1
    ELSE
        fails = fails + 32
    END IF
    IF g_flag <> 1 THEN fails = fails + 32
    IF g_calls <> 0 THEN fails = fails + 64
    ConPrint "BATCH515=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION