' batch 434: MACROTEMP identifiers get a four-digit expansion suffix at
' expansion time.  The suffix must not hide the handle/pointer spelling from
' the x64 wide-slot rules: PBForms.INC's PBFormsInitComCtls declares
' `MACROTEMP pProc` + `DIM pProc AS DWORD`, stores GetProcAddress in it and
' later does `CALL DWORD pProc`.  A 32-bit pProc truncated the address and
' crashed the PBForms GUI sample with 0xC0000005 in PBFormsInitComCtls.
' Both the plain-local and macro-expanded paths are checked here.
#COMPILE EXE
#DIM ALL
#INCLUDE ONCE "WIN32API.INC"

GLOBAL g_fails AS LONG
GLOBAL g_procExpected AS QUAD

MACRO CHECK_MACRO_PROC()
    MACROTEMP pProc
    DIM pProc AS DWORD
    pProc = GetProcAddress(GetModuleHandle("COMCTL32.DLL"), "InitCommonControlsEx")
    IF pProc <> g_procExpected THEN g_fails = g_fails + 1
END MACRO

FUNCTION PBMAIN() AS LONG
    LOCAL pProc AS DWORD

    g_procExpected = GetProcAddress(GetModuleHandle("COMCTL32.DLL"), "InitCommonControlsEx")
    pProc = g_procExpected
    IF pProc <> g_procExpected THEN g_fails = g_fails + 1

    CHECK_MACRO_PROC

    PRINT "macro-proc-fails="; g_fails
    IF g_fails THEN FUNCTION = 1 ELSE FUNCTION = 0
END FUNCTION
