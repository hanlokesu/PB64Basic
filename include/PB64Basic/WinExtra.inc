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

%MF_UNCHECKED     = &H00000000    ' WinUser.h: menu item check state
%TPM_RIGHTBUTTON  = &H0002        ' WinUser.h: TrackPopupMenu flag

#ENDIF
