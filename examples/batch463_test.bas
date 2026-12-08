' batch463: official CHM CALL UDT -> Variant conversion
' CALL_statement.htm: CALL ProcName(UDTVar AS STRING)
TYPE UdtImage
    value AS LONG
END TYPE

SUB ProcName(v AS VARIANT)
    IF VARIANTVT(v) <> 8 THEN
        ERROR 1001
    END IF
    IF LEN(VARIANT$(v)) <> 4 THEN
        ERROR 1002
    END IF
END SUB

FUNCTION PBMAIN () AS LONG
    LOCAL u AS UdtImage
    DIM a(1 TO 4) AS LONG
    DIM sa(1 TO 3) AS STRING
    a(1) = 11
    a(2) = 22
    ARRAY INSERT a()
    IF a(1) <> 0 THEN
        ERROR 1003
    END IF
    IF a(2) <> 11 THEN
        ERROR 1004
    END IF
    sa(1) = "first"
    ARRAY INSERT sa()
    IF LEN(sa(1)) <> 0 THEN
        ERROR 1005
    END IF
    IF sa(2) <> "first" THEN
        ERROR 1006
    END IF
    u.value = &H12345678
    CALL ProcName(u AS STRING)
    PRINT "batch463 ok"
    FUNCTION = 0
END FUNCTION
