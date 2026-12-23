#CONSOLE ON
' batch 511 self-check: PowerCollection FOR EACH late-bound enumeration (0291)
' and an implicit suffix variable used as a BYREF out-arg lvalue (1479).
' Deliberately no #DIM ALL so the implicit-variable path is exercised.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL Collect AS IPowerCollection
    LOCAL v AS VARIANT
    LOCAL n AS LONG, total AS LONG, cnt AS LONG

    LET Collect = CLASS "PowerCollection"
    Collect.Add "one", 5
    Collect.Add "two", 6
    Collect.Add "three", 7
    FOR EACH v IN Collect
        cnt = cnt + 1
        total = total + VARIANT#(v)
    NEXT
    IF cnt <> 3 THEN fails = fails + 1
    IF total <> 18 THEN fails = fails + 2

    SetByRef ImpVar&
    IF ImpVar& <> 42 THEN fails = fails + 4

    PRINT "COUNT="; cnt; " TOTAL="; total; " IMP="; ImpVar&; " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION

SUB SetByRef(BYREF x AS LONG)
    x = 42
END SUB