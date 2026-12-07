'***********************************************************************************************
' this file is for integration of user code (aka "addon") into JK-IDE, you may freely add to it
' or adapt it to your needs. You are given the chance here of adding your own features to this
' IDE.

' If you managed to crash the IDE, delete "userdll.dll" from the IDE directory and rename
' "userdll.dll.old" back to "userdll.dll" (which is always the last version, you just overwrote)
' restart the IDE and try again to produce working code.

' you should add own code only in special areas of this file embordered by these two lines:
#utility begin usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

  ' Subclass the file tab bar so right-click shows our 7-item menu.
  JK_SubclassTab
  OPEN "D:\JK-IDE\jk_dbg_setup.log" FOR APPEND AS #9
  PRINT #9, TIME$; " usersetup ran hw="; @hw.main
  CLOSE #9
  IF gMainOldProc = 0 THEN gMainOldProc = SetWindowLong(@hw.main, %GWL_WNDPROC, CODEPTR(JK_MainProc))

  ' ===== Compilers submenu (HAN 2026-10-27, startup install) =====
  ' Each compiler entry is a popup submenu holding "Compile" and "Run"
  ' (HAN 2026-11-01): clicking the entry opens { Compile, Run }.
  ' The installer lives in User_Code.bas and checks for an existing copy, so
  ' userinitmenu can call it again after the IDE rebuilds the menu
  ' (HAN 2026-12-07).
  JK_InstallCompilersMenu hmenu

' Restore the files from the last session after the menus are ready.
  JK_StartSessionRestore

' Watch for JK-IDE 2.5's own JKB_LICE "Untrapped Error #70" box and press OK
' (HAN 2026-12-07).  Runs in its own process for ~30 s after startup.
  JK_LaunchErrorWatch
#utility end usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
' they were added to separate "no change" areas (left for better readabilty) from areas for
' user code.

' Don�t edit the lines with metastatements for conditional compiling (#if ..., #endif),
' otherwise you will raise compile errors.
'***********************************************************************************************

#if 0
function usersetup alias "usersetup" (byval hmenu as dword, haccel as dword, byval p as JK_Handles ptr) export as long
'***********************************************************************************************
' setup a new accelerator table, if you want
' you may modfiy the main menu using it�s handle (hmenu)
'***********************************************************************************************


'  ModifyMenu hmenu, %IDM_HELP, %MF_Bycommand, %IDM_HELP, "test"


'***********************************************************************************************
' create a new accelerator table
'***********************************************************************************************
'local n as long
'static acc() as accelapi
'
'
'  redim acc(1 to 100)                                 'ensure this is enough for you ...
#endif
#utility begin usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++


'  DeleteMenu hmenu, %IDM_CALCULATOR, %MF_Bycommand
'  DeleteMenu hmenu, %IDM_NOTEPAD, %MF_Bycommand
'  DeleteMenu hmenu, %IDM_MSPAINT, %MF_Bycommand


  AccelAdd(%FVIRTKEY OR %FCONTROL,           %VK_LEFT, %IDC_Userbase + 3)
                                                      'change the Ctrl + Left behavior
                                                      'by assigning a new command id and do further processing
                                                      'usercommand


'***********************************************************************************************
' you may simply ADD new assignments here. But if you want to redefine assignments, you MUST
' setup the entire accelerator table (copy it form userdll.bas and adapt here) and you MUST
' leave with the following code ...
'***********************************************************************************************


'  redim preserve acc(1 to n)
'  haccel = CreateAcceleratorTable(acc(1), n)
'  function = 1
'  exit function


#utility end usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
#if 0
end function
#endif
