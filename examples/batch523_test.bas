#COMPILE EXE
#DIM ALL

' batch 523 self-check: RMChart 64-bit clean-room DLL (rmchart\RMCHART.dll).
' Compiles unchanged PowerBASIC code against the original rmchart.inc and
' checks the 186-export DLL at runtime: version 4.12, chart creation, region,
' grid, data axis, label axis, bar series and PNG export.
#INCLUDE "..\rmchart\rmchart.inc"

DECLARE FUNCTION GetStdHandle523 LIB "KERNEL32.DLL" ALIAS "GetStdHandle" (BYVAL nStdHandle AS DWORD) AS LONG
DECLARE FUNCTION AttachConsole523 LIB "KERNEL32.DLL" ALIAS "AttachConsole" (BYVAL dwProcessId AS DWORD) AS LONG
DECLARE FUNCTION AllocConsole523 LIB "KERNEL32.DLL" ALIAS "AllocConsole" () AS LONG
DECLARE FUNCTION WriteFile523 LIB "KERNEL32.DLL" ALIAS "WriteFile" (BYVAL hFile AS LONG, lpBuffer AS ANY, BYVAL nBytesToWrite AS DWORD, lpBytesWritten AS DWORD, BYVAL lpOverlapped AS LONG) AS LONG

SUB ConPrint(BYVAL s AS STRING)
    LOCAL h AS LONG
    LOCAL n AS DWORD
    h = GetStdHandle523(-11)
    IF h = 0 THEN
        IF AttachConsole523(-1) = 0 THEN AllocConsole523
        h = GetStdHandle523(-11)
    END IF
    IF h <> 0 THEN WriteFile523 h, BYVAL STRPTR(s), LEN(s), n, 0
END SUB

FUNCTION PBMAIN() AS LONG
    LOCAL fails AS LONG
    LOCAL ver AS DOUBLE
    LOCAL rc AS LONG
    LOCAL ID AS LONG
    LOCAL T AS tRMC_REGION
    LOCAL G AS tRMC_GRID
    LOCAL DA AS tRMC_DATAAXIS
    LOCAL LA AS tRMC_LABELAXIS
    LOCAL B AS tRMC_BARSERIES
    LOCAL vals(0 TO 4) AS DOUBLE

    ID = 523
    vals(0) = 10
    vals(1) = 20
    vals(2) = 30
    vals(3) = 40
    vals(4) = 50

    ver = RMC_GetVersion()
    IF ver < 4.11 OR ver > 4.13 THEN fails = fails + 1

    rc = RMC_CreateChartOnDC(0, ID, 0, 0, 320, 240)
    IF rc <> 0 THEN fails = fails + 2
    T.nLeft = 0
    T.nTop = 0
    T.nWidth = 320
    T.nHeight = 240
    rc = RMC_AddRegionI(ID, T)
    IF rc <> 0 THEN fails = fails + 4
    G.nGridBackColor = &HFFFFFF
    G.nAsGradient = 0
    G.nBiColor = &HFFFFFF
    G.nLeft = 40
    G.nTop = 20
    G.nWidth = 250
    G.nHeight = 170
    rc = RMC_AddGridI(ID, 1, G)
    IF rc <> 0 THEN fails = fails + 8
    DA.nAlignment = 0
    DA.nMinValue = 0
    DA.nMaxValue = 60
    DA.nTickCount = 5
    DA.nFontsize = 9
    DA.nTextColor = 0
    DA.nLineColor = 0
    DA.nLineStyle = 1
    DA.nDecimalDigits = 0
    DA.nLabelAlignment = 0
    DA.sUnit = ""
    DA.sText = ""
    DA.sLabels = ""
    rc = RMC_AddDataAxisI(ID, 1, DA)
    IF rc <> 0 THEN fails = fails + 16
    LA.nCount = 1
    LA.nTickCount = 5
    LA.nAlignment = 0
    LA.nFontsize = 9
    LA.nTextColor = 0
    LA.nTextAlignment = 0
    LA.nLineColor = 0
    LA.nLineStyle = 1
    LA.sText = "Jan|Feb|Mar|Apr|May"
    rc = RMC_AddLabelAxisI(ID, 1, LA.sText, LA)
    IF rc <> 0 THEN fails = fails + 32
    B.nType = 0
    B.nStyle = 0
    B.nIsLucent = 0
    B.nColor = &H3366CC
    B.nIsHorizontal = 0
    B.nWhichDataAxis = 0
    B.nValueLabelOn = 1
    B.nPointsPerColumn = 0
    B.nHatchMode = 0
    rc = RMC_AddBarSeriesI(ID, 1, vals(0), 5, B)
    IF rc <> 0 THEN fails = fails + 64
    rc = RMC_Draw2File(ID, "batch523_rmchart.png", 320, 240)
    IF rc <> 0 THEN fails = fails + 128
    IF ISFILE("batch523_rmchart.png") = 0 THEN fails = fails + 256

    IF ISFILE("batch523_rmchart.png") <> 0 THEN KILL "batch523_rmchart.png"
    ConPrint "BATCH523=ok FAILURES:" + FORMAT$(fails) + $CRLF
    FUNCTION = fails
END FUNCTION