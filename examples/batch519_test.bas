#COMPILE EXE
#DIM ALL

' batch 519 self-check: GitHub issue #14 (Erol-2022, ARCBALL.BAS).
'   1) HIINT(x) / LOINT(x) are PB/Win 10 builtins, not external functions.
'      HIINT = bits 31..16 of the 32-bit value, LOINT = bits 15..0, both
'      returned as a signed INTEGER (bit 15 is the sign bit).
'      The operand widens by ITS OWN signedness first: an INTEGER operand is
'      sign-extended (INTEGER &H8000 -> HIINT = -1), a WORD / DWORD operand
'      is zero-extended (WORD &H8000 -> HIINT = 0).
'   2) %SC_MONITORPOWER (61808 = &HF170) and %SC_SCREENSAVE (61760 = &HF140)
'      are PB/Win 10 compiler built-in equates; ARCBALL.BAS uses both.
' Headless only: every assertion is counted, output goes through ConPrint,
' no WAITKEY / MSGBOX / DIALOG SHOW MODAL.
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

FUNCTION HiIntOf(BYVAL v AS LONG) AS INTEGER
    FUNCTION = HIINT(v)
END FUNCTION

FUNCTION LoIntOf(BYVAL v AS LONG) AS INTEGER
    FUNCTION = LOINT(v)
END FUNCTION

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL vLong AS LONG
    LOCAL vDword AS DWORD
    LOCAL vWord AS WORD
    LOCAL vByte AS BYTE
    LOCAL vInt AS INTEGER

    ' --- HIINT / LOINT bit fields and signed INTEGER result ---
    vLong = &H7FFF8001
    IF HIINT(vLong) <> 32767 THEN fails = fails + 1
    IF LOINT(vLong) <> -32767 THEN fails = fails + 2
    vLong = &H0000FFFF
    IF HIINT(vLong) <> 0 THEN fails = fails + 4
    IF LOINT(vLong) <> -1 THEN fails = fails + 8
    vLong = -1
    IF HIINT(vLong) <> -1 THEN fails = fails + 16
    IF LOINT(vLong) <> -1 THEN fails = fails + 32
    vLong = -32768
    IF HIINT(vLong) <> -1 THEN fails = fails + 64
    IF LOINT(vLong) <> -32768 THEN fails = fails + 128
    vLong = 196613
    IF HIINT(vLong) <> 3 THEN fails = fails + 256
    IF LOINT(vLong) <> 5 THEN fails = fails + 512
    vLong = &H80000000
    IF HIINT(vLong) <> -32768 THEN fails = fails + 1024

    ' --- operand widens by its own signedness ---
    vDword = &H00008000
    IF HIINT(vDword) <> 0 THEN fails = fails + 2048
    IF LOINT(vDword) <> -32768 THEN fails = fails + 4096
    vWord = &H8000
    IF HIINT(vWord) <> 0 THEN fails = fails + 8192
    IF LOINT(vWord) <> -32768 THEN fails = fails + 16384
    vInt = &H8000
    IF HIINT(vInt) <> -1 THEN fails = fails + 32768
    IF LOINT(vInt) <> -32768 THEN fails = fails + 65536
    vByte = 200
    IF HIINT(vByte) <> 0 THEN fails = fails + 131072
    IF LOINT(vByte) <> 200 THEN fails = fails + 262144

    ' --- result is signed INTEGER in comparisons and arithmetic ---
    vLong = &H80000000
    IF NOT (HIINT(vLong) < 0) THEN fails = fails + 524288
    vLong = &H00008000
    IF NOT (LOINT(vLong) < 0) THEN fails = fails + 1048576
    vLong = &H12348000
    IF 40 + LOINT(vLong) <> -32728 THEN fails = fails + 2097152

    ' --- return through an INTEGER-typed function ---
    IF HiIntOf(&H7FFF8001) <> 32767 THEN fails = fails + 4194304
    IF LoIntOf(&H0000FFFF) <> -1 THEN fails = fails + 8388608

    ' --- neighbours that must keep working ---
    vLong = &H12345678
    IF HIWRD(vLong) <> 4660 THEN fails = fails + 16777216
    IF LOWRD(vLong) <> 22136 THEN fails = fails + 33554432
    IF HIBYT(vLong) <> 86 THEN fails = fails + 67108864
    IF LOBYT(vLong) <> 120 THEN fails = fails + 134217728
    IF HI(INTEGER, vLong) <> 4660 THEN fails = fails + 268435456
    IF LO(INTEGER, vLong) <> 22136 THEN fails = fails + 536870912

    ' --- PB/Win 10 built-in SC_ equates used by ARCBALL.BAS ---
    IF %SC_MONITORPOWER <> &HF170 THEN fails = fails + 1073741824
    IF %SC_SCREENSAVE <> &HF140 THEN fails = fails + 1

    ConPrint "BATCH519=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION
