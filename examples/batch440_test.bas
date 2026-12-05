' =====================================================================
' PB64Basic Enhanced - batch 440 - BYREF literal 0 to a user procedure
'   Batch 440 fixes compile_call_args: a literal 0 was always lowered to
'   a null pointer because of the Win32 NULL convention, even for a
'   BYREF numeric parameter of a user Sub/Function.  OpenGL samples such
'   as 1214 call DrawScene(..., 0) and crashed on the first dereference.
'   Now only an external (Win32) declaration receives NULL; a user
'   procedure gets a temporary slot and the code can write through it.
'   Expected output: inside= 1 / after= 0 / === FAILURES: 0
' =====================================================================
#COMPILE EXE
#CONSOLE ON
#DIM ALL

DECLARE FUNCTION GetStdHandle LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG

SUB ShowPlusOne(BYREF v AS LONG)
    v = v + 1
    PRINT "inside="; v
END SUB

FUNCTION PBMAIN () AS LONG
    LOCAL fails AS LONG
    LOCAL hOut  AS LONG

    hOut = GetStdHandle(-11)
    fails = 0
    ShowPlusOne 0
    PRINT "after="; fails
    IF fails = 0 THEN PRINT "=== FAILURES: 0"

    FUNCTION = fails
END FUNCTION