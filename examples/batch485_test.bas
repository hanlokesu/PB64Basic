#CONSOLE ON
' batch 485 self-check: the examples no longer hard-pin one exact version.
' A fixture that says  IF VERSION$() <> "v0.2.269"  fails on every later
' release, so 21 of them turned the run layer red on a clean v0.2.273 install.
' They now assert a floor instead - v0.2 line, patch >= 269 - so a newer build
' stays green while an older compiler still fails.  This fixture pins the
' predicate itself, including the boundary cases.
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
    IF pbPatchOf(VERSION$()) < 269 THEN fails = fails + 1
    ' a future release passes the same check (the old equality pin did not)
    IF pbPatchOf("v0.2.999") < 269 THEN fails = fails + 1
    ' an older compiler still fails it
    IF pbPatchOf("v0.2.100") >= 269 THEN fails = fails + 1
    ' a different line is not silently accepted
    IF pbPatchOf("v0.3.001") <> -1 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch485 fails="; fails
    FUNCTION = fails
END FUNCTION
