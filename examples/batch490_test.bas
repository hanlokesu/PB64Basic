#CONSOLE ON
' batch 490 self-check: bare #IF conditions, built-in booleans and a guarded
' DECLARE.  Before v0.2.280 every bare number evaluated to false, so #IF 1
' skipped its block and a DECLARE inside it disappeared.
%BATCH490_GUARD = 0
%BATCH490_ARITH = 0
%BATCH490_TRUE = 0
%BATCH490_NOT = 0
%BATCH490_PAREN = 0
%BATCH490_AND = 0
%BATCH490_OR = 0

#IF 1
    %BATCH490_GUARD = 490
    DECLARE SUB Batch490Probe(BYVAL n AS LONG)
#ENDIF

#IF 0
    %BATCH490_GUARD = 1
#ENDIF

#IF 2 + 3
    %BATCH490_ARITH = 1
#ENDIF

#IF 2 - 2
    %BATCH490_ARITH = 2
#ENDIF

#IF %TRUE
    %BATCH490_TRUE = 1
#ENDIF

#IF %FALSE
    %BATCH490_TRUE = 2
#ENDIF

#IF NOT 0
    %BATCH490_NOT = 1
#ENDIF

#IF NOT -1
    %BATCH490_NOT = 2
#ENDIF

#IF (1)
    %BATCH490_PAREN = 1
#ENDIF

#IF 1 AND 1
    %BATCH490_AND = 1
#ENDIF

#IF 0 OR 0
    %BATCH490_OR = 2
#ENDIF

#IF 1 OR 0
    %BATCH490_OR = 1
#ENDIF

' v0.2.283: an un-aliased DECLARE keeps the spelling written here.  Before
' that fix the identifier was upper-cased, so the import asked the linker /
' GetProcAddress for "GETTICKCOUNT", which kernel32 does not export.
DECLARE FUNCTION GetTickCount LIB "KERNEL32.DLL" () AS DWORD

FUNCTION pbPatchOf(BYVAL v AS STRING) AS LONG
    IF LEFT$(v, 5) <> "v0.2." THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    FUNCTION = VAL(MID$(v, 6))
END FUNCTION

SUB Batch490Probe(BYVAL n AS LONG)
    IF n <> 490 THEN
        PRINT "Batch490Probe got "; n
    END IF
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL tick  AS DWORD
    fails = 0
    IF %BATCH490_GUARD <> 490 THEN fails = fails + 1
    IF %BATCH490_ARITH <> 1 THEN fails = fails + 1
    IF %BATCH490_TRUE <> 1 THEN fails = fails + 1
    IF %BATCH490_NOT <> 1 THEN fails = fails + 1
    IF %BATCH490_PAREN <> 1 THEN fails = fails + 1
    IF %BATCH490_AND <> 1 THEN fails = fails + 1
    IF %BATCH490_OR <> 1 THEN fails = fails + 1
    IF pbPatchOf(VERSION$()) < 283 THEN fails = fails + 1
    tick = GetTickCount
    IF tick = 0 THEN fails = fails + 1
    CALL Batch490Probe(490)
    PRINT "VERSION="; VERSION$
    PRINT "batch490 fails="; fails
    FUNCTION = fails
END FUNCTION
