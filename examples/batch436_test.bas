' =====================================================================
' PB64Basic Enhanced - batch 436 - ROUND ties-to-even and UDT layout
'   Regression for the runtime roundeven helper used by CINT/ROUND and for
'   the size of a user-defined TYPE.
'   Expected output: round25=  2 round35=  4 udt-size=  8
'   === FAILURES: 0
' =====================================================================
#COMPILE EXE
#DIM ALL

TYPE CHARRANGE64
    cpMin AS LONG
    cpMax AS LONG
END TYPE

FUNCTION PBMAIN () AS LONG
    LOCAL fails AS LONG
    LOCAL cr AS CHARRANGE64
    fails = 0
    IF ROUND(2.5) <> 2.0 THEN fails = fails + 1
    IF ROUND(3.5) <> 4.0 THEN fails = fails + 1
    IF ROUND(-2.5) <> -2.0 THEN fails = fails + 1
    IF ROUND(-3.5) <> -4.0 THEN fails = fails + 1
    IF CINT(2.5) <> 2 THEN fails = fails + 1
    IF CINT(3.5) <> 4 THEN fails = fails + 1
    IF SIZEOF(cr) <> 8 THEN fails = fails + 1
    OPEN "batch436_out.txt" FOR OUTPUT AS #1
    PRINT #1, "round25= " & STR$(ROUND(2.5)) & " round35= " & STR$(ROUND(3.5)) & " udt-size= " & STR$(SIZEOF(cr))
    IF fails = 0 THEN
        PRINT #1, "=== FAILURES: 0"
        FUNCTION = 0
    ELSE
        PRINT #1, "=== FAILURES: " & STR$(fails)
        FUNCTION = 1
    END IF
    CLOSE #1
END FUNCTION
