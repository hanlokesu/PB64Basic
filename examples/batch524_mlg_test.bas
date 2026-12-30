#COMPILE EXE
#DIM ALL

' batch 524 self-check: clean-room 64-bit MLG control (mlg\MLG.dll).
' Declares the 8 published MLG.INC functions itself, on purpose, so the test
' does not depend on the author's INC file being present, then creates a real
' MYLITTLEGRID control and exercises put/get, corner cells, ArrayRedim and
' SetProperty over the DLL route.

#IF %TARGET_64
DECLARE SUB MLG_Init LIB "MLG.DLL" ()
DECLARE FUNCTION MLG_Get LIB "MLG.DLL" (gridVal AS DWORD, ROW AS LONG, COL AS LONG) AS STRING
DECLARE SUB MLG_Put LIB "MLG.DLL" (gridVal AS DWORD, ROW AS LONG, COL AS LONG, mystr AS STRING, refresh AS LONG)
DECLARE FUNCTION MLG_ArrayRedim LIB "MLG.DLL" (BYVAL gridVal AS DWORD, ROW AS LONG, COL AS LONG, rowdim AS LONG, coldim AS LONG) AS LONG
DECLARE FUNCTION MLG_SetProperty LIB "MLG.DLL" (BYVAL gridVal AS LONG, BYVAL PROPERTY AS STRING, BYVAL thevalue1 AS LONG, BYVAL thevalue2 AS LONG, BYVAL thestr AS STRING) AS LONG
#ENDIF

DECLARE FUNCTION GetStdHandle524 LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole524 LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole524 LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile524 LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

SUB ConPrint(ByVal s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle524(-11)
    IF h = 0 THEN
        IF AttachConsole524(-1) = 0 THEN AllocConsole524
        h = GetStdHandle524(-11)
    END IF
    IF h <> 0 THEN WriteFile524 h, BYVAL STRPTR(s), LEN(s), n, 0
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
    DIALOG NEW PIXELS, 0, "MLG self-check", 0, 0, 440, 320 TO hDlg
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
        s = MLG_Get(hGrid, 1, 1)
        IF s <> "Alpha" THEN INCR fails
        rc = MLG_SetProperty(hGrid, "Test", 0, 0, "")
        IF rc <> 0 THEN INCR fails
    END IF
    DIALOG END hDlg
    IF fails = 0 THEN ConPrint "BATCH524=ok FAILURES:0" & CHR$(13, 10) ELSE ConPrint "BATCH524=fail FAILURES:" & TRIM$(STR$(fails)) & CHR$(13, 10)
#ELSE
    ConPrint "BATCH524=skip (x86 target: the 64-bit MLG.dll is not loaded)" & CHR$(13, 10)
#ENDIF
    FUNCTION = fails
END FUNCTION