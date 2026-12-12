#CONSOLE ON
' PB64Basic Enhanced - Batch 487: CODEPTR(<code label>)
' A label may carry a data table (`label:` followed by `! db ...`); CODEPTR()
' must return the address of those bytes.  LLVM's i686 COFF backend emits 1
' for `blockaddress`, so the compiler materialises the bytes in .rdata and
' hands out that address; this fixture pins the contents and the offsets.
#COMPILE EXE
#DIM ALL

FUNCTION PBMAIN() AS LONG
    LOCAL p AS QUAD
    LOCAL pass AS LONG

    pass = 1

    p = CODEPTR(datalabel)
    IF p = 0 THEN pass = 0
    IF PEEK(BYTE, p + 0) <> 65 THEN pass = 0
    IF PEEK(BYTE, p + 1) <> 66 THEN pass = 0
    IF PEEK(BYTE, p + 2) <> 67 THEN pass = 0
    IF PEEK(BYTE, p + 3) <> 68 THEN pass = 0
    IF PEEK(DWORD, p) <> &H44434241 THEN pass = 0

    p = CODEPTR(paddlabel)
    IF PEEK(BYTE, p + 0) <> 48 THEN pass = 0
    IF PEEK(BYTE, p + 1) <> 49 THEN pass = 0

    IF pass = 1 THEN
        PRINT "Batch 487 CODEPTR(label): ALL PASS (8/8)"
    ELSE
        PRINT "Batch 487 CODEPTR(label): FAIL"
    END IF

    EXIT FUNCTION

datalabel:
    ! db 65,66,67,68
paddlabel:
    ! db 48,49
END FUNCTION
