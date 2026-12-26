'***********************************************************************************************
' this file is for integration of user code (aka "addon") into JK-IDE, you may freely add to it
' or adapt it to your needs. You are given the chance here of adding your own features to this
' IDE.

' If you managed to crash the IDE, delete "userdll.dll" from the IDE directory and rename
' "userdll.dll.old" back to "userdll.dll" (which is always the last version, you just overwrote)
' restart the IDE and try again to produce working code.

' you should add own code only in special areas of this file embordered by these two lines:
#utility begin usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

#INCLUDE ONCE "HtmlHelp.inc"

' ============ Compiler menu helpers - HAN 2026-10-27 ============
%JKCOMP_PBWIN10 = %IDC_Userbase + 11
%JKCOMP_PB64    = %IDC_Userbase + 12   ' compile - PB64Basic 64-bit (x86_64)
%JKCOMP_PBXB64  = %IDC_Userbase + 13
%JKCOMP_JKINI   = %IDC_Userbase + 14   ' open JKIDE.ini for editing (HAN 2026-10-28)
%JKCOMP_RUN_PBWIN10 = %IDC_Userbase + 15   ' compile (sync) then run - PBWin 10 (HAN 2026-11-01)
%JKCOMP_RUN_PB64    = %IDC_Userbase + 16   ' compile then run - PB64Basic 64-bit
%JKCOMP_RUN_PBXB64  = %IDC_Userbase + 17   ' compile then run - PBXB64
%JKCOMP_RUN_DEFAULT = %IDC_Userbase + 18   ' compile (sync, default compiler) then run
%JKCOMP_PBHELP  = %IDC_Userbase + 19   ' F1: context help in PB64Basic.chm (HAN 2026-12-12)
%JKCOMP_OPENPBHELP = %IDC_Userbase + 34 ' menu: open original PBWin 10 help (PBWin.chm)
%JKCOMP_PB64CHM = %IDC_Userbase + 27   ' open PB64Basic.chm via hh.exe (HAN 2026-11-19)
%JKCOMP_PB64X86 = %IDC_Userbase + 28   ' compile - PB64Basic 32-bit (i686)
%JKCOMP_RUN_PB64X86 = %IDC_Userbase + 29   ' compile then run - PB64Basic 32-bit
%JKCOMP_ANDROID_ARM64 = %IDC_Userbase + 30   ' Android APK - arm64-v8a (real phones)
%JKCOMP_ANDROID_X86   = %IDC_Userbase + 31   ' Android APK - x86_64 (Windows emulator)
%JKCOMP_ANDROID_BOTH  = %IDC_Userbase + 32   ' Android APK - arm64-v8a + x86_64 in one APK
%JKCOMP_RUN_ANDROID   = %IDC_Userbase + 33   ' Android APK - build x86_64, install and launch
%JK_TIMER_RESTORE = 4242              ' one-shot timer: session restore after startup (HAN 2026-12-07)
%JK_TIMER_ERRWATCH = 4243             ' startup watchdog: auto-OK JK-IDE 2.5 license error (HAN 2026-12-07)
%JKIDE_Open     = 101                  ' WM_COPYDATA dwData: (re)open file in JK-IDE (VCS protocol)
%JKIDE_Close    = 102                  ' WM_COPYDATA dwData: close file in JK-IDE (VCS protocol, HAN 2026-11-06)
%JKIDE_Save     = 103                  ' WM_COPYDATA dwData: save active file in JK-IDE (VCS protocol, HAN 2026-11-01)

' ============ Context (right-click) menu - HAN 2026-11-06 ============
' Replicates the PB_IDE tab right-click menu (7 items). IDs start at the
' first free slot after the compiler/help menu (55019).
%JKCTX_COPYPATH  = %IDC_Userbase + 20   ' Copy Path
%JKCTX_COPYNAME  = %IDC_Userbase + 21   ' Copy File Name
%JKCTX_COPY      = %IDC_Userbase + 22   ' Copy (file itself, CF_HDROP)
%JKCTX_OPENWITH  = %IDC_Userbase + 23   ' Open with...
%JKCTX_EXPLORER  = %IDC_Userbase + 24   ' Open in Explorer
%JKCTX_RENAME    = %IDC_Userbase + 25   ' Rename...
%JKCTX_CLOSETAB  = %IDC_Userbase + 26   ' Close Tab

' ============ JKIDE.ini reader - HAN 2026-10-28 ============
' Every compiler path comes from JKIDE.ini (the file next to userdll.dll),
' so the addon works on any customer machine without recompiling.  The
' JK-IDE setup.bat writes this file during installation.
' NOTE: GetModuleHandleA / GetModuleFileNameA are already DECLAREd by
' Win32API.inc (included by Userdll.bas) - do NOT re-declare them here
' (PBWin Error 417).

FUNCTION JK_IniFile$() AS STRING
  LOCAL hMod AS DWORD
  LOCAL buf AS ASCIIZ * 2048
  LOCAL s AS STRING
  LOCAL i AS LONG
  LOCAL j AS LONG
  LOCAL sIni AS STRING
  hMod = GetModuleHandleA("userdll.dll")
  IF hMod = 0 THEN hMod = GetModuleHandleA("userdll.DLL")
  IF ISTRUE hMod THEN
    IF GetModuleFileNameA(hMod, BYVAL VARPTR(buf), 2048) > 0 THEN
      s = buf
      i = LEN(s)
      DO WHILE i > 0
        IF MID$(s, i, 1) = "\" THEN EXIT LOOP
        DECR i
      LOOP
      IF i > 0 THEN
        sIni = LEFT$(s, i) + "JKIDE.ini"
        ' The addon may live in <root>\Addon\; the compiler list lives in
        ' <root>\JKIDE.ini.  Fall back to the parent folder in that case.
        IF ISFALSE ISFILE(sIni) THEN
          j = i - 1
          DO WHILE j > 0
            IF MID$(s, j, 1) = "\" THEN EXIT LOOP
            DECR j
          LOOP
          IF j > 0 THEN sIni = LEFT$(s, j) + "JKIDE.ini"
        END IF
        FUNCTION = sIni
      END IF
    END IF
  END IF
END FUNCTION

FUNCTION JK_IniValue$(BYVAL cfgSection AS STRING, BYVAL cfgKey AS STRING) AS STRING
  LOCAL iniFile AS STRING
  LOCAL ff AS LONG
  LOCAL iniLine AS STRING
  LOCAL sect AS STRING
  LOCAL k AS STRING
  LOCAL v AS STRING
  LOCAL eq AS LONG
  iniFile = JK_IniFile$()
  IF LEN(iniFile) = 0 THEN EXIT FUNCTION
  IF ISFALSE ISFILE(iniFile) THEN EXIT FUNCTION
  ff = FREEFILE
  OPEN iniFile FOR INPUT AS #ff
  WHILE NOT EOF(ff)
    LINE INPUT #ff, iniLine
    iniLine = TRIM$(iniLine)
    IF LEN(iniLine) > 0 AND LEFT$(iniLine, 1) <> ";" THEN
      IF LEFT$(iniLine, 1) = "[" THEN
        IF RIGHT$(iniLine, 1) = "]" THEN sect = TRIM$(MID$(iniLine, 2, LEN(iniLine) - 2))
      ELSE
        eq = INSTR(iniLine, "=")
        IF eq > 0 THEN
          k = TRIM$(LEFT$(iniLine, eq - 1))
          IF UCASE$(sect) = UCASE$(cfgSection) AND UCASE$(k) = UCASE$(cfgKey) THEN
            v = TRIM$(MID$(iniLine, eq + 1))
            IF LEN(v) >= 2 AND LEFT$(v, 1) = CHR$(34) AND RIGHT$(v, 1) = CHR$(34) THEN
              v = MID$(v, 2, LEN(v) - 2)
            END IF
            CLOSE #ff
            FUNCTION = v
            EXIT FUNCTION
          END IF
        END IF
      END IF
    END IF
  WEND
  CLOSE #ff
END FUNCTION

' ============ Open JKIDE.ini in JK-IDE itself (HAN 2026-10-28) ============
' JK-IDE's VCS protocol (see Addon\VCS_Stub.bas): WM_COPYDATA with
' dwData = %IDE_Open (101) and lpData = ASCIIZ file path opens/reopens
' the file in the IDE editor. @hw.main is the IDE main window handle.
SUB JK_OpenIni()
  LOCAL iniFile AS STRING
  LOCAL cds AS COPYDATASTRUCT
  LOCAL fp AS ASCIIZ * 1024
  iniFile = JK_IniFile$()
  IF LEN(iniFile) = 0 THEN
    JK_SendOutput "Compilers: cannot locate JKIDE.ini (userdll.dll folder).", &HFF
    EXIT SUB
  END IF
  IF ISFALSE ISFILE(iniFile) THEN
    JK_SendOutput "Compilers: " + iniFile + " not found - run setup.bat first.", &HFF
    EXIT SUB
  END IF
  IF @hw.main = 0 THEN
    JK_SendOutput "Compilers: JK-IDE main window handle unavailable.", &HFF
    EXIT SUB
  END IF
  fp = iniFile
  cds.dwData = %JKIDE_Open
  cds.cbData = LEN(fp) + 1
  cds.lpData = VARPTR(fp)
  SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
END SUB

SUB JK_OpenHelpFile(BYVAL iniKey AS STRING)
' Open the CHM named by iniKey in JKIDE.ini. The entry is always the .CHM
' (never the .CHW); the matching .chw kept in the same folder is loaded by
' hh.exe by itself as the merged index. The path is wrapped in double quotes
' so a path containing spaces still parses as one argument.
  LOCAL helpFile AS STRING
  LOCAL zVerb AS ASCIIZ * 32
  LOCAL zFile AS ASCIIZ * 260
  LOCAL zPar  AS ASCIIZ * 2048
  helpFile = JK_IniValue$("Compilers", iniKey)
  IF LEN(helpFile) = 0 THEN
    JK_SendOutput "Compilers: key " + iniKey + " missing in " + JK_IniFile$ + ". Edit JKIDE.ini, then restart JK-IDE.", &HFF
    EXIT SUB
  END IF
  IF ISFALSE ISFILE(helpFile) THEN
    JK_SendOutput "Compilers: help file not found: " + helpFile + ". Check " + iniKey + " in JKIDE.ini.", &HFF
    EXIT SUB
  END IF
  zVerb = "open"
  ' 32-bit JK-IDE resolves bare "hh.exe" to SysWOW64\hh.exe; that 32-bit
  ' viewer hangs on Windows 11 when the Index filter is edited (2026-12-26).
  ' The full path forces the 64-bit C:\Windows\hh.exe instead.
  zFile = "C:\Windows\hh.exe"
  zPar  = $DQ + helpFile + $DQ
  ShellExecuteA 0, zVerb, zFile, zPar, "", %SW_SHOW
END SUB

' F1 / Help > Contents: if the caret is on a word that has an entry in
' PB64Basic.map, open that topic directly; otherwise fall back to the CHM
' home page (the old behaviour).  HAN 2026-12-12
'
' NOTE: do not call SCI_GetWord() here.  SciCtrl.inc links it to
' Scintilla_DirectFunction, but SciLexer.dll exports the stdcall-decorated
' name _Scintilla_DirectFunction@16, so userdll.dll then fails to load with
' error 127 and the whole addon silently disappears.  Read the word through
' SCI_GETCURRENTPOS / SCI_GETCHARAT messages instead (HAN 2026-12-12).
FUNCTION JK_IsWordChar(BYVAL ch AS LONG) AS LONG
  IF (ch >= 65 AND ch <= 90) OR (ch >= 97 AND ch <= 122) OR _
     (ch >= 48 AND ch <= 57) OR ch = 95 OR ch = 35 OR ch = 36 OR _
     ch = 37 OR ch = 46 OR ch = 63 THEN FUNCTION = 1
END FUNCTION

FUNCTION JK_WordAtCaret(BYVAL hsci AS DWORD) AS STRING
  LOCAL nCaret AS LONG
  LOCAL nScan AS LONG
  LOCAL nCh AS LONG
  LOCAL sWord AS STRING
  nCaret = SendMessage(hsci, %SCI_GETCURRENTPOS, 0, 0)
  nScan = nCaret
  DO WHILE nScan > 0
    nCh = SendMessage(hsci, %SCI_GETCHARAT, nScan - 1, 0)
    IF JK_IsWordChar(nCh) = 0 THEN EXIT DO
    DECR nScan
  LOOP
  DO WHILE nScan < nCaret + 128
    nCh = SendMessage(hsci, %SCI_GETCHARAT, nScan, 0)
    IF JK_IsWordChar(nCh) = 0 THEN EXIT DO
    sWord = sWord + CHR$(nCh)
    INCR nScan
  LOOP
  FUNCTION = sWord
END FUNCTION

SUB JK_OpenPbHelp()
  LOCAL helpFile AS STRING
  LOCAL topic AS STRING
  LOCAL w AS STRING
  LOCAL hsci AS DWORD
  ' F1 must use the fork help, never the original PBWin help.
  helpFile = JK_IniValue$("Compilers", "Pb64HelpFile")
  IF LEN(helpFile) = 0 THEN helpFile = JK_IniValue$("Compilers", "PbHelpFile")
  IF LEN(helpFile) = 0 THEN
    JK_OpenHelpFile "Pb64HelpFile"
    EXIT SUB
  END IF
  hsci = GetWindow(SendMessage(@hw.mdi, %WM_MDIGETACTIVE, 0, 0), %GW_Child)
  IF hsci <> 0 THEN
    w = JK_WordAtCaret(hsci)
    topic = JK_HelpTopicForWord(helpFile, w)
  END IF
  IF LEN(topic) THEN
    JK_OpenHelpTopic helpFile, topic
    EXIT SUB
  END IF
  JK_OpenHelpFile "Pb64HelpFile"
END SUB

SUB JK_OpenHelpTopic(BYVAL helpFile AS STRING, BYVAL topic AS STRING)
' Open an exact CHM topic through hh.exe.  hh.exe always navigates to the
' requested page, while HtmlHelpA(HH_DISPLAY_TOPIC) may only raise an
' existing help window that is already showing another page.
' HAN 2026-12-12
  LOCAL zVerb AS ASCIIZ * 32
  LOCAL zFile AS ASCIIZ * 32
  LOCAL zPar  AS ASCIIZ * 2048
  zVerb = "open"
  zFile = "C:\Windows\hh.exe"   ' 64-bit viewer; see JK_OpenHelpFile
  zPar  = $DQ + helpFile + "::/" + topic + $DQ
  ShellExecuteA 0, zVerb, zFile, zPar, "", %SW_SHOW
END SUB

SUB JK_OpenOriginalPbHelp()
  JK_OpenHelpFile "PbHelpFile"
END SUB

FUNCTION JK_HelpTopicForWord(BYVAL helpFile AS STRING, BYVAL w AS STRING) AS STRING
' Look up w (case-insensitive) in PB64Basic.map next to the CHM.
' Each line is KEY=topic, e.g. FUNCTION=topics/function-end-function.htm.
  LOCAL f AS LONG
  LOCAL i AS LONG
  LOCAL p AS LONG
  LOCAL q AS LONG
  LOCAL ln AS STRING
  LOCAL mapFile AS STRING
  w = UCASE$(TRIM$(w))
  IF LEN(w) = 0 THEN EXIT FUNCTION
  q = 0
  FOR i = 1 TO LEN(helpFile)
    IF MID$(helpFile, i, 1) = "\" THEN q = i
  NEXT i
  IF q = 0 THEN EXIT FUNCTION
  mapFile = LEFT$(helpFile, q) + "PB64Basic.map"
  IF ISFALSE ISFILE(mapFile) THEN EXIT FUNCTION
  f = FREEFILE
  OPEN mapFile FOR INPUT AS #f
  DO WHILE NOT EOF(f)
    LINE INPUT #f, ln
    p = INSTR(ln, "=")
    IF p > 1 THEN
      IF UCASE$(LEFT$(ln, p - 1)) = w THEN
        FUNCTION = MID$(ln, p + 1)
        CLOSE #f
        EXIT FUNCTION
      END IF
    END IF
  LOOP
  CLOSE #f
END FUNCTION

SUB JK_OpenPb64Help()
  JK_OpenHelpFile "Pb64HelpFile"
END SUB

' ============ Compilers menu installer (HAN 2026-12-07) ============
' JK-IDE rebuilds the main menu when Compiler Options are applied, and the
' popup created at startup disappears with it.  The installer is shared by
' usersetup (first build) and userinitmenu (every time the menu is shown),
' so a rebuilt menu gets the Compilers popup back without a restart.
FUNCTION JK_MenuHasCompilers(BYVAL hmenu AS DWORD) AS LONG
  LOCAL i AS LONG, n AS LONG
  LOCAL z AS ASCIIZ * 64
  IF hmenu = 0 THEN EXIT FUNCTION
  n = GetMenuItemCount(hmenu)
  FOR i = 0 TO n - 1
    z = ""
    GetMenuStringA hmenu, i, z, 63, %MF_BYPOSITION
    IF UCASE$(z) = "COMPILERS" THEN FUNCTION = 1: EXIT FUNCTION
  NEXT
END FUNCTION

SUB JK_InstallCompilersMenu(BYVAL hmenu AS DWORD)
  LOCAL hcomp AS DWORD, hsub1 AS DWORD, hsub2 AS DWORD, hsub3 AS DWORD
  LOCAL hsub4 AS DWORD, hsub5 AS DWORD, hsub6 AS DWORD
  IF hmenu = 0 THEN EXIT SUB
  IF JK_MenuHasCompilers(hmenu) THEN EXIT SUB
  hcomp = CreatePopupMenu()
  IF hcomp = 0 THEN EXIT SUB
  hsub1 = CreatePopupMenu()                       ' PBWin 10
  AppendMenu hsub1, %MF_STRING, %JKCOMP_PBWIN10, "Compile"
  AppendMenu hsub1, %MF_STRING, %JKCOMP_RUN_PBWIN10, "Run"
  hsub2 = CreatePopupMenu()                       ' PB64Basic 64-bit
  AppendMenu hsub2, %MF_STRING, %JKCOMP_PB64, "Compile"
  AppendMenu hsub2, %MF_STRING, %JKCOMP_RUN_PB64, "Run"
  hsub3 = CreatePopupMenu()                       ' PB64Basic 32-bit
  AppendMenu hsub3, %MF_STRING, %JKCOMP_PB64X86, "Compile"
  AppendMenu hsub3, %MF_STRING, %JKCOMP_RUN_PB64X86, "Run"
  hsub4 = CreatePopupMenu()                       ' PBXB64
  AppendMenu hsub4, %MF_STRING, %JKCOMP_PBXB64, "Compile"
  AppendMenu hsub4, %MF_STRING, %JKCOMP_RUN_PBXB64, "Run"
  hsub5 = CreatePopupMenu()                       ' Compile (default)
  AppendMenu hsub5, %MF_STRING, %IDM_COMPILE, "Compile"
  AppendMenu hsub5, %MF_STRING, %JKCOMP_RUN_DEFAULT, "Run"
  hsub6 = CreatePopupMenu()                       ' Android APK
  AppendMenu hsub6, %MF_STRING, %JKCOMP_ANDROID_ARM64, "Compile (arm64-v8a / phone)"
  AppendMenu hsub6, %MF_STRING, %JKCOMP_ANDROID_X86, "Compile (x86_64 / emulator)"
  AppendMenu hsub6, %MF_STRING, %JKCOMP_ANDROID_BOTH, "Compile (both)"
  AppendMenu hsub6, %MF_SEPARATOR, 0, ""
  AppendMenu hsub6, %MF_STRING, %JKCOMP_RUN_ANDROID, "Build + Install (x86_64)"
  AppendMenu hcomp, %MF_POPUP, hsub1, "PBWin 10"
  AppendMenu hcomp, %MF_POPUP, hsub2, "PB64Basic (64bit)"
  AppendMenu hcomp, %MF_POPUP, hsub3, "PB64Basic (32bit)"
  AppendMenu hcomp, %MF_POPUP, hsub4, "PBXB64"
  AppendMenu hcomp, %MF_POPUP, hsub5, "Compile (default)"
  AppendMenu hcomp, %MF_POPUP, hsub6, "Android APK"
  AppendMenu hcomp, %MF_SEPARATOR, 0, ""
  AppendMenu hcomp, %MF_STRING, %JKCOMP_OPENPBHELP, "Open PB Help"
  AppendMenu hcomp, %MF_STRING, %JKCOMP_PB64CHM, "PB64BASIC.CHM"
  AppendMenu hcomp, %MF_STRING, %JKCOMP_JKINI, "JKIDE.INI"
  InsertMenu hmenu, %ID_TOOLS, %MF_BYCOMMAND OR %MF_POPUP, hcomp, "Compilers"
END SUB

' ============ Output window protocol (JK-IDE VCS convention) ============
%IDE_OUTPUT      = 104                                   'WM_COPYDATA dwData: send string to outputwindow

FUNCTION JK_ActiveFile$() AS STRING
  LOCAL buf AS ASCIIZ * 1024
  LOCAL mtext AS ASCIIZ * %MAX_PATH
  LOCAL hmdi AS DWORD
  LOCAL s AS STRING
  LOCAL i AS LONG
  LOCAL j AS LONG
  LOCAL hm AS DWORD
  ' Preferred: the MDI child title holds the complete file name; the main
  ' window title is capped at ~128 chars and truncates deep paths.
  IF hw <> 0 THEN
    hmdi = SendMessage(@hw.mdi, %WM_MDIGETACTIVE, 0, 0)
    IF hmdi <> 0 THEN
      GetWindowTextA hmdi, mtext, %MAX_PATH
      IF LEN(mtext) > 0 THEN FUNCTION = mtext: EXIT FUNCTION
    END IF
  END IF
  hm = FindWindow("PBWindowClass:0", "")
  IF ISTRUE IsWindow(hm) THEN
    GetWindowText hm, buf, 1024
    s = buf
    i = INSTR(s, "[")
    j = INSTR(s, "]")
    IF i > 0 AND j > i THEN
      FUNCTION = MID$(s, i + 1, j - i - 1)
    ELSE
      FUNCTION = ""
    END IF
  END IF
END FUNCTION

' JK-IDE truncates its window title to ~128 chars, so JK_ActiveFile$ returns a
' cut-off path for deep folders.  Recover the real file by matching the truncated
' stem inside its (complete) directory.
FUNCTION JK_ResolveActiveFile$(BYVAL path AS STRING) AS STRING
  LOCAL d AS STRING, p AS STRING, nm AS STRING
  LOCAL res AS STRING
  IF ISFILE(path) THEN res = path
  IF LEN(res) = 0 THEN
    d = PATHNAME$(PATH, path)
    p = path
    DO WHILE INSTR(p, "\")
      p = MID$(p, INSTR(p, "\") + 1)
    LOOP
    IF LEN(d) > 0 AND LEN(p) > 0 THEN
      IF RIGHT$(d, 1) <> "\" THEN d = d + "\"
      nm = DIR$(d + p + "*")
      DO WHILE LEN(nm)
        IF UCASE$(RIGHT$(nm, 4)) = ".BAS" THEN
          res = d + nm
          EXIT DO
        END IF
        nm = DIR$(NEXT)
      LOOP
      DIR$ CLOSE
    END IF
  END IF
  IF LEN(res) = 0 THEN res = path
  FUNCTION = res
END FUNCTION


FUNCTION JK_SendOutput(BYVAL txt AS STRING, BYVAL rgbVal AS LONG) AS LONG
' write one text line to the JK-IDE Output window, using the official
' protocol from Userdll.bas "how to" (sendmessage @hw.out, %WM_Settext,
' 2, STRPTR(txt) = append line).  JK-IDE colors a line RED automatically
' if it contains "Error " (case sensitive), so error lines are sent as
' plain text; any other color is requested with the CHR$(1)+8-hex prefix.
' Fallback: the WM_COPYDATA %IDE_Output protocol (VCS_Stub style).
  LOCAL cds AS COPYDATASTRUCT
  LOCAL hwMain AS DWORD
  LOCAL body AS STRING
  IF INSTR(txt, "Error ") > 0 THEN
    body = txt
  ELSE
    body = CHR$(1) + HEX$(rgbVal, 8) + txt
  END IF
  IF ISTRUE @hw.out THEN
    sendmessage @hw.out, %WM_Settext, 2, BYVAL STRPTR(body)
    FUNCTION = 1
  ELSE
    hwMain = FindWindow("PBWindowClass:0", "")
    IF ISTRUE IsWindow(hwMain) THEN
      cds.dwData = %IDE_OUTPUT
      cds.lpData = STRPTR(body)
      cds.cbData = LEN(body) + 1
      SendMessage hwMain, %WM_COPYDATA, LEN(cds), VARPTR(cds)
      FUNCTION = 1
    END IF
  END IF
END FUNCTION

FUNCTION JK_EditorScintilla() AS DWORD
' locate the Scintilla editor window of the active MDI child, so we can
' fake the JK-IDE error jump for compilers the IDE does not know about.
' MDI children are JK_PBFrameClass frames kept in z-order; the topmost
' frame is the active document and its direct child is the Scintilla.
  LOCAL hMDI AS DWORD, hChild AS DWORD, hSci AS DWORD
  LOCAL cls AS ASCIIZ * 64
  hMDI = @hw.mdi
  IF hMDI = 0 THEN
    hMDI = GetWindow(@hw.main, %GW_CHILD)
    DO WHILE hMDI
      GetClassName hMDI, cls, 64
      IF UCASE$(cls) = "MDICLIENT" THEN EXIT LOOP
      hMDI = GetWindow(hMDI, %GW_HWNDNEXT)
    LOOP
  END IF
  IF hMDI = 0 THEN EXIT FUNCTION
  hChild = GetWindow(hMDI, %GW_CHILD)
  DO WHILE hChild
    GetClassName hChild, cls, 64
    IF UCASE$(cls) = "SCINTILLA" THEN
      FUNCTION = hChild
      EXIT FUNCTION
    END IF
    hSci = GetWindow(hChild, %GW_CHILD)
    DO WHILE hSci
      GetClassName hSci, cls, 64
      IF UCASE$(cls) = "SCINTILLA" THEN
        FUNCTION = hSci
        EXIT FUNCTION
      END IF
      hSci = GetWindow(hSci, %GW_HWNDNEXT)
    LOOP
    hChild = GetWindow(hChild, %GW_HWNDNEXT)
  LOOP
END FUNCTION

FUNCTION JK_ActiveEditorLength() AS LONG
' Text length of the ACTIVE MDI child's Scintilla editor.  Used before a
' compile-and-run save: if the editor is empty but the disk file is not,
' saving would truncate a good source file.  In that case compile the disk
' copy instead of saving (HAN 2026-12-07).
  LOCAL hMDI AS DWORD, hChild AS DWORD, hSci AS DWORD
  LOCAL cls AS ASCIIZ * 64
  hMDI = @hw.mdi
  IF hMDI = 0 THEN EXIT FUNCTION
  hChild = SendMessage(hMDI, %WM_MDIGETACTIVE, 0, 0)
  IF hChild = 0 THEN EXIT FUNCTION
  hSci = GetWindow(hChild, %GW_CHILD)
  DO WHILE hSci
    GetClassName hSci, cls, 64
    IF UCASE$(cls) = "SCINTILLA" THEN
      FUNCTION = SendMessage(hSci, %SCI_GETLENGTH, 0, 0)
      EXIT FUNCTION
    END IF
    hSci = GetWindow(hSci, %GW_HWNDNEXT)
  LOOP
END FUNCTION

' ---- hover error tooltip (native yellow) - HAN 2026-11-01 ----

TYPE JK_SCN
  hwndFrom AS LONG
  idFrom AS LONG
  code AS LONG
  position AS LONG
  ch AS LONG
  modifiers AS LONG
  modificationType AS LONG
  text AS LONG
END TYPE

GLOBAL gErrLine AS LONG
GLOBAL gErrText AS STRING
GLOBAL gSciHwnd AS DWORD
GLOBAL gSciOldProc AS DWORD

FUNCTION JK_FrameProc(BYVAL hWnd AS DWORD, BYVAL wMsg AS LONG, BYVAL wParam AS DWORD, BYVAL lParam AS LONG) AS LONG
' Subclass kept as a plain passthrough. The inline error is rendered with a
' Scintilla annotation inside JK_MarkError (light-pink background, black
' text, shown immediately - no hover, dwell, timer or calltip).
  FUNCTION = CallWindowProc(gSciOldProc, hWnd, wMsg, wParam, lParam)
END FUNCTION

SUB JK_MarkError(BYVAL ln AS LONG, BYVAL errText AS STRING)
' Jump to the error line, place a red roundrect marker on it and show an
' inline annotation directly under the line: light-pink background, black
' text, displayed automatically without hover or timer. The annotation text
' is the pure compiler message after the "(line:col):" location part.
  LOCAL hSci AS DWORD
  LOCAL annText AS STRING, p AS LONG, annOff AS LONG
  hSci = JK_EditorScintilla()
  IF ISTRUE IsWindow(hSci) THEN
    IF gSciHwnd <> hSci OR gSciOldProc = 0 THEN
      gSciHwnd = hSci
      gSciOldProc = SetWindowLong(GetParent(hSci), %GWL_WNDPROC, CODEPTR(JK_FrameProc))
    END IF
    gErrLine = ln
    gErrText = errText
    ' red roundrect marker (accepted behaviour, kept unchanged)
    SendMessage hSci, %SCI_MARKERDELETEALL, 0, 0
    SendMessage hSci, %SCI_MARKERDEFINE, 1, %SC_MARK_ROUNDRECT
    SendMessage hSci, %SCI_MARKERSETFORE, 1, RGB(255, 0, 0)
    SendMessage hSci, %SCI_MARKERSETBACK, 1, RGB(255, 0, 0)
    ' annotation style: reuse the container offset; default to 256 when unset
    annOff = SendMessage(hSci, %SCI_ANNOTATIONGETSTYLEOFFSET, 0, 0)
    IF annOff = 0 THEN annOff = 256
    SendMessage hSci, %SCI_ANNOTATIONSETSTYLEOFFSET, annOff, 0
    SendMessage hSci, %SCI_STYLESETFORE, annOff, RGB(0, 0, 0)
    SendMessage hSci, %SCI_STYLESETBACK, annOff, RGB(255, 220, 220)
    ' pure message text after the "):" location marker
    annText = errText
    p = INSTR(annText, "):")
    IF p > 0 THEN annText = LTRIM$(MID$(annText, p + 2))
    SendMessage hSci, %SCI_ANNOTATIONCLEARALL, 0, 0
    SendMessage hSci, %SCI_ANNOTATIONSETTEXT, ln - 1, STRPTR(annText)
    SendMessage hSci, %SCI_ANNOTATIONSETSTYLE, ln - 1, 0
    SendMessage hSci, %SCI_ANNOTATIONSETVISIBLE, %ANNOTATION_STANDARD, 0
    SendMessage hSci, %SCI_GOTOLINE, ln - 1, 0
    SendMessage hSci, %SCI_MARKERADD, ln - 1, 1
  END IF
END SUB

SUB JK_ClearAnnotations()
' Remove every inline annotation from the active editor. Called at the start
' of each compile so a successful build clears the previous error bar.
  LOCAL hSci AS DWORD
  hSci = JK_EditorScintilla()
  IF ISTRUE IsWindow(hSci) THEN
    SendMessage hSci, %SCI_ANNOTATIONCLEARALL, 0, 0
  END IF
END SUB

FUNCTION JK_SourceLine$(BYVAL f AS STRING, BYVAL ln AS LONG) AS STRING
' read one source line (1-based) from the active .bas to render the
' "Line N: <source>" follow-up line in the same red as the error line.
  LOCAL ff AS LONG, s AS STRING, n AS LONG
  IF ISFALSE ISFILE(f) THEN EXIT FUNCTION
  ff = FREEFILE
  OPEN f FOR INPUT AS #ff
  n = 0
  WHILE NOT EOF(ff)
    LINE INPUT #ff, s
    INCR n
    IF n = ln THEN
      CLOSE #ff
      FUNCTION = TRIM$(s)
      EXIT FUNCTION
    END IF
  WEND
  CLOSE #ff
END FUNCTION

FUNCTION JK_RunCompiler(BYVAL which AS LONG) AS LONG
  LOCAL f AS STRING, exe AS STRING, wd AS STRING, args AS STRING
  LOCAL runtime AS STRING
  LOCAL compname AS STRING
  LOCAL jbat AS STRING, jlog AS STRING, jcmd AS STRING, jlogtxt AS STRING
  LOCAL ff AS LONG
  LOCAL i AS LONG, j AS LONG, ln AS LONG, col AS LONG
  LOCAL k AS LONG, j2 AS LONG, k2 AS LONG
  LOCAL rest AS STRING, outline AS STRING
  LOCAL errMain AS STRING, cat AS STRING, code AS STRING
  LOCAL exitcode AS LONG
  LOCAL cnt_err AS LONG
  LOCAL last_ln AS LONG
  LOCAL prepath AS STRING
  LOCAL portEnabled AS LONG
  LOCAL portTool AS STRING, pyExe AS STRING
  LOCAL portOut AS STRING, portSrc AS STRING, srcDir AS STRING
  LOCAL pb64Inc AS STRING
  LOCAL srcStem AS STRING, srcExt AS STRING, exeOut AS STRING
  LOCAL isAndroid AS LONG
  LOCAL abi AS STRING, androidScript AS STRING
  LOCAL androidSdk AS STRING, androidNdk AS STRING, androidJdk AS STRING
  LOCAL androidGradle AS STRING, androidBaseline AS STRING, androidPb64 AS STRING
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Compilers: no active file with a full path. Save the file first, then retry.", &H00C040
    FUNCTION = 0
    EXIT FUNCTION
  END IF
  JK_ClearAnnotations
  isAndroid = 0
  ' Pb64Inc: PB include folder for PB64Basic builds; falls back to PbwinInc.
  ' Without it a source that needs WIN32API.INC fails with 475 (PUMP tid=142).
  pb64Inc = JK_IniValue$("Compilers", "Pb64Inc")
  IF LEN(pb64Inc) = 0 THEN pb64Inc = JK_IniValue$("Compilers", "PbwinInc")
  SELECT CASE which
    CASE %JKCOMP_PBWIN10
      ' Delegate to JK-IDE's own compile pipeline (F9 / IDM_COMPILE=1501): the IDE
      ' parses the PBWin .log itself, shows errors in the Output window and
      ' marks the offending line in the editor + jumps to it, exactly like the
      ' original compile button. No external SHELL needed.
      SendMessage FindWindow("PBWindowClass:0", ""), %WM_COMMAND, 1501, 0   'IDM_COMPILE
      FUNCTION = -2   ' asynchronous native pipeline - result not knowable here
      EXIT FUNCTION
    CASE %JKCOMP_PB64
      compname = "PB64Basic (64bit)"
      exe = JK_IniValue$("Compilers", "Pb64Exe")
      wd  = JK_IniValue$("Compilers", "Pb64Cwd")
      runtime = JK_IniValue$("Compilers", "Pb64Runtime")
      IF LEN(exe) = 0 THEN
        JK_SendOutput "Compilers: key Pb64Exe missing in " + JK_IniFile$() + ". Edit JKIDE.ini (or run setup.bat again), then restart JK-IDE.", &HFF
        FUNCTION = 0
        EXIT FUNCTION
      END IF
      IF LEN(runtime) = 0 THEN runtime = "pb_runtime_x64.obj"
      prepath = "set PATH=C:\Program Files\LLVM\bin;%PATH%" + $CRLF   ' clang must be findable by the LLVM backend
      portEnabled = 1
      IF JK_IniValue$("Compilers", "Pb64PortEnabled") = "0" THEN portEnabled = 0
      IF portEnabled THEN
        portTool = JK_IniValue$("Compilers", "Pb64PortTool")
        pyExe = JK_IniValue$("Compilers", "Pb64Python")
        IF LEN(portTool) = 0 OR ISFALSE ISFILE(portTool) THEN
          JK_SendOutput "[PORT] disabled: Pb64PortTool missing or not found; compiling the original source.", &H0096C8
          portEnabled = 0
        ELSEIF UCASE$(RIGHT$(portTool, 4)) = ".EXE" THEN
          pyExe = ""
        ELSEIF LEN(pyExe) = 0 THEN
          pyExe = "python"
        ELSEIF pyExe <> "python" AND ISFALSE ISFILE(pyExe) THEN
          JK_SendOutput "[PORT] disabled: Pb64Python not found: " + pyExe + "; compiling the original source.", &H0096C8
          portEnabled = 0
        END IF
      END IF
      IF portEnabled THEN
        srcExt = RIGHT$(f, 4)
        srcStem = PATHNAME$(NAMEX, f)
        ' PATHNAME$(NAMEX) includes the extension in JK-IDE; strip it so the
        ' ported copy is <stem>.pb64.bas rather than <stem>.bas.pb64.bas.
        IF LEN(srcStem) > LEN(srcExt) THEN
          IF UCASE$(RIGHT$(srcStem, LEN(srcExt))) = UCASE$(srcExt) THEN
            srcStem = LEFT$(srcStem, LEN(srcStem) - LEN(srcExt))
          END IF
        END IF
        srcDir = PATHNAME$(PATH, f)
        IF RIGHT$(srcDir, 1) = "\" THEN srcDir = LEFT$(srcDir, LEN(srcDir) - 1)
        portOut = ENVIRON$("TEMP") + "\pb64_port\" + srcStem
        portSrc = portOut + "\" + srcStem + ".pb64" + srcExt
        exeOut = JK_TargetExePath$(f, "_x64")
        args = "build " + CHR$(34) + portSrc + CHR$(34) + " -o " + CHR$(34) + exeOut + CHR$(34) + " --exe --target x86_64-pc-windows-msvc --runtime-lib " + runtime
        args = args + " --include-dir " + CHR$(34) + portOut + CHR$(34)
        args = args + " --include-dir " + CHR$(34) + srcDir + CHR$(34)
        IF LEN(pb64Inc) THEN args = args + " --include-dir " + CHR$(34) + pb64Inc + CHR$(34)
      ELSE
        args = "build " + CHR$(34) + f + CHR$(34) + " --exe --target x86_64-pc-windows-msvc --runtime-lib " + runtime
        IF LEN(pb64Inc) THEN args = args + " --include-dir " + CHR$(34) + pb64Inc + CHR$(34)
      END IF
    CASE %JKCOMP_PB64X86
      compname = "PB64Basic (32bit)"
      exe = JK_IniValue$("Compilers", "Pb64Exe")
      wd  = JK_IniValue$("Compilers", "Pb64Cwd")
      runtime = JK_IniValue$("Compilers", "Pb64RuntimeX86")
      IF LEN(exe) = 0 THEN
        JK_SendOutput "Compilers: key Pb64Exe missing in " + JK_IniFile$() + ". Edit JKIDE.ini (or run setup.bat again), then restart JK-IDE.", &HFF
        FUNCTION = 0
        EXIT FUNCTION
      END IF
      IF LEN(runtime) = 0 THEN runtime = "pb_runtime_x86.obj"
      prepath = "set PATH=C:\Program Files\LLVM\bin;%PATH%" + $CRLF   ' clang must be findable by the LLVM backend
      args = "build " + CHR$(34) + f + CHR$(34) + " --exe --target i686-pc-windows-msvc --runtime-lib " + runtime + " -o " + CHR$(34) + JK_TargetExePath$(f, "_x86") + CHR$(34)
      IF LEN(pb64Inc) THEN args = args + " --include-dir " + CHR$(34) + pb64Inc + CHR$(34)
    CASE %JKCOMP_PBXB64
      compname = "PBXB64"
      exe = JK_IniValue$("Compilers", "Pbxb64Exe")
      wd  = JK_IniValue$("Compilers", "Pbxb64Cwd")
      IF LEN(exe) = 0 THEN
        JK_SendOutput "Compilers: key Pbxb64Exe missing in " + JK_IniFile$() + ". Edit JKIDE.ini (or run setup.bat again), then restart JK-IDE.", &HFF
        FUNCTION = 0
        EXIT FUNCTION
      END IF
      args = "--gui -O3 -o " + CHR$(34) + JK_TargetExePath$(f, "") + CHR$(34) + " " + CHR$(34) + f + CHR$(34)
    CASE %JKCOMP_ANDROID_ARM64, %JKCOMP_ANDROID_X86, %JKCOMP_ANDROID_BOTH, %JKCOMP_RUN_ANDROID
      compname = "Android APK"
      isAndroid = 1
      androidScript = JK_IniValue$("Compilers", "AndroidBuildScript")
      IF LEN(androidScript) = 0 THEN
        JK_SendOutput "Compilers: key AndroidBuildScript missing in " + JK_IniFile$() + ". Run setup.bat again or edit JKIDE.ini, then restart JK-IDE.", &HFF
        FUNCTION = -1
        EXIT FUNCTION
      END IF
      IF ISFALSE ISFILE(androidScript) THEN
        JK_SendOutput "Compilers: Android build script not found: " + androidScript + ". Check AndroidBuildScript in JKIDE.ini.", &HFF
        FUNCTION = -1
        EXIT FUNCTION
      END IF
      IF which = %JKCOMP_ANDROID_ARM64 THEN
        abi = "arm64-v8a"
      ELSEIF which = %JKCOMP_ANDROID_X86 OR which = %JKCOMP_RUN_ANDROID THEN
        abi = "x86_64"
      ELSE
        abi = "both"
      END IF
      exe = ENVIRON$("SystemRoot") + "\System32\WindowsPowerShell\v1.0\powershell.exe"
      IF ISFALSE ISFILE(exe) THEN
        JK_SendOutput "Compilers: Windows PowerShell not found: " + exe, &HFF
        FUNCTION = -1
        EXIT FUNCTION
      END IF
      wd = PATHNAME$(PATH, androidScript)
      compname = "Android APK (" + abi + ")"
      args = "-NoProfile -ExecutionPolicy Bypass -File " + CHR$(34) + androidScript + CHR$(34)
      args = args + " -Source " + CHR$(34) + f + CHR$(34) + " -Abi " + abi
      androidPb64 = JK_IniValue$("Compilers", "AndroidPb64Exe")
      IF LEN(androidPb64) = 0 THEN androidPb64 = JK_IniValue$("Compilers", "Pb64Exe")
      IF LEN(androidPb64) > 0 THEN args = args + " -PB64Basic " + CHR$(34) + androidPb64 + CHR$(34)
      androidNdk = JK_IniValue$("Compilers", "AndroidNdk")
      IF LEN(androidNdk) > 0 THEN args = args + " -Ndk " + CHR$(34) + androidNdk + CHR$(34)
      androidGradle = JK_IniValue$("Compilers", "AndroidGradle")
      IF LEN(androidGradle) > 0 THEN args = args + " -Gradle " + CHR$(34) + androidGradle + CHR$(34)
      androidJdk = JK_IniValue$("Compilers", "AndroidJdk")
      IF LEN(androidJdk) > 0 THEN args = args + " -JavaHome " + CHR$(34) + androidJdk + CHR$(34)
      androidSdk = JK_IniValue$("Compilers", "AndroidSdk")
      IF LEN(androidSdk) > 0 THEN args = args + " -AndroidSdk " + CHR$(34) + androidSdk + CHR$(34)
      androidBaseline = JK_IniValue$("Compilers", "AndroidBaseline")
      IF LEN(androidBaseline) > 0 THEN args = args + " -RuntimeCache " + CHR$(34) + androidBaseline + CHR$(34)
      IF which = %JKCOMP_RUN_ANDROID THEN args = args + " -Install -Run"
    CASE ELSE
      FUNCTION = 0
      EXIT FUNCTION
  END SELECT
  jbat = ENVIRON$("TEMP") + "\jk_comp.bat"
  jlog = ENVIRON$("TEMP") + "\jk_comp.log"
  IF portEnabled THEN
    jcmd = "@echo off" + $CRLF + prepath + "cd /d " + CHR$(34) + wd + CHR$(34) + $CRLF
    IF LEN(pyExe) > 0 THEN
      jcmd = jcmd + CHR$(34) + pyExe + CHR$(34) + " " + CHR$(34) + portTool + CHR$(34) + " port " + CHR$(34) + f + CHR$(34) + " --out-dir " + CHR$(34) + portOut + CHR$(34) + " > " + CHR$(34) + jlog + CHR$(34) + " 2>&1" + $CRLF
    ELSE
      jcmd = jcmd + CHR$(34) + portTool + CHR$(34) + " port " + CHR$(34) + f + CHR$(34) + " --out-dir " + CHR$(34) + portOut + CHR$(34) + " > " + CHR$(34) + jlog + CHR$(34) + " 2>&1" + $CRLF
    END IF
    jcmd = jcmd + "if errorlevel 1 goto :port_failed" + $CRLF
    jcmd = jcmd + CHR$(34) + exe + CHR$(34) + " " + args + " >> " + CHR$(34) + jlog + CHR$(34) + " 2>&1" + $CRLF
    jcmd = jcmd + "echo EXITCODE=%errorlevel% >> " + CHR$(34) + jlog + CHR$(34) + $CRLF
    jcmd = jcmd + "goto :eof" + $CRLF
    jcmd = jcmd + ":port_failed" + $CRLF
    jcmd = jcmd + "echo [PORT] port failed, exit=%errorlevel% >> " + CHR$(34) + jlog + CHR$(34) + $CRLF
    jcmd = jcmd + "echo EXITCODE=%errorlevel% >> " + CHR$(34) + jlog + CHR$(34)
  ELSE
    jcmd = "@echo off" + $CRLF + prepath + "cd /d " + CHR$(34) + wd + CHR$(34) + $CRLF + CHR$(34) + exe + CHR$(34) + " " + args + " > " + CHR$(34) + jlog + CHR$(34) + " 2>&1" + $CRLF + "echo EXITCODE=%errorlevel% >> " + CHR$(34) + jlog + CHR$(34)
  END IF
  ff = FREEFILE
  OPEN jbat FOR OUTPUT AS #ff
  PRINT #ff, jcmd
  CLOSE #ff
  SHELL CHR$(34) + jbat + CHR$(34)
  jlogtxt = ""
  IF ISFILE(jlog) THEN
    ff = FREEFILE
    OPEN jlog FOR BINARY AS #ff
    jlogtxt = SPACE$(LOF(ff))
    IF LEN(jlogtxt) THEN GET$ #ff, LOF(ff), jlogtxt
    CLOSE #ff
  END IF
  KILL jbat
  KILL jlog

  ' ---- parse EXITCODE ----
  exitcode = -1
  i = INSTR(jlogtxt, "EXITCODE=")
  IF i > 0 THEN
    exitcode = VAL(MID$(jlogtxt, i + 9))
    IF i > 1 THEN jlogtxt = LEFT$(jlogtxt, i - 1)
  END IF

  ' ---- send compiler output to the JK-IDE Output window ----
  JK_SendOutput "==== " + compname + " - " + f + " ====", &H808080
  i = 1
  cnt_err = 0
  DO WHILE i <= LEN(jlogtxt)
    j = INSTR(i, jlogtxt, $CRLF)
    IF j = 0 THEN j = INSTR(i, jlogtxt, $LF)
    IF j = 0 THEN
      outline = MID$(jlogtxt, i)
      i = LEN(jlogtxt) + 1
    ELSE
      outline = MID$(jlogtxt, i, j - i)
      IF MID$(jlogtxt, j, 2) = $CRLF THEN i = j + 2 ELSE i = j + 1
    END IF
    IF LEN(outline) = 0 THEN ITERATE DO

    IF isAndroid THEN
      ' PowerShell / Gradle output is not a PB compiler log: keep every line
      ' visible but do not fake PB line annotations or count "error" words as
      ' compiler diagnostics. The exit code from the wrapper is the verdict.
      IF INSTR(outline, "warning") > 0 OR INSTR(outline, "Warning") > 0 THEN
        JK_SendOutput outline, &H0096C8
      ELSEIF INSTR(outline, "error") > 0 OR INSTR(outline, "Error") > 0 THEN
        JK_SendOutput outline, &HFF
      ELSE
        JK_SendOutput outline, &H808080
      END IF
      ITERATE DO
    END IF

    IF INSTR(outline, "Error") > 0 OR INSTR(outline, "error") > 0 THEN
      IF INSTR(outline, "warning") > 0 OR INSTR(outline, "Warning") > 0 THEN
        JK_SendOutput outline, &H0096C8
        ITERATE DO
      END IF
      ln = 0
      col = 0
      j = INSTR(outline, "line ")
      IF j = 0 THEN j = INSTR(outline, "Line ")
      IF j > 0 THEN ln = VAL(MID$(outline, j + 5))
      IF ln = 0 THEN
        k = 0
        j = INSTR(outline, "(")
        DO WHILE j > 0
          k = j
          j = INSTR(k + 1, outline, "(")
        LOOP
        IF k > 0 THEN ln = VAL(MID$(outline, k + 1))
      END IF
      IF ln = 0 AND which = %JKCOMP_PBXB64 THEN
        ' PBXB64 shape: "<file>:<ln>:<col>: error ..." - parse after the ".bas:"
        k = INSTR(outline, ".bas:")
        IF k > 0 THEN
          k = k + 5
          ln = VAL(MID$(outline, k))
          col = ln
          k = k + LEN(TRIM$(STR$(ln)))
          IF MID$(outline, k, 1) = ":" THEN
            k = k + 1
            col = VAL(MID$(outline, k))
          END IF
        END IF
      END IF
      IF ln = 0 THEN ITERATE DO   ' summary line w/o a real source location - skip it
      cnt_err = cnt_err + 1
      IF ln > 0 THEN last_ln = ln
      IF which = %JKCOMP_PB64 OR which = %JKCOMP_PB64X86 THEN
        ' PB64 shape: "Error: <cat>: ... at line <ln>:<col>: <msg>" - build the
        ' PBWin10-shaped main line with the fork's REAL error category + text
        ' (each compiler has its own error codes/messages - keep them real and
        ' unify only the shape: Error <exitcode> in <file>(<ln>:<col>):  <cat>: <msg>)
        cat = ""
        j2 = INSTR(outline, "Error: ")
        IF j2 > 0 THEN
          cat = MID$(outline, j2 + 7)
          k2 = INSTR(cat, ":")
          IF k2 > 0 THEN cat = LEFT$(cat, k2 - 1)
        END IF
        rest = MID$(outline, j + 5)
        IF VAL(rest) > 0 THEN
          ln = VAL(rest)
          rest = LTRIM$(MID$(rest, LEN(TRIM$(STR$(VAL(rest)))) + 1))
          IF LEFT$(rest, 1) = ":" THEN
            rest = MID$(rest, 2)
            IF VAL(rest) > 0 THEN
              col = VAL(rest)
              rest = LTRIM$(MID$(rest, LEN(TRIM$(STR$(VAL(rest)))) + 1))
              IF LEFT$(rest, 1) = ":" THEN rest = MID$(rest, 2)
            END IF
          END IF
        END IF
        rest = LTRIM$(rest)
        IF LEN(cat) > 0 THEN
          outline = "Error " + TRIM$(STR$(exitcode)) + " in " + f + "(" + TRIM$(STR$(ln)) + ":" + FORMAT$(col, "000") + "):  " + cat + ": " + rest
        ELSE
          outline = "Error " + TRIM$(STR$(exitcode)) + " in " + f + "(" + TRIM$(STR$(ln)) + ":" + FORMAT$(col, "000") + "):  " + rest
        END IF
        errMain = outline
        JK_SendOutput outline, &HFF
        JK_SendOutput "[PB64Basic] " + rest + " (exitcode=" + TRIM$(STR$(exitcode)) + ")", &H808080
        JK_SendOutput "Line " + TRIM$(STR$(ln)) + ": " + JK_SourceLine$(f, ln), &HFF
      ELSEIF which = %JKCOMP_PBXB64 THEN
        ' PBXB64 shape: "<file>:<ln>:<col>: error [CODE]: <msg>: [<src>]" - build
        ' the PBWin10-shaped main line with the fork's REAL error code + text:
        '   Error <CODE> in <file>(<ln>:<col>):  <msg>
        code = ""
        j = INSTR(outline, " error [")
        IF j > 0 THEN
          code = MID$(outline, j + 8)
          k = INSTR(code, "]:")
          IF k > 0 THEN code = LEFT$(code, k - 1)
        END IF
        rest = outline
        j = INSTR(rest, " error ")
        IF j > 0 THEN rest = MID$(rest, j + 7)
        j = INSTR(rest, "]:")
        IF j > 0 THEN rest = MID$(rest, j + 2)
        rest = LTRIM$(rest)
        k = INSTR(rest, " [")
        IF k > 0 AND RIGHT$(rest, 1) = "]" THEN rest = LEFT$(rest, k - 1)
        IF RIGHT$(rest, 1) = ":" THEN rest = LEFT$(rest, LEN(rest) - 1)
        IF LEN(code) > 0 THEN
          outline = "Error " + code + " in " + f + "(" + TRIM$(STR$(ln)) + ":" + FORMAT$(col, "000") + "):  " + rest
        ELSE
          outline = "Error 1 in " + f + "(" + TRIM$(STR$(ln)) + ":" + FORMAT$(col, "000") + "):  " + rest
        END IF
        errMain = outline
        JK_SendOutput outline, &HFF
        JK_SendOutput "[PBXB64] " + rest + " (exitcode=" + TRIM$(STR$(exitcode)) + ")", &H808080
        JK_SendOutput "Line " + TRIM$(STR$(ln)) + ": " + JK_SourceLine$(f, ln), &HFF
      ELSE
        JK_SendOutput outline, &HFF
      END IF
    ELSEIF INSTR(outline, "warning") > 0 OR INSTR(outline, "Warning") > 0 THEN
      JK_SendOutput outline, &H0096C8
    ELSE
      JK_SendOutput outline, &H808080
    END IF
  LOOP

  ' ---- fake the JK-IDE error jump for external compilers ----
  IF (which = %JKCOMP_PB64 OR which = %JKCOMP_PB64X86 OR which = %JKCOMP_PBXB64) AND cnt_err > 0 AND last_ln > 0 THEN
    JK_MarkError last_ln, errMain
  END IF

  ' ---- verdict line ----
  IF cnt_err = 0 AND exitcode = 0 THEN
    JK_SendOutput "Compile OK (EXITCODE=0)", &HFF00
    FUNCTION = 0
  ELSE
    JK_SendOutput "Compile FAILED - EXITCODE=" + TRIM$(STR$(exitcode)) + " (" + TRIM$(STR$(cnt_err)) + " error line(s))", &HFF
    FUNCTION = exitcode
  END IF
END FUNCTION

' ============ Compile & Run entries (HAN 2026-11-01) ============
' The five new "- Run" menu items compile the ACTIVE file synchronously
' (so the result is known), and only when the compile succeeded do they
' start the produced executable.  PBWin's SHELL statement waits for the
' child to terminate, so the program is launched via "cmd /c start"
' which returns immediately and detaches the executable.

' ---- #COMPILE EXE "name" resolution (HAN 2026-12-12) ----------------------
' PB/Win writes the executable under the name given in #COMPILE EXE "...", but
' the Run commands looked for "<source>.exe" only, so a successful compile
' still ended in "Compile OK but executable not found" (PUMP tid=142, Walt).
' Read the directive from the source and fall back to the source name.
FUNCTION JK_SourceExeName$(BYVAL srcFile AS STRING) AS STRING
  LOCAL hFile AS LONG
  LOCAL nLen AS LONG
  LOCAL buf AS STRING
  LOCAL uBuf AS STRING
  LOCAL iPos AS LONG
  LOCAL jPos AS LONG
  LOCAL qPos AS LONG
  LOCAL kPos AS LONG
  LOCAL sLine AS STRING
  LOCAL sName AS STRING
  IF ISFALSE ISFILE(srcFile) THEN EXIT FUNCTION
  ON ERROR GOTO NoExeName
  hFile = FREEFILE
  OPEN srcFile FOR BINARY AS #hFile
  nLen = LOF(hFile)
  IF nLen > 262144 THEN nLen = 262144
  IF nLen > 0 THEN
    buf = SPACE$(nLen)
    GET$ #hFile, nLen, buf
  END IF
  CLOSE #hFile
  uBuf = UCASE$(buf)
  iPos = 1
  DO WHILE iPos <= LEN(uBuf)
    iPos = INSTR(iPos, uBuf, "#COMPILE")
    IF iPos = 0 THEN EXIT DO
    jPos = INSTR(iPos, uBuf, $LF)
    IF jPos = 0 THEN jPos = LEN(uBuf) + 1
    sLine = MID$(buf, iPos, jPos - iPos)
    IF INSTR(UCASE$(sLine), " EXE") > 0 THEN
      qPos = INSTR(sLine, CHR$(34))
      IF qPos > 0 THEN
        sName = MID$(sLine, qPos + 1)
        kPos = INSTR(sName, CHR$(34))
        IF kPos > 0 THEN sName = LEFT$(sName, kPos - 1)
      END IF
    END IF
    IF LEN(sName) > 0 THEN EXIT DO
    iPos = jPos + 1
  LOOP
  DO WHILE INSTR(sName, "\") > 0
    sName = MID$(sName, INSTR(sName, "\") + 1)
  LOOP
  IF LEN(sName) = 0 THEN EXIT FUNCTION
  IF UCASE$(RIGHT$(sName, 4)) = ".EXE" THEN sName = LEFT$(sName, LEN(sName) - 4)
  FUNCTION = sName + ".exe"
  EXIT FUNCTION
NoExeName:
  ON ERROR GOTO 0
  FUNCTION = ""
END FUNCTION

FUNCTION JK_StemOf$(BYVAL srcFile AS STRING) AS STRING
' File name without folder and without extension
' ("D:\x\TEST270E.BAS" -> "TEST270E", "...\JKIDE_DEMO.exe" -> "JKIDE_DEMO").
' The Run commands need the bare stem for taskkill; the old code recomputed it
' inline three times and always appended "_x64"/"_x86", which broke as soon as
' #COMPILE EXE renamed the product (HAN 2026-12-12).
  LOCAL s AS STRING
  s = PATHNAME$(NAMEX, srcFile)
  IF INSTR(s, ".") > 0 THEN s = LEFT$(s, INSTR(s, ".") - 1)
  FUNCTION = s
END FUNCTION

FUNCTION JK_TargetExePath$(BYVAL srcFile AS STRING, BYVAL defExtra AS STRING) AS STRING
' Full path of the EXE the next compile of srcFile will produce.
' `#COMPILE EXE "name"` outranks `-o` (pbcompiler/src/codegen.rs:944
' resolve_target_path returns the explicit name before looking at -o), so the
' Run commands must resolve exactly that name instead of guessing
' "<source>_x64.exe".  defExtra is the per-compiler fallback suffix:
' "_x64" (PB64Basic 64bit), "_x86" (32bit), "" (PBWin / PBXB64).
  LOCAL dir AS STRING
  LOCAL nm AS STRING
  dir = PATHNAME$(PATH, srcFile)
  IF LEN(dir) > 0 THEN
    IF RIGHT$(dir, 1) <> "\" THEN dir = dir + "\"
  END IF
  nm = JK_SourceExeName$(srcFile)
  IF LEN(nm) = 0 THEN nm = JK_StemOf$(srcFile) + defExtra + ".exe"
  FUNCTION = dir + nm
END FUNCTION

FUNCTION JK_FindProducedExe$(BYVAL exePath AS STRING, BYVAL compCwd AS STRING) AS STRING
' Where did the linker actually write the EXE?
' PB/Win and PB64Basic create the product in the compiler's current directory
' unless the name carries a path: a #COMPILE EXE "name" without "=" is a plain
' relative name (pbcompiler/src/codegen.rs:918 -> PathBuf::from(name)), so with
' cwd = Pb64Cwd / PbwinCwd the EXE lands there, not next to the source.  Prefer
' the copy next to the source, then the compiler cwd, then return exePath so the
' caller can still report the expected location (HAN 2026-12-12, PUMP tid=142).
  LOCAL cand AS STRING
  IF ISFILE(exePath) THEN
    FUNCTION = exePath
    EXIT FUNCTION
  END IF
  IF LEN(compCwd) > 0 THEN
    IF RIGHT$(compCwd, 1) <> "\" THEN compCwd = compCwd + "\"
    cand = compCwd + PATHNAME$(NAMEX, exePath)
    IF ISFILE(cand) THEN
      FUNCTION = cand
      EXIT FUNCTION
    END IF
  END IF
  FUNCTION = exePath
END FUNCTION

SUB JK_RunCompiledExe(BYVAL exePath AS STRING)
  LOCAL exeDir AS STRING
  LOCAL zOp AS ASCIIZ * 16
  LOCAL zFile AS ASCIIZ * 1024
  LOCAL zPar AS ASCIIZ * 4
  LOCAL zDir AS ASCIIZ * 1024
  IF ISFILE(exePath) THEN
    JK_SendOutput "Compile OK - starting: " + exePath, &HFF00
    exeDir = exePath
    DO WHILE INSTR(exeDir, "\") > 0
      exeDir = MID$(exeDir, INSTR(exeDir, "\") + 1)
    LOOP
    exeDir = LEFT$(exePath, LEN(exePath) - LEN(exeDir))
    ' SHELL is limited to 255 characters; a deep source path makes the command
    ' longer than that, truncating the exe path (e.g. ...\0127_File_Fold) and
    ' producing "Windows cannot find ...".  ShellExecuteA has no such limit and
    ' also lets us set the working directory explicitly.
    zOp = "open" : zFile = exePath : zPar = "" : zDir = exeDir
    IF ShellExecuteA(0, zOp, zFile, zPar, zDir, %SW_SHOW) <= 32 THEN
      JK_SendOutput "Launch failed: " + exePath, &HFF
    END IF
  ELSE
    JK_SendOutput "Compile OK but executable not found: " + exePath, &HFF
  END IF
END SUB

SUB JK_RunLastCompiled()
' "Execute last compiled" (toolbar / Ctrl+F9).  Resolve the EXE that sits next
' to the active source and start it via ShellExecuteA; the IDE's own handler
' passes only the bare file name, which fails when the source folder contains
' spaces (HAN 2026-12-07).
  LOCAL f AS STRING, stem AS STRING, exePath AS STRING
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Run: no active file with a full path.", &H00C040
    EXIT SUB
  END IF
  stem = f
  DO WHILE INSTR(stem, "\") > 0
    stem = MID$(stem, INSTR(stem, "\") + 1)
  LOOP
  IF INSTR(stem, ".") > 0 THEN stem = LEFT$(stem, INSTR(stem, ".") - 1)
  ' "Execute last compiled" is compiler-agnostic, so probe the per-compiler
  ' default names when #COMPILE EXE did not pin one: _x64, then _x86, then the
  ' plain PBWin/PBXB64 name (HAN 2026-12-12).
  exePath = JK_TargetExePath$(f, "_x64")
  IF ISFALSE ISFILE(exePath) THEN
    IF ISFILE(JK_TargetExePath$(f, "_x86")) THEN
      exePath = JK_TargetExePath$(f, "_x86")
    ELSEIF ISFILE(JK_TargetExePath$(f, "")) THEN
      exePath = JK_TargetExePath$(f, "")
    END IF
  END IF
  ' The product may sit in the compiler cwd instead of the source folder.
  IF ISFALSE ISFILE(exePath) THEN exePath = JK_FindProducedExe$(exePath, JK_IniValue$("Compilers", "Pb64Cwd"))
  IF ISFALSE ISFILE(exePath) THEN exePath = JK_FindProducedExe$(exePath, JK_IniValue$("Compilers", "PbwinCwd"))
  IF ISFALSE ISFILE(exePath) THEN exePath = JK_FindProducedExe$(exePath, JK_IniValue$("Compilers", "Pbxb64Cwd"))
  JK_RunCompiledExe exePath
END SUB

FUNCTION JK_CompilePBWinSync() AS LONG
' Synchronous PBWin 10 command-line compile: writes the same bat+log
' mechanism as JK_RunCompiler and returns the compile EXITCODE (0 = OK).
' The produced .exe lands in the compiler cwd (PbwinCwd from JKIDE.ini).
  LOCAL f AS STRING, exe AS STRING, wd AS STRING, inc AS STRING
  LOCAL jbat AS STRING, jlog AS STRING, jcmd AS STRING, jlogtxt AS STRING
  LOCAL ff AS LONG, i AS LONG, j AS LONG, exitcode AS LONG
  LOCAL outline AS STRING
  LOCAL cnt_err AS LONG, last_ln AS LONG, ln AS LONG, k AS LONG
  LOCAL stem AS STRING, pblog AS STRING, pbdet AS STRING
  LOCAL srcDir AS STRING, errMain AS STRING
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Compilers: no active file with a full path. Save the file first, then retry.", &H00C040
    FUNCTION = -1
    EXIT FUNCTION
  END IF
  JK_ClearAnnotations
  exe = JK_IniValue$("Compilers", "PbwinExe")
  wd  = JK_IniValue$("Compilers", "PbwinCwd")
  inc = JK_IniValue$("Compilers", "PbwinInc")
  IF LEN(exe) = 0 THEN
    JK_SendOutput "Compilers: key PbwinExe missing in " + JK_IniFile$() + ". Edit JKIDE.ini (or run setup.bat again), then restart JK-IDE.", &HFF
    FUNCTION = -1
    EXIT FUNCTION
  END IF
  IF LEN(wd) = 0 THEN wd = "C:\PBWin10\bin"
  IF LEN(inc) = 0 THEN inc = "C:\PBWin10\WINAPI"
  jbat = ENVIRON$("TEMP") + "\jk_pbwin_run.bat"
  jlog = ENVIRON$("TEMP") + "\jk_pbwin_run.log"
  srcDir = f
  DO WHILE INSTR(srcDir, "\") > 0
    srcDir = MID$(srcDir, INSTR(srcDir, "\") + 1)
  LOOP
  srcDir = LEFT$(f, LEN(f) - LEN(srcDir))
  jcmd = "@echo off" + $CRLF + "cd /d " + CHR$(34) + srcDir + CHR$(34) + $CRLF _
       + CHR$(34) + exe + CHR$(34) + " /I" + inc + " /L /Q " + CHR$(34) + f + CHR$(34) _
       + " > " + CHR$(34) + jlog + CHR$(34) + " 2>&1" + $CRLF _
       + "echo EXITCODE=%errorlevel% >> " + CHR$(34) + jlog + CHR$(34)
  ff = FREEFILE
  OPEN jbat FOR OUTPUT AS #ff
  PRINT #ff, jcmd
  CLOSE #ff
  SHELL CHR$(34) + jbat + CHR$(34)
  jlogtxt = ""
  IF ISFILE(jlog) THEN
    ff = FREEFILE
    OPEN jlog FOR BINARY AS #ff
    jlogtxt = SPACE$(LOF(ff))
    IF LEN(jlogtxt) THEN GET$ #ff, LOF(ff), jlogtxt
    CLOSE #ff
  END IF
  KILL jbat
  KILL jlog
  ' PBWin writes its DETAILED log (Error lines) next to the compile
  ' target in the compiler cwd, not to stdout under /Q - read it in.
  stem = f
  DO WHILE INSTR(stem, "\") > 0
    stem = MID$(stem, INSTR(stem, "\") + 1)
  LOOP
  IF INSTR(stem, ".") > 0 THEN stem = LEFT$(stem, INSTR(stem, ".") - 1)
  pblog = srcDir + "\" + stem + ".log"
  IF ISFILE(pblog) THEN
    ff = FREEFILE
    OPEN pblog FOR BINARY AS #ff
    pbdet = SPACE$(LOF(ff))
    IF LEN(pbdet) THEN GET$ #ff, LOF(ff), pbdet
    CLOSE #ff
    KILL pblog
    IF INSTR(pbdet, "Error") > 0 THEN jlogtxt = pbdet + jlogtxt
  END IF
  exitcode = -1
  i = INSTR(jlogtxt, "EXITCODE=")
  IF i > 0 THEN
    exitcode = VAL(MID$(jlogtxt, i + 9))
    IF i > 1 THEN jlogtxt = LEFT$(jlogtxt, i - 1)
  END IF
  JK_SendOutput "==== PBWin 10 (sync) - " + f + " ====", &H808080
  i = 1
  cnt_err = 0
  last_ln = 0
  DO WHILE i <= LEN(jlogtxt)
    j = INSTR(i, jlogtxt, $CRLF)
    IF j = 0 THEN j = INSTR(i, jlogtxt, $LF)
    IF j = 0 THEN
      outline = MID$(jlogtxt, i)
      i = LEN(jlogtxt) + 1
    ELSE
      outline = MID$(jlogtxt, i, j - i)
      IF MID$(jlogtxt, j, 2) = $CRLF THEN i = j + 2 ELSE i = j + 1
    END IF
    IF LEN(outline) = 0 THEN ITERATE DO
    IF INSTR(outline, "Error") > 0 OR INSTR(outline, "error") > 0 THEN
      cnt_err = cnt_err + 1
      errMain = outline
      ln = 0
      j = INSTR(outline, "Line ")
      IF j = 0 THEN j = INSTR(outline, "line ")
      IF j > 0 THEN ln = VAL(MID$(outline, j + 5))
      IF ln = 0 THEN
        k = 0
        j = INSTR(outline, "(")
        DO WHILE j > 0
          k = j
          j = INSTR(k + 1, outline, "(")
        LOOP
        IF k > 0 THEN ln = VAL(MID$(outline, k + 1))
      END IF
      IF ln > 0 THEN last_ln = ln
      JK_SendOutput outline, &HFF
    ELSEIF LEFT$(LTRIM$(outline), 5) = "Line " THEN
      ' PBWin "  Line N: <source>" follow-up line -> same red as the error
      JK_SendOutput LTRIM$(outline), &HFF
      ln = VAL(MID$(LTRIM$(outline), 6))
      IF ln > 0 THEN last_ln = ln
    ELSEIF INSTR(outline, "warning") > 0 OR INSTR(outline, "Warning") > 0 THEN
      JK_SendOutput outline, &H0096C8
    ELSE
      JK_SendOutput outline, &H808080
    END IF
  LOOP

  ' jump to the first error line in the editor (same as PB64/PBXB64)
  IF cnt_err > 0 AND last_ln > 0 THEN JK_MarkError last_ln, errMain

  FUNCTION = exitcode
END FUNCTION

FUNCTION JK_CompileAndRun(BYVAL which AS LONG) AS LONG
' Dispatch for the four "- Run" menu items: compile synchronously, and
' only on success start the executable produced by that compiler.
  LOCAL rc AS LONG
  LOCAL f AS STRING, stem AS STRING, exePath AS STRING, wd AS STRING, srcDir AS STRING
  LOCAL exeName AS STRING, runStem AS STRING
  LOCAL cds AS COPYDATASTRUCT
  LOCAL fp AS ASCIIZ * 1024
  LOCAL edLen AS LONG
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Compilers: no active file with a full path. Save the file first, then retry.", &H00C040
    FUNCTION = 0
    EXIT FUNCTION
  END IF

  ' --- save the active file to disk FIRST: the compile below reads the .bas
  '     from disk, so an unsaved edit in the editor would otherwise compile
  '     STALE bytes and run a program the user already changed (HAN 2026-11-01).
  '     BUT: if the editor is empty while the disk file is not, saving would
  '     truncate a good source (seen on 2026-12-07 after a failed reload), so
  '     compile the disk copy and leave it untouched. ---
  edLen = JK_ActiveEditorLength()
  IF edLen > 0 OR ISFALSE ISFILE(f) THEN
    fp = f
    cds.dwData = %JKIDE_Save
    cds.cbData = LEN(fp) + 1
    cds.lpData = VARPTR(fp)
    IF @hw.main > 0 THEN SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
  ELSE
    JK_SendOutput "Compilers: active editor is empty; compiling the file on disk without saving: " + f, &H0096C8
  END IF

  SELECT CASE which
    CASE %JKCOMP_RUN_PBWIN10, %JKCOMP_RUN_DEFAULT
      wd = JK_IniValue$("Compilers", "PbwinCwd")
      IF LEN(wd) = 0 THEN wd = "C:\PBWin10\bin"
      stem = f
      DO WHILE INSTR(stem, "\") > 0
        stem = MID$(stem, INSTR(stem, "\") + 1)
      LOOP
      IF INSTR(stem, ".") > 0 THEN stem = LEFT$(stem, INSTR(stem, ".") - 1)
      srcDir = LEFT$(f, LEN(f) - LEN(stem) - 4)
      exeName = JK_SourceExeName$(f)
      IF LEN(exeName) = 0 THEN exeName = stem + ".exe"
      exePath = srcDir + "\" + exeName
      runStem = exeName
      IF INSTR(runStem, ".") > 0 THEN runStem = LEFT$(runStem, INSTR(runStem, ".") - 1)
      IF JK_DeleteStaleExe(exePath, runStem) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
      END IF
      rc = JK_CompilePBWinSync()
      IF rc = 0 THEN
        JK_RunCompiledExe JK_FindProducedExe$(exePath, wd)
      ELSE
        JK_DeleteStaleExe exePath, runStem
        JK_SendOutput "PBWin 10 compile failed - not running (EXITCODE=" + TRIM$(STR$(rc)) + ")", &HFF
      END IF
    CASE %JKCOMP_RUN_PB64
      exePath = JK_TargetExePath$(f, "_x64")
      stem = JK_StemOf$(exePath)
      IF JK_DeleteStaleExe(exePath, stem) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
      END IF
      rc = JK_RunCompiler(%JKCOMP_PB64)
      IF rc = 0 THEN
        JK_RunCompiledExe JK_FindProducedExe$(exePath, JK_IniValue$("Compilers", "Pb64Cwd"))
      ELSE
        JK_DeleteStaleExe exePath, stem
        JK_SendOutput "PB64Basic (64bit) compile failed - not running (EXITCODE=" + TRIM$(STR$(rc)) + ")", &HFF
      END IF
    CASE %JKCOMP_RUN_PB64X86
      exePath = JK_TargetExePath$(f, "_x86")
      stem = JK_StemOf$(exePath)
      IF JK_DeleteStaleExe(exePath, stem) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
      END IF
      rc = JK_RunCompiler(%JKCOMP_PB64X86)
      IF rc = 0 THEN
        JK_RunCompiledExe JK_FindProducedExe$(exePath, JK_IniValue$("Compilers", "Pb64Cwd"))
      ELSE
        JK_DeleteStaleExe exePath, stem
        JK_SendOutput "PB64Basic (32bit) compile failed - not running (EXITCODE=" + TRIM$(STR$(rc)) + ")", &HFF
      END IF
    CASE %JKCOMP_RUN_ANDROID
      ' build_apk.ps1 appends -Install -Run for this command; the script
      ' installs the x86_64 APK and starts it on the running emulator.
      rc = JK_RunCompiler(%JKCOMP_RUN_ANDROID)
      IF rc <> 0 THEN
        JK_SendOutput "Android build/install failed - not launched (EXITCODE=" + TRIM$(STR$(rc)) + ")", &HFF
      END IF
    CASE %JKCOMP_RUN_PBXB64
      exePath = JK_TargetExePath$(f, "")
      stem = JK_StemOf$(exePath)
      IF JK_DeleteStaleExe(exePath, stem) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
      END IF
      rc = JK_RunCompiler(%JKCOMP_PBXB64)
      IF rc = 0 THEN
        JK_RunCompiledExe JK_FindProducedExe$(exePath, JK_IniValue$("Compilers", "Pbxb64Cwd"))
      ELSE
        JK_DeleteStaleExe exePath, stem
        JK_SendOutput "PBXB64 compile failed - not running (EXITCODE=" + TRIM$(STR$(rc)) + ")", &HFF
      END IF
  END SELECT
  FUNCTION = 1
END FUNCTION

FUNCTION JK_DeleteStaleExe(BYVAL exePath AS STRING, BYVAL stem AS STRING) AS LONG
' KILL-FIRST user rule: the stale product EXE must be GONE before compiling,
' so a failed compile leaves no EXE and can never run the old binary.
' Returns TRUE when the exe is gone (deleted or never existed).
  IF ISFILE(exePath) THEN
    ON ERROR GOTO KillFail
    KILL exePath
    ON ERROR GOTO 0
  END IF
  IF ISFILE(exePath) THEN
    ' locked by a still-running process -> force-kill it, then retry delete
    SHELL "cmd.exe /c taskkill /F /IM " + stem + ".exe >nul 2>&1"
    ON ERROR GOTO KillFail
    KILL exePath
    ON ERROR GOTO 0
  END IF
  IF ISFILE(exePath) THEN
    JK_SendOutput "Run: cannot delete stale EXE (still locked by a running process?). Close it and retry: " + exePath, &HFF
    FUNCTION = 0
    EXIT FUNCTION
  END IF
  FUNCTION = 1
  EXIT FUNCTION
KillFail:
  RESUME NEXT
END FUNCTION

' ============ Context menu actions (replicate PB_IDE) - HAN 2026-11-06 ============

TYPE JK_DROPFILES
  pFiles AS DWORD
  x AS LONG
  y AS LONG
  fNC AS LONG
  fWide AS LONG
END TYPE

GLOBAL gRnOk AS LONG
GLOBAL gRnInitial AS STRING
GLOBAL gRnResult AS STRING

' ===== In-process subclass of the MDI child frame (JK_PBFrameClass) =====
' The context menu WM_COMMAND is delivered to the active MDI child frame, which
' does not forward the 55000-range user commands to usercommand. We subclass each
' MDI child frame and forward our menu commands to the main frame, whose WndProc
' routes them correctly through usercommand.
FUNCTION JK_MDIChildProc(BYVAL hWin AS DWORD, BYVAL uMsg AS DWORD, _
                         BYVAL wParam AS DWORD, BYVAL lParam AS LONG) AS LONG
  LOCAL id AS DWORD, ntf AS DWORD, oldProc AS DWORD
  IF uMsg = %WM_COMMAND THEN
    id = (wParam AND &H0000FFFF)
    ntf = ((wParam AND &HFFFF0000) \ 65536)
    IF ntf = 0 AND id >= %JKCTX_COPYPATH AND id <= %JKCTX_CLOSETAB THEN
      FUNCTION = SendMessage(@hw.main, %WM_COMMAND, wParam, lParam)
      EXIT FUNCTION
    END IF
  END IF
  oldProc = GetProp(hWin, "JK_OLDPROC")
  FUNCTION = CallWindowProc(oldProc, hWin, uMsg, wParam, lParam)
END FUNCTION

SUB JK_SubclassActiveMDI
  LOCAL hChild AS DWORD, oldProc AS DWORD
  hChild = SendMessage(@hw.mdi, %WM_MDIGETACTIVE, 0, 0)
  IF hChild = 0 THEN EXIT SUB
  IF GetProp(hChild, "JK_SUBCLASS") = 0 THEN
    oldProc = SetWindowLongPtr(hChild, %GWLP_WNDPROC, CODEPTR(JK_MDIChildProc))
    SetProp hChild, "JK_OLDPROC", oldProc
    SetProp hChild, "JK_SUBCLASS", 1
  END IF
END SUB

' ===== Tab control subclass: right-click a file tab to show the same menu =====
' The tab bar is a standard SysTabControl32 (control id 106). It does not
' invoke usercontextmenu, so we subclass it and show our own popup menu.
%JK_TAB_ID = 106
' Deferred rename: the DDT modal dialog must run from a clean message-loop
' stack, not nested inside a menu/context call. Post this to the (subclassed)
' tab control and show the dialog once the menu has fully unwound.
%JK_WM_DO_RENAME = %WM_APP + 100

FUNCTION JK_TabProc(BYVAL hWin AS DWORD, BYVAL uMsg AS DWORD, _
                    BYVAL wParam AS DWORD, BYVAL lParam AS LONG) AS LONG
  LOCAL oldProc AS DWORD
  IF uMsg = %WM_CONTEXTMENU THEN
    JK_TabMenu hWin, lParam
    FUNCTION = 0
    EXIT FUNCTION
  END IF
  IF uMsg = %JK_WM_DO_RENAME THEN
    JK_DoRenameImpl
    FUNCTION = 0
    EXIT FUNCTION
  END IF
  oldProc = GetProp(hWin, "JK_TABOLDPROC")
  FUNCTION = CallWindowProc(oldProc, hWin, uMsg, wParam, lParam)
END FUNCTION

SUB JK_SubclassTab
  LOCAL hTab AS DWORD, oldProc AS DWORD
  IF @hw.main = 0 THEN EXIT SUB
  hTab = GetDlgItem(@hw.main, %JK_TAB_ID)
  IF hTab = 0 THEN EXIT SUB
  IF GetProp(hTab, "JK_TABSUBCLASS") = 0 THEN
    oldProc = SetWindowLongPtr(hTab, %GWLP_WNDPROC, CODEPTR(JK_TabProc))
    SetProp hTab, "JK_TABOLDPROC", oldProc
    SetProp hTab, "JK_TABSUBCLASS", 1
  END IF
END SUB

SUB JK_TabMenu(BYVAL hTab AS DWORD, BYVAL ctxlParam AS LONG)
  LOCAL pt AS POINT, cp AS POINT, idx AS LONG, hflags AS DWORD
  LOCAL ht AS TC_HITTESTINFO, hMenu AS DWORD, n AS LONG, k AS LONG
  LOCAL tci AS TCITEMW, zlab AS WSTRINGZ * 260
  LOCAL mdi AS DWORD, walk AS DWORD, target AS DWORD
  LOCAL wBuf AS ASCIIZ * 1024, wCls AS ASCIIZ * 64
  LOCAL sBase AS STRING, sFull AS STRING, p2 AS LONG, sel AS LONG
  GetCursorPos pt
  cp = pt
  ScreenToClient hTab, cp
  ht.pt = cp
  ht.flags = 0
  idx = SendMessage(hTab, %TCM_HITTEST, 0, VARPTR(ht))
  hflags = ht.flags
  IF idx < 0 THEN EXIT SUB
  ' Enumerate every tab with its label.
  n = SendMessage(hTab, %TCM_GETITEMCOUNT, 0, 0)
  FOR k = 0 TO n - 1
    tci.Mask = %TCIF_TEXT
    tci.pszText = VARPTR(zlab)
    tci.cchTextMax = 260
    SendMessage hTab, %TCM_GETITEMW, k, VARPTR(tci)
  NEXT
  ' Read the label of the hit tab.
  tci.Mask = %TCIF_TEXT
  tci.pszText = VARPTR(zlab)
  tci.cchTextMax = 260
  SendMessage hTab, %TCM_GETITEMW, idx, VARPTR(tci)
  sBase = zlab
  ' Find the MDI child whose basename matches the tab label.
  mdi = @hw.mdi
  IF mdi = 0 THEN mdi = GetDlgItem(@hw.main, 101)
  target = 0
  walk = GetWindow(mdi, %GW_CHILD)
  DO WHILE walk
    GetWindowText walk, wBuf, 1024
    GetClassName walk, wCls, 64
    sFull = wBuf
    p2 = 0
    FOR k = 1 TO LEN(sFull)
      IF MID$(sFull, k, 1) = "\" THEN p2 = k
    NEXT
    IF MID$(sFull, p2 + 1) = sBase THEN target = walk
    walk = GetWindow(walk, %GW_HWNDNEXT)
  LOOP
  IF target THEN SendMessage mdi, %WM_MDIACTIVATE, target, 0
  ' Build the same 7-item popup menu.
  hMenu = CreatePopupMenu()
  IF hMenu = 0 THEN EXIT SUB
  AppendMenu hMenu, %MF_STRING, %JKCTX_COPYPATH, "Copy Path"
  AppendMenu hMenu, %MF_STRING, %JKCTX_COPYNAME, "Copy File Name"
  AppendMenu hMenu, %MF_STRING, %JKCTX_COPY,     "Copy File"
  AppendMenu hMenu, %MF_STRING, %JKCTX_OPENWITH, "Open with..."
  AppendMenu hMenu, %MF_STRING, %JKCTX_EXPLORER, "Open in Explorer"
  AppendMenu hMenu, %MF_STRING, %JKCTX_RENAME,   "Rename..."
  AppendMenu hMenu, %MF_SEPARATOR, 0, ""
  AppendMenu hMenu, %MF_STRING, %JKCTX_CLOSETAB, "Close Tab"
  ' TPM_RETURNCMD returns the chosen id instead of sending WM_COMMAND, so the
  ' command is dispatched only after the menu modal loop has exited. This keeps
  ' the DDT rename dialog from running nested inside TrackPopupMenu.
  sel = TrackPopupMenu(hMenu, %TPM_RIGHTBUTTON OR %TPM_RETURNCMD, _
                       pt.x, pt.y, 0, @hw.main, BYVAL 0)
  DestroyMenu hMenu
  IF sel = 0 THEN
    EXIT SUB
  END IF
  SendMessage @hw.main, %WM_COMMAND, sel, 0
END SUB

FUNCTION JK_MenuHasId(BYVAL hMenu AS DWORD, BYVAL targetId AS DWORD) AS LONG
' TRUE when hMenu already contains an item with the given command id.
' Used to stop the context menu from stacking duplicate items when
' usercontextmenu fires on every right-click.
  LOCAL cnt AS LONG, i AS LONG, itemId AS DWORD
  cnt = GetMenuItemCount(hMenu)
  FOR i = 0 TO cnt - 1
    itemId = GetMenuItemID(hMenu, i)
    IF itemId = targetId THEN
      FUNCTION = 1
      EXIT FUNCTION
    END IF
  NEXT
END FUNCTION

SUB JK_ClipSetText(BYVAL s AS STRING)
' Put text on the clipboard as CF_UNICODETEXT (same idea as PB_IDE, which
' uses the Win32 clipboard directly). The ANSI string is widened to
' UTF-16 so non-ASCII paths round-trip cleanly.
  LOCAL w AS WSTRINGZ * 1024
  LOCAL cb AS LONG, hMem AS DWORD, pMem AS DWORD
  IF LEN(s) = 0 THEN EXIT SUB
  w = s
  cb = (LEN(w) + 1) * 2
  IF OpenClipboard(0) = 0 THEN
    JK_SendOutput "Clipboard busy, retry.", &HFF
    EXIT SUB
  END IF
  EmptyClipboard
  hMem = GlobalAlloc(%GMEM_MOVEABLE, cb)
  IF hMem THEN
    pMem = GlobalLock(hMem)
    CopyMemory pMem, VARPTR(w), cb
    GlobalUnlock hMem
    SetClipboardData %CF_UNICODETEXT, hMem
  END IF
  CloseClipboard
END SUB

SUB JK_ClipSetFile(BYVAL p AS STRING)
' Put the FILE ITSELF on the clipboard exactly the way Explorer does.
' Three formats are provided: CF_HDROP, "Shell IDList Array" (the CIDA
' PIDL list, which Explorer prefers) and "Preferred DropEffect".
  LOCAL w AS WSTRINGZ * 1024
  LOCAL df AS JK_DROPFILES
  LOCAL cb AS LONG, total AS LONG, hMem AS DWORD, pMem AS DWORD
  LOCAL zFmt AS ASCIIZ * 32, uFmt AS DWORD
  LOCAL hEff AS DWORD, pEff AS DWORD
  LOCAL pFull AS DWORD, pIT AS ITEMIDLIST PTR, pChild AS DWORD
  LOCAL parentRaw AS LONG, parentLen AS LONG, childLen AS LONG
  LOCAL cidaLen AS LONG, idaFmt AS DWORD
  LOCAL hIda AS DWORD, pIda AS DWORD
  LOCAL zIda AS ASCIIZ * 32
  IF LEN(p) = 0 THEN
    JK_SendOutput "Copy: empty path.", &HFF
    EXIT SUB
  END IF
  IF ISFALSE ISFILE(p) THEN
    JK_SendOutput "Copy: file not found: " + p, &HFF
    EXIT SUB
  END IF
  ' Build the absolute PIDL, then split it into parent folder and the
  ' last (relative) SHITEMID that identifies the file.
  w = p
  pFull = ILCreateFromPathW(w)
  IF pFull = 0 THEN
    JK_SendOutput "Copy: ILCreateFromPath failed.", &HFF
    EXIT SUB
  END IF
  pIT = pFull
  pChild = ILFindLastID(@pIT)
  childLen = PEEK(WORD, pChild) + 2
  parentRaw = pChild - pFull
  parentLen = parentRaw + 2              ' parent PIDL + NUL terminator
  cidaLen = 12 + parentLen + childLen
  LOCAL oc AS LONG
  oc = OpenClipboard(0)
  IF oc = 0 THEN
    JK_SendOutput "Clipboard busy, retry.", &HFF
    CoTaskMemFree BYVAL pFull
    EXIT SUB
  END IF
  EmptyClipboard
  ' 1) CF_HDROP
  cb = (LEN(w) + 1) * 2                  ' wide path + one NUL
  total = 20 + cb + 2                    ' DROPFILES + path + end-of-list NUL
  hMem = GlobalAlloc(%GMEM_MOVEABLE OR %GMEM_ZEROINIT, total)
  IF hMem THEN
    pMem = GlobalLock(hMem)
    df.pFiles = 20
    df.x = 0
    df.y = 0
    df.fNC = 0
    df.fWide = 1
    CopyMemory pMem, VARPTR(df), 20
    CopyMemory pMem + 20, VARPTR(w), cb
    GlobalUnlock hMem
    SetClipboardData %CF_HDROP, hMem
  END IF
  ' 2) Shell IDList Array (CIDA): cidl + (cidl+1) offsets + PIDL data
  zIda = "Shell IDList Array"
  idaFmt = RegisterClipboardFormatA(zIda)
  hIda = GlobalAlloc(%GMEM_MOVEABLE OR %GMEM_ZEROINIT, cidaLen)
  IF hIda THEN
    pIda = GlobalLock(hIda)
    POKE DWORD, pIda, 1
    POKE DWORD, pIda + 4, 12
    POKE DWORD, pIda + 8, 12 + parentLen
    CopyMemory pIda + 12, pFull, parentRaw
    POKE WORD, pIda + 12 + parentRaw, 0
    CopyMemory pIda + 12 + parentLen, pChild, childLen
    GlobalUnlock hIda
    SetClipboardData idaFmt, hIda
  END IF
  ' 3) Preferred DropEffect = COPY(1) | LINK(4) = 5
  zFmt = "Preferred DropEffect"
  uFmt = RegisterClipboardFormatA(zFmt)
  hEff = GlobalAlloc(%GMEM_MOVEABLE OR %GMEM_ZEROINIT, 4)
  IF hEff THEN
    pEff = GlobalLock(hEff)
    POKE DWORD, pEff, 5
    GlobalUnlock hEff
    SetClipboardData uFmt, hEff
  END IF
  CloseClipboard
  CoTaskMemFree BYVAL pFull
END SUB

SUB JK_RestoreOW(BYVAL h AS DWORD)
' Force a minimized interim "Open With" window to the foreground and restore it.
' AttachThreadInput shares the input state so SetForegroundWindow is allowed.
  LOCAL tid AS DWORD, pid AS DWORD, curT AS DWORD
  tid = GetWindowThreadProcessId(h, pid)
  curT = GetCurrentThreadId()
  AllowSetForegroundWindow %ASFW_ANY
  AttachThreadInput curT, tid, 1
  SetForegroundWindow h
  ShowWindow h, 9                      ' SW_RESTORE
  SetWindowPos h, 0, 400, 250, 520, 460, &H0040
  AttachThreadInput curT, tid, 0
END SUB

SUB JK_OpenWith()
' Save first, then launch the native Windows "Open with" picker through
' rundll32 OpenAs_RunDLL - the same reliable entry point PB_IDE uses.
  LOCAL f AS STRING
  LOCAL cds AS COPYDATASTRUCT, fp AS ASCIIZ * 1024
  LOCAL cmd AS ASCIIZ * 2048, argPath AS STRING
  LOCAL si AS STARTUPINFOA, pi AS PROCESS_INFORMATION
  LOCAL ok AS LONG
  LOCAL t0 AS DWORD, hReal AS DWORD, hDummy AS DWORD
  LOCAL zReal AS WSTRINGZ * 40, zDummy AS WSTRINGZ * 120, zEmpty AS WSTRINGZ * 4
  zReal = "Open With"
  zDummy = "Open With Dummy Window Class For Interim Dialog"
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Open with: no active file with a full path.", &HFF
    EXIT SUB
  END IF
  fp = f
  cds.dwData = %JKIDE_Save
  cds.cbData = LEN(fp) + 1
  cds.lpData = VARPTR(fp)
  IF @hw.main > 0 THEN SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
  IF INSTR(f, " ") > 0 THEN
    argPath = CHR$(34) + f + CHR$(34)
  ELSE
    argPath = f
  END IF
  ' 32-bit addon: use the Sysnative alias to launch the 64-bit rundll32. The
  ' 32-bit (SysWOW64) rundll32 creates only an invisible RunDLL helper window.
  cmd = "C:\Windows\Sysnative\rundll32.exe shell32.dll,OpenAs_RunDLL " + argPath
  si.cb = SIZEOF(si)
  ok = CreateProcessA(BYVAL 0, cmd, BYVAL 0, BYVAL 0, 0, 0, 0, BYVAL 0, si, pi)
  IF ok THEN
    CloseHandle pi.hProcess
    CloseHandle pi.hThread
    ' Bounded ensure loop: wait for the real picker, restoring any minimized
    ' interim window. The real picker (class "Open With") is not EnumWindows.
    t0 = GetTickCount()
    DO
      hReal = FindWindowW(zReal, zEmpty)
      IF hReal AND IsWindowVisible(hReal) AND (IsIconic(hReal) = 0) THEN EXIT DO
      hDummy = FindWindowW(zDummy, zEmpty)
      IF hDummy AND IsIconic(hDummy) THEN JK_RestoreOW hDummy
      apiSleep 50
    LOOP WHILE (GetTickCount() - t0) < 5000
  END IF
END SUB

SUB JK_OpenInExplorer()
' Open the containing folder (matches PB_IDE os.startfile on the folder).
  LOCAL f AS STRING, folder AS STRING
  LOCAL zVerb AS ASCIIZ * 16, zDir AS ASCIIZ * 1024
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Open in Explorer: no active file.", &HFF
    EXIT SUB
  END IF
  folder = PATHNAME$(PATH, f)
  IF LEN(folder) = 0 THEN
    JK_SendOutput "Open in Explorer: no folder in path.", &HFF
    EXIT SUB
  END IF
  zVerb = "open"
  zDir = folder
  ShellExecuteA 0, zVerb, zDir, "", "", %SW_SHOW
END SUB

' Native Win32 modal dialog (independent of the DDT engine). Standard control
' class atoms used inside in-memory dialog templates.
%JK_CLS_BUTTON = &H0080
%JK_CLS_EDIT   = &H0081
%JK_CLS_STATIC = &H0082

DECLARE FUNCTION JK_DialogBoxIndirectW LIB "User32.dll" _
  ALIAS "DialogBoxIndirectParamW" (BYVAL hInstance AS DWORD, _
  BYVAL lpTemplate AS DWORD, BYVAL hWndParent AS DWORD, _
  BYVAL lpDialogFunc AS DWORD, BYVAL dwInitParam AS DWORD) AS LONG

FUNCTION JK_NativeRenameProc(BYVAL hDlg AS DWORD, BYVAL uMsg AS DWORD, _
                             BYVAL wParam AS DWORD, BYVAL lParam AS LONG) AS LONG
  LOCAL z AS WSTRINGZ * 1024, zi AS WSTRINGZ * 1024
  SELECT CASE uMsg
    CASE %WM_INITDIALOG
      zi = gRnInitial
      SetDlgItemTextW hDlg, 1001, zi
      FUNCTION = 1
    CASE %WM_COMMAND
      SELECT CASE wParam AND &HFFFF
        CASE %IDOK
          GetDlgItemTextW hDlg, 1001, z, SIZEOF(z)
          gRnResult = z
          gRnOk = 1
          EndDialog hDlg, %IDOK
          FUNCTION = 1
        CASE %IDCANCEL
          gRnOk = 0
          EndDialog hDlg, %IDCANCEL
          FUNCTION = 1
      END SELECT
    CASE %WM_CLOSE
      gRnOk = 0
      EndDialog hDlg, %IDCANCEL
      FUNCTION = 1
  END SELECT
END FUNCTION

SUB JK_AddDlgItem(buf() AS BYTE, offp AS LONG, BYVAL id AS WORD, BYVAL cls AS WORD, _
                   BYVAL x AS LONG, BYVAL y AS LONG, BYVAL cx AS LONG, BYVAL cy AS LONG, _
                   BYVAL style AS DWORD, z AS WSTRINGZ)
  LOCAL item AS DLGITEMTEMPLATE, wv AS WORD, ff AS WORD, wn AS LONG
  WHILE (offp AND 3) <> 0: offp += 1: WEND
  item.style = style OR %WS_VISIBLE
  item.ExtendedStyle = 0
  item.x = x: item.y = y: item.cx = cx: item.cy = cy
  item.id = id
  CopyMemory VARPTR(buf(offp)), VARPTR(item), SIZEOF(item)
  offp += SIZEOF(item)
  wv = &HFFFF
  CopyMemory VARPTR(buf(offp)), VARPTR(wv), 2: offp += 2
  CopyMemory VARPTR(buf(offp)), VARPTR(cls), 2: offp += 2
  wn = (LEN(z) + 1) * 2
  CopyMemory VARPTR(buf(offp)), VARPTR(z), wn: offp += wn
  ff = 0
  CopyMemory VARPTR(buf(offp)), VARPTR(ff), 2: offp += 2
END SUB

SUB JK_BuildRenameTemplate(buf() AS BYTE, n AS LONG)
  LOCAL dlg AS DLGTEMPLATE, offp AS LONG
  LOCAL zStatic AS WSTRINGZ * 64, zEdit AS WSTRINGZ * 64
  LOCAL zOk AS WSTRINGZ * 16, zCancel AS WSTRINGZ * 16, wv AS WORD, z AS WSTRINGZ * 32
  LOCAL wn AS LONG
  dlg.style = %WS_POPUP OR %WS_CAPTION OR %WS_SYSMENU OR %DS_MODALFRAME OR %DS_CENTER
  dlg.dwExtendedStyle = 0
  dlg.cdit = 4
  dlg.x = 0: dlg.y = 0: dlg.cx = 190: dlg.cy = 50
  CopyMemory VARPTR(buf(0)), VARPTR(dlg), SIZEOF(dlg)
  offp = SIZEOF(dlg)
  wv = 0
  CopyMemory VARPTR(buf(offp)), VARPTR(wv), 2: offp += 2
  CopyMemory VARPTR(buf(offp)), VARPTR(wv), 2: offp += 2
  z = "Rename"
  wn = (LEN(z) + 1) * 2
  CopyMemory VARPTR(buf(offp)), VARPTR(z), wn: offp += wn
  zStatic = "New file name:"
  zEdit = ""
  zOk = "OK"
  zCancel = "Cancel"
  JK_AddDlgItem buf(), offp, 1000, %JK_CLS_STATIC, 7, 5, 100, 10, %SS_LEFT, zStatic
  JK_AddDlgItem buf(), offp, 1001, %JK_CLS_EDIT, 7, 15, 176, 12, _
    %WS_TABSTOP OR %ES_AUTOHSCROLL OR %WS_BORDER, zEdit
  JK_AddDlgItem buf(), offp, %IDOK, %JK_CLS_BUTTON, 120, 32, 30, 14, _
    %WS_TABSTOP OR %BS_DEFPUSHBUTTON, zOk
  JK_AddDlgItem buf(), offp, %IDCANCEL, %JK_CLS_BUTTON, 155, 32, 30, 14, _
    %WS_TABSTOP OR %BS_PUSHBUTTON, zCancel
  n = offp
END SUB

SUB JK_DoRename()
' Entry point from a menu command. Defer the modal dialog to a clean stack by
' posting a message to the subclassed tab control, so it runs after the menu
' has fully unwound (avoids nested modal loops that break DDT).
  LOCAL hTab AS DWORD
  IF @hw.main = 0 THEN EXIT SUB
  hTab = GetDlgItem(@hw.main, %JK_TAB_ID)
  IF hTab = 0 THEN EXIT SUB
  PostMessage hTab, %JK_WM_DO_RENAME, 0, 0
END SUB

SUB JK_DoRenameImpl()
' Modal name prompt, then save -> close old tab -> rename on disk ->
' open new tab. The old tab is closed before the disk rename so the IDE
' does not pop a "file changed externally" modal for the missing file.
  LOCAL f AS STRING, newName AS STRING, newPath AS STRING, folder AS STRING
  LOCAL cds AS COPYDATASTRUCT, fp AS ASCIIZ * 1024
  DIM buf(0 TO 2047) AS BYTE
  LOCAL n AS LONG, hInst AS DWORD
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Rename: no active file with a full path.", &HFF
    EXIT SUB
  END IF
  gRnOk = 0
  gRnResult = ""
  gRnInitial = PATHNAME$(NAMEX, f)
  JK_BuildRenameTemplate buf(), n
  hInst = GetModuleHandleA("")
  JK_DialogBoxIndirectW hInst, VARPTR(buf(0)), @hw.main, _
                        CODEPTR(JK_NativeRenameProc), 0
  IF gRnOk = 0 THEN EXIT SUB
  newName = TRIM$(gRnResult)
  IF LEN(newName) = 0 THEN
    JK_SendOutput "Rename: empty name.", &HFF
    EXIT SUB
  END IF
  IF INSTR(newName, "\") > 0 OR INSTR(newName, "/") > 0 OR INSTR(newName, ":") > 0 _
     OR INSTR(newName, "*") > 0 OR INSTR(newName, "?") > 0 OR INSTR(newName, $DQ) > 0 _
     OR INSTR(newName, "<") > 0 OR INSTR(newName, ">") > 0 OR INSTR(newName, "|") > 0 THEN
    JK_SendOutput "Rename: name contains invalid characters.", &HFF
    EXIT SUB
  END IF
  folder = PATHNAME$(PATH, f)
  newPath = folder + newName
  IF ISFILE(newPath) THEN
    JK_SendOutput "Rename: target already exists: " + newPath, &HFF
    EXIT SUB
  END IF
  fp = f
  cds.dwData = %JKIDE_Save
  cds.cbData = LEN(fp) + 1
  cds.lpData = VARPTR(fp)
  IF @hw.main > 0 THEN SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
  fp = f
  cds.dwData = %JKIDE_Close
  cds.cbData = LEN(fp) + 1
  cds.lpData = VARPTR(fp)
  IF @hw.main > 0 THEN SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
  ON ERROR GOTO RenameFail
  NAME f AS newPath
  ON ERROR GOTO 0
  fp = newPath
  cds.dwData = %JKIDE_Open
  cds.cbData = LEN(fp) + 1
  cds.lpData = VARPTR(fp)
  IF @hw.main > 0 THEN SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
  JK_SendOutput "Rename done: " + newPath, &HFF00
  EXIT SUB
RenameFail:
  JK_SendOutput "Rename: disk rename failed (" + ERROR$ + "). Reopening original: " + f, &HFF
  fp = f
  cds.dwData = %JKIDE_Open
  cds.cbData = LEN(fp) + 1
  cds.lpData = VARPTR(fp)
  IF @hw.main > 0 THEN SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
END SUB

SUB JK_CloseTab()
' Close the active tab; the IDE itself prompts to save unsaved changes.
  LOCAL f AS STRING
  LOCAL cds AS COPYDATASTRUCT, fp AS ASCIIZ * 1024
  f = JK_ActiveFile$()
  IF ISFALSE ISFILE(f) THEN f = JK_ResolveActiveFile$(f)
  IF LEN(f) = 0 THEN
    JK_SendOutput "Close Tab: no active file.", &HFF
    EXIT SUB
  END IF
  fp = f
  cds.dwData = %JKIDE_Close
  cds.cbData = LEN(fp) + 1
  cds.lpData = VARPTR(fp)
  IF @hw.main > 0 THEN SendMessage @hw.main, %WM_COPYDATA, LEN(cds), VARPTR(cds)
END SUB

' ===== session restore (HAN 2026-12-07) =====
' The IDE's native ReloadFilesAtStartup path opens the last file set and then
' asks "File modified externally" for files touched by an external build.
' This addon keeps its own list and reopens files through WM_COPYDATA after
' startup, so the native dialog is never reached. The original .bas files are
' not modified.
GLOBAL gSessionPaths AS STRING
GLOBAL gSessionActive AS STRING
GLOBAL gSessionSaved AS LONG
GLOBAL gWatchStarted AS LONG
GLOBAL gMainOldProc AS DWORD
GLOBAL gErrWatchTicks AS LONG

FUNCTION JK_SessionFile$() AS STRING
  LOCAL d AS STRING
  d = ENVIRON$("LOCALAPPDATA")
  IF LEN(d) = 0 THEN d = ENVIRON$("TEMP")
  IF LEN(d) = 0 THEN d = "D:\JK-IDE"
  FUNCTION = d + "\JK-IDE\session.txt"
END FUNCTION

FUNCTION JK_SessionCollect(BYVAL hWnd AS DWORD, BYVAL lParam AS LONG) AS LONG
  LOCAL buf AS ASCIIZ * 1024
  LOCAL p AS STRING
  GetWindowTextA hWnd, buf, 1024
  p = TRIM$(buf)
  IF LEN(p) > 0 THEN
    IF LEFT$(p, 1) = "*" THEN p = TRIM$(MID$(p, 2))
    IF ISFILE(p) THEN
      IF p <> gSessionActive THEN
        IF INSTR(gSessionPaths, p + CHR$(13, 10)) = 0 THEN
          gSessionPaths = gSessionPaths + p + CHR$(13, 10)
        END IF
      END IF
    END IF
  END IF
  FUNCTION = 1
END FUNCTION

SUB JK_SaveSession()
  LOCAL f AS STRING
  LOCAL d AS STRING
  LOCAL dz AS ASCIIZ * 260
  LOCAL active AS STRING
  LOCAL p AS STRING
  IF hw = 0 THEN EXIT SUB
  IF gSessionSaved <> 0 THEN EXIT SUB
  gSessionPaths = ""
  gSessionActive = JK_ActiveFile$
  EnumChildWindows @hw.mdi, CODEPTR(JK_SessionCollect), 0
  active = gSessionActive
  IF LEN(active) > 0 THEN
    IF ISFILE(active) THEN
      p = active + CHR$(13, 10)
      gSessionPaths = gSessionPaths + p
    END IF
  END IF
  d = ENVIRON$("LOCALAPPDATA")
  IF LEN(d) > 0 THEN
    d = d + "\JK-IDE"
    dz = d
    CreateDirectoryA dz, BYVAL 0
  END IF
  IF LEN(gSessionPaths) = 0 THEN EXIT SUB
  f = JK_SessionFile$
  OPEN f FOR OUTPUT AS #1
  PRINT #1, gSessionPaths;
  CLOSE #1
  gSessionSaved = 1
END SUB

FUNCTION JK_MainProc(BYVAL hWnd AS DWORD, BYVAL uMsg AS DWORD, BYVAL wParam AS DWORD, BYVAL lParam AS LONG) AS LONG
  ' Session restore must not run inside usersetup: if JK-IDE is started with a
  ' file argument, opening the session files at the same moment re-enters the
  ' Scintilla host and the process dies with 0xC000041D
  ' (STATUS_FATAL_USER_CALLBACK_EXCEPTION).  Arm a one-shot timer and let the
  ' startup file load and the message loop settle first (HAN 2026-12-07).
  IF uMsg = %WM_TIMER THEN
    IF wParam = %JK_TIMER_ERRWATCH THEN
      INCR gErrWatchTicks
      JK_DismissLicenseError
      IF gErrWatchTicks >= 20 THEN KillTimer hWnd, %JK_TIMER_ERRWATCH
      FUNCTION = 0
      EXIT FUNCTION
    END IF
    IF wParam = %JK_TIMER_RESTORE THEN
      KillTimer hWnd, %JK_TIMER_RESTORE
      JK_LaunchRestoreHelper
      FUNCTION = 0
      EXIT FUNCTION
    END IF
  END IF
  IF uMsg = %WM_CLOSE THEN
    IF gSessionSaved = 0 THEN JK_SaveSession
    JK_LaunchWatchHelper
  END IF
  ' F1 and Help > Contents both arrive as %IDM_HELP.  On Windows 11 the IDE's
  ' own handler routes through WinHelp, which no longer exists, so nothing
  ' opens.  Take the command here and open the real CHM with hh.exe instead
  ' (HAN 2026-12-07).  lParam is not checked: menu items and accelerators both
  ' deliver lParam = 0, and both should reach the same CHM.
  IF uMsg = %WM_COMMAND THEN
    IF (wParam AND &HFFFF&) = %IDM_HELP THEN
      JK_OpenPbHelp
      FUNCTION = 0
      EXIT FUNCTION
    END IF
    ' The IDE's own run commands start the EXE with a bare file name through a
    ' 255-character SHELL, so a source folder containing spaces
    ' ("...\024_0127_File_Folder_Browser_I") makes Windows report
    ' "cannot find ...".  Take both commands here and use the addon's
    ' ShellExecuteA route, which passes the full path plus a working directory
    ' (HAN 2026-12-07).
    IF (wParam AND &HFFFF&) = %IDM_COMPILEANDRUN THEN
      JK_CompileAndRun %JKCOMP_RUN_PBWIN10
      FUNCTION = 0
      EXIT FUNCTION
    END IF
    IF (wParam AND &HFFFF&) = %IDM_EXECUTE THEN
      JK_RunLastCompiled
      FUNCTION = 0
      EXIT FUNCTION
    END IF
  END IF
  FUNCTION = CallWindowProc(gMainOldProc, hWnd, uMsg, wParam, lParam)
END FUNCTION

SUB JK_ArmStartupWatchdog()
  ' Called from LIBMAIN (DLL_PROCESS_ATTACH).  CreateProcess is not safe under
  ' the loader lock, so hand the job to a short-lived thread that waits until
  ' the IDE is up (HAN 2026-12-07).
  LOCAL hThread AS DWORD
  THREAD CREATE JK_StartupWatchdogThread(0) TO hThread
  IF hThread <> 0 THEN CloseHandle hThread
END SUB
THREAD FUNCTION JK_StartupWatchdogThread(BYVAL dummy AS LONG) AS LONG
  SLEEP 2000
  JK_LaunchErrorWatch
  FUNCTION = 0
END FUNCTION
SUB JK_LaunchErrorWatch()
  ' The startup watchdog lives in JK_Restore.exe because JK-IDE opens its
  ' About box and the JKB_LICE error box with modal loops that starve the
  ' addon's own timer.  A separate process can click them (HAN 2026-12-07).
  LOCAL hInst AS DWORD
  LOCAL modpath AS ASCIIZ * 1024
  LOCAL exePath AS ASCIIZ * 1024
  LOCAL par AS ASCIIZ * 1024
  LOCAL dirPath AS STRING
  LOCAL f AS LONG
  hInst = GetModuleHandleA("userdll.dll")
  f = FREEFILE
  OPEN "D:\JK-IDE\jk_addon_dbg.log" FOR APPEND AS #f
  PRINT #f, TIME$; " entry hInst="; hInst
  CLOSE #f
  IF hInst = 0 THEN EXIT SUB
  GetModuleFileNameA hInst, modpath, 1024
  IF LEN(modpath) <= LEN("userdll.dll") THEN EXIT SUB
  dirPath = LEFT$(modpath, LEN(modpath) - LEN("userdll.dll"))
  exePath = dirPath + "JK_Restore.exe"
  IF ISFALSE ISFILE(exePath) THEN EXIT SUB
  par = STR$(GetCurrentProcessId()) + " " + STR$(@hw.main) + " " + $DQ + "ERRWATCH" + $DQ
  JK_ExecHidden exePath, par
END SUB
SUB JK_DismissLicenseError()
  ' JK-IDE 2.5 runs its JKB license check (JKB_LICE) at startup and, when the
  ' machine has no licence store yet, leaves an "Untrapped Error #70
  ' (Permission denied)" message box on screen.  The IDE is fully usable after
  ' OK; the dialog is the vendor's bug and appears even with this addon
  ' disabled (verified 2026-12-07).  Press OK for the user so the start is clean.
  LOCAL hW AS DWORD, hFound AS DWORD, pid AS DWORD
  LOCAL clsZ AS ASCIIZ * 64
  LOCAL titleZ AS ASCIIZ * 128
  LOCAL msgZ AS ASCIIZ * 512
  LOCAL hTxt AS DWORD, hBtn AS DWORD
  hW = GetTopWindow(0)
  DO WHILE hW <> 0
    GetWindowThreadProcessId hW, pid
    IF pid = GetCurrentProcessId() THEN
      GetClassNameA hW, clsZ, 64
      IF clsZ = "#32770" THEN
        GetWindowTextA hW, titleZ, 128
        IF titleZ = "Error" THEN
          hFound = hW
          EXIT DO
        END IF
      END IF
    END IF
    hW = GetWindow(hW, %GW_HWNDNEXT)
  LOOP
  IF hFound = 0 THEN EXIT SUB
  hTxt = GetDlgItem(hFound, 65535)
  IF hTxt <> 0 THEN
    GetWindowTextA hTxt, msgZ, 512
    IF INSTR(msgZ, "Untrapped Error") = 0 THEN EXIT SUB
  END IF
  hBtn = GetDlgItem(hFound, 1)
  IF hBtn = 0 THEN EXIT SUB
  SendMessageA hBtn, &H00F5, 0, 0
END SUB
SUB JK_StartSessionRestore()
  ' JK-IDE reloads the last file set itself when ReloadFilesAtStartup=1.
  ' The external helper used to re-open the same files during startup and
  ' that re-entry killed the process (0xC000041D / 0xC00000FD).  Turn the
  ' built-in option on instead of launching anything (HAN 2026-12-07).
  LOCAL iniPath AS STRING
  LOCAL iniZ AS ASCIIZ * 1024
  LOCAL exeZ AS ASCIIZ * 1024
  LOCAL i AS LONG
  IF hw = 0 THEN EXIT SUB
  IF GetModuleFileNameA(0, exeZ, 1024) = 0 THEN EXIT SUB
  iniPath = exeZ
  i = 0
  FOR i = LEN(iniPath) TO 1 STEP -1
    IF MID$(iniPath, i, 1) = "\" THEN EXIT FOR
  NEXT
  IF i = 0 THEN EXIT SUB
  iniPath = LEFT$(iniPath, i) + "JK-IDE.ini"
  iniZ = iniPath
  ' Do NOT write the ini here (HAN 2026-12-07): every WritePrivateProfileStringA
  ' at startup races with JK-IDE's own license check (JKB_LICE) on the same
  ' JK-IDE.ini and surfaces as "Untrapped Error #70 (Permission denied)".
  ' The setup already ships ReloadFilesAtStartup=1, so nothing to do at runtime.
END SUB

FUNCTION JK_CommandFile$() AS STRING
  ' Return the first non-switch token of the host command line, if any.
  ' Used to tell the restore helper which file JK-IDE already opened, so it
  ' does not send the same path again (duplicate tab / Error #70).  Reading
  ' the command line is cheaper and safer than asking the active editor,
  ' which re-entered the IDE during startup (HAN 2026-12-07).
  LOCAL p AS DWORD
  LOCAL s AS STRING
  LOCAL i AS LONG
  LOCAL r AS STRING
  p = GetCommandLineA()
  IF p = 0 THEN EXIT FUNCTION
  s = PEEK$(p, 4096)
  i = INSTR(s, CHR$(0))
  IF i > 0 THEN s = LEFT$(s, i - 1)
  s = LTRIM$(RTRIM$(s))
  IF LEN(s) = 0 THEN EXIT FUNCTION
  IF LEFT$(s, 1) = $DQ THEN
    i = INSTR(2, s, $DQ)
    IF i = 0 THEN EXIT FUNCTION
    s = LTRIM$(MID$(s, i + 1))
  ELSE
    i = INSTR(s, " ")
    IF i = 0 THEN EXIT FUNCTION
    s = LTRIM$(MID$(s, i + 1))
  END IF
  IF LEN(s) = 0 THEN EXIT FUNCTION
  IF LEFT$(s, 1) = $DQ THEN
    i = INSTR(2, s, $DQ)
    IF i = 0 THEN EXIT FUNCTION
    r = MID$(s, 2, i - 2)
  ELSE
    i = INSTR(s, " ")
    IF i = 0 THEN r = s ELSE r = LEFT$(s, i - 1)
  END IF
  IF LEFT$(r, 1) = "/" OR LEFT$(r, 1) = "-" THEN r = ""
  FUNCTION = r
END FUNCTION
SUB JK_ExecHidden(exePath AS ASCIIZ * 1024, par AS ASCIIZ * 1024)
  ' Start the helper through CreateProcess instead of ShellExecuteA.
  ' ShellExecuteA honours the Mark-of-the-Web on a downloaded, unsigned exe and
  ' shows "Open File - Security Warning" on EVERY start, even when the file
  ' exists and was started a hundred times before (HAN 2026-12-07). CreateProcess
  ' ignores that flag, so the helper starts silently.
  LOCAL cmd AS ASCIIZ * 2048
  LOCAL si AS STARTUPINFOA, pi AS PROCESS_INFORMATION
  LOCAL ok AS LONG
  IF LEN(exePath) = 0 THEN EXIT SUB
  cmd = $DQ + exePath + $DQ
  IF LEN(par) > 0 THEN cmd = cmd + " " + par
  si.cb = SIZEOF(si)
  si.dwFlags = %STARTF_USESHOWWINDOW
  si.wShowWindow = %SW_HIDE
  ok = CreateProcessA(BYVAL 0, cmd, BYVAL 0, BYVAL 0, 0, 0, 0, BYVAL 0, si, pi)
  IF ok THEN
    CloseHandle pi.hProcess
    CloseHandle pi.hThread
  END IF
END SUB
SUB JK_LaunchWatchHelper()
  ' Started on WM_CLOSE: the helper stays until the IDE is gone so it can
  ' auto-click the Error #53 Cancel button; it must not touch session files.
  LOCAL hInst AS DWORD
  LOCAL modpath AS ASCIIZ * 1024
  LOCAL exePath AS ASCIIZ * 1024
  LOCAL par AS ASCIIZ * 1024
  LOCAL dirPath AS STRING
  IF gWatchStarted <> 0 THEN EXIT SUB
  gWatchStarted = 1
  hInst = GetModuleHandleA("userdll.dll")
  IF hInst = 0 THEN EXIT SUB
  GetModuleFileNameA hInst, modpath, 1024
  IF LEN(modpath) <= LEN("userdll.dll") THEN EXIT SUB
  dirPath = LEFT$(modpath, LEN(modpath) - LEN("userdll.dll"))
  exePath = dirPath + "JK_Restore.exe"
  IF ISFALSE ISFILE(exePath) THEN EXIT SUB
  par = STR$(GetCurrentProcessId()) + " " + STR$(@hw.main) + " " + $DQ + "WATCH" + $DQ
  JK_ExecHidden exePath, par
END SUB
SUB JK_LaunchRestoreHelper()
  LOCAL hInst AS DWORD
  LOCAL modpath AS ASCIIZ * 1024
  LOCAL exePath AS ASCIIZ * 1024
  LOCAL par AS ASCIIZ * 1024
  LOCAL dirPath AS STRING
  LOCAL startupFile AS STRING
  hInst = GetModuleHandleA("userdll.dll")
  IF hInst = 0 THEN EXIT SUB
  GetModuleFileNameA hInst, modpath, 1024
  IF LEN(modpath) <= LEN("userdll.dll") THEN EXIT SUB
  dirPath = LEFT$(modpath, LEN(modpath) - LEN("userdll.dll"))
  exePath = dirPath + "JK_Restore.exe"
  IF ISFALSE ISFILE(exePath) THEN EXIT SUB
  par = STR$(GetCurrentProcessId()) + " " + STR$(@hw.main) + " " + $DQ + JK_SessionFile$ + $DQ
  startupFile = JK_CommandFile$()
  IF LEN(startupFile) > 0 THEN par = par + " " + $DQ + startupFile + $DQ

  JK_ExecHidden exePath, par
END SUB

#utility end usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
' they were added to separate "no change" areas (left for better readabilty) from areas for
' user code.

' Don't edit the lines with metastatements for conditional compiling (#if ..., #endif),
' otherwise you will raise compile errors.
'***********************************************************************************************

#if 0
'***********************************************************************************************
' add own equates, declares, include files and procedures here ...
'***********************************************************************************************
#endif
#utility begin usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

'#include "Shlwapi.inc"                                'needed for GetMenuPosFromID

thread function printtext(byval sp as dword)
'***********************************************************************************************
' process and print p$
'***********************************************************************************************
local p as string ptr

  p = sp                                              'get string pointer
'  msgbox @p                                           'show what to print

' printing code here ....

  if p then
    @p = ""                                             'clean up
  end if

end function

#utility end usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++