#COMPILE EXE
#DIM ALL

' batch 522 self-check: batch37 validation sweep (no compiler or runtime change).
' Verifies the core deterministic semantics exercised by the batch 37 samples:
' local array bounds, FOR/NEXT accumulation, string concatenation with STR$ and
' the signed HIINT/LOINT split used by RMChart wrapper code.
DECLARE FUNCTION GetStdHandle522 LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole522 LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole522 LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile522 LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

SUB ConPrint(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle522(-11)
    IF h = 0 THEN
        IF AttachConsole522(-1) = 0 THEN AllocConsole522
        h = GetStdHandle522(-11)
    END IF
    IF h <> 0 THEN WriteFile522 h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL i AS LONG
    LOCAL total AS LONG
    LOCAL s AS STRING
    DIM a(1 TO 5) AS LONG

    FOR i = 1 TO 5
        a(i) = i * 3
    NEXT
    FOR i = 1 TO 5
        total = total + a(i)
    NEXT
    IF total <> 45 THEN fails = fails + 1
    IF LBOUND(a) <> 1 THEN fails = fails + 2
    IF UBOUND(a) <> 5 THEN fails = fails + 4

    s = "batch" + STR$(37)
    IF s <> "batch 37" THEN fails = fails + 8

    IF HIINT(&H12345678) <> &H1234 THEN fails = fails + 16
    IF LOINT(&H12345678) <> &H5678 THEN fails = fails + 32

    ConPrint "BATCH522=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION
