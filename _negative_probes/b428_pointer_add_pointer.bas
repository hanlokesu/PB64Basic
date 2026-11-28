' Negative probe - MUST FAIL TO COMPILE.  Not part of the runnable corpus.
' Checked by the skill script check_negative_probes.py.
' Expected: non-zero exit, a diagnostic naming pointer plus pointer, no .exe produced.
FUNCTION PBMAIN () AS LONG
    LOCAL p AS LONG PTR
    LOCAL r AS LONG PTR
    p = 1000
    r = 2000
    p = p + r
    FUNCTION = 0
END FUNCTION
