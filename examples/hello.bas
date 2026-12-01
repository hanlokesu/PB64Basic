#COMPILE EXE
' === console emulation for dual-compiler compatibility ===
' (PBWin10 has no PRINT/#CONSOLE; this wrapper uses only official Win32 API)
DECLARE FUNCTION AllocConsole LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION AttachConsole LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION GetConsoleMode LIB "KERNEL32.DLL" ALIAS "GetConsoleMode" (BYVAL hConsoleHandle AS LONG, lpMode AS DWORD) AS LONG
DECLARE FUNCTION SetConsoleMode LIB "KERNEL32.DLL" ALIAS "SetConsoleMode" (BYVAL hConsoleHandle AS LONG, BYVAL dwMode AS DWORD) AS LONG
DECLARE FUNCTION WriteFile LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG
DECLARE FUNCTION ReadFile LIB "KERNEL32.DLL" ALIAS "ReadFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToRead AS DWORD, lpBytesRead AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG
SUB ConPrint(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle(-11)
    IF h = 0 THEN
        IF AttachConsole(-1) = 0 THEN AllocConsole
        h = GetStdHandle(-11)
    END IF
    IF h <> 0 THEN
        WriteFile h, BYVAL STRPTR(s), LEN(s), n, 0
    END IF
END SUB
SUB ConWaitKey()
    LOCAL h AS LONG
    LOCAL c AS STRING * 1
    LOCAL n AS DWORD
    LOCAL mode AS DWORD
    LOCAL orig AS DWORD
    h = GetStdHandle(-10)
    IF h <> 0 THEN
        IF GetConsoleMode(h, mode) <> 0 THEN
            orig = mode
            SetConsoleMode h, mode AND &HFFFFFFFD
        END IF
        ReadFile h, c, 1, n, 0
        IF orig <> 0 THEN SetConsoleMode h, orig
    END IF
END SUB

' hello.bas - PB64Basic Enhanced v0.1.15 smoke demo

FUNCTION PBMAIN() AS LONG
    LOCAL here AS STRING
    ConPrint "Hello from PB64Basic Enhanced v0.1.15!" & CHR$(13, 10)
    here = CURDIR$
    ConPrint "CURDIR$ = " & here & CHR$(13, 10)
    ConPrint "Press any key to exit..." & CHR$(13, 10)
    ConWaitKey
END FUNCTION


