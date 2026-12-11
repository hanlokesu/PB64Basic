#Compile Exe
#Dim All
%Unicode=1
#Include "Win32API.inc"

Function PBMain() As Long
   Local p As Dword Ptr, i As Long
   If Version$() <> "v0.2.264" Then Function = 2: Exit Function
   For i = 1 To 2000
      p = CoTaskMemAlloc(16)
      If p = 0 Then Function = 3: Exit Function
      CoTaskMemFree p
   Next i
   Function = 0
End Function
