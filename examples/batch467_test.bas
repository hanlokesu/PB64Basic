' batch467: CHK_CONSOLE must not treat DDT GRAPHIC PRINT as console PRINT.
' Regression: pbPacMan is a GUI app; GRAPHIC PRINT draws button captions.
' Before the fix the wrapper appended --console, creating a CMD window whose
' close event killed the game.  This test must build as GUI subsystem and exit 0.
#COMPILE EXE
#DIM ALL

FUNCTION PBMAIN () AS LONG
    LOCAL hDlg AS DWORD
    LOCAL s AS STRING

    DIALOG NEW 0, "batch467", 0, 0, 200, 100 TO hDlg
    CONTROL ADD GRAPHIC, hDlg, 100, "", 10, 10, 100, 50
    GRAPHIC ATTACH hDlg, 100
    s = "batch467"
    GRAPHIC PRINT s;
    DIALOG END hDlg

    FUNCTION = 0
END FUNCTION
