#CONSOLE ON
' batch 456 self-check: the release ships the PBR embedding fix.
' `#RESOURCE "name.pbr"` entries are written by the ResFile path; batch 11
' sample 0280 is the pixel-level witness that `Control Add ImageX` finds its
' named BITMAP. This headless example keeps the PBR path in the release gate.
#RESOURCE "batch456_res.pbr"
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    fails = 0
    IF LEFT$(VERSION$(), 5) <> "v0.2." OR VAL(MID$(VERSION$(), 6)) < 269 THEN fails = fails + 1
    PRINT "VERSION="; VERSION$
    PRINT "batch456 fails="; fails
    FUNCTION = fails
END FUNCTION
