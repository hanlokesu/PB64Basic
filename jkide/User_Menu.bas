'***********************************************************************************************
' this file is for integration of user code (aka "addon") into JK-IDE, you may freely add to it
' or adapt it to your needs. You are given the chance here of adding your own features to this
' IDE.

' If you managed to crash the IDE, delete "userdll.dll" from the IDE directory and rename
' "userdll.dll.old" back to "userdll.dll" (which is always the last version, you just overwrote)
' restart the IDE and try again to produce working code.

' you should add own code only in special areas of this file embordered by these two lines:
#utility begin usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
#utility end usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
' they were added to separate "no change" areas (left for better readabilty) from areas for
' user code.

' Don�t edit the lines with metastatements for conditional compiling (#if ..., #endif),
' otherwise you will raise compile errors.
'***********************************************************************************************

#if 0
function userinitmenu alias "userinitmenu" (byval hmenu as dword) export as long
'***********************************************************************************************
' this function is called each time the main menu is shown (%WM_INITMENU processing)
' hmenu is a handle to the main menu, you are free to modify this menu here ...
'***********************************************************************************************
#endif
#utility begin usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++


' JK-IDE rebuilds the main menu when Compiler Options are applied, which
' drops the popup created at startup.  Re-install it here; the installer
' itself checks whether a "Compilers" item already exists, so this is a no-op
' on a normal menu display (HAN 2026-12-07).
  JK_InstallCompilersMenu hmenu
  OPEN "D:\JK-IDE\jk_dbg_menu.log" FOR APPEND AS #9
  PRINT #9, TIME$; " userinitmenu ran hw="; @hw.main
  CLOSE #9


#utility end usercode area +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
#if 0
end function
#endif
