' batch465: DIM ... AT absolute array must keep every element
' Regression for the forum report where the second column printed 0.
#COMPILE EXE
#DIM ALL

DECLARE FUNCTION CmpLen(BYREF a AS STRING*4, BYREF b AS STRING*4) AS LONG

FUNCTION PBMAIN () AS LONG
    LOCAL s AS STRING*44
    LOCAL i AS LONG
    DIM m(10) AS DWORD AT VARPTR(s)

    FOR i = 0 TO 10
        MID$(s, 4 * i + 1, 4) = MKL$(i)
    NEXT

    FOR i = 0 TO 10
        IF m(i) <> i THEN
            ERROR 4601
        END IF
    NEXT

    ' Fixed-string array + custom CALL comparator: element storage is an
    ' inline [N x i8] buffer, and BYREF STRING*N must bind to that buffer.
    DIM arr(1 TO 4) AS STRING*4
    arr(1) = "xxxx"
    arr(2) = "a"
    arr(3) = "ccc"
    arr(4) = "bb"
    ARRAY SORT arr(), CALL CmpLen
    IF RTRIM$(arr(1)) <> "a" THEN ERROR 4602
    IF RTRIM$(arr(2)) <> "bb" THEN ERROR 4603
    IF RTRIM$(arr(3)) <> "ccc" THEN ERROR 4604
    IF RTRIM$(arr(4)) <> "xxxx" THEN ERROR 4605

    FUNCTION = 0
END FUNCTION

FUNCTION CmpLen(BYREF a AS STRING*4, BYREF b AS STRING*4) AS LONG
    IF LEN(a) < LEN(b) THEN FUNCTION = -1 : EXIT FUNCTION
    IF LEN(a) > LEN(b) THEN FUNCTION = 1 : EXIT FUNCTION
    IF a < b THEN FUNCTION = -1 : EXIT FUNCTION
    IF a > b THEN FUNCTION = 1 : EXIT FUNCTION
    FUNCTION = 0
END FUNCTION
