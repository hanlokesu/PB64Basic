#COMPILE EXE
#DIM ALL
#INCLUDE "Win32api.inc"

' batch 526 self-check: BBS topic 23 (Vortex) OPTIONAL BYREF ANY varargs.
'   wsprintfA's PBWin header declares 2 fixed args + 16 OPTIONAL BYREF ANY.
'   A BYVAL scalar at the call site must travel as ONE pointer-width slot
'   (3 scalars + 13 omitted zero slots + 2 fixed = 18 slots / 72 bytes on
'   i686: `add esp, 72`), never as a 16-byte VARIANT container (which made
'   63 slots / `add esp, 252` and corrupted the stack).
' Headless only: output goes through ConPrint, no MSGBOX / WAITKEY.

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
    LOCAL a AS LONG
    LOCAL b AS LONG
    LOCAL sumAB AS LONG
    LOCAL n AS LONG
    LOCAL buf AS ASCIIZ * 256
    LOCAL s AS STRING
    LOCAL expected AS STRING

    ' Vortex's exact reproducer: 3 BYVAL scalars, 13 optionals omitted.
    a = 2
    b = 3
    sumAB = a + b
    n = wsprintf(buf, "%ld + %ld = %ld", BYVAL a, BYVAL b, BYVAL sumAB)
    IF n <> 9 THEN fails = fails + 1
    IF buf <> "2 + 3 = 5" THEN fails = fails + 2

    ' Negative and unsigned values must keep their 32-bit bit pattern.
    a = -123456
    b = &H7FFFFFFF
    n = wsprintf(buf, "%ld / %lu", BYVAL a, BYVAL b)
    IF n <> 20 THEN fails = fails + 4
    IF buf <> "-123456 / 2147483647" THEN fails = fails + 8

    ' Pointer value passed BYVAL (STRPTR) in the optional ANY slot.
    s = "PB64Basic"
    n = wsprintf(buf, "[%s] %ld", BYVAL STRPTR(s), BYVAL 42)
    IF n <> 14 THEN fails = fails + 16
    IF buf <> "[PB64Basic] 42" THEN fails = fails + 32

    ' Consume every one of wsprintfA's 16 optional slots so a wrong slot
    ' width/offset on either i686 or x64 changes the output.
    n = wsprintf(buf, "%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld", BYVAL 1, BYVAL 2, BYVAL 3, BYVAL 4, BYVAL 5, BYVAL 6, BYVAL 7, BYVAL 8, BYVAL 9, BYVAL 10, BYVAL 11, BYVAL 12, BYVAL 13, BYVAL 14, BYVAL 15, BYVAL 16)
    expected = "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16"
    IF n <> LEN(expected) THEN fails = fails + 64
    IF buf <> expected THEN fails = fails + 128

    ConPrint "BATCH526=ok FAILURES:" + FORMAT$(fails) + " [" + buf + "]" + $CRLF
    FUNCTION = fails
END FUNCTION
