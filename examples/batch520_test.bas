#COMPILE EXE
#DIM ALL

' batch 520 self-check: batch35 root-cause fixes from gsfsoftware/Tutorials.
'   1) `$SERVICE_DESCRIPTION` is a string equate, not the WinSvc.inc
'      `SERVICE_DESCRIPTION -> SERVICE_DESCRIPTIONA` macro (samples 014/018).
'   2) A declaration name followed by AS is not macro-expanded: `NMHeader AS
'      LONG` stays NMHeader even when CommCtrl defines NMHEADER -> NMHEADERW
'      (sample 028).
'   3) Bare `PRINT #1` writes a blank line (PB_MLG_Utilities.inc, sample 045).
' Headless only: every assertion is counted, output goes through ConPrint,
' no WAITKEY / MSGBOX / DIALOG SHOW MODAL.
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

MACRO SERVICE_DESCRIPTION = SERVICE_DESCRIPTIONA
MACRO NMHEADER = NMHEADERW

TYPE MyGridData
    NMHeader AS LONG
END TYPE

$SERVICE_DESCRIPTION = "svc-desc"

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
    LOCAL g AS MyGridData
    LOCAL s1 AS STRING
    LOCAL s2 AS STRING
    LOCAL s3 AS STRING

    IF $SERVICE_DESCRIPTION <> "svc-desc" THEN fails = fails + 1

    g.NMHeader = 42
    IF g.NMHeader <> 42 THEN fails = fails + 2


    OPEN "batch520_tmp.txt" FOR OUTPUT AS #1
    PRINT #1, "A"
    PRINT #1
    PRINT #1, "B"
    CLOSE #1
    OPEN "batch520_tmp.txt" FOR INPUT AS #1
    LINE INPUT #1, s1
    LINE INPUT #1, s2
    LINE INPUT #1, s3
    CLOSE #1
    KILL "batch520_tmp.txt"
    IF s1 <> "A" THEN fails = fails + 8
    IF LEN(s2) <> 0 THEN fails = fails + 16
    IF s3 <> "B" THEN fails = fails + 32

    ConPrint "BATCH520=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION