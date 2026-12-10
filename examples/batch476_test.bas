#CONSOLE ON
' batch 476 self-check: the v0.2.261 fixes from the batch15 Gary Beene corpus.
' 0903 RGB equates, 0010 zero-argument WSTRING result + wide concatenation.
#COMPILE EXE
#DIM ALL

FUNCTION WideNote () AS WSTRING
    FUNCTION = Chr$$(&HD834, &HDD5D)
END FUNCTION

FUNCTION PBMAIN () AS LONG
    LOCAL fails AS LONG
    LOCAL s AS WSTRING

    ' 0903: these two PB/Win colour equates used to fold to zero.
    IF %RGB_WHEAT <> &H00B3DEF5 THEN fails = fails + 1
    IF %RGB_PERU <> &H003F85CD THEN fails = fails + 2

    ' 0010: a zero-argument WSTRING function is a wide call result, and
    ' concatenating it must not be truncated by a statement temp-arena reset.
    s = WideNote() + "x" + WideNote()
    IF LEN(s) <> 5 THEN fails = fails + 4

    PRINT "batch476 fails="; fails
    FUNCTION = fails
END FUNCTION
