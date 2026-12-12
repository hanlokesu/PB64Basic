#Compile Exe
#Dim All
%Unicode=1
#Include "Win32API.inc"

' 0274 regression: pushad/popad are a 32-bit save/restore idiom.  PB64Basic
' drops the pair on both targets (LLVM already preserves named clobbers) and
' aliases esi/edi to rsi/rdi on x64.  Both branches must still produce j=0
' for equal strings and j=1 for different strings.

Function AsmEqual() As Long
   Local j As Long
   Local a$, b$ As String
   Local pa, pb As Byte Ptr
   a$ = "rr "
   b$ = "rr "
   pa = StrPtr(a$): pb = StrPtr(b$)

   !pushad
   !mov j,1
   !mov esi,pa
   !mov edi,pb
   !cmp esi,0
   !jne short EqSkip1
   !cmp edi,0
   !je short EqMatch
   !jmp short EqExit
EqSkip1:
   !cmp edi,0
   !je short EqExit
   !mov ecx,[esi-4]
   !cmp ecx,[edi-4]
   !jne short EqExit
   !test ecx,1
   !jz short EqOddWord
   !dec ecx
   !mov al,[esi+ecx]
   !cmp al,[edi+ecx]
   !jne short EqExit
EqOddWord:
   !test ecx,2
   !jz short EqDwords
   !sub ecx,2
   !mov ax,[esi+ecx]
   !cmp ax,[edi+ecx]
   !jne short EqExit
EqDwords:
   !test ecx,-1
   !jz short EqMatch
EqLoop:
   !mov eax,[esi+ecx-4]
   !cmp eax,[edi+ecx-4]
   !jne short EqExit
   !sub ecx,4
   !jnz short EqLoop
EqMatch:
   !mov j,0
EqExit:
   !popad

   Function = j
End Function

Function AsmNotEqual() As Long
   Local j As Long
   Local a$, b$ As String
   Local pa, pb As Byte Ptr
   a$ = "rr "
   b$ = "rt "
   pa = StrPtr(a$): pb = StrPtr(b$)

   !pushad
   !mov j,1
   !mov esi,pa
   !mov edi,pb
   !cmp esi,0
   !jne short NeSkip1
   !cmp edi,0
   !je short NeMatch
   !jmp short NeExit
NeSkip1:
   !cmp edi,0
   !je short NeExit
   !mov ecx,[esi-4]
   !cmp ecx,[edi-4]
   !jne short NeExit
   !test ecx,1
   !jz short NeOddWord
   !dec ecx
   !mov al,[esi+ecx]
   !cmp al,[edi+ecx]
   !jne short NeExit
NeOddWord:
   !test ecx,2
   !jz short NeDwords
   !sub ecx,2
   !mov ax,[esi+ecx]
   !cmp ax,[edi+ecx]
   !jne short NeExit
NeDwords:
   !test ecx,-1
   !jz short NeMatch
NeLoop:
   !mov eax,[esi+ecx-4]
   !cmp eax,[edi+ecx-4]
   !jne short NeExit
   !sub ecx,4
   !jnz short NeLoop
NeMatch:
   !mov j,0
NeExit:
   !popad

   Function = j
End Function

Function PBMain() As Long
   If Left$(Version$(), 5) <> "v0.2." Or Val(Mid$(Version$(), 6)) < 269 Then Function = 2: Exit Function
   If AsmEqual() <> 0 Then Function = 3: Exit Function
   If AsmNotEqual() <> 1 Then Function = 4: Exit Function
   Function = 0
End Function
