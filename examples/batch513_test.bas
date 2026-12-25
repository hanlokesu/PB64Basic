#COMPILE EXE

' batch 513 self-check: batch31 fixes.
'   EXT decimal literal is truncated to PB/Win 18 significant digits
'   before conversion to x87 80-bit; INSTR(..., ANY chars$) works with
'   optional start and 3-argument forms; BS_* button styles are defined.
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
    LOCAL fails AS LONG, v AS LONG
    LOCAL s AS STRING
    LOCAL extv AS EXT
    extv = 3.14159265358979323846##
    s = STR$(extv, 18)
    IF LTRIM$(s) <> "3.14159265358979323" THEN fails = fails + 1
    #IF %BS_ICON <> 64
        fails = fails + 2
    #ENDIF
    #IF %BS_BITMAP <> 128
        fails = fails + 2
    #ENDIF
    v = INSTR(2, "abc-def-ghi", ANY "-")
    IF v <> 4 THEN fails = fails + 4
    v = INSTR(6, "abc-def-ghi", ANY "-")
    IF v <> 8 THEN fails = fails + 8
    v = INSTR("abc-def-ghi", ANY "-")
    IF v <> 4 THEN fails = fails + 16
    ConPrint "PI=" + s + " ANY=" + FORMAT$(INSTR(2, "abc-def-ghi", ANY "-")) + " FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION