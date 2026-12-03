' batch 435: self-check for the Gary Beene batch 7 fixes.
' Headless part: RGB component saturation, the LO(BYTE, ByRef-param \ 256)
' 16-bit mask, and the %SUBDIR equate.  Parse-only part: DISPATCH object
' variables, STRINGZ fixed strings, THREAD CREATE with a stray comma before
' TO, and the GRAPHIC CLIENT / GRAPHIC CANVAS forms (never executed here).
#COMPILE EXE
#DIM ALL
#INCLUDE ONCE "WIN32API.INC"

GLOBAL g_fails AS LONG

FUNCTION GetGValue(BYREF rgb AS LONG) AS LONG
    ' PBWin's GetGValue is LO(BYTE, color \ 256); the ByRef operand must not
    ' degrade to a 16-bit temporary (batch7 0915).
    FUNCTION = LO(BYTE, rgb \ 256)
END FUNCTION

FUNCTION Worker(BYVAL n AS LONG) AS LONG
    FUNCTION = n
END FUNCTION

FUNCTION DeadParseOnly() AS LONG
    LOCAL o AS DISPATCH
    LOCAL z AS STRINGZ * 100
    LOCAL hThread AS LONG
    LOCAL hDlg AS DWORD
    LOCAL hGraphic AS DWORD

    z = "stringz"
    IF LEN(z) <> 7 THEN g_fails = g_fails + 1
    o = NOTHING
    THREAD CREATE Worker(1), TO hThread
    IF hThread <> 0 THEN CLOSE hThread

    DIALOG NEW 0, "parse-only", 0, 0, 200, 120, TO hDlg
    DIALOG END hDlg
    GRAPHIC CLIENT 20, 20
    GRAPHIC CANVAS 20, 20
    GRAPHIC PIE (0, 0)-(100, 60), 0, 3.14159, %RED, %BLUE
    FUNCTION = 0
END FUNCTION

FUNCTION PBMAIN() AS LONG
    LOCAL v AS LONG
    LOCAL test AS LONG

    IF %SUBDIR <> &H10 THEN g_fails = g_fails + 1

    test = &H00FF00
    IF GetGValue(test) <> 255 THEN g_fails = g_fails + 1
    test = &H0000FF
    IF GetGValue(test) <> 0 THEN g_fails = g_fails + 1

    v = RGB(300, 0, 0)
    IF v <> &H0000FF THEN g_fails = g_fails + 1
    v = RGB(0, 300, 0)
    IF v <> &H00FF00 THEN g_fails = g_fails + 1
    v = RGB(0, 0, 300)
    IF v <> &HFF0000 THEN g_fails = g_fails + 1

    PRINT "batch435-fails="; g_fails
    IF g_fails THEN FUNCTION = 1 ELSE FUNCTION = 0
END FUNCTION
