#INCLUDE ONCE "Win32API.inc"

' PBUtils 64-bit compatibility body (clean-room reimplementation).
' Public exports: PBMsgbox, PBRemoveString.

%PBU_ID_LABEL = 2000
%PBU_ID_ICON = 2010
%PBU_ID_EDIT = 2001
%PBU_ID_BUTTON_BASE = 1000

FUNCTION PBMsgbox ALIAS "PBMsgbox" (hApp AS LONG, _
                                    strTitle AS STRING, _
                                    strMessage AS STRING, _
                                    strButtons AS STRING, _
                                    lngIcon AS LONG, _
                                    lngDefaultButton AS LONG, _
                                    OPTIONAL strURL AS STRING) AS STRING
  LOCAL sLocalUrl AS STRING
  LOCAL sCaption AS STRING
  LOCAL sBody AS STRING
  LOCAL sIconName AS STRING
  LOCAL sButtonText AS STRING
  LOCAL sReply AS STRING
  LOCAL hDlg AS LONG
  LOCAL nParseCount AS LONG
  LOCAL nButton AS LONG
  LOCAL nResult AS LONG
  LOCAL nIndex AS LONG
  LOCAL nStartX AS LONG
  LOCAL nStartY AS LONG
  LOCAL nGap AS LONG
  LOCAL nDialogW AS LONG
  LOCAL nDialogH AS LONG
  LOCAL nButtonW AS LONG
  LOCAL nButtonH AS LONG
  LOCAL nTextW AS LONG
  LOCAL nTextH AS LONG
  LOCAL nStyle AS LONG
  LOCAL hRich AS LONG

  IF ISFALSE ISMISSING(strURL) THEN
    sLocalUrl = strURL
  END IF

  IF TRIM$(strButtons) = "" THEN
    FUNCTION = ""
    EXIT FUNCTION
  END IF
  IF TRIM$(strTitle) = "" THEN strTitle = "No Title"
  IF TRIM$(strMessage) = "" THEN strMessage = "No Message"

  nParseCount = PARSECOUNT(strButtons, ANY "|")
  IF lngDefaultButton > nParseCount OR lngDefaultButton < 0 THEN
    FUNCTION = ""
    EXIT FUNCTION
  END IF

  sCaption = strTitle
  sBody = strMessage
  nStartX = 10
  nStartY = 30
  nButtonW = 60
  nButtonH = 14
  nDialogH = 50
  nGap = 5
  nDialogW = 210
  nTextH = 4 + (10 * ROUND((LEN(sBody) \ 33), 0)) + 10
  nTextH = nTextH + (10 * PARSECOUNT(sBody, ANY $LF))

  IF nParseCount > 3 THEN
    nDialogW = (nParseCount * nButtonW) + (nParseCount * nGap) + 15
  ELSE
    PBU_CenterButtons nParseCount, nDialogW, nStartX, nGap, nButtonW
  END IF

  IF (LEN(sCaption) \ 33 + 1) > (nDialogW \ 210) THEN
    nDialogW = nDialogW + ((LEN(sCaption) - 28) * 3)
    PBU_CenterButtons nParseCount, nDialogW, nStartX, nGap, nButtonW
  END IF

  SELECT CASE lngIcon
    CASE 1
      sIconName = "PBCritical"
    CASE 2
      sIconName = "PBInformation"
    CASE 3
      sIconName = "PBQuestion"
    CASE 4
      sIconName = "PBExclamation"
    CASE ELSE
      sIconName = "PBInformation"
  END SELECT

PBU_DialogAgain:
  hDlg = 0
  nStartY = 30
  DIALOG NEW hApp, sCaption, , , nDialogW, nDialogH, _
        %DS_SYSMODAL OR %DS_MODALFRAME OR %WS_CAPTION OR _
        %DS_CENTERMOUSE OR %DS_CENTER, _
        %WS_EX_TOPMOST OR %WS_EX_TOOLWINDOW TO hDlg

  CONTROL ADD LABEL, hDlg, %PBU_ID_LABEL, sBody, 30, 5, _
               nDialogW - 40, nTextH, %SS_NOPREFIX
  CONTROL GET SIZE hDlg, %PBU_ID_LABEL TO nTextW, nTextH
  nStartY = nTextH
  nDialogH = nStartY + nButtonH + 5

  CONTROL ADD IMAGE, hDlg, %PBU_ID_ICON, sIconName, 5, 5, 30, 30

  IF LEN(sLocalUrl) > 0 THEN
    hRich = LoadLibrary("riched20.dll")
    IF hRich <> 0 THEN
      CONTROL ADD "RichEdit20A", hDlg, %PBU_ID_EDIT, "", 10, _
                   nStartY, nDialogW - 10, 30, _
                   %WS_CHILD OR %WS_VISIBLE OR %WS_TABSTOP OR %ES_LEFT OR _
                   %ES_MULTILINE OR %ES_READONLY OR %ES_WANTRETURN, _
                   %WS_EX_LEFT OR %WS_EX_LTRREADING OR %WS_EX_RIGHTSCROLLBAR
      CONTROL SEND hDlg, %PBU_ID_EDIT, %EM_SETBKGNDCOLOR, 0, RGB(239, 239, 239)
      CONTROL SEND hDlg, %PBU_ID_EDIT, %EM_AutoUrlDetect, %TRUE, 0
      CONTROL SEND hDlg, %PBU_ID_EDIT, %EM_SETEventMask, 0, %ENM_LINK
      CONTROL SET TEXT hDlg, %PBU_ID_EDIT, sLocalUrl
      nStartY = nStartY + 30
      nDialogH = nDialogH + 35
    END IF
  END IF

  FOR nButton = 1 TO nParseCount
    sButtonText = PARSE$(strButtons, ANY "|", nButton)
    IF nButton = lngDefaultButton THEN
      nStyle = %BS_DEFAULT + %WS_TABSTOP
    ELSE
      nStyle = %WS_TABSTOP
    END IF
    CONTROL ADD BUTTON, hDlg, %PBU_ID_BUTTON_BASE + nButton, sButtonText, _
                 nStartX, nStartY, nButtonW, nButtonH, nStyle
    nStartX = nStartX + nButtonW + nGap
  NEXT nButton

  PBU_CenterWindow hDlg
  DIALOG SET SIZE hDlg, nDialogW, nDialogH + 15

  IF lngDefaultButton > 0 THEN
    CONTROL SET FOCUS hDlg, %PBU_ID_BUTTON_BASE + lngDefaultButton
    CONTROL SEND hDlg, %PBU_ID_BUTTON_BASE + lngDefaultButton, _
                 %BM_SETSTYLE, %BS_DEFPUSHBUTTON, %TRUE
  END IF

  DIALOG SHOW MODAL hDlg, CALL PBU_DialogEvents TO nResult

  IF lngDefaultButton = 0 AND nResult = 1 THEN
    GOTO PBU_DialogAgain
  END IF

  IF nResult > %PBU_ID_BUTTON_BASE THEN
    nIndex = nResult - %PBU_ID_BUTTON_BASE
  ELSE
    nIndex = lngDefaultButton
  END IF
  IF nIndex < 1 OR nIndex > nParseCount THEN
    FUNCTION = ""
    EXIT FUNCTION
  END IF

  sReply = TRIM$(PARSE$(strButtons, ANY "|", nIndex))
  FUNCTION = PBRemoveString(sReply, "&")
END FUNCTION

CALLBACK FUNCTION PBU_DialogEvents()
  LOCAL pNotify AS NMHDR PTR
  LOCAL sLink AS STRING

  SELECT CASE CB.MSG
    CASE %WM_NOTIFY
      pNotify = CB.LPARAM
      IF @pNotify.idfrom = %PBU_ID_EDIT AND @pNotify.code = %EN_Link THEN
        CONTROL GET TEXT CB.HNDL, %PBU_ID_EDIT TO sLink
        IF LEN(sLink) > 0 THEN
          ShellExecute %NULL, "open", BYCOPY sLink, "", "", %SW_SHOW
        END IF
        FUNCTION = %TRUE
        EXIT FUNCTION
      END IF
    CASE %WM_COMMAND
      IF CB.CTLMSG = %BN_CLICKED THEN
        DIALOG END CB.HNDL, CB.CTL
      END IF
  END SELECT
  FUNCTION = 0
END FUNCTION

SUB PBU_CenterButtons(BYVAL nCount AS LONG, BYVAL nDialogW AS LONG, _
                      BYREF nStartX AS LONG, BYREF nGap AS LONG, _
                      BYVAL nButtonW AS LONG)
  SELECT CASE nCount
    CASE 1
      nStartX = (nDialogW \ 2) - (nButtonW \ 2)
    CASE 2
      nStartX = (nDialogW \ 4) - (nButtonW \ 2)
      nGap = (nDialogW \ 2) - nButtonW
  END SELECT
END SUB

SUB PBU_CenterWindow(BYVAL hWnd AS LONG)
  LOCAL rc AS RECT
  LOCAL x AS LONG
  LOCAL y AS LONG

  GetWindowRect hWnd, rc
  x = (GetSystemMetrics(%SM_CXSCREEN) - (rc.nRight - rc.nLeft)) \ 2
  y = (GetSystemMetrics(%SM_CYSCREEN) - _
       (rc.nBottom - rc.nTop + GetSystemMetrics(%SM_CYCAPTION))) \ 2
  SetWindowPos hWnd, %NULL, x, y, 0, 0, %SWP_NOSIZE OR %SWP_NOZORDER
END SUB

FUNCTION PBRemoveString ALIAS "PBRemoveString" (strString AS STRING, _
                                                strCharacter AS STRING) AS STRING
  FUNCTION = REMOVE$(strString, strCharacter)
END FUNCTION
