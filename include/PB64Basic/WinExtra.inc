' =============================================================================
' WinExtra.inc - PB64Basic overlay for Windows constants missing from
' Windows API Headers III v. 1.07 (Jose Roca).
'
' This file is NOT part of Jose Roca's unmodified header set. It lives in the
' separate overlay folder include\PB64Basic and is searched after the chosen
' Windows API include folder, so definitions in the main headers keep priority.
'
' Usage:
'   #INCLUDE ONCE "WinExtra.inc"
'
' Missing constants can be added here as they are reported in the PB64Basic
' GitHub Discussions (https://github.com/hanlokesu/PB64Basic/discussions).
' Values match the Windows SDK WinUser.h.
' =============================================================================

#IF NOT %DEF(%WINEXTRA_INC)
%WINEXTRA_INC = 1

' Menu item flags (WinUser.h). The corresponding WinUser.inc lines are
' commented out, but AfxWin.inc uses them in its menu helper functions.
%MF_ENABLED       = &H00000000
%MF_GRAYED        = &H00000001
%MF_DISABLED      = &H00000002
%MF_UNCHECKED     = &H00000000    ' WinUser.h: menu item check state
%MF_CHECKED       = &H00000008
%MF_UNHILITE      = &H00000000
%MF_HILITE        = &H00000080
%MFS_GRAYED       = &H00000003
%MFS_DISABLED     = %MFS_GRAYED
%MFS_CHECKED      = %MF_CHECKED
%MFS_HILITE       = %MF_HILITE
%MFS_ENABLED      = %MF_ENABLED
%MFS_UNCHECKED    = %MF_UNCHECKED
%MFS_UNHILITE     = %MF_UNHILITE
%MFS_DEFAULT      = %MF_DEFAULT

%TPM_RIGHTBUTTON  = &H0002        ' WinUser.h: TrackPopupMenu flag

#ENDIF
