' Negative probe - MUST FAIL TO COMPILE.  Not part of the runnable corpus.
' Checked by the skill script check_negative_probes.py.
' Expected: non-zero exit, a diagnostic naming pointer multiplication, no .exe produced.
FUNCTION PBMAIN () AS LONG
    LOCAL p AS LONG PTR
    LOCAL q AS DWORD
    p = 1000
    q = p * 2
    FUNCTION = 0
END FUNCTION
