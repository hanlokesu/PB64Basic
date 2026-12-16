#CONSOLE ON
' batch 496 self-check: string equates are not expanded inside string literals,
' literal suffix chains like &HFFFFFFFF??? are consumed whole, and the default
' RND stream starts fresh at state 0xFFFFFFFF. Runtime GRAPHIC GET/SET BITS,
' GRAPHIC RENDER ICON, REDIM ... AT binding and column-major array layout are
' exercised by the Gary Beene batch 20 samples.

$FOO = "ABC"

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL s AS STRING
    LOCAL v AS QUAD
    LOCAL r AS DOUBLE
    fails = 0
    s = "A$FOO"
    IF s <> "A$FOO" THEN fails = fails + 1
    s = $FOO
    IF s <> "ABC" THEN fails = fails + 2
    v = &HFFFFFFFF???
    IF v = 0 THEN fails = fails + 4
    r = RND
    IF ABS(r - 0.9686200609#) > 0.0001# THEN fails = fails + 8
    PRINT "literal="; s; " suffix="; v
    PRINT "rnd="; r
    PRINT "VERSION="; VERSION$
    PRINT "batch496 fails="; fails
    FUNCTION = fails
END FUNCTION
