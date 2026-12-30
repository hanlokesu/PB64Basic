#COMPILE EXE
#DIM ALL

' batch 528 self-check: clean-room 64-bit PBUtils.sll.
' Exercises PBRemoveString edge cases and two real PBMsgbox modal dialogs.
' The x86 target skips the calls because the bundled PBUtils.sll is x64.

#LINK "..\pbutils\PBUtils.sll"

DECLARE FUNCTION FindWindow528 LIB "USER32.DLL" ALIAS "FindWindowA" (BYVAL lpClassName AS STRING, BYVAL lpWindowName AS STRING) AS LONG
DECLARE FUNCTION GetDlgItem528 LIB "USER32.DLL" ALIAS "GetDlgItem" (BYVAL hDlg AS LONG, BYVAL nIDDlgItem AS LONG) AS LONG
DECLARE FUNCTION PostMessage528 LIB "USER32.DLL" ALIAS "PostMessageA" (BYVAL hWnd AS LONG, BYVAL Msg AS LONG, BYVAL wParam AS LONG, BYVAL lParam AS LONG) AS LONG
DECLARE FUNCTION GetStdHandle528 LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole528 LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole528 LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile528 LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

GLOBAL gClicked AS LONG

SUB ConPrint528(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle528(-11)
    IF h = 0 THEN
        IF AttachConsole528(-1) = 0 THEN AllocConsole528
        h = GetStdHandle528(-11)
    END IF
    IF h <> 0 THEN WriteFile528 h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

THREAD FUNCTION Clicker528(BYVAL dummy AS LONG) AS LONG
    LOCAL h AS LONG
    LOCAL b AS LONG
    LOCAL k AS LONG
    FOR k = 1 TO 400
        SLEEP 25
        h = FindWindow528("PBWIN_DLG_CLASS", "PBUTILS_SELFTEST_1")
        IF h <> 0 THEN
            b = GetDlgItem528(h, 1002)
            IF b <> 0 THEN
                PostMessage528 b, &HF5, 0, 0
                gClicked = 1
                EXIT FUNCTION
            END IF
        END IF
    NEXT k
    FUNCTION = 0
END FUNCTION

THREAD FUNCTION Clicker528B(BYVAL dummy AS LONG) AS LONG
    LOCAL h AS LONG
    LOCAL b AS LONG
    LOCAL k AS LONG
    FOR k = 1 TO 400
        SLEEP 25
        h = FindWindow528("PBWIN_DLG_CLASS", "PBUTILS_SELFTEST_2")
        IF h <> 0 THEN
            b = GetDlgItem528(h, 1001)
            IF b <> 0 THEN
                PostMessage528 b, &HF5, 0, 0
                gClicked = 1
                EXIT FUNCTION
            END IF
        END IF
    NEXT k
    FUNCTION = 0
END FUNCTION

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL r AS STRING
    LOCAL th AS DWORD

    fails = 0
#IF %TARGET_64
    IF PBRemoveString("A&B&C", "&") <> "ABC" THEN INCR fails
    IF PBRemoveString("Hello", "l") <> "Heo" THEN INCR fails
    IF PBRemoveString("ABC", "") <> "ABC" THEN INCR fails
    IF PBRemoveString("", "x") <> "" THEN INCR fails
    IF PBMsgbox(0, "T", "M", "", 2, 0) <> "" THEN INCR fails
    IF PBMsgbox(0, "T", "M", "One|Two", 2, 3) <> "" THEN INCR fails
    IF PBMsgbox(0, "T", "M", "One|Two", 2, -1) <> "" THEN INCR fails

    gClicked = 0
    THREAD CREATE Clicker528(0) TO th
    r = PBMsgbox(0, "PBUTILS_SELFTEST_1", "Pick the second button", "&One|&Two|Three&", 3, 2)
    THREAD CLOSE th
    IF r <> "Two" THEN INCR fails
    IF gClicked = 0 THEN INCR fails

    gClicked = 0
    THREAD CREATE Clicker528B(0) TO th
    r = PBMsgbox(0, "PBUTILS_SELFTEST_2", "Pick the first button", "&Yes|&No", 4, 1, "https://example.invalid/pbutils")
    THREAD CLOSE th
    IF r <> "Yes" THEN INCR fails
    IF gClicked = 0 THEN INCR fails

    IF fails = 0 THEN
        ConPrint528 "BATCH528=ok FAILURES:0" & CHR$(13, 10)
    ELSE
        ConPrint528 "BATCH528=fail FAILURES:" & TRIM$(STR$(fails)) & CHR$(13, 10)
    END IF
#ELSE
    ConPrint528 "BATCH528=skip (x86 target: the 64-bit PBUtils.sll is not linked)" & CHR$(13, 10)
#ENDIF
    FUNCTION = fails
END FUNCTION
