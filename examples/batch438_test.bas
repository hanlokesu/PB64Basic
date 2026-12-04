' =====================================================================
' PB64Basic Enhanced - batch 438 - STATIC label erase before repaint
'   Sample 1595 rewrites two labels from a 250 ms timer.  While
'   WM_CTLCOLORSTATIC answered with TRANSPARENT + NULL_BRUSH the old
'   digits were never cleared and the accumulating strokes merged into
'   solid black blobs.  The answer is now an OPAQUE solid brush in the
'   dialog face colour, so the control erases its own cell first.
'   Expected output: batch438-fails= 0 / === FAILURES: 0
' =====================================================================
#COMPILE EXE
#DIM ALL
#INCLUDE ONCE "WIN32API.INC"

FUNCTION PBMAIN () AS LONG
    LOCAL hDlg  AS DWORD
    LOCAL hLbl  AS DWORD
    LOCAL hDC   AS DWORD
    LOCAL hBr   AS DWORD
    LOCAL fails AS LONG

    fails = 0
    DIALOG NEW PIXELS, 0, "batch438",,, 150, 100 TO hDlg
    CONTROL ADD LABEL, hDlg, 100, " 1", 10, 10, 60, 14
    CONTROL HANDLE hDlg, 100 TO hLbl

    hDC = GetDC(hLbl)
    hBr = SendMessage(hDlg, %WM_CTLCOLORSTATIC, hDC, hLbl)

    IF hBr = 0 THEN fails = fails + 1
    IF GetBkMode(hDC) <> 2 THEN fails = fails + 1          ' %OPAQUE
    IF GetBkColor(hDC) <> GetSysColor(%COLOR_BTNFACE) THEN fails = fails + 1

    ReleaseDC hLbl, hDC
    DIALOG END hDlg

    PRINT "batch438-fails="; fails
    IF fails = 0 THEN PRINT "=== FAILURES: 0"
    FUNCTION = fails
END FUNCTION
