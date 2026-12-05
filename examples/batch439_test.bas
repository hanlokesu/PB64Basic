' =====================================================================
' PB64Basic Enhanced - batch 439 - console opt-in still builds and runs
'   Batch 439 made the documented default explicit: a source without a
'   #COMPILE / #CONSOLE directive is a GUI EXE (PE subsystem 2) and PRINT
'   has no console.  #CONSOLE ON is the supported opt-in; this example
'   builds through it, obtains a standard-output handle and runs the PRINT
'   path to completion.
'   Expected output: batch439-fails= 0 / === FAILURES: 0
' =====================================================================
#COMPILE EXE
#CONSOLE ON
#DIM ALL

DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG

FUNCTION PBMAIN () AS LONG
    LOCAL hOut  AS LONG
    LOCAL fails AS LONG

    fails = 0
    hOut = GetStdHandle(-11)                ' STD_OUTPUT_HANDLE
    IF hOut = 0 THEN fails = fails + 1

    PRINT "batch439 console handle="; hOut
    PRINT "batch439-fails="; fails
    IF fails = 0 THEN PRINT "=== FAILURES: 0"

    FUNCTION = fails
END FUNCTION