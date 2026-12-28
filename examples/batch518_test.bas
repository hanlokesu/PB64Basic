#COMPILE EXE
#DIM ALL

' batch 518 self-check: batch34 follow-up root-cause fixes (sample 041 RMChart).
'   1) DDT CONTROL ADD scalar arguments are normalized to 32-bit integers:
'      a floating-point expression such as (nWidth / 2) - 85 used to mis-align
'      the argument slots (i686 crashed 0xC000041D, x64 created a zero-height
'      button with a NULL callback).
'   2) REDIM prescan also runs for SUB bodies, and a later bare REDIM keeps
'      the element type of the earlier typed REDIM: REDIM a(0) AS DOUBLE plus
'      REDIM a(3) is a 4-element DOUBLE array (before: [1 x double] in a SUB,
'      and max-size pass turned the type into LONG -> [4 x i32]).
' Headless only: every assertion is counted, output goes through ConPrint,
' no WAITKEY / MSGBOX / DIALOG SHOW MODAL.
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG
DECLARE FUNCTION IsWindow LIB "USER32.DLL" ALIAS "IsWindow" (BYVAL hWnd AS LONG) AS LONG
DECLARE FUNCTION GetDlgItem LIB "USER32.DLL" ALIAS "GetDlgItem" (BYVAL hDlg AS LONG, BYVAL nIDDlgItem AS LONG) AS LONG
DECLARE FUNCTION GetClientRect LIB "USER32.DLL" ALIAS "GetClientRect" (BYVAL hWnd AS LONG, lpRect AS RC518) AS LONG

TYPE RC518
    rLeft AS LONG
    rTop AS LONG
    rRight AS LONG
    rBottom AS LONG
END TYPE

%ID_B1 = 1501
%ID_B2 = 1502
%ID_B3 = 1503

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

SUB RedimInSub(BYREF fails AS LONG)
    REDIM aData(0) AS DOUBLE
    REDIM aColor(0) AS LONG
    REDIM aColor(3)
    REDIM aData(3)
    aColor(0) = 1
    aColor(3) = 2
    aData(0) = 3
    aData(3) = 9
    IF aData(0) <> 3 THEN fails = fails + 1
    IF aData(3) <> 9 THEN fails = fails + 2
    IF aColor(0) <> 1 THEN fails = fails + 4
    IF aColor(3) <> 2 THEN fails = fails + 8
    ' a re-REDIM without PRESERVE zeroes the (whole max-size) buffer
    REDIM aData(3)
    IF aData(3) <> 0 THEN fails = fails + 16
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL hDlg AS LONG
    LOCAL hBtn AS LONG
    LOCAL nWidth AS LONG
    LOCAL nHeight AS LONG
    LOCAL rc AS RC518
    LOCAL cx AS LONG
    LOCAL cy AS LONG

    RedimInSub fails

    ' Same pattern directly in PBMAIN (the prescan path that already existed).
    REDIM bData(0) AS DOUBLE
    REDIM bData(3)
    bData(0) = 3
    bData(3) = 9
    IF bData(0) <> 3 THEN fails = fails + 32
    IF bData(3) <> 9 THEN fails = fails + 64

    ' DDT CONTROL ADD with a floating-point width expression (041 geometry).
    nWidth = 630
    nHeight = 510
    DIALOG NEW 0, "PB64 518", 0, 0, nWidth, nHeight, 0, 0 TO hDlg
    IF hDlg = 0 THEN
        fails = fails + 128
    ELSE
        CONTROL ADD BUTTON, hDlg, %ID_B1, "&Save bitmap", (nWidth / 2) - 85, nHeight - 20, 50, 15
        CONTROL ADD BUTTON, hDlg, %ID_B2, "&Print", (nWidth / 2) - 25, nHeight - 20, 50, 15
        CONTROL ADD BUTTON, hDlg, %ID_B3, "&Close", (nWidth / 2) + 35, nHeight - 20, 50, 15
        hBtn = GetDlgItem(hDlg, %ID_B1)
        IF hBtn = 0 THEN fails = fails + 256
        IF IsWindow(hBtn) = 0 THEN fails = fails + 512
        IF GetClientRect(hBtn, rc) <> 0 THEN
            cx = rc.rRight - rc.rLeft
            cy = rc.rBottom - rc.rTop
            IF cx <= 0 THEN fails = fails + 1024
            IF cy <= 0 THEN fails = fails + 2048
        ELSE
            fails = fails + 4096
        END IF
        IF GetDlgItem(hDlg, %ID_B2) = 0 THEN fails = fails + 8192
        IF GetDlgItem(hDlg, %ID_B3) = 0 THEN fails = fails + 16384
        DIALOG END hDlg
    END IF

    ConPrint "BATCH518=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION