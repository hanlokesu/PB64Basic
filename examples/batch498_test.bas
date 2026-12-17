#CONSOLE ON
' batch 498 self-check: PB64Basic overlay WinExtra.inc supplies the missing
' Windows API constants requested in GitHub Discussion #13.
' Included without ONCE twice to exercise the include guard as well.
#DIM ALL
#INCLUDE ONCE "..\include\PB64Basic\WinExtra.inc"
#INCLUDE "..\include\PB64Basic\WinExtra.inc"

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG

    IF %MF_UNCHECKED <> &H00000000 THEN fails = fails + 1
    IF %TPM_RIGHTBUTTON <> &H0002 THEN fails = fails + 2
    IF %WINEXTRA_INC = 0 THEN fails = fails + 4

    PRINT "MF_UNCHECKED="; %MF_UNCHECKED; " TPM_RIGHTBUTTON="; %TPM_RIGHTBUTTON; " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION