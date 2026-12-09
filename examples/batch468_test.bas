' batch468: GRAPHIC(VIEW.X) / GRAPHIC(VIEW.Y) are graphic methods, not variables.
' Regression: under OPTION EXPLICIT the parser used to see VIEW as an undeclared
' variable and refused sample 0363. This test must compile on x64 and i686 and
' exit 0 after calling both forms.
#COMPILE EXE
#DIM ALL

FUNCTION PBMAIN () AS LONG
    LOCAL hDlg AS DWORD
    LOCAL s AS STRING

    DIALOG NEW 0, "batch468", 0, 0, 320, 240 TO hDlg
    CONTROL ADD GRAPHIC, hDlg, 100, "", 10, 10, 300, 200
    GRAPHIC ATTACH hDlg, 100
    GRAPHIC SET VIRTUAL 600, 400
    s = STR$(GRAPHIC(VIEW.X)) + "," + STR$(GRAPHIC(VIEW.Y))
    DIALOG END hDlg

    FUNCTION = 0
END FUNCTION
