#Compile Exe
#Dim All
%Unicode=1
#Include "Win32API.inc"

' batch 482 regression witness.
'
' 0849: a REDIM larger than 64 KB must become a heap descriptor instead of a
' huge alloca + aggregate store.  The old path made LLVM InstCombine spin and
' also reserved ~400 KB of stack.
Global BigStrings() As String

Function PBMain() As Long
   If Left$(Version$(), 5) <> "v0.2." Or Val(Mid$(Version$(), 6)) < 269 Then Function = 2: Exit Function

   ReDim BigStrings(70000) As String
   BigStrings(0) = "first"
   BigStrings(70000) = "last"
   If BigStrings(0) <> "first" Then Function = 3: Exit Function
   If BigStrings(70000) <> "last" Then Function = 4: Exit Function

   Print "=== FAILURES:0 ==="
   Function = 0
End Function
