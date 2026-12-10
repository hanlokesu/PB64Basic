#CONSOLE ON
' batch 475 self-check: parser/codegen gaps found by the batch15 Gary Beene corpus.
' 0013 SHELL parenthesized args, 0831 Put# without space, 1250 ISFALSE on PTR,
' 1327 SELECT CASE pre-body, 1457 @ptr compound assignment, 0631 GLOBAL dynamic array.
#COMPILE EXE
#DIM ALL

GLOBAL gArr() AS LONG

SUB FillGlobal
    REDIM gArr(2)
    gArr(1) = 41
END SUB

FUNCTION PBMAIN () AS LONG
    LOCAL fails AS LONG
    LOCAL x AS LONG

    ' 0013: parse-only check; the old parser rejected the parenthesized arg list.
    SHELL("cmd /c exit 7", 0)

    ' 0831: Put# with no space before the file number.
    LOCAL r AS QUAD
    r = 305419896
    OPEN "batch475.tmp" FOR BINARY AS #1
    Put#1,,r
    IF LOF(1) <> 8 THEN fails = fails + 1
    CLOSE #1
    KILL "batch475.tmp"

    ' 1250: ISFALSE/ISTRUE on a pointer must compare against null.
    LOCAL v AS LONG
    LOCAL p AS DWORD PTR
    p = VARPTR(v)
    IF ISFALSE p THEN fails = fails + 2
    p = 0
    IF NOT ISFALSE p THEN fails = fails + 2

    ' 1457: @ptr[index] compound assignment.
    LOCAL arr(3) AS LONG
    LOCAL q AS LONG PTR
    arr(0) = 1
    q = VARPTR(arr(0))
    @q[0] XOR = 3
    IF arr(0) <> 2 THEN fails = fails + 4

    ' 1327: statements between SELECT CASE and the first CASE (zero-CASE SELECT).
    x = 2
    SELECT CASE x
        x = x + 11
    END SELECT
    IF x <> 13 THEN fails = fails + 8

    ' 0631: GLOBAL dynamic array used from a SUB.
    FillGlobal
    IF gArr(1) <> 41 THEN fails = fails + 16

    PRINT "batch475 fails="; fails
    FUNCTION = fails
END FUNCTION
