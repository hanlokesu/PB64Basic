' =====================================================================
' PB64Basic Enhanced - batch 428 - pointer arithmetic must stay numeric
'   `p += 8` on a Long/Byte/Word/Dword Pointer used to be lowered as a
'   string concatenation because every POINTER shares IrType::Ptr.
'   The runtime then read the numeric address as a BSTR and crashed.
'   This sample exercises all four scalar pointee types plus a String
'   `+=` control case (string concatenation must stay untouched).
'   === FAILURES: 0
' =====================================================================
#COMPILE EXE
#DIM ALL

GLOBAL fails AS LONG

FUNCTION PBMain()
    LOCAL lp AS LONG POINTER
    LOCAL bp AS BYTE POINTER
    LOCAL wp AS WORD POINTER
    LOCAL dp AS DWORD POINTER
    LOCAL cp AS LONG POINTER
    LOCAL ap AS ANY PTR
    LOCAL q  AS DWORD
    LOCAL d  AS DWORD
    LOCAL s  AS STRING
    LOCAL s2 AS STRING

    lp = 1000
    lp += 8
    q = lp
    IF q <> 1008 THEN fails = fails + 1
    lp -= 8
    q = lp
    IF q <> 1000 THEN fails = fails + 1

    bp = 500
    bp += 1
    q = bp
    IF q <> 501 THEN fails = fails + 1

    wp = 600
    wp += 2
    q = wp
    IF q <> 602 THEN fails = fails + 1

    dp = 700
    dp += 8
    q = dp
    IF q <> 708 THEN fails = fails + 1

    lp = lp + 16
    q = lp
    IF q <> 1016 THEN fails = fails + 1
    lp = lp - 16
    q = lp
    IF q <> 1000 THEN fails = fails + 1

    ' ANY PTR has no pointee type but is still an address, not a BSTR.
    ap = 1000
    ap += 4
    q = ap
    IF q <> 1004 THEN fails = fails + 1
    IF ap <> 1004 THEN fails = fails + 1

    ' Pointer comparisons and boolean tests are address operations.
    cp = 1000
    IF lp <> cp THEN fails = fails + 1
    IF lp = 0 THEN fails = fails + 1
    IF lp < cp + 1 THEN
        ' expected true
    ELSE
        fails = fails + 1
    END IF
    lp = 0
    IF lp THEN fails = fails + 1
    lp = 1000

    ' Bitwise operators must mask/complement the address, not a BSTR.
    q = lp AND &HFF
    IF q <> 232 THEN fails = fails + 1
    q = lp OR 1
    IF q <> 1001 THEN fails = fails + 1
    q = lp XOR 1
    IF q <> 1001 THEN fails = fails + 1

    ' DWORD is unsigned: STR$(&HFFFFFFFF) must be " 4294967295".
    d = &HFFFFFFFF
    s2 = STR$(d)
    IF s2 <> " 4294967295" THEN fails = fails + 1
    s2 = "x" & d
    IF s2 <> "x 4294967295" THEN fails = fails + 1

    s = "A"
    s += "B"
    IF s <> "AB" THEN fails = fails + 1

    PRINT "=== FAILURES:"; fails; " ==="
END FUNCTION
