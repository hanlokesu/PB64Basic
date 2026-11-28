' =====================================================================
' PB64Basic Enhanced - batch 428 - tab-page callback routing
'   TAB INSERT PAGE ... CALL cb must register the page callback on the
'   real page HWND.  A page inserted without CALL falls back to the
'   owning dialog callback, never to a different page's callback.
'   Compile-only in the automated gate (contains DIALOG SHOW MODAL);
'   manual run writes batch428_tab_callbacks.txt:
'       MAININIT / P1MSG / P2MSG / MAINMSG / OK / DONE
' =====================================================================
#COMPILE EXE
#DIM ALL
#INCLUDE "Win32API.inc"

GLOBAL gh AS LONG
GLOBAL nP1 AS LONG
GLOBAL nP2 AS LONG
GLOBAL nMain AS LONG

CALLBACK FUNCTION MainCb() AS LONG
    LOCAL p1  AS DWORD
    LOCAL p2  AS DWORD
    LOCAL p3  AS DWORD
    LOCAL r   AS LONG
    SELECT CASE CB.MSG
        CASE %WM_INITDIALOG
            PRINT #gh, "MAININIT"
            CONTROL ADD TAB, CB.HNDL, 301, "", 10, 10, 220, 130
            TAB INSERT PAGE CB.HNDL, 301, 1, 0, "first"  CALL Page1Cb TO p1
            TAB INSERT PAGE CB.HNDL, 301, 2, 0, "second" CALL Page2Cb TO p2
            TAB INSERT PAGE CB.HNDL, 301, 3, 0, "third" TO p3
            r = SendMessage(p1, %WM_USER + 1, 0, 0)
            r = SendMessage(p2, %WM_USER + 2, 0, 0)
            r = SendMessage(p3, %WM_USER + 3, 0, 0)
            IF nP1 <> 1 OR nP2 <> 1 OR nMain <> 1 THEN
                PRINT #gh, "FAILED"
            ELSE
                PRINT #gh, "OK"
            END IF
            DIALOG END CB.HNDL
        CASE %WM_USER + 3
            INCR nMain
            PRINT #gh, "MAINMSG"
    END SELECT
END FUNCTION

CALLBACK FUNCTION Page1Cb() AS LONG
    SELECT CASE CB.MSG
        CASE %WM_USER + 1
            INCR nP1
            PRINT #gh, "P1MSG"
    END SELECT
END FUNCTION

CALLBACK FUNCTION Page2Cb() AS LONG
    SELECT CASE CB.MSG
        CASE %WM_USER + 2
            INCR nP2
            PRINT #gh, "P2MSG"
    END SELECT
END FUNCTION

FUNCTION PBMain() AS LONG
    LOCAL hMain AS DWORD
    gh = FREEFILE
    OPEN "batch428_tab_callbacks.txt" FOR OUTPUT AS #gh
    DIALOG NEW PIXELS, 0, "Tab callback probe", 0, 0, 260, 180 TO hMain
    DIALOG SHOW MODAL hMain CALL MainCb
    PRINT #gh, "DONE"
    CLOSE #gh
END FUNCTION
