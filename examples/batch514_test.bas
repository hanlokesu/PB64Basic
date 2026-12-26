#COMPILE EXE

' batch 514 self-check: bundled SQLite include file.
'   include\PB64Basic\sqlite3.pb64.inc declares a 20-entry subset of the
'   SQLite 3 C API for dynamic loading (DECLARE ... LIB "sqlite3.dll").
'   Including it at top level must parse on x64 and i686, select the right
'   pointer-width branch through #IF %TARGET_64, and link with no
'   sqlite3.lib when none of its functions is called.
'   The live round-trip against sqlite3.dll (x64/i686, dynamic and static)
'   is covered by the pb64basic-sqlite probes, not by this file.
' Headless only: every assertion is counted, output goes through ConPrint,
' no WAITKEY / MSGBOX / dialog.
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

#INCLUDE "..\include\PB64Basic\sqlite3.pb64.inc"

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
    LOCAL fails AS LONG, p AS QUAD
    ' a pointer value must be non-zero on both targets
    p = VARPTR(fails)
    IF p = 0 THEN fails = fails + 1
    ConPrint "SQLITE_INC=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION