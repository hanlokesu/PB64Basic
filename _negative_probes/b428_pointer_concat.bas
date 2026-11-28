' Negative probe - MUST FAIL TO COMPILE.  Not part of the runnable corpus.
' Checked by the skill script check_negative_probes.py.
' Expected: non-zero exit, a diagnostic naming pointer used as a string operand, no .exe produced.
FUNCTION PBMAIN () AS LONG
    LOCAL p AS LONG PTR
    LOCAL s AS STRING
    p = 1000
    s = p & "x"
    FUNCTION = 0
END FUNCTION
