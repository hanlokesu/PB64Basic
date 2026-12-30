#COMPILE EXE
#DIM ALL

' batch 525 self-check: clean-room 64-bit MLG control over the static route.
' No DECLARE and no #INCLUDE: #LINK of MLG.SLL alone must supply all prototypes
' through the PB64_LINK_PROTO block carried inside the .SLL, and the resulting
' EXE must not need MLG.dll at run time.

#LINK "..\mlg\MLG.SLL"

DECLARE FUNCTION GetStdHandle525 LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole525 LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole525 LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile525 LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

SUB ConPrint(ByVal s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle525(-11)
    IF h = 0 THEN
        IF AttachConsole525(-1) = 0 THEN AllocConsole525
        h = GetStdHandle525(-11)
    END IF
    IF h <> 0 THEN WriteFile525 h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL hDlg AS DWORD
    LOCAL hGrid AS DWORD
    LOCAL s AS STRING
    LOCAL rc AS LONG

    fails = 0
#IF %TARGET_64
    MLG_Init
    DIALOG NEW PIXELS, 0, "MLG self-check (SLL)", 0, 0, 440, 320 TO hDlg
    CONTROL ADD "MYLITTLEGRID", hDlg, 100, "", 5, 5, 420, 300 TO hGrid
    IF hGrid = 0 THEN
        INCR fails
    ELSE
        MLG_Put hGrid, 1, 1, "Alpha", 1
        MLG_Put hGrid, 6, 4, "Zulu", 1
        s = MLG_Get(hGrid, 1, 1)
        IF s <> "Alpha" THEN INCR fails
        s = MLG_Get(hGrid, 6, 4)
        IF s <> "Zulu" THEN INCR fails
        rc = MLG_ArrayRedim(hGrid, 6, 4, 8, 3)
        IF rc <> 1 THEN INCR fails
        rc = MLG_SetProperty(hGrid, "Test", 0, 0, "")
        IF rc <> 0 THEN INCR fails
    END IF
    DIALOG END hDlg
    IF fails = 0 THEN ConPrint "BATCH525=ok FAILURES:0" & CHR$(13, 10) ELSE ConPrint "BATCH525=fail FAILURES:" & TRIM$(STR$(fails)) & CHR$(13, 10)
#ELSE
    ConPrint "BATCH525=skip (x86 target: the 64-bit MLG.SLL is not linked)" & CHR$(13, 10)
#ENDIF
    FUNCTION = fails
END FUNCTION