#COMPILE EXE
#DIM ALL
#INCLUDE "MSXML.inc"

' batch 521 self-check: batch36 root-cause fixes from gsfsoftware/Tutorials.
'   1) `%DEF(%DEBUG)` in an ordinary IF statement (sample 021).
'   2) `DIALOG DOEVENTS :` colon statement separator (sample 008).
'   3) PREFIX block with indented `(n).X` statements on a UDT array (sample 024).
'   4) COM `PROPERTY GET responseText ... AS WSTRING` late-bound result type
'      (sample 007; compile-only helper below).
'   5) Built-in `%DS_NOFAILCREATE` value matches PB/Win 10 (&H10, not &H800).
' Headless only: every assertion is counted, output goes through ConPrint,
' no WAITKEY / MSGBOX / DIALOG SHOW MODAL.
%DEBUG = 1

TYPE Point521
    X AS LONG
    Y AS LONG
END TYPE

DECLARE FUNCTION GetStdHandle521 LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole521 LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole521 LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile521 LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG
DECLARE FUNCTION GetSysColorBrush521 LIB "USER32.DLL" ALIAS "GetSysColorBrush" (BYVAL nIndex AS LONG) AS LONG

GLOBAL gBatch521Ctl AS LONG

CALLBACK FUNCTION Batch521CtlColor()
    IF CB.MSG = %WM_CTLCOLORSTATIC THEN
        gBatch521Ctl = gBatch521Ctl + 1
        FUNCTION = GetSysColorBrush521(24)  ' COLOR_INFOBK
    END IF
END FUNCTION

SUB ConPrint(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle521(-11)
    IF h = 0 THEN
        IF AttachConsole521(-1) = 0 THEN AllocConsole521
        h = GetStdHandle521(-11)
    END IF
    IF h <> 0 THEN WriteFile521 h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

' Compile-only: the colon must end DIALOG DOEVENTS instead of starting its
' optional sleep expression.
SUB Batch521ColonCompileOnly()
    LOCAL i AS LONG
    FOR i = 1 TO 2 : DIALOG DOEVENTS : NEXT
END SUB

' Compile-only: exercises PROPERTY GET parsing and the late-bound WSTRING
' result slot; the sample itself decides at run time whether to call the API.
SUB Batch521ComCompileOnly()
    LOCAL oXml AS IServerXMLHTTPRequest2
    LOCAL s AS STRING
    SET oXml = NEWCOM "MsXml2.ServerXMLHTTP"
    s = oXml.ResponseText
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL s1 AS STRING
    LOCAL hDlg AS DWORD
    LOCAL i AS LONG
    DIM locs(1 TO 2) AS Point521

    IF %DEF(%DEBUG) THEN
    ELSE
        fails = fails + 1
    END IF
    IF NOT %DEF(%NEVER_DEFINED_521) THEN
    ELSE
        fails = fails + 2
    END IF

    PREFIX "locs"
        (1).X = 11
        (1).Y = 12
        (2).X = 21
        (2).Y = 22
    END PREFIX
    IF locs(1).X <> 11 THEN fails = fails + 4
    IF locs(1).Y <> 12 THEN fails = fails + 8
    IF locs(2).X <> 21 THEN fails = fails + 16
    IF locs(2).Y <> 22 THEN fails = fails + 32

    s1 = "%DEF(%DEBUG)"
    IF s1 <> "%DEF(%DEBUG)" THEN fails = fails + 64

    ' A program WM_CTLCOLORSTATIC handler must run even for a LABEL with no
    ' registered CONTROL SET COLOR slot (batch36 sample 008 yellow banner).
    gBatch521Ctl = 0
    DIALOG NEW PIXELS, 0, "batch521 ctlcolor", 10, 10, 180, 80, %WS_POPUP OR %WS_CAPTION, 0, TO hDlg
    CONTROL ADD LABEL, hDlg, 101, "ctltest", 10, 10, 100, 20
    DIALOG SHOW MODELESS hDlg, CALL Batch521CtlColor
    FOR i = 1 TO 30
        DIALOG DOEVENTS
        SLEEP 10
    NEXT i
    DIALOG END hDlg
    DIALOG DOEVENTS
    IF gBatch521Ctl = 0 THEN fails = fails + 128

    IF %DS_NOFAILCREATE <> &H10 THEN fails = fails + 256
    IF %DS_CENTER <> &H800 THEN fails = fails + 512

    ConPrint "BATCH521=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION