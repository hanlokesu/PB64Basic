' ============================================================================
' zSpinPB10 clean-room x64 compatibility SLL for PB64Basic
' Exports: ZSPINNERINIT, ZSPINNERCLOSE
'
' Loads a .ski sprite sheet (8-byte little-endian header: width, height,
' version; followed by LZNT1-compressed straight-alpha BGRA pixels),
' converts to premultiplied alpha, and shows a centered, topmost, click-through
' layered animation window driven by a 75 ms timer on the caller's message pump.
' ============================================================================

DECLARE FUNCTION GetWindowRect LIB "USER32.DLL" ALIAS "GetWindowRect"(BYVAL hwnd AS QUAD, BYVAL lpRect AS QUAD) AS LONG
DECLARE FUNCTION GetSystemMetrics LIB "USER32.DLL" ALIAS "GetSystemMetrics"(BYVAL idx AS LONG) AS LONG
DECLARE FUNCTION RegisterClassExA LIB "USER32.DLL" ALIAS "RegisterClassExA"(BYVAL lpwc AS QUAD) AS DWORD
DECLARE FUNCTION DefWindowProcA LIB "USER32.DLL" ALIAS "DefWindowProcA"(BYVAL hwnd AS QUAD, BYVAL msg AS DWORD, BYVAL wp AS QUAD, BYVAL lp AS QUAD) AS QUAD
DECLARE FUNCTION GetModuleHandleA LIB "KERNEL32.DLL" ALIAS "GetModuleHandleA"(BYVAL nm AS QUAD) AS QUAD
DECLARE FUNCTION LoadCursorA LIB "USER32.DLL" ALIAS "LoadCursorA"(BYVAL h AS QUAD, BYVAL nm AS QUAD) AS QUAD
DECLARE FUNCTION SetTimer LIB "USER32.DLL" ALIAS "SetTimer"(BYVAL hwnd AS QUAD, BYVAL id AS QUAD, BYVAL elapse AS DWORD, BYVAL proc AS QUAD) AS QUAD
DECLARE FUNCTION KillTimer LIB "USER32.DLL" ALIAS "KillTimer"(BYVAL hwnd AS QUAD, BYVAL id AS QUAD) AS LONG
DECLARE FUNCTION CreateWindowExA LIB "USER32.DLL" ALIAS "CreateWindowExA"(BYVAL exs AS DWORD, BYVAL cls AS QUAD, BYVAL title AS QUAD, BYVAL style AS DWORD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL parent AS QUAD, BYVAL id AS QUAD, BYVAL inst AS QUAD, BYVAL param AS QUAD) AS QUAD
DECLARE FUNCTION DestroyWindow LIB "USER32.DLL" ALIAS "DestroyWindow"(BYVAL hwnd AS QUAD) AS LONG
DECLARE FUNCTION ShowWindow LIB "USER32.DLL" ALIAS "ShowWindow"(BYVAL hwnd AS QUAD, BYVAL cmd AS LONG) AS LONG
DECLARE FUNCTION SetWindowPos LIB "USER32.DLL" ALIAS "SetWindowPos"(BYVAL hwnd AS QUAD, BYVAL after AS QUAD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL cx AS LONG, BYVAL cy AS LONG, BYVAL flags AS DWORD) AS LONG
DECLARE FUNCTION GetDC LIB "USER32.DLL" ALIAS "GetDC"(BYVAL hwnd AS QUAD) AS QUAD
DECLARE FUNCTION ReleaseDC LIB "USER32.DLL" ALIAS "ReleaseDC"(BYVAL hwnd AS QUAD, BYVAL hdc AS QUAD) AS LONG
DECLARE FUNCTION CreateCompatibleDC LIB "GDI32.DLL" ALIAS "CreateCompatibleDC"(BYVAL hdc AS QUAD) AS QUAD
DECLARE FUNCTION DeleteDC LIB "GDI32.DLL" ALIAS "DeleteDC"(BYVAL hdc AS QUAD) AS LONG
DECLARE FUNCTION SelectObject LIB "GDI32.DLL" ALIAS "SelectObject"(BYVAL hdc AS QUAD, BYVAL h AS QUAD) AS QUAD
DECLARE FUNCTION DeleteObject LIB "GDI32.DLL" ALIAS "DeleteObject"(BYVAL h AS QUAD) AS LONG
DECLARE FUNCTION CreateDIBSection LIB "GDI32.DLL" ALIAS "CreateDIBSection"(BYVAL hdc AS QUAD, BYVAL pbmi AS QUAD, BYVAL usage AS DWORD, BYVAL ppvBits AS QUAD, BYVAL hSection AS QUAD, BYVAL offset AS DWORD) AS QUAD
DECLARE FUNCTION UpdateLayeredWindow LIB "USER32.DLL" ALIAS "UpdateLayeredWindow"(BYVAL hwnd AS QUAD, BYVAL hdcDst AS QUAD, BYVAL pptDst AS QUAD, BYVAL psize AS QUAD, BYVAL hdcSrc AS QUAD, BYVAL pptSrc AS QUAD, BYVAL crKey AS DWORD, BYVAL pblend AS QUAD, BYVAL flags AS DWORD) AS LONG
DECLARE FUNCTION CreateFileA LIB "KERNEL32.DLL" ALIAS "CreateFileA"(BYVAL lp AS QUAD, BYVAL access AS DWORD, BYVAL share AS DWORD, BYVAL sec AS QUAD, BYVAL disp AS DWORD, BYVAL flags AS DWORD, BYVAL tmpl AS QUAD) AS QUAD
DECLARE FUNCTION GetFileSize LIB "KERNEL32.DLL" ALIAS "GetFileSize"(BYVAL h AS QUAD, BYVAL hi AS QUAD) AS DWORD
DECLARE FUNCTION ReadFile LIB "KERNEL32.DLL" ALIAS "ReadFile"(BYVAL h AS QUAD, BYVAL buf AS QUAD, BYVAL n AS DWORD, BYVAL got AS QUAD, BYVAL ov AS QUAD) AS LONG
DECLARE FUNCTION CloseHandle LIB "KERNEL32.DLL" ALIAS "CloseHandle"(BYVAL h AS QUAD) AS LONG
DECLARE FUNCTION RtlDecompressBuffer LIB "NTDLL.DLL" ALIAS "RtlDecompressBuffer"(BYVAL fmt AS DWORD, BYVAL dest AS QUAD, BYVAL destSize AS DWORD, BYVAL src AS QUAD, BYVAL srcSize AS DWORD, BYVAL finalSize AS QUAD) AS DWORD

GLOBAL gClsName AS STRING
GLOBAL gClassReg AS LONG
GLOBAL gHwnd AS QUAD
GLOBAL gTimer AS QUAD

GLOBAL gHdcScreen AS QUAD
GLOBAL gHdcMem AS QUAD
GLOBAL gHbm AS QUAD
GLOBAL gOldBmp AS QUAD
GLOBAL gBits AS QUAD

GLOBAL gRaw AS STRING
GLOBAL gFileData AS STRING

GLOBAL gW AS LONG
GLOBAL gH AS LONG
GLOBAL gFrames AS LONG
GLOBAL gFrame AS LONG
GLOBAL gPosX AS LONG
GLOBAL gPosY AS LONG

GLOBAL gPtDst AS STRING
GLOBAL gSzBuf AS STRING
GLOBAL gPtSrc AS STRING
GLOBAL gBlend AS STRING

FUNCTION SpinPaintFrame() AS LONG
    LOCAL p AS QUAD
    LOCAL r AS LONG

    IF gHwnd = 0 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF LEN(gPtDst) = 0 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF

    p = STRPTR(gPtSrc)
    POKE LONG, p, gFrame * gH
    POKE LONG, p + 4, 0

    r = UpdateLayeredWindow(gHwnd, 0, STRPTR(gPtDst), STRPTR(gSzBuf), gHdcMem, STRPTR(gPtSrc), 0, STRPTR(gBlend), 2)
    FUNCTION = r
END FUNCTION

FUNCTION SpinWndProc(BYVAL hWnd AS QUAD, BYVAL uMsg AS DWORD, BYVAL wParam AS QUAD, BYVAL lParam AS QUAD) AS QUAD
    IF uMsg = 275 THEN
        ' WM_TIMER: advance one frame and repaint the layered window
        IF gFrames > 1 THEN
            gFrame = gFrame + 1
            IF gFrame >= gFrames THEN gFrame = 0
        END IF
        SpinPaintFrame
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF uMsg = 15 THEN
        ' WM_PAINT: layered window content is supplied by UpdateLayeredWindow
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF uMsg = 20 THEN
        ' WM_ERASEBKGND
        FUNCTION = 1
        EXIT FUNCTION
    END IF
    FUNCTION = DefWindowProcA(hWnd, uMsg, wParam, lParam)
END FUNCTION

SUB SpinCleanup()
    IF gHwnd <> 0 THEN
        IF gTimer <> 0 THEN
            KillTimer gHwnd, 1
            gTimer = 0
        END IF
        DestroyWindow gHwnd
        gHwnd = 0
    END IF
    gTimer = 0

    IF gHdcMem <> 0 THEN
        IF gOldBmp <> 0 THEN
            SelectObject gHdcMem, gOldBmp
            gOldBmp = 0
        END IF
    END IF
    IF gHbm <> 0 THEN
        DeleteObject gHbm
        gHbm = 0
    END IF
    IF gHdcMem <> 0 THEN
        DeleteDC gHdcMem
        gHdcMem = 0
    END IF
    IF gHdcScreen <> 0 THEN
        ReleaseDC 0, gHdcScreen
        gHdcScreen = 0
    END IF

    gBits = 0
    gRaw = ""
    gFileData = ""

    gW = 0
    gH = 0
    gFrames = 0
    gFrame = 0
    gPosX = 0
    gPosY = 0
    gPtDst = ""
    gSzBuf = ""
    gPtSrc = ""
    gBlend = ""
END SUB

SUB ZSPINNERCLOSE()
    SpinCleanup
END SUB

FUNCTION ZSPINNERINIT(BYVAL hParent AS QUAD, BYVAL pszFile AS STRING, BYVAL flags AS LONG) AS LONG
    LOCAL pathCopy AS STRING
    LOCAL hFile AS QUAD
    LOCAL fsz AS DWORD
    LOCAL got AS DWORD
    LOCAL w AS LONG
    LOCAL h AS LONG
    LOCAL frames AS LONG
    LOCAL pixels AS LONG
    LOCAL totalBytes AS LONG
    LOCAL fin AS DWORD
    LOCAL rc AS DWORD
    LOCAL p AS QUAD
    LOCAL src AS QUAD
    LOCAL dst AS QUAD
    LOCAL i AS LONG
    LOCAL a AS LONG
    LOCAL b AS LONG
    LOCAL gg AS LONG
    LOCAL rr AS LONG

    LOCAL pr AS STRING
    LOCAL pl AS LONG
    LOCAL pt AS LONG
    LOCAL pw AS LONG
    LOCAL ph AS LONG
    LOCAL x AS LONG
    LOCAL y AS LONG

    LOCAL bmi AS STRING
    LOCAL pb AS QUAD

    LOCAL wc AS STRING
    LOCAL wp AS QUAD
    LOCAL hInst AS QUAD
    LOCAL hCur AS QUAD
    LOCAL reg AS DWORD
    LOCAL hwnd AS QUAD
    LOCAL timerId AS QUAD

    ' Any previous spinner is closed first so repeated init is deterministic.
    SpinCleanup

    pathCopy = pszFile
    IF LEN(pathCopy) = 0 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF

    ' ---- read the .ski file ----
    hFile = CreateFileA(STRPTR(pathCopy), &H80000000, 1, 0, 3, &H80, 0)
    IF hFile = 0 OR hFile = -1 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    fsz = GetFileSize(hFile, 0)
    IF fsz <= 8 OR fsz > 67108864 THEN
        CloseHandle hFile
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    gFileData = SPACE$(fsz)
    got = 0
    IF ReadFile(hFile, STRPTR(gFileData), fsz, VARPTR(got), 0) = 0 THEN
        CloseHandle hFile
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    CloseHandle hFile
    IF got <> fsz THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF

    ' ---- parse 8-byte header: width, height, version (all little endian) ----
    p = STRPTR(gFileData)
    w = PEEK(BYTE, p) + PEEK(BYTE, p + 1) * 256
    h = PEEK(BYTE, p + 2) + PEEK(BYTE, p + 3) * 256
    IF w < 1 OR h < 1 OR w > 8192 OR h > 8192 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF w < h THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF (w MOD h) <> 0 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    frames = w \ h
    IF frames < 1 OR frames > 10000 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    pixels = w * h
    IF pixels > 16777216 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    totalBytes = pixels * 4

    ' ---- LZNT1 decompress payload (format 2) ----
    gRaw = SPACE$(totalBytes)
    fin = 0
    rc = RtlDecompressBuffer(2, STRPTR(gRaw), totalBytes, p + 8, fsz - 8, VARPTR(fin))
    IF rc <> 0 OR fin <> totalBytes THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF

    ' ---- create top-down 32bpp DIB and convert straight BGRA to premultiplied ----
    bmi = SPACE$(40)
    pb = VARPTR(bmi)
    POKE LONG, pb + 0, 40
    POKE LONG, pb + 4, w
    POKE LONG, pb + 8, -h
    POKE BYTE, pb + 12, 1
    POKE BYTE, pb + 13, 0
    POKE BYTE, pb + 14, 32
    POKE BYTE, pb + 15, 0
    POKE LONG, pb + 16, 0
    POKE LONG, pb + 20, 0
    POKE LONG, pb + 24, 0
    POKE LONG, pb + 28, 0
    POKE LONG, pb + 32, 0
    POKE LONG, pb + 36, 0

    gHdcScreen = GetDC(0)
    IF gHdcScreen = 0 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    gHdcMem = CreateCompatibleDC(gHdcScreen)
    IF gHdcMem = 0 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    gHbm = CreateDIBSection(gHdcScreen, pb, 0, VARPTR(gBits), 0, 0)
    IF gHbm = 0 OR gBits = 0 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    gOldBmp = SelectObject(gHdcMem, gHbm)

    src = STRPTR(gRaw)
    dst = gBits
    FOR i = 0 TO totalBytes - 1 STEP 4
        b = PEEK(BYTE, src + i)
        gg = PEEK(BYTE, src + i + 1)
        rr = PEEK(BYTE, src + i + 2)
        a = PEEK(BYTE, src + i + 3)
        POKE BYTE, dst + i, (b * a + 127) \ 255
        POKE BYTE, dst + i + 1, (gg * a + 127) \ 255
        POKE BYTE, dst + i + 2, (rr * a + 127) \ 255
        POKE BYTE, dst + i + 3, a
    NEXT i

    gW = w
    gH = h
    gFrames = frames
    gFrame = 0

    ' ---- compute centered position using parent window rect or full screen ----
    ' Matches the original SLL exactly: center via separate integer halves:
    ' parentLeft + parentWidth \ 2 - frameSize \ 2.
    pl = 0
    pt = 0
    pw = 0
    ph = 0
    IF hParent <> 0 THEN
        pr = SPACE$(16)
        IF GetWindowRect(hParent, STRPTR(pr)) <> 0 THEN
            pl = PEEK(LONG, STRPTR(pr) + 0)
            pt = PEEK(LONG, STRPTR(pr) + 4)
            pw = PEEK(LONG, STRPTR(pr) + 8) - pl
            ph = PEEK(LONG, STRPTR(pr) + 12) - pt
        END IF
    END IF
    IF pw <= 0 OR ph <= 0 THEN
        pl = 0
        pt = 0
        pw = GetSystemMetrics(0)
        ph = GetSystemMetrics(1)
    END IF

    x = pl + (pw \ 2) - (h \ 2)
    y = pt + (ph \ 2) - (h \ 2)
    gPosX = x
    gPosY = y

    ' ---- register the ZSPINNER window class once ----
    IF gClassReg = 0 THEN
        IF LEN(gClsName) = 0 THEN gClsName = "ZSPINNER"
        wc = SPACE$(80)
        wp = VARPTR(wc)
        POKE LONG, wp + 0, 80
        POKE LONG, wp + 4, 8
        POKE QUAD, wp + 8, CODEPTR(SpinWndProc)
        POKE LONG, wp + 16, 0
        POKE LONG, wp + 20, 0
        hInst = GetModuleHandleA(0)
        POKE QUAD, wp + 24, hInst
        POKE QUAD, wp + 32, 0
        hCur = LoadCursorA(0, 32512)
        POKE QUAD, wp + 40, hCur
        POKE QUAD, wp + 48, 0
        POKE QUAD, wp + 56, 0
        POKE QUAD, wp + 64, STRPTR(gClsName)
        POKE QUAD, wp + 72, 0
        reg = RegisterClassExA(wp)
        IF reg = 0 THEN
            SpinCleanup
            FUNCTION = 0
            EXIT FUNCTION
        END IF
        gClassReg = 1
    END IF
    hInst = GetModuleHandleA(0)

    ' ---- create the layered popup window (initially hidden) ----
    hwnd = CreateWindowExA(&H80088, STRPTR(gClsName), STRPTR(gClsName), &H84000000, x, y, h, h, 0, 0, hInst, 0)
    IF hwnd = 0 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    gHwnd = hwnd

    ' ---- buffers for UpdateLayeredWindow ----
    gPtDst = SPACE$(8)
    POKE LONG, STRPTR(gPtDst) + 0, x
    POKE LONG, STRPTR(gPtDst) + 4, y
    gSzBuf = SPACE$(8)
    POKE LONG, STRPTR(gSzBuf) + 0, h
    POKE LONG, STRPTR(gSzBuf) + 4, h
    gPtSrc = SPACE$(8)
    POKE LONG, STRPTR(gPtSrc) + 0, 0
    POKE LONG, STRPTR(gPtSrc) + 4, 0
    gBlend = SPACE$(4)
    POKE BYTE, STRPTR(gBlend) + 0, 0
    POKE BYTE, STRPTR(gBlend) + 1, 0
    POKE BYTE, STRPTR(gBlend) + 2, 255
    POKE BYTE, STRPTR(gBlend) + 3, 1

    ' First frame is prepared before the window becomes visible.
    IF SpinPaintFrame() = 0 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    ShowWindow gHwnd, 4
    SetWindowPos gHwnd, -1, x, y, h, h, &H0010
    SpinPaintFrame
    timerId = SetTimer(gHwnd, 1, 75, 0)
    IF timerId = 0 THEN
        SpinCleanup
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    gTimer = timerId

    FUNCTION = 1
END FUNCTION
