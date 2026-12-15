#CONSOLE ON
' batch 492 self-check: DIM ... AT <pointer expression>.  Gary Beene 0861
' overlays WORD arrays on StrPtr results (`DIM w1(rows*23) AS WORD AT pBuffer`).
' The AT operand is already a BYTE PTR, and the codegen used to run inttoptr
' on it unconditionally, emitting `inttoptr ptr to ptr`; clang rejects that
' cast outright ("invalid cast opcode for cast from 'ptr' to 'ptr'").

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL s AS STRING
    LOCAL p AS BYTE PTR
    LOCAL w() AS WORD
    LOCAL p2 AS BYTE PTR
    LOCAL w2() AS WORD
    fails = 0
    s = "ABCD"
    p = STRPTR(s)
    DIM w(1) AS WORD AT p
    IF w(0) <> &H4241 THEN fails = fails + 1     ' "AB"
    IF w(1) <> &H4443 THEN fails = fails + 1     ' "CD"
    ' offset AT operand: still a pointer, must not be inttoptr'd either
    p2 = STRPTR(s) + 1
    DIM w2(1) AS WORD AT p2
    IF w2(0) <> &H4342 THEN fails = fails + 1    ' "BC"
    IF w2(1) <> &H0044 THEN fails = fails + 1    ' "D" + NUL
    PRINT "VERSION="; VERSION$
    PRINT "batch492 fails="; fails
    FUNCTION = fails
END FUNCTION