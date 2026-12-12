' batch484_test.bas - batch18 regression probes (v0.2.273)
' 1. Statement-level "TO <target>" on a call with arguments (Gary Beene 0858
'    wrote "SendMessage hRE, %EM_LineIndex, i, 0 To P.cpmin").
' 2. A user %equate that aliases a compiler built-in equate must keep the
'    built-in value, not collapse to 0 (Gary Beene 1014: %Blocked = %Blue).
' 3. DIALOG NEW <parent> must create a real WS_CHILD dialog (Gary Beene 0439).
#COMPILE EXE
#CONSOLE ON
#DIM ALL
#INCLUDE "WIN32API.INC"

DECLARE FUNCTION GetWindowLong LIB "USER32.DLL" ALIAS "GetWindowLongA" (BYVAL hWnd AS DWORD, BYVAL nIndex AS LONG) AS LONG

%ID_CHILD = 500
%MYBLUE   = %BLUE
%MYRED    = %RED

GLOBAL failures AS LONG

DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION WriteFile LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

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

FUNCTION AddTwo(BYVAL a AS LONG, BYVAL b AS LONG) AS LONG
    FUNCTION = a + b
END FUNCTION

FUNCTION PBMAIN() AS LONG
    LOCAL n AS LONG
    LOCAL hDlg, hChild AS DWORD
    LOCAL st AS LONG

    ' 1. statement-level call with a TO target
    AddTwo 3, 4 To n
    IF n <> 7 THEN
        ConPrint "FAIL: AddTwo 3,4 To n gave " & STR$(n)
        failures = failures + 1
    END IF

    ' 2. equate aliasing a built-in colour
    IF %MYBLUE <> 16711680 THEN
        ConPrint "FAIL: %MYBLUE=" & STR$(%MYBLUE)
        failures = failures + 1
    END IF
    IF %MYRED <> 255 THEN
        ConPrint "FAIL: %MYRED=" & STR$(%MYRED)
        failures = failures + 1
    END IF

    ' 3. child dialog keeps its parent
    DIALOG NEW 0, "batch484",,, 240, 120, %WS_OverlappedWindow, 0 TO hDlg
    DIALOG NEW PIXELS, hDlg, "", 0, 0, 75, 40, %WS_Popup OR %WS_Child TO hChild
    st = GetWindowLong(hChild, -16)
    IF (st AND %WS_CHILD) = 0 THEN
        ConPrint "FAIL: child style=" & HEX$(st)
        failures = failures + 1
    END IF

    IF failures = 0 THEN ConPrint "batch484 PASS" & CHR$(13,10) ELSE ConPrint "batch484 FAIL" & CHR$(13,10)
    ConPrint "=== FAILURES:" & STR$(failures) & " ===" & CHR$(13,10)
    FUNCTION = failures
END FUNCTION
