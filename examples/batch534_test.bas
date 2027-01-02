#COMPILE EXE
#CONSOLE ON
%MF_DEFAULT = &H00001000
#INCLUDE ONCE "..\include\PB64Basic\WinExtra.inc"

FUNCTION PBMAIN() AS LONG
    LOCAL failures AS LONG

    IF %MF_ENABLED <> &H00000000 THEN failures = failures + 1
    IF %MF_GRAYED <> &H00000001 THEN failures = failures + 1
    IF %MF_DISABLED <> &H00000002 THEN failures = failures + 1
    IF %MF_UNCHECKED <> &H00000000 THEN failures = failures + 1
    IF %MF_CHECKED <> &H00000008 THEN failures = failures + 1
    IF %MF_UNHILITE <> &H00000000 THEN failures = failures + 1
    IF %MF_HILITE <> &H00000080 THEN failures = failures + 1
    IF %MFS_GRAYED <> &H00000003 THEN failures = failures + 1
    IF %MFS_DISABLED <> %MFS_GRAYED THEN failures = failures + 1
    IF %MFS_CHECKED <> %MF_CHECKED THEN failures = failures + 1
    IF %MFS_HILITE <> %MF_HILITE THEN failures = failures + 1
    IF %MFS_ENABLED <> %MF_ENABLED THEN failures = failures + 1
    IF %MFS_UNCHECKED <> %MF_UNCHECKED THEN failures = failures + 1
    IF %MFS_UNHILITE <> %MF_UNHILITE THEN failures = failures + 1
    IF %MFS_DEFAULT <> &H00001000 THEN failures = failures + 1
    IF %TPM_RIGHTBUTTON <> &H0002 THEN failures = failures + 1

    IF failures = 0 THEN
        PRINT "BATCH534=ok FAILURES:0"
    ELSE
        PRINT "BATCH534=bad FAILURES:"; failures
    END IF
END FUNCTION
