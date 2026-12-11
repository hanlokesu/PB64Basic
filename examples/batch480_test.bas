#Compiler PBWin 10
#Compile Exe
#Dim All
#Console On
%Unicode = 1
#Include "Win32API.inc"

%IDC_BOTH  = 500
%IDC_VONLY = 501

Function PBMain() As Long
   Local hDlg As Dword
   Local hBoth, hVonly As Dword
   Local stBoth, stVonly As Long
   Local fails As Long

   Dialog New Pixels, 0, "batch480", 0, 0, 220, 220, %WS_OverlappedWindow To hDlg

   ' 0389 shape: explicit HSCROLL + VSCROLL must keep both bits in Pixels mode.
   Control Add ListBox, hDlg, %IDC_BOTH, "", 10, 10, 180, 180, _
      %WS_HScroll Or %WS_VScroll Or %LBS_Notify Or %WS_TabStop, %WS_Ex_ClientEdge

   ' 1634 shape: VSCROLL without HSCROLL is stripped by PBWin in Pixels mode.
   Control Add ListBox, hDlg, %IDC_VONLY, "", 10, 10, 180, 180, _
      %WS_VScroll Or %LBS_Notify Or %WS_TabStop, %WS_Ex_ClientEdge

   hBoth  = GetDlgItem(hDlg, %IDC_BOTH)
   hVonly = GetDlgItem(hDlg, %IDC_VONLY)
   stBoth  = GetWindowLong(hBoth,  %GWL_STYLE)
   stVonly = GetWindowLong(hVonly, %GWL_STYLE)

   If (stBoth And %WS_HScroll) = 0 Then
      Print "FAIL: HSCROLL+VSCROLL lost WS_HSCROLL"
      Incr fails
   End If
   If (stBoth And %WS_VScroll) = 0 Then
      Print "FAIL: HSCROLL+VSCROLL lost WS_VSCROLL"
      Incr fails
   End If
   If (stVonly And %WS_VScroll) <> 0 Then
      Print "FAIL: VSCROLL-only kept WS_VSCROLL in Pixels mode"
      Incr fails
   End If

   If fails = 0 Then
      Print "batch480 test ok"
   Else
      Print "=== FAILURES:"; Str$(fails)
   End If
   Dialog End hDlg
End Function
