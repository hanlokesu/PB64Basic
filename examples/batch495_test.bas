#CONSOLE ON
' batch 495 self-check: same-length string assignment keeps the buffer address
' (so a STRPTR alias taken before the assignment still sees the new text),
' and handle-suffixed LONG variables (BmpStart/Base/Offset) hold full pointers.
' v0.2.289 also fixes GRAPHIC PRINT numbers, BYREF UDT fields, Graphic Set Size,
' world-transform display, Graphic Attach id 0 and per-thread graphic targets;
' those are exercised by the Gary Beene batch 20 samples.

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL s AS STRING
    LOCAL p AS LONG PTR
    LOCAL h AS LONG
    fails = 0
    s = "AAAA"
    p = STRPTR(s)
    s = "BBBB"
    IF p <> STRPTR(s) THEN fails = fails + 1
    IF s <> "BBBB" THEN fails = fails + 1
    PRINT "same-len-reuse="; IIF&(p = STRPTR(s), 1, 0); " value="; s
    DIM BmpStart AS LONG
    BmpStart = STRPTR(s)
    IF BmpStart <> STRPTR(s) THEN fails = fails + 1
    PRINT "handle-suffix="; IIF&(BmpStart = STRPTR(s), 1, 0)
    PRINT "VERSION="; VERSION$
    PRINT "batch495 fails="; fails
    FUNCTION = fails
END FUNCTION