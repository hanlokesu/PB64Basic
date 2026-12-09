' batch466: PBWin compatibility regressions reported by Walt Decker
' (PUMP tid=142 pid=1309, CLONE_DRAW_017.BAS).
' Covers: LOF(#n)/SEEK(#n) expression arguments, CASE IS <expr> shorthand,
' chained $ string equates, EXE.INST, MAKWRD, and built-in % constants.
#COMPILE EXE
#DIM ALL

$REALCLASS = "tooltips_class32"
$ALIASCLASS = $REALCLASS

FUNCTION PBMAIN () AS LONG
    LOCAL s AS STRING
    LOCAL n AS LONG
    LOCAL x AS SINGLE
    LOCAL f AS LONG
    LOCAL hInst AS DWORD

    ' 1. # is optional in LOF/SEEK expression arguments.
    OPEN "batch466.tmp" FOR OUTPUT AS #1
    PRINT #1, "ABCDEFGH"
    CLOSE #1
    OPEN "batch466.tmp" FOR INPUT AS #1
    IF LOF(#1) <> 8 THEN ERROR 4610
    IF SEEK(#1) <> 0 THEN ERROR 4611
    SEEK #1, 4
    IF SEEK(#1) <> 4 THEN ERROR 4612
    CLOSE #1
    KILL "batch466.tmp"

    ' 2. CASE IS with no relational operator means equality.
    x = 0.0!
    SELECT CASE x
        CASE IS 0.0!
            n = 1
        CASE ELSE
            n = 0
    END SELECT
    IF n <> 1 THEN ERROR 4620

    ' 3. A string equate may alias another string equate.
    s = $ALIASCLASS
    IF s <> "tooltips_class32" THEN ERROR 4630

    ' 4. EXE.INST is the running module handle.
    hInst = EXE.INST
    IF hInst = 0 THEN ERROR 4640

    ' 5. Legacy MAKWRD packs two bytes into a word.
    IF MAKWRD(1, 2) <> &H0201 THEN ERROR 4650

    ' 6. PBWin built-in numeric equates are available without #INCLUDE.
    IF %MF_ENABLED <> 0 THEN ERROR 4660
    IF %MAX_PATH <> 260 THEN ERROR 4661
    IF %WS_EX_APPWINDOW <> &H00040000 THEN ERROR 4662

    FUNCTION = 0
END FUNCTION
