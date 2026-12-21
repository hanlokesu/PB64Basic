#CONSOLE ON
' batch 508 self-check: the 11 common-control style equates added in v0.2.302.
' WINAPI III's CommCtrl.inc leaves these commented out, so before v0.2.302
' %CCS_NoMoveY and friends evaluated to 0 and sample 1635 got a style-less toolbar.
#DIM ALL

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG

    IF %CCS_TOP <> &H0001 THEN fails = fails + 1
    IF %CCS_NOMOVEY <> &H0002 THEN fails = fails + 2
    IF %CCS_BOTTOM <> &H0003 THEN fails = fails + 4
    IF %CCS_NORESIZE <> &H0004 THEN fails = fails + 8
    IF %CCS_NOPARENTALIGN <> &H0008 THEN fails = fails + 16
    IF %CCS_ADJUSTABLE <> &H0020 THEN fails = fails + 32
    IF %CCS_NODIVIDER <> &H0040 THEN fails = fails + 64
    IF %CCS_VERT <> &H0080 THEN fails = fails + 128
    IF %CCS_LEFT <> &H0081 THEN fails = fails + 256
    IF %CCS_RIGHT <> &H0083 THEN fails = fails + 512
    IF %CCS_NOMOVEX <> &H0082 THEN fails = fails + 1024

    PRINT "CCS_TOP="; %CCS_TOP; " CCS_NOMOVEX="; %CCS_NOMOVEX; " FAILURES:"; fails
    FUNCTION = fails
END FUNCTION