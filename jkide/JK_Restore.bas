#COMPILE EXE
#DIM ALL
#INCLUDE "WIN32API.INC"

%JK_WM_COPYDATA = &H004A
%JK_WM_CLOSE    = &H0010
%JK_WM_COMMAND  = &H0111
%JK_BM_CLICK    = &H00F5
%JK_IDOK        = 1
%JK_IDCANCEL    = 2
%JK_IDNO        = 7
%JK_OPEN        = 101
%JK_PROC_SYNC   = &H00100000
%JK_FILE_ATTR_DIR = &H10

GLOBAL g_Pid      AS DWORD
GLOBAL g_Main     AS DWORD
GLOBAL g_Dir      AS STRING
GLOBAL g_DirNS    AS STRING
GLOBAL g_Session  AS STRING
GLOBAL g_Skip     AS STRING   ' file already opened from the command line (HAN 2026-12-07)
GLOBAL g_LogPath  AS STRING
GLOBAL g_SendPath AS STRING
GLOBAL g_Hit      AS LONG
GLOBAL g_Name     AS STRING
GLOBAL g_StartupMode AS LONG   ' ERRWATCH: answer "Yes" to File modified (load disk copy)

SUB ResetLog()
    LOCAL f AS LONG
    ON ERROR RESUME NEXT
    f = FREEFILE
    OPEN g_LogPath FOR OUTPUT AS #f
    CLOSE #f
END SUB

SUB LogIt(s AS STRING)
    LOCAL f AS LONG
    ON ERROR RESUME NEXT
    f = FREEFILE
    OPEN g_LogPath FOR APPEND AS #f
    PRINT #f, TIME$ + " " + s
    CLOSE #f
END SUB

FUNCTION CommandArg(BYVAL n AS LONG) AS STRING
    LOCAL s AS STRING
    LOCAL i AS LONG
    LOCAL j AS LONG
    LOCAL k AS LONG
    s = LTRIM$(RTRIM$(COMMAND$))
    i = 1
    k = 0
    DO WHILE i <= LEN(s)
        DO WHILE i <= LEN(s)
            IF MID$(s, i, 1) <> " " THEN EXIT DO
            INCR i
        LOOP
        IF i > LEN(s) THEN EXIT DO
        INCR k
        IF MID$(s, i, 1) = CHR$(34) THEN
            INCR i
            j = i
            DO WHILE i <= LEN(s)
                IF MID$(s, i, 1) = CHR$(34) THEN EXIT DO
                INCR i
            LOOP
            IF k = n THEN FUNCTION = MID$(s, j, i - j)
            INCR i
        ELSE
            j = i
            DO WHILE i <= LEN(s)
                IF MID$(s, i, 1) = " " THEN EXIT DO
                INCR i
            LOOP
            IF k = n THEN FUNCTION = MID$(s, j, i - j)
        END IF
        IF k >= n THEN EXIT DO
    LOOP
END FUNCTION

FUNCTION FileNameOf(path AS STRING) AS STRING
    LOCAL i AS LONG
    LOCAL p AS LONG
    p = 0
    FOR i = LEN(path) TO 1 STEP -1
        IF MID$(path, i, 1) = "\" THEN
            p = i
            EXIT FOR
        END IF
    NEXT
    IF p > 0 THEN
        FUNCTION = MID$(path, p + 1)
    ELSE
        FUNCTION = path
    END IF
END FUNCTION

FUNCTION PathIsDir(s AS STRING) AS LONG
    LOCAL dwAttr AS DWORD
    LOCAL szDir AS ASCIIZ * 1024
    IF LEN(s) = 0 THEN EXIT FUNCTION
    szDir = s
    dwAttr = GetFileAttributesA(szDir)
    IF dwAttr = &HFFFFFFFF THEN EXIT FUNCTION
    IF (dwAttr AND %JK_FILE_ATTR_DIR) <> 0 THEN FUNCTION = 1
END FUNCTION

SUB SanitizeIni()
    LOCAL sIni AS STRING
    LOCAL sTmp AS STRING
    LOCAL sAll AS STRING
    LOCAL sOut AS STRING
    LOCAL sLine AS STRING
    LOCAL sTrim AS STRING
    LOCAL sKey AS STRING
    LOCAL sVal AS STRING
    LOCAL p AS LONG
    LOCAL q AS LONG
    LOCAL eq AS LONG
    LOCAL f AS LONG

    sIni = g_Dir + "JK-IDE.ini"
    IF DIR$(sIni) = "" THEN EXIT SUB

    f = FREEFILE
    OPEN sIni FOR BINARY AS #f
    IF LOF(f) = 0 THEN
        CLOSE #f
        EXIT SUB
    END IF
    sAll = SPACE$(LOF(f))
    GET #f, , sAll
    CLOSE #f

    p = 1
    DO WHILE p <= LEN(sAll)
        q = INSTR(p, sAll, $CRLF)
        IF q = 0 THEN
            sLine = MID$(sAll, p)
            p = LEN(sAll) + 1
        ELSE
            sLine = MID$(sAll, p, q - p)
            p = q + 2
        END IF
        sTrim = LTRIM$(RTRIM$(sLine))
        eq = INSTR(sTrim, "=")
        IF eq > 0 THEN
            sKey = UCASE$(LTRIM$(RTRIM$(LEFT$(sTrim, eq - 1))))
            sVal = LTRIM$(RTRIM$(MID$(sTrim, eq + 1)))
            SELECT CASE sKey
                CASE "LASTERROR"
                    sLine = "LastError=0"
                CASE "RECOVERY"
                    sLine = "Recovery=1"
                CASE "SYNC"
                    sLine = "Sync=0"
                CASE "XOFFSET"
                    sLine = "XOffset=0"
                CASE "YOFFSET"
                    sLine = "YOffset=0"
                CASE "LASTFOLDER"
                    IF PathIsDir(sVal) = 0 THEN sLine = "LastFolder=" + g_DirNS
            END SELECT
        END IF
        sOut = sOut + sLine + $CRLF
    LOOP

    sTmp = sIni + ".tmp"
    f = FREEFILE
    OPEN sTmp FOR BINARY AS #f
    PUT #f, , sOut
    CLOSE #f
    LOCAL szSrc AS ASCIIZ * 1024
    LOCAL szDst AS ASCIIZ * 1024
    szSrc = sTmp
    szDst = sIni
    IF MoveFileExA(szSrc, szDst, %MOVEFILE_REPLACE_EXISTING) = 0 THEN
        CALL LogIt("sanitize: MoveFileEx failed")
    ELSE
        CALL LogIt("sanitize: ini rewritten")
    END IF
END SUB

FUNCTION DialogText(hDlg AS DWORD) AS STRING
    LOCAL h AS DWORD
    LOCAL sClass AS ASCIIZ * 128
    LOCAL sText AS ASCIIZ * 1024
    LOCAL sOut AS STRING
    h = GetWindow(hDlg, %GW_CHILD)
    DO WHILE h <> 0
        GetClassNameA h, sClass, 128
        IF UCASE$(sClass) = "STATIC" THEN
            GetWindowTextA h, sText, 1024
            IF LEN(sText) > 0 THEN sOut = sOut + sText + $CRLF
        END IF
        h = GetWindow(h, %GW_HWNDNEXT)
    LOOP
    FUNCTION = sOut
END FUNCTION

SUB CloseDialogs()
    LOCAL h AS DWORD
    LOCAL sClass AS ASCIIZ * 128
    LOCAL sTitle AS ASCIIZ * 512
    LOCAL dwPid AS DWORD
    LOCAL hBtn AS DWORD
    LOCAL sBody AS STRING
    LOCAL sRaw AS STRING

    h = GetTopWindow(0)
    DO WHILE h <> 0
        GetClassNameA h, sClass, 128
        IF UCASE$(sClass) = "#32770" THEN
            dwPid = 0
            GetWindowThreadProcessId h, dwPid
            IF dwPid = g_Pid THEN
                GetWindowTextA h, sTitle, 512
                IF UCASE$(sTitle) = "ERROR" THEN
                    sRaw = DialogText(h)
                    sBody = UCASE$(sRaw)
                    IF INSTR(sBody, "ERROR #53") > 0 THEN
                        hBtn = GetDlgItem(h, %JK_IDCANCEL)
                        IF hBtn <> 0 THEN
                            SendMessageA hBtn, %JK_BM_CLICK, 0, 0
                            CALL LogIt("dialog: Error #53 -> Cancel [" + LEFT$(sRaw, 160) + "]")
                        END IF
                    ELSE
                        SendMessageA h, %JK_WM_COMMAND, %JK_IDOK, 0
                        hBtn = GetDlgItem(h, %JK_IDOK)
                        IF hBtn <> 0 THEN SendMessageA hBtn, %JK_BM_CLICK, 0, 0
                        CALL LogIt("dialog: Error -> OK [" + LEFT$(sRaw, 160) + "]")
                    END IF
                ELSEIF UCASE$(sTitle) = "ABOUT" THEN
                    PostMessageA h, %JK_WM_CLOSE, 0, 0
                    CALL LogIt("dialog: About -> close")
                ELSEIF INSTR(UCASE$(sTitle), "FILE MODIFIED") > 0 THEN
                    IF g_StartupMode <> 0 THEN
                        hBtn = GetDlgItem(h, 6)          ' Yes = reload from disk
                    ELSE
                        hBtn = GetDlgItem(h, %JK_IDNO)
                    END IF
                    IF hBtn = 0 THEN hBtn = GetDlgItem(h, 2)
                    IF hBtn <> 0 THEN
                        SendMessageA hBtn, %JK_BM_CLICK, 0, 0
                        CALL LogIt("dialog: File modified -> No")
                    END IF
                END IF
            END IF
        END IF
        h = GetWindow(h, %GW_HWNDNEXT)
    LOOP
END SUB

SUB WalkChildren(BYVAL hParent AS DWORD)
    LOCAL h AS DWORD
    LOCAL sClass AS ASCIIZ * 128
    LOCAL sText AS ASCIIZ * 1024
    h = GetWindow(hParent, %GW_CHILD)
    DO WHILE h <> 0
        IF g_Hit <> 0 THEN EXIT SUB
        GetClassNameA h, sClass, 128
        IF INSTR(UCASE$(sClass), "SCINTILLA") > 0 THEN
            GetWindowTextA h, sText, 1024
            IF LEN(sText) > 0 THEN
                IF INSTR(UCASE$(sText), UCASE$(g_Name)) > 0 THEN
                    g_Hit = 1
                    EXIT SUB
                END IF
            END IF
        END IF
        CALL WalkChildren(h)
        h = GetWindow(h, %GW_HWNDNEXT)
    LOOP
END SUB

FUNCTION AlreadyOpen(path AS STRING) AS LONG
    g_Hit = 0
    g_Name = FileNameOf(path)
    IF LEN(g_Name) = 0 THEN EXIT FUNCTION
    CALL WalkChildren(g_Main)
    FUNCTION = g_Hit
END FUNCTION

THREAD FUNCTION SendOpenThread(BYVAL dummy AS LONG) AS LONG
    LOCAL cds AS COPYDATASTRUCT
    LOCAL szPath AS ASCIIZ * 1024
    szPath = g_SendPath
    cds.dwData = %JK_OPEN
    cds.cbData = LEN(g_SendPath) + 1
    cds.lpData = VARPTR(szPath)
    SendMessageA g_Main, %JK_WM_COPYDATA, g_Main, VARPTR(cds)
    FUNCTION = 0
END FUNCTION

SUB OpenOne(path AS STRING)
    LOCAL hThread AS DWORD
    LOCAL dwCode  AS DWORD
    LOCAL i AS LONG

    g_SendPath = path
    THREAD CREATE SendOpenThread(0) TO hThread
    IF hThread = 0 THEN
        CALL LogIt("thread create failed: " + path)
        EXIT SUB
    END IF
    FOR i = 1 TO 100
        SLEEP 50
        CALL CloseDialogs
        dwCode = %STILL_ACTIVE
        GetExitCodeThread hThread, dwCode
        IF dwCode <> %STILL_ACTIVE THEN EXIT FOR
    NEXT
    CloseHandle hThread
    CALL LogIt("opened: " + path)
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL hInst AS DWORD
    LOCAL szNull AS ASCIIZ * 4
    LOCAL szMod AS ASCIIZ * 1024
    LOCAL i AS LONG
    LOCAL p AS LONG
    LOCAL sA1 AS STRING
    LOCAL sA2 AS STRING
    LOCAL sA3 AS STRING
    LOCAL sA4 AS STRING
    LOCAL sLine AS STRING
    LOCAL hProc AS DWORD
    LOCAL dwWait AS DWORD
    LOCAL f AS LONG

    szNull = ""
    hInst = GetModuleHandleA(szNull)
    GetModuleFileNameA hInst, szMod, 1024
    p = 0
    FOR i = LEN(szMod) TO 1 STEP -1
        IF MID$(szMod, i, 1) = "\" THEN
            p = i
            EXIT FOR
        END IF
    NEXT
    IF p > 0 THEN g_Dir = LEFT$(szMod, p)
    g_DirNS = RTRIM$(g_Dir, "\")
    g_LogPath = g_Dir + "JK_Restore_run.log"

    CALL ResetLog
    CALL LogIt("start")

    sA1 = CommandArg(1)
    sA2 = CommandArg(2)
    sA3 = CommandArg(3)
    sA4 = CommandArg(4)
    g_Pid = VAL(sA1)
    g_Main = VAL(sA2)
    g_Session = sA3
    g_Skip = sA4

    CALL SanitizeIni

    IF g_Pid = 0 THEN
        CALL LogIt("sanitize-only run")
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF (g_Main = 0 OR LEN(g_Session) = 0) AND UCASE$(g_Session) <> "ERRWATCH" THEN
        CALL LogIt("bad arguments")
        FUNCTION = 2
        EXIT FUNCTION
    END IF
    CALL LogIt("pid=" + STR$(g_Pid) + " hwnd=" + STR$(g_Main) + " session=" + g_Session)

    IF UCASE$(g_Session) = "ERRWATCH" THEN
        ' Startup watchdog (HAN 2026-12-07): JK-IDE 2.5 shows its About box and
        ' then an "Untrapped Error #70 ... JKB_LICE" box before the editor is
        ' usable, and its own modal loops stop the addon's timer from running.
        ' This helper lives in its own process, so it can click those dialogs
        ' away.  Runs 30 s, then exits; it does not stay for the whole session.
        g_StartupMode = 1
        CALL LogIt("errwatch mode")
        FOR i = 1 TO 300
            CALL CloseDialogs
            SLEEP 100
        NEXT
        CALL SanitizeIni
        CALL LogIt("errwatch exit")
        FUNCTION = 0
        EXIT FUNCTION
    END IF

    IF g_Main <> 0 THEN
        FOR i = 1 TO 100
            CALL CloseDialogs
            IF IsWindowVisible(g_Main) <> 0 THEN EXIT FOR
            SLEEP 100
        NEXT
    END IF

    IF UCASE$(g_Session) = "WATCH" THEN
        CALL LogIt("watch mode")
    ELSEIF DIR$(g_Session) <> "" THEN
        f = FREEFILE
        OPEN g_Session FOR INPUT AS #f
        DO WHILE NOT EOF(f)
            LINE INPUT #f, sLine
            sLine = LTRIM$(RTRIM$(sLine))
            IF LEN(sLine) > 0 THEN
                IF LEN(g_Skip) > 0 AND UCASE$(sLine) = UCASE$(g_Skip) THEN
                    CALL LogIt("skip (startup file): " + sLine)
                ELSEIF DIR$(sLine) <> "" THEN
                    IF AlreadyOpen(sLine) = 0 THEN
                        CALL OpenOne(sLine)
                    ELSE
                        CALL LogIt("skip (already open): " + sLine)
                    END IF
                ELSE
                    CALL LogIt("skip (missing): " + sLine)
                END IF
            END IF
        LOOP
        CLOSE #f
        CALL CloseDialogs
    ELSE
        CALL LogIt("no session file")
    END IF

    hProc = OpenProcess(%JK_PROC_SYNC, 0, g_Pid)
    IF hProc <> 0 THEN
        DO
            dwWait = WaitForSingleObject(hProc, 50)
            CALL CloseDialogs
            IF dwWait = %WAIT_OBJECT_0 THEN EXIT DO
        LOOP
        CloseHandle hProc
    END IF

    CALL SanitizeIni
    CALL LogIt("exit")
    FUNCTION = 0
END FUNCTION
