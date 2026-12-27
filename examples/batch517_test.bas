#COMPILE EXE

' batch 517 self-check: batch34 fixes.
'   GRAPHIC COPY accepts the optional , %MIX_* last argument on the bitmap and
'   coordinate forms (parser -> codegen -> runtime BitBlt rop);
'   OPEN "" fails with ERR=64 / ERROR$(64)="Bad file name";
'   XPRINT ATTACH to a nonexistent device fails with ERR=68 /
'   ERROR$(68)="Device unavailable".
' Headless only: every assertion is counted, output goes through ConPrint,
' no WAITKEY / MSGBOX / dialog.
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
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

SUB MixSyntaxOnly(BYVAL hBmp AS LONG)
    ' Never called: compile-time check that the optional mix style parses and
    ' reaches codegen for both GRAPHIC COPY bitmap forms.
    GRAPHIC COPY hBmp, 0, (0, 0)-(4, 4) TO (0, 0), %MIX_MASKSRC
    GRAPHIC COPY hBmp, 0 TO (0, 0), %MIX_MERGESRC
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL fn AS LONG
    ERRCLEAR
    OPEN "" FOR OUTPUT AS #fn
    IF ERR <> 64 THEN fails = fails + 1
    IF ERROR$(64) <> "Bad file name" THEN fails = fails + 2
    ERRCLEAR
    XPRINT ATTACH "PB64Basic No Such Printer 517"
    IF ERR <> 68 THEN fails = fails + 8
    IF ERROR$(68) <> "Device unavailable" THEN fails = fails + 16
    XPRINT CLOSE
    ConPrint "BATCH517=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION