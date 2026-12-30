#COMPILE EXE
#DIM ALL

' batch 527 self-check: clean-room 64-bit zSpinPB10 SLL (ZE-SPINNER API).
' Linked with the packaged x64 static library through its PB64_LINK_PROTO
' block; no hand-written DECLARE is needed.  The x86 target skips the call so
' the same source still passes --compile-all for i686.

#LINK "..\zspin\zSpinPB10.sll"

DECLARE FUNCTION FindWindow527 LIB "USER32.DLL" ALIAS "FindWindowA" (BYVAL lpClassName AS STRING, BYVAL lpWindowName AS STRING) AS QUAD
DECLARE FUNCTION GetWindowRect527 LIB "USER32.DLL" ALIAS "GetWindowRect" (BYVAL hwnd AS QUAD, BYVAL lpRect AS QUAD) AS LONG
DECLARE FUNCTION GetStdHandle527 LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole527 LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole527 LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile527 LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

SUB ConPrint527(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle527(-11)
    IF h = 0 THEN
        IF AttachConsole527(-1) = 0 THEN AllocConsole527
        h = GetStdHandle527(-11)
    END IF
    IF h <> 0 THEN WriteFile527 h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL r AS LONG
    LOCAL hwnd AS QUAD
    LOCAL rect AS STRING
    LOCAL w AS LONG
    LOCAL h AS LONG

    fails = 0
#IF %TARGET_64
    r = zSpinnerInit(0, "zspin\demo.ski", 0)
    IF r = 0 THEN r = zSpinnerInit(0, "..\zspin\demo.ski", 0)
    IF r = 0 THEN INCR fails
    SLEEP 150
    hwnd = FindWindow527("ZSPINNER", "ZSPINNER")
    IF hwnd = 0 THEN INCR fails
    IF hwnd <> 0 THEN
        rect = SPACE$(16)
        IF GetWindowRect527(hwnd, STRPTR(rect)) = 0 THEN
            INCR fails
        ELSE
            w = PEEK(LONG, STRPTR(rect) + 8) - PEEK(LONG, STRPTR(rect) + 0)
            h = PEEK(LONG, STRPTR(rect) + 12) - PEEK(LONG, STRPTR(rect) + 4)
            IF w <> 32 OR h <> 32 THEN INCR fails
        END IF
    END IF
    SLEEP 150
    zSpinnerClose
    SLEEP 100
    IF FindWindow527("ZSPINNER", "ZSPINNER") <> 0 THEN INCR fails
    r = zSpinnerInit(0, "zspin\demo.ski", 0)
    IF r = 0 THEN INCR fails
    zSpinnerClose
    SLEEP 80
    IF FindWindow527("ZSPINNER", "ZSPINNER") <> 0 THEN INCR fails
    IF fails = 0 THEN ConPrint527 "BATCH527=ok FAILURES:0" & CHR$(13, 10) ELSE ConPrint527 "BATCH527=fail FAILURES:" & TRIM$(STR$(fails)) & CHR$(13, 10)
#ELSE
    ConPrint527 "BATCH527=skip (x86 target: the 64-bit zSpinPB10.sll is not linked)" & CHR$(13, 10)
#ENDIF
    FUNCTION = fails
END FUNCTION
