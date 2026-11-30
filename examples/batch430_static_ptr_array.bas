' =====================================================================
' PB64Basic Enhanced - batch 430 - bounded STATIC arrays and SIZEOF(@UDT)
'   Regression for the Apollo11 silent-exit report: a bounded STATIC
'   array inside a callback must keep its contents between calls, and
'   SIZEOF(@udt) must report the size of the pointed-to type.
'   Expected output: static= 77 sizeof= 14
'   === FAILURES: 0
' =====================================================================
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
    IF h <> 0 THEN WriteFile h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

TYPE BITMAPFILEHEADER_LIKE
    bfType AS WORD
    bfSize AS DWORD
    bfReserved1 AS WORD
    bfReserved2 AS WORD
    bfOffBits AS DWORD
END TYPE

GLOBAL fails AS LONG
GLOBAL target AS LONG
GLOBAL hdr AS BITMAPFILEHEADER_LIKE

FUNCTION StaticArrayProbe(BYVAL phase AS LONG) AS LONG
    STATIC p(1) AS LONG PTR
    IF phase = 1 THEN
        p(0) = VARPTR(target)
        target = 77
        FUNCTION = 1
        EXIT FUNCTION
    END IF
    IF p(0) = 0 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF @p(0) = 77 THEN FUNCTION = 1 ELSE FUNCTION = 0
END FUNCTION

FUNCTION PBMAIN () AS LONG
    LOCAL v AS LONG
    fails = 0

    IF SIZEOF(@hdr) <> 14 THEN fails = fails + 1

    v = StaticArrayProbe(1)
    IF v <> 1 THEN fails = fails + 1
    v = StaticArrayProbe(2)
    IF v <> 1 THEN fails = fails + 1

    OPEN "batch430_out.txt" FOR OUTPUT AS #1
    PRINT #1, "static= " & STR$(target) & " sizeof= " & STR$(SIZEOF(@hdr))
    IF fails = 0 THEN
        PRINT #1, "=== FAILURES: 0"
        FUNCTION = 0
    ELSE
        PRINT #1, "=== FAILURES: " & STR$(fails)
        FUNCTION = 1
    END IF
    CLOSE #1
END FUNCTION

