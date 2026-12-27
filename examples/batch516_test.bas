#COMPILE EXE

' batch 516 self-check: batch33 fixes.
'   New PB/Win built-in scrollbar/scroll-info/message/open-dialog equates;
'   PLAY WAVE ... SYNCH, YIELDMS(ms) TO result& parser/runtime path;
'   ARRAY SORT survives NULL (empty) STRING array elements.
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

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL wv AS LONG
    LOCAL s(1 TO 3) AS STRING
    IF %SB_LINELEFT <> 0 THEN fails = fails + 1
    IF %SB_LINERIGHT <> 1 THEN fails = fails + 2
    IF %SB_PAGELEFT <> 2 THEN fails = fails + 4
    IF %SB_PAGERIGHT <> 3 THEN fails = fails + 8
    IF %SB_THUMBTRACK <> 5 THEN fails = fails + 16
    IF %SB_ENDSCROLL <> 8 THEN fails = fails + 32
    IF %SIF_ALL <> &H17 THEN fails = fails + 64
    IF %SBS_VERT <> 1 THEN fails = fails + 128
    IF %WM_CHAR <> &H102 THEN fails = fails + 256
    IF %WM_MOUSEWHEEL <> &H20A THEN fails = fails + 512
    IF %OFN_ALLOWMULTISELECT <> &H200 THEN fails = fails + 1024
    IF %NORMAL_PRIORITY_CLASS <> &H20 THEN fails = fails + 2048
    wv = 1
    PLAY WAVE "pb64_no_such_sound_zz.wav", SYNCH, YIELDMS(0) TO wv
    IF wv <> 0 THEN fails = fails + 4096
    s(2) = "b"
    s(1) = "a"
    ARRAY SORT s()
    IF s(1) <> "" THEN fails = fails + 8192
    IF s(2) <> "a" THEN fails = fails + 16384
    IF s(3) <> "b" THEN fails = fails + 32768
    ConPrint "BATCH516=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION