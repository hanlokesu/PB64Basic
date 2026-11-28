' =====================================================================
' PB64Basic Enhanced - batch 428 - per-handle modeless dialog callbacks
'   Two modeless children are created inside the parent's WM_INITDIALOG,
'   each with its own CALLBACK FUNCTION, plus a third child with no CALL.
'   Before this fix the global pb_dialog_cb made every child run the last
'   registered callback and suppressed the children's WM_INITDIALOG.
'   Expected trace: MAININIT / C1INIT / C2INIT / C1MSG / DONE
'   and no C3INIT or C3MSG.
'   This is a GUI sample, so the example harness compiles it but does not
'   run it; _bak/dlg_map_probe*.bas are the executed witnesses.
'   === FAILURES: 0
' =====================================================================
#COMPILE EXE
#DIM ALL
#INCLUDE "Win32API.inc"

GLOBAL hFile AS LONG
GLOBAL fails AS LONG
GLOBAL nC1Init AS LONG
GLOBAL nC2Init AS LONG
GLOBAL nC1Msg AS LONG
GLOBAL nC2Msg AS LONG
GLOBAL nC3Msg AS LONG

CALLBACK FUNCTION MainCb() AS LONG
    LOCAL h1 AS DWORD
    LOCAL h2 AS DWORD
    LOCAL h3 AS DWORD
    LOCAL r AS LONG
    SELECT CASE CB.MSG
        CASE %WM_INITDIALOG
            PRINT #hFile, "MAININIT"
            DIALOG NEW PIXELS, CB.HNDL, "Child1", 0, 0, 120, 60 TO h1
            DIALOG SHOW MODELESS h1 CALL Child1Cb
            DIALOG NEW PIXELS, CB.HNDL, "Child2", 0, 0, 120, 60 TO h2
            DIALOG SHOW MODELESS h2 CALL Child2Cb
            DIALOG NEW PIXELS, CB.HNDL, "Child3", 0, 0, 120, 60 TO h3
            DIALOG SHOW MODELESS h3
            r = SendMessage(h1, %WM_USER + 1, 0, 0)
            r = SendMessage(h3, %WM_USER + 1, 0, 0)
            DIALOG END CB.HNDL
    END SELECT
END FUNCTION

CALLBACK FUNCTION Child1Cb() AS LONG
    SELECT CASE CB.MSG
        CASE %WM_INITDIALOG
            nC1Init = nC1Init + 1
            PRINT #hFile, "C1INIT"
        CASE %WM_USER + 1
            nC1Msg = nC1Msg + 1
            PRINT #hFile, "C1MSG"
    END SELECT
END FUNCTION

CALLBACK FUNCTION Child2Cb() AS LONG
    SELECT CASE CB.MSG
        CASE %WM_INITDIALOG
            nC2Init = nC2Init + 1
            PRINT #hFile, "C2INIT"
        CASE %WM_USER + 1
            nC2Msg = nC2Msg + 1
            PRINT #hFile, "C2MSG"
    END SELECT
END FUNCTION

FUNCTION PBMain() AS LONG
    LOCAL hMain AS DWORD
    LOCAL f AS LONG
    hFile = FREEFILE
    OPEN "batch428_dialog_map.txt" FOR OUTPUT AS #hFile
    DIALOG NEW PIXELS, 0, "Main", 0, 0, 240, 120 TO hMain
    DIALOG SHOW MODAL hMain CALL MainCb
    PRINT #hFile, "DONE"
    IF nC1Init <> 1 THEN fails = fails + 1
    IF nC2Init <> 1 THEN fails = fails + 1
    IF nC1Msg <> 1 THEN fails = fails + 1
    IF nC2Msg <> 0 THEN fails = fails + 1
    IF nC3Msg <> 0 THEN fails = fails + 1
    PRINT #hFile, "=== FAILURES:"; fails; " ==="
    CLOSE #hFile
    OPEN "batch428_dialog_map.txt" FOR INPUT AS #f
    CLOSE #f
END FUNCTION
