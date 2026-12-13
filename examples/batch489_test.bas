#CONSOLE ON
' batch 489 self-check: release identity and SDK link smoke for v0.2.279.
' v0.2.279 widened Windows SDK detection past C:\Program Files* by reading the
' registry KitsRoot10 value first.  A source file cannot observe that search
' path, so this fixture pins the version floor and proves at the same time that
' the SDK import libraries still link: the executable below only builds when
' kernel32.lib was found.
FUNCTION pbPatchOf(BYVAL v AS STRING) AS LONG
    IF LEFT$(v, 5) <> "v0.2." THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    FUNCTION = VAL(MID$(v, 6))
END FUNCTION

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    ' the running compiler is on the v0.2 line and at least the floor
    IF pbPatchOf(VERSION$()) < 279 THEN fails = fails + 1
    ' a future release passes the same check
    IF pbPatchOf("v0.2.999") < 279 THEN fails = fails + 1
    ' an older compiler still fails it
    IF pbPatchOf("v0.2.100") >= 279 THEN fails = fails + 1
    ' a different line is not silently accepted
    IF pbPatchOf("v0.3.001") <> -1 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch489 fails="; fails
    FUNCTION = fails
END FUNCTION
