#CONSOLE ON
' batch 486 self-check: two batch-18 gaps.
' 1) PBWin's compiler-built-in.inc defines the whole HTML colour set.  Only a
'    handful were in our built-in table, so %RGB_DarkRed (0993) folded to 0 and
'    the bisector rendered black.  Pin a sample of the imported values.
' 2) GRAPHIC PIE with a sub-pixel sweep used to hand GDI two identical
'    endpoints, which GDI answers with a full ellipse; the bisector then
'    repainted the whole outline in the wedge colour.  Exercise that branch.
FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL hDlg AS DWORD
    fails = 0
    IF %RGB_DARKRED <> 139 THEN fails = fails + 1
    IF %RGB_TOMATO <> 4678655 THEN fails = fails + 1
    IF %RGB_GOLD <> 55295 THEN fails = fails + 1
    IF %RGB_LIME <> 65280 THEN fails = fails + 1
    IF %RGB_TEAL <> 8421376 THEN fails = fails + 1
    IF %RGB_NAVY <> 8388608 THEN fails = fails + 1
    IF %RGB_MAROON <> 128 THEN fails = fails + 1
    IF %RGB_SILVER <> 12632256 THEN fails = fails + 1
    DIALOG NEW PIXELS, 0, "batch486", , , 200, 150 TO hDlg
    CONTROL ADD GRAPHIC, hDlg, 100, "", 0, 0, 200, 150
    GRAPHIC ATTACH hDlg, 100
    GRAPHIC PIE (10,10)-(190,140), 4.7114, 4.7134, %RGB_DARKRED
    GRAPHIC PIE (10,10)-(190,140), 0, 6.28318, %RGB_LIME
    DIALOG END hDlg
    PRINT "batch486 fails="; fails
    FUNCTION = fails
END FUNCTION
