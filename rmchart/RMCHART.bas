#COMPILE DLL
#EXPORT RMC_AddBarSeries, RMC_AddBarSeriesI, RMC_AddCaption, RMC_AddCaptionI, RMC_AddDataAxis, RMC_AddDataAxisI, RMC_AddGrid, RMC_AddGridI, RMC_AddGridlessSeries, RMC_AddGridlessSeriesI, RMC_AddHighLowSeries, RMC_AddLabelAxis, RMC_AddLabelAxisI, RMC_AddLegend, RMC_AddLegendI, RMC_AddLineSeries
#EXPORT RMC_AddLineSeriesI, RMC_AddRegion, RMC_AddRegionI, RMC_AddToolTips, RMC_AddVolumeBarSeries, RMC_AddXAxis, RMC_AddXAxisI, RMC_AddYAxis, RMC_AddYAxisI, RMC_AddXYSeries, RMC_AddXYSeriesI, RMC_CalcAverage, RMC_CalcTrend, RMC_COBox, RMC_COCircle, RMC_CODash
#EXPORT RMC_CODelete, RMC_COGetTextWH, RMC_COImage, RMC_COLine, RMC_COPolygon, RMC_COSymbol, RMC_COText, RMC_COVisible, RMC_CreateChart, RMC_CreateChartI, RMC_CreateChartFromFile, RMC_CreateChartOnDC, RMC_CreateChartOnDCI, RMC_CreateChartFromFileOnDC, RMC_CreateChartOnDC_PB8, RMC_CreateChartOnDCI_PB8
#EXPORT RMC_CreateChartFromFileOnDC_PB8, RMC_DeleteChart, RMC_Draw, RMC_Draw2Clipboard, RMC_Draw2File, RMC_Draw2Printer, RMC_GetChartsizeFromFile, RMC_GetCtrlLeft, RMC_GetCtrlTop, RMC_GetCtrlWidth, RMC_GetCtrlHeight, RMC_GetData, RMC_GetDataCount, RMC_GetDataLocation, RMC_GetDataLocationXY, RMC_GetSeriesDataRange
#EXPORT RMC_GetVersion, RMC_GetGridLocation, RMC_GetImageSizeFromFile, RMC_GetINFO, RMC_GetINFOXY, RMC_Magnifier, RMC_Paint, RMC_ReadDataFromFile, RMC_ReadStringFromFile, RMC_Reset, RMC_RND, RMC_SaveBMP, RMC_SetCaptionText, RMC_SetCaptionBGColor, RMC_SetCaptionTextColor, RMC_SetCaptionFontSize
#EXPORT RMC_SetCaptionFontBold, RMC_SetCtrlBGColor, RMC_SetCtrlBGImage, RMC_SetCtrlFont, RMC_SetCtrlPos, RMC_SetCtrlSize, RMC_SetCtrlStyle, RMC_SetCustomToolTipText, RMC_SetDAXAlignment, RMC_SetDAXDecimalDigits, RMC_SetDAXFontSize, RMC_SetDAXLabelAlignment, RMC_SetDAXLabels, RMC_SetDAXLineColor, RMC_SetDAXLineStyle, RMC_SetDAXMaxValue
#EXPORT RMC_SetDAXMinValue, RMC_SetDAXText, RMC_SetDAXTextColor, RMC_SetDAXTickcount, RMC_SetDAXUnit, RMC_SetGridBGColor, RMC_SetGridBiColor, RMC_SetGridGradient, RMC_SetGridMargin, RMC_SetHelpingGrid, RMC_SetLAXAlignment, RMC_SetLAXCount, RMC_SetLAXFontSize, RMC_SetLAXLabelAlignment, RMC_SetLAXLabels, RMC_SetLAXLabelsFile
#EXPORT RMC_SetLAXLabelsRange, RMC_SetLAXLineColor, RMC_SetLAXLineStyle, RMC_SetLAXText, RMC_SetLAXTextColor, RMC_SetLAXTickCount, RMC_SetLegendAlignment, RMC_SetLegendBGColor, RMC_SetLegendFontBold, RMC_SetLegendFontSize, RMC_SetLegendHide, RMC_SetLegendStyle, RMC_SetLegendText, RMC_SetLegendTextColor, RMC_SetRegionFooter, RMC_SetRegionMargin
#EXPORT RMC_SetRegionBorder, RMC_SetRMCFile, RMC_SetSeriesColor, RMC_SetSeriesExplodeMode, RMC_SetSeriesData, RMC_SetSeriesDataAxis, RMC_SetSeriesDataFile, RMC_SetSeriesDataRange, RMC_SetSeriesHatchMode, RMC_SetSeriesHide, RMC_SetSeriesHighLowColor, RMC_SetSeriesLinestyle, RMC_SetSeriesLucent, RMC_SetSeriesPPColumn, RMC_SetSeriesPPColumnArray, RMC_SetSeriesSingleData
#EXPORT RMC_SetSeriesStartAngle, RMC_SetSeriesStyle, RMC_SetSeriesSymbol, RMC_SetSeriesValuelabel, RMC_SetSeriesVertical, RMC_SetSeriesXAxis, RMC_SetSeriesYAxis, RMC_SetSingleBarColors, RMC_SetToolTipWidth, RMC_SetWatermark, RMC_SetXAXAlignment, RMC_SetYAXAlignment, RMC_SetXAXDecimalDigits, RMC_SetYAXDecimalDigits, RMC_SetXAXFontSize, RMC_SetYAXFontSize
#EXPORT RMC_SetXAXLabels, RMC_SetYAXLabels, RMC_SetXAXLabelAlignment, RMC_SetYAXLabelAlignment, RMC_SetXAXLineColor, RMC_SetYAXLineColor, RMC_SetXAXLineStyle, RMC_SetYAXLineStyle, RMC_SetXAXMaxValue, RMC_SetYAXMaxValue, RMC_SetXAXMinValue, RMC_SetYAXMinValue, RMC_SetXAXText, RMC_SetYAXText, RMC_SetXAXTextColor, RMC_SetYAXTextColor
#EXPORT RMC_SetXAXTickcount, RMC_SetYAXTickcount, RMC_SetXAXUnit, RMC_SetYAXUnit, RMC_ShowToolTips, RMC_Split, RMC_Split2Double, RMC_Split2Long, RMC_WriteRMCFile, RMC_Zoom

' ---------------------------------------------------------------------------
' RMChart64 clean-room compatibility DLL (prototype)
' Public API layout follows the published rmchart.inc contract.
' Rendering uses Windows GDI+ / GDI only; no code or data from rmchart.dll.
' ---------------------------------------------------------------------------

TYPE tRMC_CHART
    nTop            AS LONG
    nLeft           AS LONG
    nWidth          AS LONG
    nHeight         AS LONG
    nBackColor      AS LONG
    nCtrlStyle      AS LONG
    nExportOnly     AS LONG
    sBgImage        AS ASCIIZ * 100
    sFontName       AS ASCIIZ * 50
    nToolTipWidth   AS LONG
    nBitmapBKColor  AS LONG
END TYPE

TYPE tRMC_REGION
    nTop        AS LONG
    nLeft       AS LONG
    nWidth      AS LONG
    nHeight     AS LONG
    sFooter     AS ASCIIZ * 200
    nShowBorder AS LONG
END TYPE

TYPE tRMC_CAPTION
    nBackColor  AS LONG
    nTextColor  AS LONG
    nFontSize   AS LONG
    nIsBold     AS LONG
    sText       AS ASCIZ * 200
END TYPE

TYPE tRMC_LEGEND
    nLegendAlign     AS LONG
    nLegendBackColor AS LONG
    nLegendStyle     AS LONG
    nLegendTextColor AS LONG
    nLegendFontSize  AS LONG
    nLegendIsBold    AS LONG
END TYPE

TYPE tRMC_GRIDLESSSERIES
    nStyle              AS LONG
    nPieAlignment       AS LONG
    nExplodemode        AS LONG
    nIsLucent           AS LONG
    nValueLabelOn       AS LONG
    nHatchMode          AS LONG
    nStartAngle         AS LONG
END TYPE

TYPE tRMC_BARSERIES
    nType               AS LONG
    nStyle              AS LONG
    nIsLucent           AS LONG
    nColor              AS LONG
    nIsHorizontal       AS LONG
    nWhichDataAxis      AS LONG
    nValueLabelOn       AS LONG
    nPointsPerColumn    AS LONG
    nHatchMode          AS LONG
END TYPE

TYPE tRMC_LINESERIES
    nType               AS LONG
    nStyle              AS LONG
    nLineStyle          AS LONG
    nIsLucent           AS LONG
    nColor              AS LONG
    nSeriesSymbol       AS LONG
    nWhichDataAxis      AS LONG
    nValueLabelOn       AS LONG
    nHatchMode          AS LONG
END TYPE

TYPE tRMC_GRID
    nGridBackColor AS LONG
    nAsGradient    AS LONG
    nBiColor       AS LONG
    nLeft          AS LONG
    nTop           AS LONG
    nWidth         AS LONG
    nHeight        AS LONG
END TYPE

TYPE tRMC_DATAAXIS
    nAlignment      AS LONG
    nMinValue       AS DOUBLE
    nMaxValue       AS DOUBLE
    nTickCount      AS LONG
    nFontsize       AS LONG
    nTextColor      AS LONG
    nLineColor      AS LONG
    nLineStyle      AS LONG
    nDecimalDigits  AS LONG
    nLabelAlignment AS LONG
    sUnit           AS ASCIZ * 16
    sText           AS ASCIZ * 100
    sLabels         AS ASCIZ * 500
END TYPE

TYPE tRMC_LABELAXIS
    nCount          AS LONG
    nTickCount      AS LONG
    nAlignment      AS LONG
    nFontsize       AS LONG
    nTextColor      AS LONG
    nTextAlignment  AS LONG
    nLineColor      AS LONG
    nLineStyle      AS LONG
    sText           AS ASCIZ * 100
END TYPE

TYPE GdiplusStartupInput
    GdiplusVersion AS DWORD
    DebugEventCallback AS QUAD
    SuppressBackgroundThread AS LONG
    SuppressExternalCodecs AS LONG
END TYPE

TYPE RMCGUID
    Data1 AS DWORD
    Data2 AS WORD
    Data3 AS WORD
    D0 AS BYTE
    D1 AS BYTE
    D2 AS BYTE
    D3 AS BYTE
    D4 AS BYTE
    D5 AS BYTE
    D6 AS BYTE
    D7 AS BYTE
END TYPE

TYPE RMCPOINT
    x AS LONG
    y AS LONG
END TYPE

TYPE RMCRECTF
    x AS SINGLE
    y AS SINGLE
    w AS SINGLE
    h AS SINGLE
END TYPE

TYPE RMC_RECTL
    l AS LONG
    t AS LONG
    r AS LONG
    b AS LONG
END TYPE

TYPE RMC_SIZEL
    cx AS LONG
    cy AS LONG
END TYPE

TYPE tRMC_INFO
    nXPos        AS LONG
    nYPos        AS LONG
    nXMove       AS LONG
    nYMove       AS LONG
    nRegionIndex AS LONG
    nRLeft       AS LONG
    nRTop        AS LONG
    nRRight      AS LONG
    nRBottom     AS LONG
    nSeriesIndex AS LONG
    nDataIndex   AS LONG
    nChartType   AS LONG
    nSLeft       AS LONG
    nSTop        AS LONG
    nSRight      AS LONG
    nSBottom     AS LONG
    nSTop2       AS LONG
    nSBottom2    AS LONG
    nGLeft       AS LONG
    nGTop        AS LONG
    nGRight      AS LONG
    nGBottom     AS LONG
    nGCol        AS LONG
    nGRow        AS LONG
    nData1       AS DOUBLE
    nData2       AS DOUBLE
    nData3       AS DOUBLE
    nData4       AS DOUBLE
    nVirtData1   AS DOUBLE
    nVirtData2   AS DOUBLE
    nVirtData3   AS DOUBLE
    nVirtData4   AS DOUBLE
END TYPE

TYPE tRMC_XYAXIS
    nAlignment      AS LONG
    nMinValue       AS DOUBLE
    nMaxValue       AS DOUBLE
    nTickCount      AS LONG
    nFontsize       AS LONG
    nTextColor      AS LONG
    nLineColor      AS LONG
    nLineStyle      AS LONG
    nDecimalDigits  AS LONG
    nLabelAlignment AS LONG
    sUnit           AS ASCIZ * 16
    sText           AS ASCIZ * 100
    sLabels         AS ASCIZ * 500
END TYPE

TYPE tRMC_XYSERIES
    nColor              AS LONG
    nStyle              AS LONG
    nLineStyle          AS LONG
    nSeriesSymbol       AS LONG
    nWhichXAxis         AS LONG
    nWhichYAxis         AS LONG
    nValueLabelOn       AS LONG
END TYPE

TYPE RMC_BITMAPINFOHEADER
    biSize AS DWORD
    biWidth AS LONG
    biHeight AS LONG
    biPlanes AS WORD
    biBitCount AS WORD
    biCompression AS DWORD
    biSizeImage AS DWORD
    biXPelsPerMeter AS LONG
    biYPelsPerMeter AS LONG
    biClrUsed AS DWORD
    biClrImportant AS DWORD
END TYPE

DECLARE FUNCTION GdiplusStartup LIB "gdiplus.dll" ALIAS "GdiplusStartup" (token AS QUAD, gsi AS GdiplusStartupInput, BYVAL output AS QUAD) AS LONG
DECLARE SUB GdiplusShutdown LIB "gdiplus.dll" ALIAS "GdiplusShutdown" (BYVAL token AS QUAD)
DECLARE FUNCTION GdipCreateBitmapFromScan0 LIB "gdiplus.dll" ALIAS "GdipCreateBitmapFromScan0" (BYVAL w AS LONG, BYVAL h AS LONG, BYVAL stride AS LONG, BYVAL fmt AS LONG, BYVAL scan0 AS QUAD, bitmap AS QUAD) AS LONG
DECLARE FUNCTION GdipGetImageGraphicsContext LIB "gdiplus.dll" ALIAS "GdipGetImageGraphicsContext" (BYVAL bitmap AS QUAD, graphics AS QUAD) AS LONG
DECLARE FUNCTION GdipGraphicsClear LIB "gdiplus.dll" ALIAS "GdipGraphicsClear" (BYVAL graphics AS QUAD, BYVAL color AS DWORD) AS LONG
DECLARE FUNCTION GdipCreateSolidFill LIB "gdiplus.dll" ALIAS "GdipCreateSolidFill" (BYVAL color AS DWORD, brush AS QUAD) AS LONG
DECLARE FUNCTION GdipCreatePen1 LIB "gdiplus.dll" ALIAS "GdipCreatePen1" (BYVAL color AS DWORD, BYVAL width AS SINGLE, BYVAL unit AS LONG, pen AS QUAD) AS LONG
DECLARE FUNCTION GdipDeletePen LIB "gdiplus.dll" ALIAS "GdipDeletePen" (BYVAL pen AS QUAD) AS LONG
DECLARE FUNCTION GdipFillPie LIB "gdiplus.dll" ALIAS "GdipFillPie" (BYVAL graphics AS QUAD, BYVAL brush AS QUAD, BYVAL x AS SINGLE, BYVAL y AS SINGLE, BYVAL w AS SINGLE, BYVAL h AS SINGLE, BYVAL startAngle AS SINGLE, BYVAL sweepAngle AS SINGLE) AS LONG
DECLARE FUNCTION GdipFillEllipse LIB "gdiplus.dll" ALIAS "GdipFillEllipse" (BYVAL graphics AS QUAD, BYVAL brush AS QUAD, BYVAL x AS SINGLE, BYVAL y AS SINGLE, BYVAL w AS SINGLE, BYVAL h AS SINGLE) AS LONG
DECLARE FUNCTION GdipFillRectangle LIB "gdiplus.dll" ALIAS "GdipFillRectangle" (BYVAL graphics AS QUAD, BYVAL brush AS QUAD, BYVAL x AS SINGLE, BYVAL y AS SINGLE, BYVAL w AS SINGLE, BYVAL h AS SINGLE) AS LONG
DECLARE FUNCTION GdipDrawRectangle LIB "gdiplus.dll" ALIAS "GdipDrawRectangle" (BYVAL graphics AS QUAD, BYVAL pen AS QUAD, BYVAL x AS SINGLE, BYVAL y AS SINGLE, BYVAL w AS SINGLE, BYVAL h AS SINGLE) AS LONG
DECLARE FUNCTION GdipDrawLine LIB "gdiplus.dll" ALIAS "GdipDrawLine" (BYVAL graphics AS QUAD, BYVAL pen AS QUAD, BYVAL x1 AS SINGLE, BYVAL y1 AS SINGLE, BYVAL x2 AS SINGLE, BYVAL y2 AS SINGLE) AS LONG
DECLARE FUNCTION GdipCreateHBITMAPFromBitmap LIB "gdiplus.dll" ALIAS "GdipCreateHBITMAPFromBitmap" (BYVAL bitmap AS QUAD, hbm AS QUAD, BYVAL background AS DWORD) AS LONG
DECLARE FUNCTION GdipCreateBitmapFromHBITMAP LIB "gdiplus.dll" ALIAS "GdipCreateBitmapFromHBITMAP" (BYVAL hbm AS QUAD, BYVAL hpal AS QUAD, bitmap AS QUAD) AS LONG
DECLARE FUNCTION GdipSaveImageToFile LIB "gdiplus.dll" ALIAS "GdipSaveImageToFile" (BYVAL image AS QUAD, BYVAL filename AS QUAD, BYREF clsid AS RMCGUID, BYVAL encoderParams AS QUAD) AS LONG
DECLARE FUNCTION GdipDeleteBrush LIB "gdiplus.dll" ALIAS "GdipDeleteBrush" (BYVAL brush AS QUAD) AS LONG
DECLARE FUNCTION GdipDeleteGraphics LIB "gdiplus.dll" ALIAS "GdipDeleteGraphics" (BYVAL graphics AS QUAD) AS LONG
DECLARE FUNCTION GdipDisposeImage LIB "gdiplus.dll" ALIAS "GdipDisposeImage" (BYVAL bitmap AS QUAD) AS LONG
DECLARE FUNCTION GdipLoadImageFromFile LIB "gdiplus.dll" ALIAS "GdipLoadImageFromFile" (BYVAL filename AS QUAD, image AS QUAD) AS LONG
DECLARE FUNCTION GdipDrawImageRectI LIB "gdiplus.dll" ALIAS "GdipDrawImageRectI" (BYVAL graphics AS QUAD, BYVAL image AS QUAD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG) AS LONG
DECLARE FUNCTION GdipGetImageWidth LIB "gdiplus.dll" ALIAS "GdipGetImageWidth" (BYVAL image AS QUAD, width AS LONG) AS LONG
DECLARE FUNCTION GdipGetImageHeight LIB "gdiplus.dll" ALIAS "GdipGetImageHeight" (BYVAL image AS QUAD, height AS LONG) AS LONG
DECLARE FUNCTION GdipFillPolygon LIB "gdiplus.dll" ALIAS "GdipFillPolygonI" (BYVAL graphics AS QUAD, BYVAL brush AS QUAD, BYVAL points AS QUAD, BYVAL count AS LONG, BYVAL fillMode AS LONG) AS LONG
DECLARE FUNCTION GdipCreateFontFamilyFromName LIB "gdiplus.dll" ALIAS "GdipCreateFontFamilyFromName" (BYVAL name AS QUAD, BYVAL fontCollection AS QUAD, family AS QUAD) AS LONG
DECLARE FUNCTION GdipCreateFont LIB "gdiplus.dll" ALIAS "GdipCreateFont" (BYVAL family AS QUAD, BYVAL emSize AS SINGLE, BYVAL style AS LONG, BYVAL unit AS LONG, font AS QUAD) AS LONG
DECLARE FUNCTION GdipCreateStringFormat LIB "gdiplus.dll" ALIAS "GdipCreateStringFormat" (BYVAL formatAttributes AS LONG, BYVAL language AS LONG, format AS QUAD) AS LONG
DECLARE FUNCTION GdipSetStringFormatAlign LIB "gdiplus.dll" ALIAS "GdipSetStringFormatAlign" (BYVAL format AS QUAD, BYVAL align AS LONG) AS LONG
DECLARE FUNCTION GdipSetStringFormatLineAlign LIB "gdiplus.dll" ALIAS "GdipSetStringFormatLineAlign" (BYVAL format AS QUAD, BYVAL align AS LONG) AS LONG
DECLARE FUNCTION GdipDrawString LIB "gdiplus.dll" ALIAS "GdipDrawString" (BYVAL graphics AS QUAD, BYVAL str AS QUAD, BYVAL length AS LONG, BYVAL font AS QUAD, layoutRect AS RMCRECTF, BYVAL format AS QUAD, BYVAL brush AS QUAD) AS LONG
DECLARE FUNCTION GdipDeleteFont LIB "gdiplus.dll" ALIAS "GdipDeleteFont" (BYVAL font AS QUAD) AS LONG
DECLARE FUNCTION GdipDeleteFontFamily LIB "gdiplus.dll" ALIAS "GdipDeleteFontFamily" (BYVAL family AS QUAD) AS LONG
DECLARE FUNCTION GdipDeleteStringFormat LIB "gdiplus.dll" ALIAS "GdipDeleteStringFormat" (BYVAL format AS QUAD) AS LONG
DECLARE FUNCTION GdipCreateLineBrush LIB "gdiplus.dll" ALIAS "GdipCreateLineBrushI" (point1 AS RMCPOINT, point2 AS RMCPOINT, BYVAL color1 AS DWORD, BYVAL color2 AS DWORD, BYVAL wrapMode AS LONG, lineGradient AS QUAD) AS LONG

DECLARE FUNCTION GetModuleHandleA LIB "KERNEL32.DLL" ALIAS "GetModuleHandleA" (BYVAL name AS QUAD) AS QUAD
DECLARE FUNCTION MultiByteToWideChar LIB "KERNEL32.DLL" ALIAS "MultiByteToWideChar" (BYVAL CodePage AS DWORD, BYVAL dwFlags AS DWORD, BYVAL lpMultiByteStr AS STRING, BYVAL cbMultiByte AS LONG, BYVAL lpWideCharStr AS QUAD, BYVAL cchWideChar AS LONG) AS LONG
DECLARE FUNCTION CreateWindowExA LIB "USER32.DLL" ALIAS "CreateWindowExA" (BYVAL dwExStyle AS DWORD, BYVAL lpClassName AS STRING, BYVAL lpWindowName AS STRING, BYVAL dwStyle AS DWORD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL hWndParent AS QUAD, BYVAL hMenu AS QUAD, BYVAL hInstance AS QUAD, BYVAL lpParam AS QUAD) AS QUAD
DECLARE FUNCTION SendMessageA LIB "USER32.DLL" ALIAS "SendMessageA" (BYVAL hWnd AS QUAD, BYVAL msg AS DWORD, BYVAL wParam AS QUAD, BYVAL lParam AS QUAD) AS QUAD
DECLARE FUNCTION GetClientRect LIB "USER32.DLL" ALIAS "GetClientRect" (BYVAL hWnd AS QUAD, lpRect AS QUAD) AS LONG
DECLARE FUNCTION MoveWindow LIB "USER32.DLL" ALIAS "MoveWindow" (BYVAL hWnd AS QUAD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL repaint AS LONG) AS LONG
DECLARE FUNCTION CreateCompatibleDC LIB "GDI32.DLL" ALIAS "CreateCompatibleDC" (BYVAL hdc AS QUAD) AS QUAD
DECLARE FUNCTION SelectObject LIB "GDI32.DLL" ALIAS "SelectObject" (BYVAL hdc AS QUAD, BYVAL h AS QUAD) AS QUAD
DECLARE FUNCTION DeleteDC LIB "GDI32.DLL" ALIAS "DeleteDC" (BYVAL hdc AS QUAD) AS LONG
DECLARE FUNCTION DeleteObject LIB "GDI32.DLL" ALIAS "DeleteObject" (BYVAL h AS QUAD) AS LONG
DECLARE FUNCTION SetBkMode LIB "GDI32.DLL" ALIAS "SetBkMode" (BYVAL hdc AS QUAD, BYVAL mode AS LONG) AS LONG
DECLARE FUNCTION SetTextColor LIB "GDI32.DLL" ALIAS "SetTextColor" (BYVAL hdc AS QUAD, BYVAL color AS DWORD) AS DWORD
DECLARE FUNCTION SetTextAlign LIB "GDI32.DLL" ALIAS "SetTextAlign" (BYVAL hdc AS QUAD, BYVAL align AS DWORD) AS DWORD
DECLARE FUNCTION TextOutA LIB "GDI32.DLL" ALIAS "TextOutA" (BYVAL hdc AS QUAD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL s AS STRING, BYVAL c AS LONG) AS LONG
DECLARE FUNCTION CreateFontA LIB "GDI32.DLL" ALIAS "CreateFontA" (BYVAL h AS LONG, BYVAL w AS LONG, BYVAL esc AS LONG, BYVAL orient AS LONG, BYVAL weight AS LONG, BYVAL italic AS LONG, BYVAL underline AS LONG, BYVAL strike AS LONG, BYVAL charset AS LONG, BYVAL outprec AS LONG, BYVAL clipprec AS LONG, BYVAL quality AS LONG, BYVAL pitch AS LONG, BYVAL face AS STRING) AS QUAD
DECLARE FUNCTION CreateSolidBrush LIB "GDI32.DLL" ALIAS "CreateSolidBrush" (BYVAL color AS DWORD) AS QUAD
DECLARE FUNCTION FillRect LIB "USER32.DLL" ALIAS "FillRect" (BYVAL hdc AS QUAD, lpRect AS RMC_RECTL, BYVAL hbr AS QUAD) AS LONG
DECLARE FUNCTION FrameRect LIB "USER32.DLL" ALIAS "FrameRect" (BYVAL hdc AS QUAD, lpRect AS RMC_RECTL, BYVAL hbr AS QUAD) AS LONG
DECLARE FUNCTION GetTextExtentPoint32A LIB "GDI32.DLL" ALIAS "GetTextExtentPoint32A" (BYVAL hdc AS QUAD, s AS STRING, BYVAL c AS LONG, lpSize AS RMC_SIZEL) AS LONG
DECLARE FUNCTION GetDIBits LIB "GDI32.DLL" ALIAS "GetDIBits" (BYVAL hdc AS QUAD, BYVAL hbm AS QUAD, BYVAL start AS DWORD, BYVAL cLines AS DWORD, BYVAL lpvBits AS QUAD, lpbi AS RMC_BITMAPINFOHEADER, BYVAL usage AS DWORD) AS LONG
DECLARE FUNCTION StretchDIBits LIB "GDI32.DLL" ALIAS "StretchDIBits" (BYVAL hdc AS QUAD, BYVAL xDest AS LONG, BYVAL yDest AS LONG, BYVAL wDest AS LONG, BYVAL hDest AS LONG, BYVAL xSrc AS LONG, BYVAL ySrc AS LONG, BYVAL wSrc AS LONG, BYVAL hSrc AS LONG, BYVAL bits AS QUAD, lpbi AS RMC_BITMAPINFOHEADER, BYVAL usage AS DWORD, BYVAL rop AS DWORD) AS LONG
DECLARE FUNCTION DestroyWindow LIB "USER32.DLL" ALIAS "DestroyWindow" (BYVAL hWnd AS QUAD) AS LONG
DECLARE FUNCTION OpenClipboard LIB "USER32.DLL" ALIAS "OpenClipboard" (BYVAL hWnd AS QUAD) AS LONG
DECLARE FUNCTION EmptyClipboard LIB "USER32.DLL" ALIAS "EmptyClipboard" () AS LONG
DECLARE FUNCTION SetClipboardData LIB "USER32.DLL" ALIAS "SetClipboardData" (BYVAL uFormat AS DWORD, BYVAL hMem AS QUAD) AS QUAD
DECLARE FUNCTION CloseClipboard LIB "USER32.DLL" ALIAS "CloseClipboard" () AS LONG

GLOBAL ghChart AS QUAD
GLOBAL ghBitmap AS QUAD
GLOBAL gToken AS QUAD
GLOBAL gCaption AS STRING
GLOBAL gCaptionSize AS LONG
GLOBAL gLegend AS STRING
GLOBAL gLegendSize AS LONG
GLOBAL gLegendColor AS LONG
GLOBAL gLegendBold AS LONG
GLOBAL gFooter AS STRING
GLOBAL gData() AS DOUBLE
GLOBAL gDataCount AS LONG
GLOBAL gColors() AS LONG
GLOBAL gColorCount AS LONG
GLOBAL gChartW AS LONG
GLOBAL gChartH AS LONG
GLOBAL gChartX AS LONG
GLOBAL gChartY AS LONG
GLOBAL gChartFont AS STRING
GLOBAL gStartAngle AS LONG
GLOBAL gSeriesStyle AS LONG
GLOBAL gPiePresent AS LONG
GLOBAL gPieRegion AS LONG

GLOBAL gRegionCount AS LONG
GLOBAL gRgnLeft() AS LONG
GLOBAL gRgnTop() AS LONG
GLOBAL gRgnW() AS LONG
GLOBAL gRgnH() AS LONG
GLOBAL gRgnShowBorder() AS LONG
GLOBAL gRgnFooter() AS STRING
GLOBAL gRgnCapText() AS STRING
GLOBAL gRgnCapColor() AS LONG
GLOBAL gRgnCapSize() AS LONG
GLOBAL gRgnCapBold() AS LONG
GLOBAL gRgnHasGrid() AS LONG
GLOBAL gRgnGridBack() AS LONG
GLOBAL gRgnGridGrad() AS LONG
GLOBAL gRgnGridBi() AS LONG
GLOBAL gRgnGridLeft() AS LONG
GLOBAL gRgnGridTop() AS LONG
GLOBAL gRgnGridW() AS LONG
GLOBAL gRgnGridH() AS LONG
GLOBAL gRgnHasDA() AS LONG
GLOBAL gRgnDAMin() AS DOUBLE
GLOBAL gRgnDAMax() AS DOUBLE
GLOBAL gRgnDATicks() AS LONG
GLOBAL gRgnDAFont() AS LONG
GLOBAL gRgnDATextColor() AS LONG
GLOBAL gRgnDADecimals() AS LONG
GLOBAL gRgnDAAalign() AS LONG
GLOBAL gRgnHasLA() AS LONG
GLOBAL gRgnLAText() AS STRING
GLOBAL gRgnLAFont() AS LONG
GLOBAL gRgnLATextColor() AS LONG
GLOBAL gRgnLAAlign() AS LONG
GLOBAL gRgnSeriesCount() AS LONG

GLOBAL gSerType() AS LONG
GLOBAL gSerBarStyle() AS LONG
GLOBAL gSerLineStyle() AS LONG
GLOBAL gSerSymbol() AS LONG
GLOBAL gSerColor() AS LONG
GLOBAL gSerVLabel() AS LONG
GLOBAL gSerDataCount() AS LONG
GLOBAL gSerData() AS DOUBLE
GLOBAL gSerColors() AS LONG
GLOBAL gSerColorCount() AS LONG
GLOBAL gRgnLegend() AS STRING
GLOBAL gRgnLegendSize() AS LONG
GLOBAL gRgnLegendColor() AS LONG
GLOBAL gRgnLegendBold() AS LONG
GLOBAL gChartStyle AS LONG
GLOBAL gBgImage AS STRING
GLOBAL gLegItemRow() AS LONG
GLOBAL gLegItemX() AS LONG
GLOBAL gLegRowW() AS LONG
GLOBAL gLegRows AS LONG
GLOBAL gPieCx() AS LONG
GLOBAL gPieCy() AS LONG
GLOBAL gPieD() AS LONG
GLOBAL gWMText AS STRING
GLOBAL gWMColor AS LONG
GLOBAL gWMLucent AS LONG
GLOBAL gWMAlign AS LONG
GLOBAL gWMFontSize AS LONG
GLOBAL gCOCount AS LONG
GLOBAL gCOType() AS LONG
GLOBAL gCOX() AS LONG
GLOBAL gCOY() AS LONG
GLOBAL gCOW() AS LONG
GLOBAL gCOH() AS LONG
GLOBAL gCOStyle() AS LONG
GLOBAL gCOBg() AS LONG
GLOBAL gCOLine() AS LONG
GLOBAL gCOTrans() AS LONG
GLOBAL gCOAlign() AS LONG
GLOBAL gCOTextColor() AS LONG
GLOBAL gCOText() AS STRING
GLOBAL gCOPolyN() AS LONG
GLOBAL gCOPolyX() AS LONG
GLOBAL gCOPolyY() AS LONG

GLOBAL gChartBG AS LONG
GLOBAL gChartFile AS STRING
GLOBAL gChartOnDC AS LONG
GLOBAL gToolTipW AS LONG
GLOBAL gToolTipHWND AS QUAD
GLOBAL gZoomMode AS LONG
GLOBAL gMagnifierOn AS LONG
GLOBAL gMagnifierSize AS LONG
GLOBAL gMagnifierColor AS LONG
GLOBAL gMagnifierLineColor AS LONG
GLOBAL gMagnifierTrans AS LONG
GLOBAL gParentDC AS QUAD
GLOBAL gCustomTip() AS STRING
GLOBAL gRgnCapBG() AS LONG
GLOBAL gRgnMarginL() AS LONG
GLOBAL gRgnMarginT() AS LONG
GLOBAL gRgnMarginW() AS LONG
GLOBAL gRgnMarginH() AS LONG
GLOBAL gRgnDALineColor() AS LONG
GLOBAL gRgnDALineStyle() AS LONG
GLOBAL gRgnDAText() AS STRING
GLOBAL gRgnDAUnit() AS STRING
GLOBAL gRgnDALabels() AS STRING
GLOBAL gRgnLACount() AS LONG
GLOBAL gRgnLATick() AS LONG
GLOBAL gRgnLALineColor() AS LONG
GLOBAL gRgnLALineStyle() AS LONG
GLOBAL gRgnLALabelAlign() AS LONG
GLOBAL gRgnLALabels() AS STRING
GLOBAL gRgnLAUnit() AS STRING
GLOBAL gRgnLegendAlign() AS LONG
GLOBAL gRgnLegendBG() AS LONG
GLOBAL gRgnLegendStyle() AS LONG
GLOBAL gRgnLegendHide() AS LONG
GLOBAL gGridHelpSize AS LONG
GLOBAL gGridHelpColor AS LONG
GLOBAL gXAxisAlign() AS LONG
GLOBAL gXAxisMin() AS DOUBLE
GLOBAL gXAxisMax() AS DOUBLE
GLOBAL gXAxisTick() AS LONG
GLOBAL gXAxisFont() AS LONG
GLOBAL gXAxisTextColor() AS LONG
GLOBAL gXAxisLineColor() AS LONG
GLOBAL gXAxisLineStyle() AS LONG
GLOBAL gXAxisDecimals() AS LONG
GLOBAL gXAxisLabelAlign() AS LONG
GLOBAL gXAxisUnit() AS STRING
GLOBAL gXAxisText() AS STRING
GLOBAL gXAxisLabels() AS STRING
GLOBAL gYAxisAlign() AS LONG
GLOBAL gYAxisMin() AS DOUBLE
GLOBAL gYAxisMax() AS DOUBLE
GLOBAL gYAxisTick() AS LONG
GLOBAL gYAxisFont() AS LONG
GLOBAL gYAxisTextColor() AS LONG
GLOBAL gYAxisLineColor() AS LONG
GLOBAL gYAxisLineStyle() AS LONG
GLOBAL gYAxisDecimals() AS LONG
GLOBAL gYAxisLabelAlign() AS LONG
GLOBAL gYAxisUnit() AS STRING
GLOBAL gYAxisText() AS STRING
GLOBAL gYAxisLabels() AS STRING
GLOBAL gSerHide() AS LONG
GLOBAL gSerHatch() AS LONG
GLOBAL gSerLucent() AS LONG
GLOBAL gSerDataAxis() AS LONG
GLOBAL gSerExplode() AS LONG
GLOBAL gSerStartAngle() AS LONG
GLOBAL gSerPPC() AS LONG
GLOBAL gSerPPCCount() AS LONG
GLOBAL gSerPPCVal() AS LONG
GLOBAL gSerFirst() AS LONG
GLOBAL gSerLast() AS LONG
GLOBAL gSerLowColor() AS LONG
GLOBAL gSerHighColor() AS LONG
GLOBAL gSerVertical() AS LONG
GLOBAL gSerXAxis() AS LONG
GLOBAL gSerYAxis() AS LONG
GLOBAL gSerDataFile() AS STRING
GLOBAL gSerXData() AS DOUBLE
GLOBAL gSerXDataCount() AS LONG
GLOBAL gCOVisible() AS LONG
GLOBAL gCOAsSpline() AS LONG
GLOBAL gCOLineWidth() AS LONG
GLOBAL gCOStartCap() AS LONG
GLOBAL gCOEndCap() AS LONG
GLOBAL gCOPointsCount() AS LONG
GLOBAL gParentDC AS QUAD
GLOBAL gTmpStr() AS STRING
GLOBAL gTmpCount AS LONG

FUNCTION RMC_GetVersion() AS DOUBLE
    FUNCTION = 4.12
END FUNCTION

FUNCTION ClampByte(BYVAL v AS LONG) AS LONG
    IF v < 0 THEN
        FUNCTION = 0
    ELSEIF v > 255 THEN
        FUNCTION = 255
    ELSE
        FUNCTION = v
    END IF
END FUNCTION

FUNCTION ColToARGB(BYVAL colorVal AS LONG) AS DWORD
    IF colorVal = 0 THEN
        FUNCTION = &HFF000000
    ELSE
        FUNCTION = &HFF000000 OR (colorVal AND &H00FFFFFF)
    END IF
END FUNCTION

FUNCTION ARGBToColorRef(BYVAL c AS DWORD) AS DWORD
    LOCAL r AS LONG
    LOCAL g AS LONG
    LOCAL b AS LONG
    r = (c AND &H00FF0000) / 65536
    g = (c AND &H0000FF00) / 256
    b = c AND &H000000FF
    FUNCTION = r + g * 256 + b * 65536
END FUNCTION

FUNCTION ShadeColor(BYVAL c AS DWORD, BYVAL delta AS LONG) AS DWORD
    LOCAL r AS LONG
    LOCAL g AS LONG
    LOCAL b AS LONG
    r = ClampByte((c AND &H00FF0000) / 65536 + delta)
    g = ClampByte((c AND &H0000FF00) / 256 + delta)
    b = ClampByte((c AND &H000000FF) + delta)
    FUNCTION = &HFF000000 OR (r * 65536) OR (g * 256) OR b
END FUNCTION

FUNCTION BarPalette(BYVAL idx AS LONG) AS DWORD
    SELECT CASE idx MOD 8
        CASE 0
            FUNCTION = &HFF2E5FA3
        CASE 1
            FUNCTION = &HFF2E8B57
        CASE 2
            FUNCTION = &HFFB22222
        CASE 3
            FUNCTION = &HFFC9A227
        CASE 4
            FUNCTION = &HFF8A9A1F
        CASE 5
            FUNCTION = &HFF4F7E85
        CASE 6
            FUNCTION = &HFF8A2E8A
        CASE ELSE
            FUNCTION = &HFF3A3A3A
    END SELECT
END FUNCTION

FUNCTION SliceColor(BYVAL idx AS LONG, BYVAL colorVal AS LONG) AS DWORD
    IF colorVal <> 0 THEN
        FUNCTION = &HFF000000 OR (colorVal AND &H00FFFFFF)
    ELSE
        SELECT CASE idx
            CASE 1
                FUNCTION = &HFF4CAF50
            CASE 2
                FUNCTION = &HFFE5534B
            CASE 3
                FUNCTION = &HFFE6B422
            CASE ELSE
                FUNCTION = &HFF3C78D8
        END SELECT
    END IF
END FUNCTION

FUNCTION GetToken(BYVAL s AS STRING, BYVAL idx AS LONG, BYVAL sep AS STRING) AS STRING
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL ch AS STRING
    LOCAL workStr AS STRING
    n = 0
    workStr = ""
    FOR i = 1 TO LEN(s)
        ch = MID$(s, i, 1)
        IF ch = sep THEN
            IF n = idx THEN
                FUNCTION = workStr
                EXIT FUNCTION
            END IF
            n = n + 1
            workStr = ""
        ELSE
            workStr = workStr + ch
        END IF
    NEXT i
    IF n = idx THEN FUNCTION = workStr
END FUNCTION

FUNCTION LayoutLegend(BYVAL ri AS LONG, BYVAL availW AS LONG, BYVAL swW AS LONG, BYVAL gap AS LONG, BYVAL charW AS LONG) AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL curX AS LONG
    LOCAL row AS LONG
    LOCAL w AS LONG
    LOCAL s AS STRING
    FOR i = 0 TO 15
        gLegRowW(i) = 0
    NEXT i
    gLegRows = 0
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    n = CountTokens(gRgnLegend(ri), "*")
    IF n > 64 THEN n = 64
    row = 0
    curX = 0
    FOR i = 0 TO n - 1
        s = GetToken(gRgnLegend(ri), i, "*")
        w = swW + LEN(s) * charW + gap
        IF curX > 0 AND curX + w > availW THEN
            row = row + 1
            curX = 0
            IF row > 15 THEN row = 15
        END IF
        gLegItemRow(i) = row
        gLegItemX(i) = curX
        curX = curX + w
        gLegRowW(row) = curX
    NEXT i
    gLegRows = row + 1
    FUNCTION = gLegRows
END FUNCTION

FUNCTION CountTokens(BYVAL s AS STRING, BYVAL sep AS STRING) AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL ch AS STRING
    IF LEN(s) = 0 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    n = 1
    FOR i = 1 TO LEN(s)
        ch = MID$(s, i, 1)
        IF ch = sep THEN n = n + 1
    NEXT i
    FUNCTION = n
END FUNCTION

FUNCTION ReadAsciiz(BYVAL p AS QUAD, BYVAL maxLen AS LONG) AS STRING
    LOCAL i AS LONG
    LOCAL ch AS BYTE
    LOCAL s AS STRING
    s = ""
    IF p = 0 THEN
        FUNCTION = s
        EXIT FUNCTION
    END IF
    FOR i = 0 TO maxLen - 1
        ch = PEEK(BYTE, p + i)
        IF ch = 0 THEN EXIT FOR
        s = s + CHR$(ch)
    NEXT i
    FUNCTION = s
END FUNCTION

SUB DrawGdiText(BYVAL hdc AS QUAD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL s AS STRING, BYVAL pxH AS LONG, BYVAL c AS DWORD, BYVAL bold AS LONG, BYVAL align AS LONG, BYVAL face AS STRING)
    LOCAL hFont AS QUAD
    LOCAL hOldFont AS QUAD
    LOCAL weight AS LONG
    IF LEN(s) = 0 THEN EXIT SUB
    IF pxH < 8 THEN pxH = 8
    weight = 400
    IF bold <> 0 THEN weight = 700
    hFont = CreateFontA(-pxH, 0, 0, 0, weight, 0, 0, 0, 0, 0, 0, 0, 0, face)
    hOldFont = SelectObject(hdc, hFont)
    SetTextColor hdc, ARGBToColorRef(c)
    SetTextAlign hdc, align
    TextOutA hdc, x, y, s, LEN(s)
    SetTextAlign hdc, 0
    SelectObject hdc, hOldFont
    DeleteObject hFont
END SUB

SUB DrawGdiTextBox(BYVAL hdc AS QUAD, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL s AS STRING, BYVAL pxH AS LONG, BYVAL c AS DWORD, BYVAL align AS LONG, BYVAL face AS STRING)
    LOCAL hFont AS QUAD
    LOCAL hOldFont AS QUAD
    LOCAL hWhite AS QUAD
    LOCAL hBorder AS QUAD
    LOCAL sz AS RMC_SIZEL
    LOCAL rc AS RMC_RECTL
    IF LEN(s) = 0 THEN EXIT SUB
    IF pxH < 8 THEN pxH = 8
    hFont = CreateFontA(-pxH, 0, 0, 0, 400, 0, 0, 0, 0, 0, 0, 0, 0, face)
    hOldFont = SelectObject(hdc, hFont)
    sz.cx = 0
    sz.cy = 0
    GetTextExtentPoint32A hdc, s, LEN(s), sz
    rc.t = y - 1
    rc.b = y + sz.cy + 1
    IF align = 2 THEN
        rc.l = x - sz.cx - 3
        rc.r = x + 3
    ELSEIF align = 6 THEN
        rc.l = x - sz.cx / 2 - 3
        rc.r = x + sz.cx / 2 + 3
    ELSE
        rc.l = x - 3
        rc.r = x + sz.cx + 3
    END IF
    hWhite = CreateSolidBrush(&H00FFFFFF)
    FillRect hdc, rc, hWhite
    DeleteObject hWhite
    hBorder = CreateSolidBrush(&H00505050)
    FrameRect hdc, rc, hBorder
    DeleteObject hBorder
    SetBkMode hdc, 1
    SetTextColor hdc, ARGBToColorRef(c)
    SetTextAlign hdc, align
    TextOutA hdc, x, y, s, LEN(s)
    SetTextAlign hdc, 0
    SelectObject hdc, hOldFont
    DeleteObject hFont
END SUB

FUNCTION RegionMaxTick(BYVAL ri AS LONG) AS DOUBLE
    LOCAL si AS LONG
    LOCAL j AS LONG
    LOCAL i AS LONG
    LOCAL v AS DOUBLE
    LOCAL maxVal AS DOUBLE
    LOCAL rawStep AS DOUBLE
    LOCAL st AS LONG
    LOCAL maxTick AS DOUBLE
    maxVal = 0
    FOR j = 0 TO gRgnSeriesCount(ri) - 1
        si = ri * 4 + j
        IF gSerType(si) = 1 OR gSerType(si) = 2 THEN
            FOR i = 0 TO gSerDataCount(si) - 1
                v = gSerData(si * 64 + i)
                IF v > maxVal THEN maxVal = v
            NEXT i
        END IF
    NEXT j
    IF maxVal <= 0 THEN maxVal = 1
    rawStep = maxVal / 8.0
    st = CLNG(rawStep)
    IF st < rawStep THEN st = st + 1
    IF st < 1 THEN st = 1
    maxTick = st * 8.0
    IF maxTick <= maxVal THEN maxTick = maxTick + st
    IF gRgnHasDA(ri) <> 0 THEN
        IF gRgnDAMax(ri) > 0 THEN maxTick = gRgnDAMax(ri)
    END IF
    FUNCTION = maxTick
END FUNCTION

FUNCTION CreateChartState() AS LONG
    LOCAL ri AS LONG
    REDIM gRgnLeft(0 TO 5)
    REDIM gRgnTop(0 TO 5)
    REDIM gRgnW(0 TO 5)
    REDIM gRgnH(0 TO 5)
    REDIM gRgnShowBorder(0 TO 5)
    REDIM gRgnFooter(0 TO 5)
    REDIM gRgnCapText(0 TO 5)
    REDIM gRgnCapColor(0 TO 5)
    REDIM gRgnCapSize(0 TO 5)
    REDIM gRgnCapBold(0 TO 5)
    REDIM gRgnHasGrid(0 TO 5)
    REDIM gRgnGridBack(0 TO 5)
    REDIM gRgnGridGrad(0 TO 5)
    REDIM gRgnGridBi(0 TO 5)
    REDIM gRgnGridLeft(0 TO 5)
    REDIM gRgnGridTop(0 TO 5)
    REDIM gRgnGridW(0 TO 5)
    REDIM gRgnGridH(0 TO 5)
    REDIM gRgnHasDA(0 TO 5)
    REDIM gRgnDAMin(0 TO 5)
    REDIM gRgnDAMax(0 TO 5)
    REDIM gRgnDATicks(0 TO 5)
    REDIM gRgnDAFont(0 TO 5)
    REDIM gRgnDATextColor(0 TO 5)
    REDIM gRgnDADecimals(0 TO 5)
    REDIM gRgnDAAalign(0 TO 5)
    REDIM gRgnHasLA(0 TO 5)
    REDIM gRgnLAText(0 TO 5)
    REDIM gRgnLAFont(0 TO 5)
    REDIM gRgnLATextColor(0 TO 5)
    REDIM gRgnLAAlign(0 TO 5)
    REDIM gRgnSeriesCount(0 TO 5)
    REDIM gRgnLegend(0 TO 5)
    REDIM gRgnLegendSize(0 TO 5)
    REDIM gRgnLegendColor(0 TO 5)
    REDIM gRgnLegendBold(0 TO 5)
    REDIM gLegItemRow(0 TO 63)
    REDIM gLegItemX(0 TO 63)
    REDIM gLegRowW(0 TO 15)
    REDIM gPieCx(0 TO 5)
    REDIM gPieCy(0 TO 5)
    REDIM gPieD(0 TO 5)
    REDIM gCOType(0 TO 15)
    REDIM gCOX(0 TO 15)
    REDIM gCOY(0 TO 15)
    REDIM gCOW(0 TO 15)
    REDIM gCOH(0 TO 15)
    REDIM gCOStyle(0 TO 15)
    REDIM gCOBg(0 TO 15)
    REDIM gCOLine(0 TO 15)
    REDIM gCOTrans(0 TO 15)
    REDIM gCOAlign(0 TO 15)
    REDIM gCOTextColor(0 TO 15)
    REDIM gCOText(0 TO 15)
    REDIM gCOPolyN(0 TO 15)
    REDIM gCOPolyX(0 TO 127)
    REDIM gCOPolyY(0 TO 127)
    REDIM gCOVisible(0 TO 15)
    REDIM gCOAsSpline(0 TO 15)
    REDIM gCOLineWidth(0 TO 15)
    REDIM gCOStartCap(0 TO 15)
    REDIM gCOEndCap(0 TO 15)
    REDIM gCOPointsCount(0 TO 15)
    REDIM gRgnCapBG(0 TO 5)
    REDIM gRgnMarginL(0 TO 5)
    REDIM gRgnMarginT(0 TO 5)
    REDIM gRgnMarginW(0 TO 5)
    REDIM gRgnMarginH(0 TO 5)
    REDIM gRgnDALineColor(0 TO 5)
    REDIM gRgnDALineStyle(0 TO 5)
    REDIM gRgnDAText(0 TO 5)
    REDIM gRgnDAUnit(0 TO 5)
    REDIM gRgnDALabels(0 TO 5)
    REDIM gRgnLACount(0 TO 5)
    REDIM gRgnLATick(0 TO 5)
    REDIM gRgnLALineColor(0 TO 5)
    REDIM gRgnLALineStyle(0 TO 5)
    REDIM gRgnLALabelAlign(0 TO 5)
    REDIM gRgnLALabels(0 TO 5)
    REDIM gRgnLAUnit(0 TO 5)
    REDIM gRgnLegendAlign(0 TO 5)
    REDIM gRgnLegendBG(0 TO 5)
    REDIM gRgnLegendStyle(0 TO 5)
    REDIM gRgnLegendHide(0 TO 5)
    REDIM gXAxisAlign(0 TO 5)
    REDIM gXAxisMin(0 TO 5)
    REDIM gXAxisMax(0 TO 5)
    REDIM gXAxisTick(0 TO 5)
    REDIM gXAxisFont(0 TO 5)
    REDIM gXAxisTextColor(0 TO 5)
    REDIM gXAxisLineColor(0 TO 5)
    REDIM gXAxisLineStyle(0 TO 5)
    REDIM gXAxisDecimals(0 TO 5)
    REDIM gXAxisLabelAlign(0 TO 5)
    REDIM gXAxisUnit(0 TO 5)
    REDIM gXAxisText(0 TO 5)
    REDIM gXAxisLabels(0 TO 5)
    REDIM gYAxisAlign(0 TO 5)
    REDIM gYAxisMin(0 TO 5)
    REDIM gYAxisMax(0 TO 5)
    REDIM gYAxisTick(0 TO 5)
    REDIM gYAxisFont(0 TO 5)
    REDIM gYAxisTextColor(0 TO 5)
    REDIM gYAxisLineColor(0 TO 5)
    REDIM gYAxisLineStyle(0 TO 5)
    REDIM gYAxisDecimals(0 TO 5)
    REDIM gYAxisLabelAlign(0 TO 5)
    REDIM gYAxisUnit(0 TO 5)
    REDIM gYAxisText(0 TO 5)
    REDIM gYAxisLabels(0 TO 5)
    REDIM gSerHide(0 TO 23)
    REDIM gSerHatch(0 TO 23)
    REDIM gSerLucent(0 TO 23)
    REDIM gSerDataAxis(0 TO 23)
    REDIM gSerExplode(0 TO 23)
    REDIM gSerStartAngle(0 TO 23)
    REDIM gSerPPC(0 TO 23)
    REDIM gSerPPCCount(0 TO 23)
    REDIM gSerPPCVal(0 TO 1535)
    REDIM gSerFirst(0 TO 23)
    REDIM gSerLast(0 TO 23)
    REDIM gSerLowColor(0 TO 23)
    REDIM gSerHighColor(0 TO 23)
    REDIM gSerVertical(0 TO 23)
    REDIM gSerXAxis(0 TO 23)
    REDIM gSerYAxis(0 TO 23)
    REDIM gSerDataFile(0 TO 23)
    REDIM gSerXData(0 TO 1535)
    REDIM gSerXDataCount(0 TO 23)
    REDIM gCustomTip(0 TO 1535)
    REDIM gTmpStr(0 TO 4095)
    gTmpCount = 0
    gParentDC = 0
    gCOCount = 0
    gWMText = ""
    gWMColor = 0
    gWMLucent = 0
    gWMAlign = 0
    gWMFontSize = 0
    gLegRows = 0
    REDIM gSerType(0 TO 23)
    REDIM gSerBarStyle(0 TO 23)
    REDIM gSerLineStyle(0 TO 23)
    REDIM gSerSymbol(0 TO 23)
    REDIM gSerColor(0 TO 23)
    REDIM gSerVLabel(0 TO 23)
    REDIM gSerDataCount(0 TO 23)
    REDIM gSerData(0 TO 1535)
    REDIM gSerColors(0 TO 1535)
    REDIM gSerColorCount(0 TO 23)
    REDIM gData(0 TO 31)
    REDIM gColors(0 TO 31)
    gRegionCount = 0
    gDataCount = 0
    gColorCount = 0
    gPiePresent = 0
    gPieRegion = 0
    gLegend = ""
    gLegendSize = 8
    gLegendColor = 0
    gLegendBold = 0
    gChartStyle = 0
    gChartBG = 0
    gChartFile = ""
    gChartOnDC = 0
    gToolTipW = 0
    gToolTipHWND = 0
    gZoomMode = 0
    gMagnifierOn = 0
    gMagnifierSize = 0
    gMagnifierColor = 0
    gMagnifierLineColor = 0
    gMagnifierTrans = 0
    gGridHelpSize = 0
    gGridHelpColor = 0
    gBgImage = ""
    gFooter = ""
    gCaption = ""
    gCaptionSize = 0
    gStartAngle = 0
    gSeriesStyle = 0
    FOR ri = 0 TO 5
        gRgnLegend(ri) = ""
        gRgnLegendSize(ri) = 8
        gRgnLegendColor(ri) = 0
        gRgnLegendBold(ri) = 0
    NEXT ri
    FUNCTION = 1
END FUNCTION

FUNCTION RMC_CreateChartI(BYVAL nParentHndl AS LONG, BYVAL nCtrlID AS LONG, BYREF T AS tRMC_CHART) AS LONG
    LOCAL hInst AS QUAD
    LOCAL hWnd AS QUAD
    CreateChartState
    hInst = GetModuleHandleA(0)
    gChartX = T.nLeft
    gChartY = T.nTop
    gChartW = T.nWidth
    gChartH = T.nHeight
    gChartFont = T.sFontName
    hWnd = CreateWindowExA(0, "STATIC", "", &H5080000E, T.nLeft, T.nTop, T.nWidth, T.nHeight, nParentHndl, nCtrlID, hInst, 0)
    ghChart = hWnd
    IF hWnd = 0 THEN
        FUNCTION = -1
    ELSE
        FUNCTION = 0
    END IF
END FUNCTION

FUNCTION RMC_AddRegionI(BYVAL nCtrlID AS LONG, BYREF T AS tRMC_REGION) AS LONG
    LOCAL ri AS LONG
    IF gRegionCount > 5 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    ri = gRegionCount
    gRgnLeft(ri) = T.nLeft
    gRgnTop(ri) = T.nTop
    IF T.nWidth < 0 THEN
        gRgnW(ri) = gChartW + T.nWidth - T.nLeft
    ELSE
        gRgnW(ri) = T.nWidth
    END IF
    IF T.nHeight < 0 THEN
        gRgnH(ri) = gChartH + T.nHeight - T.nTop
    ELSE
        gRgnH(ri) = T.nHeight
    END IF
    gRgnShowBorder(ri) = T.nShowBorder
    gRgnFooter(ri) = T.sFooter
    gRgnCapText(ri) = ""
    gRgnCapColor(ri) = 0
    gRgnCapSize(ri) = 0
    gRgnCapBold(ri) = 0
    gRgnHasGrid(ri) = 0
    gRgnGridLeft(ri) = 0
    gRgnGridTop(ri) = 0
    gRgnGridW(ri) = 0
    gRgnGridH(ri) = 0
    gRgnHasDA(ri) = 0
    gRgnDAMin(ri) = 0
    gRgnDAMax(ri) = 0
    gRgnDATicks(ri) = 0
    gRgnDAFont(ri) = 8
    gRgnDATextColor(ri) = 0
    gRgnDADecimals(ri) = 0
    gRgnDAAalign(ri) = 1
    gRgnHasLA(ri) = 0
    gRgnLAText(ri) = ""
    gRgnLAFont(ri) = 8
    gRgnLATextColor(ri) = 0
    gRgnLAAlign(ri) = 8
    gRgnSeriesCount(ri) = 0
    gRgnLegend(ri) = ""
    gRgnLegendSize(ri) = 8
    gRgnLegendColor(ri) = 0
    gRgnLegendBold(ri) = 0
    IF ri = 0 THEN gFooter = T.sFooter
    gRegionCount = gRegionCount + 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddCaptionI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF T AS tRMC_CAPTION) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gRgnCapText(ri) = T.sText
    gRgnCapColor(ri) = T.nTextColor
    gRgnCapSize(ri) = T.nFontSize
    gRgnCapBold(ri) = T.nIsBold
    gCaption = T.sText
    gCaptionSize = T.nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddLegendI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL pLegend AS QUAD, BYREF T AS tRMC_LEGEND) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    gLegend = ReadAsciiz(pLegend, 2000)
    gLegendSize = T.nLegendFontSize
    gLegendColor = T.nLegendTextColor
    gLegendBold = T.nLegendIsBold
    IF ri >= 0 AND ri <= 5 THEN
        gRgnLegend(ri) = gLegend
        gRgnLegendSize(ri) = gLegendSize
        gRgnLegendColor(ri) = gLegendColor
        gRgnLegendBold(ri) = gLegendBold
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddGridlessSeriesI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYREF nFirstColorElement AS LONG, BYVAL nColorElementsCount AS LONG, BYREF T AS tRMC_GRIDLESSSERIES) AS LONG
    LOCAL i AS LONG
    LOCAL pData AS QUAD
    LOCAL pColor AS QUAD
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL cnt AS LONG
    LOCAL ccnt AS LONG
    pData = VARPTR(nFirstDataValue)
    pColor = VARPTR(nFirstColorElement)
    gDataCount = nDataValuesCount
    gColorCount = nColorElementsCount
    IF gDataCount > 32 THEN gDataCount = 32
    IF gColorCount > 32 THEN gColorCount = 32
    FOR i = 0 TO gDataCount - 1
        IF pData <> 0 THEN gData(i) = PEEK(DOUBLE, pData + i * 8) ELSE gData(i) = 0
    NEXT i
    FOR i = 0 TO gColorCount - 1
        IF pColor <> 0 THEN gColors(i) = PEEK(LONG, pColor + i * 4) ELSE gColors(i) = 0
    NEXT i
    gStartAngle = T.nStartAngle
    gSeriesStyle = T.nStyle
    gPiePresent = 1
    gPieRegion = nRegion - 1
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 AND gRgnSeriesCount(ri) < 4 THEN
        si = ri * 4 + gRgnSeriesCount(ri)
        gSerType(si) = 3
        gSerBarStyle(si) = T.nStyle
        gSerColor(si) = 0
        gSerVLabel(si) = T.nValueLabelOn
        cnt = nDataValuesCount
        IF cnt > 64 THEN cnt = 64
        IF cnt < 0 THEN cnt = 0
        gSerDataCount(si) = cnt
        FOR i = 0 TO cnt - 1
            gSerData(si * 64 + i) = PEEK(DOUBLE, pData + i * 8)
        NEXT i
        ccnt = nColorElementsCount
        IF ccnt > 64 THEN ccnt = 64
        IF ccnt < 0 THEN ccnt = 0
        gSerColorCount(si) = ccnt
        FOR i = 0 TO ccnt - 1
            gSerColors(si * 64 + i) = PEEK(LONG, pColor + i * 4)
        NEXT i
        gRgnSeriesCount(ri) = gRgnSeriesCount(ri) + 1
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddGridI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF T AS tRMC_GRID) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gRgnGridBack(ri) = T.nGridBackColor
    gRgnGridGrad(ri) = T.nAsGradient
    gRgnGridBi(ri) = T.nBiColor
    gRgnGridLeft(ri) = T.nLeft
    gRgnGridTop(ri) = T.nTop
    gRgnGridW(ri) = T.nWidth
    gRgnGridH(ri) = T.nHeight
    IF gRgnGridW(ri) <= 0 THEN
        gRgnGridLeft(ri) = 60
        gRgnGridW(ri) = gRgnW(ri) - 80
    END IF
    IF gRgnGridH(ri) <= 0 THEN
        gRgnGridTop(ri) = 45
        gRgnGridH(ri) = gRgnH(ri) - 95
    END IF
    IF gRgnGridW(ri) < 20 THEN gRgnGridW(ri) = 20
    IF gRgnGridH(ri) < 20 THEN gRgnGridH(ri) = 20
    gRgnHasGrid(ri) = 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddDataAxisI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF T AS tRMC_DATAAXIS) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gRgnDAAalign(ri) = T.nAlignment
    gRgnDAMin(ri) = T.nMinValue
    gRgnDAMax(ri) = T.nMaxValue
    gRgnDATicks(ri) = T.nTickCount
    gRgnDAFont(ri) = T.nFontsize
    gRgnDATextColor(ri) = T.nTextColor
    gRgnDADecimals(ri) = T.nDecimalDigits
    gRgnHasDA(ri) = 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddLabelAxisI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL pLabel AS QUAD, BYREF T AS tRMC_LABELAXIS) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gRgnLAText(ri) = ReadAsciiz(pLabel, 2000)
    gRgnLAFont(ri) = T.nFontsize
    gRgnLATextColor(ri) = T.nTextColor
    gRgnLAAlign(ri) = T.nAlignment
    gRgnHasLA(ri) = 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddBarSeriesI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYREF T AS tRMC_BARSERIES) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL cnt AS LONG
    LOCAL pData AS QUAD
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF gRgnSeriesCount(ri) >= 4 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    si = ri * 4 + gRgnSeriesCount(ri)
    gSerType(si) = 1
    gSerBarStyle(si) = T.nStyle
    gSerColor(si) = T.nColor
    gSerVLabel(si) = T.nValueLabelOn
    cnt = nDataValuesCount
    IF cnt > 64 THEN cnt = 64
    IF cnt < 0 THEN cnt = 0
    gSerDataCount(si) = cnt
    pData = VARPTR(nFirstDataValue)
    FOR i = 0 TO cnt - 1
        IF pData <> 0 THEN gSerData(si * 64 + i) = PEEK(DOUBLE, pData + i * 8) ELSE gSerData(si * 64 + i) = 0
    NEXT i
    gRgnSeriesCount(ri) = gRgnSeriesCount(ri) + 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddLineSeriesI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYREF nFirstPPCValue AS LONG, BYVAL nPPCValuesCount AS LONG, BYREF T AS tRMC_LINESERIES) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL cnt AS LONG
    LOCAL pData AS QUAD
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF gRgnSeriesCount(ri) >= 4 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    si = ri * 4 + gRgnSeriesCount(ri)
    gSerType(si) = 2
    gSerBarStyle(si) = T.nStyle
    gSerLineStyle(si) = T.nLineStyle
    gSerSymbol(si) = T.nSeriesSymbol
    gSerColor(si) = T.nColor
    gSerVLabel(si) = T.nValueLabelOn
    cnt = nDataValuesCount
    IF cnt > 64 THEN cnt = 64
    IF cnt < 0 THEN cnt = 0
    gSerDataCount(si) = cnt
    pData = VARPTR(nFirstDataValue)
    FOR i = 0 TO cnt - 1
        IF pData <> 0 THEN gSerData(si * 64 + i) = PEEK(DOUBLE, pData + i * 8) ELSE gSerData(si * 64 + i) = 0
    NEXT i
    gRgnSeriesCount(ri) = gRgnSeriesCount(ri) + 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetWatermark(BYVAL pText AS QUAD, BYVAL nWMColor AS LONG, BYVAL nWMLucentValue AS LONG, BYVAL nAlignment AS LONG, BYVAL nFontSize AS LONG) AS LONG
    gWMText = ReadAsciiz(pText, 512)
    gWMColor = nWMColor
    gWMLucent = nWMLucentValue
    gWMAlign = nAlignment
    gWMFontSize = nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCtrlStyle(BYVAL nCtrlID AS LONG, BYVAL nStyle AS LONG) AS LONG
    gChartStyle = nStyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCtrlBGImage(BYVAL nCtrlID AS LONG, BYVAL pBgImage AS QUAD) AS LONG
    gBgImage = ReadAsciiz(pBgImage, 512)
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesData(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYREF nData AS DOUBLE, BYVAL nDataCount AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL cnt AS LONG
    LOCAL pData AS QUAD
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    si = ri * 4 + nSeries - 1
    IF si < 0 OR si > 23 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    cnt = nDataCount
    IF cnt > 64 THEN cnt = 64
    IF cnt < 0 THEN cnt = 0
    pData = VARPTR(nData)
    gSerDataCount(si) = cnt
    FOR i = 0 TO cnt - 1
        gSerData(si * 64 + i) = PEEK(DOUBLE, pData + i * 8)
    NEXT i
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetRegionFooter(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sFooter AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnFooter(ri) = sFooter
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COCircle(BYVAL nCtrlID AS LONG, BYVAL nCOIndex AS LONG, BYVAL nXCenter AS LONG, BYVAL nYCenter AS LONG, BYVAL nWidth AS LONG, BYVAL nStyle AS LONG, BYVAL nBGColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nTransparency AS LONG) AS LONG
    LOCAL idx AS LONG
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        gCOType(idx) = 5
        gCOX(idx) = nXCenter
        gCOY(idx) = nYCenter
        gCOW(idx) = nWidth
        gCOH(idx) = nWidth
        gCOStyle(idx) = nStyle
        gCOBg(idx) = nBGColor
        gCOLine(idx) = nLineColor
        gCOTrans(idx) = nTransparency
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COImage(BYVAL nCtrlID AS LONG, BYVAL nCOIndex AS LONG, BYVAL pImagePath AS QUAD, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG) AS LONG
    LOCAL idx AS LONG
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        gCOType(idx) = 2
        gCOText(idx) = ReadAsciiz(pImagePath, 512)
        gCOX(idx) = nLeft
        gCOY(idx) = nTop
        gCOW(idx) = nWidth
        gCOH(idx) = nHeight
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COPolygon(BYVAL nCtrlID AS LONG, BYVAL nCOIndex AS LONG, BYREF nXPoints AS LONG, BYREF nYPoints AS LONG, BYVAL nPointsCount AS LONG, BYVAL nBGColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nAsSpline AS LONG, BYVAL nTransparency AS LONG) AS LONG
    LOCAL idx AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL pX AS QUAD
    LOCAL pY AS QUAD
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        n = nPointsCount
        IF n > 16 THEN n = 16
        IF n < 0 THEN n = 0
        gCOType(idx) = 3
        gCOPolyN(idx) = n
        gCOBg(idx) = nBGColor
        gCOLine(idx) = nLineColor
        gCOTrans(idx) = nTransparency
        pX = VARPTR(nXPoints)
        pY = VARPTR(nYPoints)
        FOR i = 0 TO n - 1
            gCOPolyX(idx * 8 + i) = PEEK(LONG, pX + i * 4)
            gCOPolyY(idx * 8 + i) = PEEK(LONG, pY + i * 4)
        NEXT i
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COSymbol(BYVAL nCtrlID AS LONG, BYVAL nCOIndex AS LONG, BYVAL nXCenter AS LONG, BYVAL nYCenter AS LONG, BYVAL nStyle AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL idx AS LONG
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        gCOType(idx) = 4
        gCOX(idx) = nXCenter
        gCOY(idx) = nYCenter
        gCOStyle(idx) = nStyle
        gCOBg(idx) = nColor
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COText(BYVAL nCtrlID AS LONG, BYVAL nCOIndex AS LONG, BYVAL pText AS QUAD, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL nStyle AS LONG, BYVAL nBGColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nTransparency AS LONG, BYVAL nLineAlignment AS LONG, BYVAL nTextColor AS LONG, BYVAL pProps AS QUAD) AS LONG
    LOCAL idx AS LONG
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        gCOType(idx) = 1
        gCOText(idx) = ReadAsciiz(pText, 512)
        gCOX(idx) = nLeft
        gCOY(idx) = nTop
        gCOW(idx) = nWidth
        IF nHeight > 0 THEN
            gCOH(idx) = nHeight
        ELSE
            gCOH(idx) = 36
        END IF
        gCOStyle(idx) = nStyle
        gCOBg(idx) = nBGColor
        gCOLine(idx) = nLineColor
        gCOTrans(idx) = nTransparency
        gCOAlign(idx) = nLineAlignment
        gCOTextColor(idx) = nTextColor
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCtrlPos(BYVAL nCtrlID AS LONG, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nRelative AS LONG) AS LONG
    IF ghChart = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF nRelative <> 0 THEN
        gChartX = gChartX + nLeft
        gChartY = gChartY + nTop
    ELSE
        gChartX = nLeft
        gChartY = nTop
    END IF
    MoveWindow ghChart, gChartX, gChartY, gChartW, gChartH, 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCtrlSize(BYVAL nCtrlID AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL nRelative AS LONG, BYVAL nRecalcMode AS LONG) AS LONG
    IF ghChart = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF nRelative <> 0 THEN
        gChartW = gChartW + nWidth
        gChartH = gChartH + nHeight
    ELSE
        gChartW = nWidth
        gChartH = nHeight
    END IF
    MoveWindow ghChart, gChartX, gChartY, gChartW, gChartH, 1
    FUNCTION = 0
END FUNCTION

FUNCTION DrawBarShape(BYVAL graphics AS QUAD, BYVAL bx AS SINGLE, BYVAL by AS SINGLE, BYVAL bw AS SINGLE, BYVAL bh AS SINGLE, BYVAL base AS DWORD, BYVAL style AS LONG) AS LONG
    LOCAL brush AS QUAD
    LOCAL c AS DWORD
    LOCAL hl AS SINGLE
    IF bh <= 0 THEN
        FUNCTION = 0
        EXIT FUNCTION
    END IF
    IF style = 8 OR style = 9 THEN
        ' 3D / 3D-gradient approximation: cylindrical body with top ellipse
        GdipCreateSolidFill base, brush
        GdipFillRectangle graphics, brush, bx, by + 3, bw, bh - 3
        GdipDeleteBrush brush
        hl = bw / 4.0
        GdipCreateSolidFill ShadeColor(base, 55), brush
        GdipFillRectangle graphics, brush, bx + 1, by + 5, hl, bh - 8
        GdipDeleteBrush brush
        GdipCreateSolidFill ShadeColor(base, -55), brush
        GdipFillRectangle graphics, brush, bx + bw - hl, by + 5, hl - 1, bh - 8
        GdipDeleteBrush brush
        GdipCreateSolidFill ShadeColor(base, 35), brush
        GdipFillEllipse graphics, brush, bx, by - 2, bw, 8
        GdipDeleteBrush brush
        GdipCreateSolidFill ShadeColor(base, -35), brush
        GdipFillEllipse graphics, brush, bx, by + bh - 5, bw, 7
        GdipDeleteBrush brush
    ELSE
        GdipCreateSolidFill base, brush
        GdipFillRectangle graphics, brush, bx, by, bw, bh
        GdipDeleteBrush brush
        GdipCreateSolidFill ShadeColor(base, 45), brush
        GdipFillRectangle graphics, brush, bx, by, bw, bh * 0.3
        GdipDeleteBrush brush
        GdipCreateSolidFill ShadeColor(base, 65), brush
        GdipFillRectangle graphics, brush, bx, by, bw * 0.22, bh - bh * 0.3
        GdipDeleteBrush brush
        GdipCreateSolidFill ShadeColor(base, -55), brush
        GdipFillRectangle graphics, brush, bx + bw * 0.78, by + bh * 0.3, bw * 0.22, bh - bh * 0.3
        GdipDeleteBrush brush
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RenderChart(BYVAL w AS LONG, BYVAL h AS LONG, BYREF hbmOut AS QUAD) AS LONG
    LOCAL gsi AS GdiplusStartupInput
    LOCAL st AS LONG
    LOCAL bitmap AS QUAD
    LOCAL graphics AS QUAD
    LOCAL hbm AS QUAD
    LOCAL hdc AS QUAD
    LOCAL hOld AS QUAD
    LOCAL brush AS QUAD
    LOCAL pen AS QUAD
    LOCAL i AS LONG
    LOCAL ri AS LONG
    LOCAL j AS LONG
    LOCAL si AS LONG
    LOCAL k AS LONG
    LOCAL total AS DOUBLE
    LOCAL sweep AS SINGLE
    LOCAL startAngle AS SINGLE
    LOCAL x AS SINGLE
    LOCAL y AS SINGLE
    LOCAL pw AS SINGLE
    LOCAL ph AS SINGLE
    LOCAL color AS DWORD
    LOCAL colorVal AS LONG
    LOCAL pieP1 AS RMCPOINT
    LOCAL pieP2 AS RMCPOINT
    LOCAL pieBrush AS QUAD
    LOCAL pieMid AS SINGLE
    LOCAL pieRad AS SINGLE
    LOCAL base AS DWORD
    LOCAL s AS STRING
    LOCAL lx AS LONG
    LOCAL totalW AS LONG
    LOCAL capSize AS LONG
    LOCAL vcount AS LONG
    LOCAL vals(0 TO 31) AS STRING
    LOCAL workStr AS STRING
    LOCAL ch AS STRING
    LOCAL gx AS SINGLE
    LOCAL gy AS SINGLE
    LOCAL gw AS SINGLE
    LOCAL gh AS SINGLE
    LOCAL maxTick AS DOUBLE
    LOCAL intervals AS LONG
    LOCAL y1 AS SINGLE
    LOCAL y2 AS SINGLE
    LOCAL px AS SINGLE
    LOCAL py AS SINGLE
    LOCAL plotW AS SINGLE
    LOCAL plotH AS SINGLE
    LOCAL slotW AS SINGLE
    LOCAL groupW AS SINGLE
    LOCAL barW AS SINGLE
    LOCAL slotLeft AS SINGLE
    LOCAL bx AS SINGLE
    LOCAL by AS SINGLE
    LOCAL bh AS SINGLE
    LOCAL n AS LONG
    LOCAL ns AS LONG
    LOCAL v AS DOUBLE
    LOCAL wmText AS STRING
    LOCAL isPie AS LONG
    LOCAL lx1 AS SINGLE
    LOCAL ly1 AS SINGLE
    LOCAL lx2 AS SINGLE
    LOCAL ly2 AS SINGLE
    LOCAL diam AS SINGLE
    LOCAL legendStr AS STRING
    LOCAL legendSize AS LONG
    LOCAL legendColor AS LONG
    LOCAL legendBold AS LONG
    LOCAL legendTop AS SINGLE
    LOCAL rowIdx AS LONG
    LOCAL rad AS SINGLE
    LOCAL pct AS DOUBLE
    LOCAL midA AS SINGLE
    LOCAL tx AS SINGLE
    LOCAL ty AS SINGLE
    LOCAL bgWPath AS WSTRING * 260
    LOCAL bgImg AS QUAD
    LOCAL imgW AS LONG
    LOCAL imgH AS LONG
    LOCAL ci AS LONG
    LOCAL k AS LONG
    LOCAL pts(0 TO 15) AS RMCPOINT
    LOCAL wmTextW AS WSTRING * 260
    LOCAL wmNameW AS WSTRING * 32
    LOCAL wmFam AS QUAD
    LOCAL wmFont AS QUAD
    LOCAL wmFmt AS QUAD
    LOCAL wmRect AS RMCRECTF
    LOCAL alpha AS LONG
    LOCAL wmLen AS LONG
    LOCAL wmPx AS SINGLE

    IF w <= 0 THEN w = 600
    IF h <= 0 THEN h = 450
    IF gToken = 0 THEN
        gsi.GdiplusVersion = 1
        gsi.DebugEventCallback = 0
        gsi.SuppressBackgroundThread = 0
        gsi.SuppressExternalCodecs = 0
        st = GdiplusStartup(gToken, gsi, 0)
        IF st <> 0 THEN
            FUNCTION = -2
            EXIT FUNCTION
        END IF
    END IF

    st = GdipCreateBitmapFromScan0(w, h, w * 4, &H26200A, 0, bitmap)
    IF st <> 0 THEN
        FUNCTION = -3
        EXIT FUNCTION
    END IF
    st = GdipGetImageGraphicsContext(bitmap, graphics)
    IF st <> 0 THEN
        GdipDisposeImage bitmap
        FUNCTION = -4
        EXIT FUNCTION
    END IF
    GdipGraphicsClear(graphics, &HFFFFFFFF)

    IF LEN(gBgImage) > 0 THEN
        MEMORY FILL VARPTR(bgWPath), 520, BYTE 0
        s = gBgImage
        i = MultiByteToWideChar(0, 0, s, LEN(s), VARPTR(bgWPath), 259)
        bgImg = 0
        st = GdipLoadImageFromFile(VARPTR(bgWPath), bgImg)
        IF st = 0 AND bgImg <> 0 THEN
            GdipDrawImageRectI graphics, bgImg, 0, 0, w, h
            GdipDisposeImage bgImg
        END IF
    END IF

    IF LEN(gWMText) > 0 THEN
        MEMORY FILL VARPTR(wmTextW), 520, BYTE 0
        s = gWMText
        wmLen = MultiByteToWideChar(0, 0, s, LEN(s), VARPTR(wmTextW), 259)
        MEMORY FILL VARPTR(wmNameW), 64, BYTE 0
        s = "Tahoma"
        i = MultiByteToWideChar(0, 0, s, LEN(s), VARPTR(wmNameW), 31)
        wmFam = 0
        wmFont = 0
        wmFmt = 0
        st = GdipCreateFontFamilyFromName(VARPTR(wmNameW), 0, wmFam)
        IF st = 0 AND wmFam <> 0 THEN
            wmPx = gWMFontSize
            IF wmPx < 8 THEN wmPx = h / 4
            st = GdipCreateFont(wmFam, wmPx, 1, 2, wmFont)
            IF st = 0 AND wmFont <> 0 THEN
                st = GdipCreateStringFormat(0, 0, wmFmt)
                IF st = 0 AND wmFmt <> 0 THEN
                    GdipSetStringFormatAlign wmFmt, 1
                    GdipSetStringFormatLineAlign wmFmt, 1
                    wmRect.x = 0
                    wmRect.y = 0
                    wmRect.w = w
                    wmRect.h = h
                    alpha = gWMLucent
                    IF alpha < 1 THEN alpha = 10
                    IF alpha > 255 THEN alpha = 255
                    color = (alpha * 16777216) OR (ColToARGB(gWMColor) AND &H00FFFFFF)
                    GdipCreateSolidFill color, brush
                    GdipDrawString graphics, VARPTR(wmTextW), wmLen, wmFont, wmRect, wmFmt, brush
                    GdipDeleteBrush brush
                    GdipDeleteStringFormat wmFmt
                END IF
                GdipDeleteFont wmFont
            END IF
            GdipDeleteFontFamily wmFam
        END IF
    END IF

    FOR ri = 0 TO gRegionCount - 1
        isPie = 0
        IF gRgnSeriesCount(ri) > 0 THEN
            si = ri * 4
            IF gSerType(si) = 3 THEN isPie = 1
        END IF
        IF isPie <> 0 THEN
            si = ri * 4
            n = gSerDataCount(si)
            total = 0
            FOR i = 0 TO n - 1
                total = total + gSerData(si * 64 + i)
            NEXT i
            IF total > 0 THEN
                diam = gRgnW(ri) * 0.62
                IF gRgnH(ri) - 130 < diam THEN diam = gRgnH(ri) - 130
                IF diam > 340 THEN diam = 340
                IF diam < 20 THEN diam = 20
                x = gRgnLeft(ri) + (gRgnW(ri) - diam) / 2
                y = gRgnTop(ri) + 38 + (gRgnH(ri) - 38 - 75 - diam) / 2
                IF y < gRgnTop(ri) + 30 THEN y = gRgnTop(ri) + 30
                pw = diam
                ph = diam
                gPieCx(ri) = x + diam / 2
                gPieCy(ri) = y + diam / 2
                gPieD(ri) = diam
                startAngle = -90.0 + gStartAngle
                FOR i = 0 TO n - 1
                    sweep = 360.0 * gSerData(si * 64 + i) / total
                    colorVal = 0
                    IF i < gSerColorCount(si) THEN colorVal = gSerColors(si * 64 + i)
                    color = SliceColor(i, colorVal)
                    pieMid = startAngle + sweep / 2
                    pieRad = pieMid * 0.0174532925
                    pieP1.x = gPieCx(ri)
                    pieP1.y = gPieCy(ri)
                    pieP2.x = gPieCx(ri) + COS(pieRad) * diam / 2
                    pieP2.y = gPieCy(ri) + SIN(pieRad) * diam / 2
                    pieBrush = 0
                    st = GdipCreateLineBrush(pieP1, pieP2, ShadeColor(color, 105), color, 0, pieBrush)
                    IF st = 0 AND pieBrush <> 0 THEN
                        GdipFillPie graphics, pieBrush, x, y, pw, ph, startAngle, sweep
                        GdipDeleteBrush pieBrush
                    ELSE
                        GdipCreateSolidFill color, brush
                        GdipFillPie graphics, brush, x, y, pw, ph, startAngle, sweep
                        GdipDeleteBrush brush
                    END IF
                    startAngle = startAngle + sweep
                NEXT i
            END IF
            legendStr = gRgnLegend(ri)
            IF LEN(legendStr) > 0 THEN
                legendSize = gRgnLegendSize(ri)
                IF legendSize < 6 THEN legendSize = 8
                IF legendSize >= 10 THEN
                    LayoutLegend ri, gRgnW(ri) - 16, 16, 6, 8
                ELSE
                    LayoutLegend ri, gRgnW(ri) - 90, 16, 6, 7
                END IF
                vcount = CountTokens(legendStr, "*")
                FOR i = 0 TO vcount - 1
                    rowIdx = gLegItemRow(i)
                    lx = gRgnLeft(ri) + (gRgnW(ri) - gLegRowW(rowIdx)) / 2 + gLegItemX(i)
                    ly1 = gRgnTop(ri) + gRgnH(ri) - 52 - (gLegRows - 1) * 18 + rowIdx * 18
                    colorVal = 0
                    IF i < gSerColorCount(si) THEN colorVal = gSerColors(si * 64 + i)
                    color = SliceColor(i, colorVal)
                    GdipCreateSolidFill color, brush
                    GdipFillEllipse graphics, brush, lx, ly1, 14, 12
                    GdipDeleteBrush brush
                NEXT i
            END IF
        ELSEIF gRgnHasGrid(ri) <> 0 THEN
            gx = gRgnLeft(ri) + gRgnGridLeft(ri)
            gy = gRgnTop(ri) + gRgnGridTop(ri)
            gw = gRgnGridW(ri)
            gh = gRgnGridH(ri)
            maxTick = RegionMaxTick(ri)
            intervals = 8
            ' base fill
            GdipCreateSolidFill &HFFF0F0F0, brush
            GdipFillRectangle graphics, brush, gx, gy, gw, gh
            GdipDeleteBrush brush
            ' alternating horizontal bands
            FOR k = 0 TO intervals - 1
                y1 = gy + gh - gh * (k + 1) / intervals
                y2 = gy + gh - gh * k / intervals
                IF (k MOD 2) = 0 THEN
                    color = &HFFD4D4D4
                ELSE
                    color = &HFFECECEC
                END IF
                GdipCreateSolidFill color, brush
                GdipFillRectangle graphics, brush, gx + 1, y1, gw - 2, y2 - y1
                GdipDeleteBrush brush
            NEXT k
            ' border and horizontal tick lines
            GdipCreatePen1 &HFF000000, 1.0, 2, pen
            GdipDrawRectangle graphics, pen, gx, gy, gw, gh
            GdipDeletePen pen
            GdipCreatePen1 &HFF606060, 1.0, 2, pen
            FOR k = 1 TO intervals - 1
                y1 = gy + gh - gh * k / intervals
                GdipDrawLine graphics, pen, gx + 1, y1, gx + gw - 1, y1
            NEXT k
            GdipDeletePen pen
            px = gx + 1
            py = gy + 1
            plotW = gw - 2
            plotH = gh - 2
            ns = gRgnSeriesCount(ri)
            IF ns < 1 THEN ns = 1
            ' Bars
            FOR j = 0 TO gRgnSeriesCount(ri) - 1
                si = ri * 4 + j
                IF gSerType(si) = 1 THEN
                    n = gSerDataCount(si)
                    IF n > 0 THEN
                        slotW = plotW / n
                        groupW = slotW * 0.50
                        barW = groupW / gRgnSeriesCount(ri)
                        FOR i = 0 TO n - 1
                            v = gSerData(si * 64 + i)
                            IF v > 0 THEN
                                bh = v / maxTick * plotH
                                IF bh > plotH THEN bh = plotH
                                slotLeft = px + i * slotW
                                bx = slotLeft + (slotW - groupW) / 2 + j * barW
                                by = py + plotH - bh
                                colorVal = gSerColor(si)
                                IF colorVal = -2 THEN
                                    base = BarPalette(i)
                                ELSEIF colorVal <> 0 THEN
                                    base = ColToARGB(colorVal)
                                ELSE
                                    base = BarPalette(j)
                                END IF
                                DrawBarShape graphics, bx, by, barW, bh, base, gSerBarStyle(si)
                            END IF
                        NEXT i
                    END IF
                END IF
            NEXT j
            ' Line series
            FOR j = 0 TO gRgnSeriesCount(ri) - 1
                si = ri * 4 + j
                IF gSerType(si) = 2 THEN
                    n = gSerDataCount(si)
                    IF n > 0 THEN
                        slotW = plotW / n
                        colorVal = gSerColor(si)
                        IF colorVal = -2 THEN
                            base = BarPalette(j)
                        ELSEIF colorVal <> 0 THEN
                            base = ColToARGB(colorVal)
                        ELSE
                            base = BarPalette(j)
                        END IF
                        ' soft drop shadow
                        GdipCreatePen1 &H50000000, 3.0, 2, pen
                        FOR i = 0 TO n - 2
                            lx1 = px + (i + 0.5) * slotW
                            ly1 = py + plotH - gSerData(si * 64 + i) / maxTick * plotH
                            lx2 = px + (i + 1.5) * slotW
                            ly2 = py + plotH - gSerData(si * 64 + i + 1) / maxTick * plotH
                            GdipDrawLine graphics, pen, lx1 + 1.5, ly1 + 1.5, lx2 + 1.5, ly2 + 1.5
                        NEXT i
                        GdipDeletePen pen
                        GdipCreatePen1 base, 2.0, 2, pen
                        FOR i = 0 TO n - 2
                            lx1 = px + (i + 0.5) * slotW
                            ly1 = py + plotH - gSerData(si * 64 + i) / maxTick * plotH
                            lx2 = px + (i + 1.5) * slotW
                            ly2 = py + plotH - gSerData(si * 64 + i + 1) / maxTick * plotH
                            GdipDrawLine graphics, pen, lx1, ly1, lx2, ly2
                        NEXT i
                        GdipDeletePen pen
                        GdipCreateSolidFill base, brush
                        FOR i = 0 TO n - 1
                            lx1 = px + (i + 0.5) * slotW
                            ly1 = py + plotH - gSerData(si * 64 + i) / maxTick * plotH
                            GdipFillEllipse graphics, brush, lx1 - 2.5, ly1 - 2.5, 5, 5
                        NEXT i
                        GdipDeleteBrush brush
                    END IF
                END IF
            NEXT j
            ' Legend swatches for grid region
            legendStr = gRgnLegend(ri)
            IF LEN(legendStr) > 0 AND gRgnSeriesCount(ri) > 0 THEN
                LayoutLegend ri, gw, 18, 8, 7
                vcount = CountTokens(legendStr, "*")
                IF vcount > gRgnSeriesCount(ri) THEN vcount = gRgnSeriesCount(ri)
                FOR i = 0 TO vcount - 1
                    rowIdx = gLegItemRow(i)
                    si = ri * 4 + i
                    lx = gx + (gw - gLegRowW(rowIdx)) / 2 + gLegItemX(i)
                    ly1 = gy - 24 - (gLegRows - 1 - rowIdx) * 16
                    colorVal = gSerColor(si)
                    IF colorVal = -2 THEN
                        base = BarPalette(i)
                    ELSEIF colorVal <> 0 THEN
                        base = ColToARGB(colorVal)
                    ELSE
                        base = BarPalette(i)
                    END IF
                    GdipCreateSolidFill base, brush
                    GdipFillRectangle graphics, brush, lx, ly1, 14, 10
                    GdipDeleteBrush brush
                NEXT i
            END IF
        END IF
    NEXT ri

    FOR ci = 0 TO 15
        IF gCOType(ci) = 1 THEN
            IF gCOW(ci) < 1 THEN gCOW(ci) = 160
            IF gCOH(ci) < 1 THEN gCOH(ci) = 36
            GdipCreateSolidFill &H80000000, brush
            GdipFillRectangle graphics, brush, gCOX(ci) + 4, gCOY(ci) + 4, gCOW(ci), gCOH(ci)
            GdipDeleteBrush brush
            color = ColToARGB(gCOBg(ci))
            GdipCreateSolidFill color, brush
            GdipFillRectangle graphics, brush, gCOX(ci), gCOY(ci), gCOW(ci), gCOH(ci)
            GdipDeleteBrush brush
            GdipCreatePen1 &HFF808080, 1, 2, pen
            GdipDrawRectangle graphics, pen, gCOX(ci), gCOY(ci), gCOW(ci), gCOH(ci)
            GdipDeletePen pen
        ELSEIF gCOType(ci) = 2 THEN
            MEMORY FILL VARPTR(bgWPath), 520, BYTE 0
            s = gCOText(ci)
            i = MultiByteToWideChar(0, 0, s, LEN(s), VARPTR(bgWPath), 259)
            bgImg = 0
            st = GdipLoadImageFromFile(VARPTR(bgWPath), bgImg)
            IF st = 0 AND bgImg <> 0 THEN
                imgW = 0
                imgH = 0
                GdipGetImageWidth bgImg, imgW
                GdipGetImageHeight bgImg, imgH
                IF gCOW(ci) <= 0 THEN gCOW(ci) = imgW
                IF gCOH(ci) <= 0 AND imgW > 0 THEN gCOH(ci) = gCOW(ci) * imgH / imgW
                IF gCOH(ci) <= 0 THEN gCOH(ci) = gCOW(ci)
                GdipDrawImageRectI graphics, bgImg, gCOX(ci), gCOY(ci), gCOW(ci), gCOH(ci)
                GdipDisposeImage bgImg
            END IF
        ELSEIF gCOType(ci) = 3 THEN
            IF gCOPolyN(ci) >= 3 THEN
                FOR k = 0 TO gCOPolyN(ci) - 1
                    POKE LONG, VARPTR(pts(0)) + k * 8, gCOPolyX(ci * 8 + k)
                    POKE LONG, VARPTR(pts(0)) + k * 8 + 4, gCOPolyY(ci * 8 + k)
                NEXT k
                color = ColToARGB(gCOBg(ci))
                IF gCOBg(ci) = 0 THEN color = &HFF9ACD32
                GdipCreateSolidFill color, brush
                GdipFillPolygon graphics, brush, VARPTR(pts(0)), gCOPolyN(ci), 0
                GdipDeleteBrush brush
            END IF
        ELSEIF gCOType(ci) = 4 THEN
            IF gCOBg(ci) = 0 THEN
                color = &HFF808080
            ELSE
                color = ColToARGB(gCOBg(ci))
            END IF
            GdipCreateSolidFill color, brush
            GdipFillEllipse graphics, brush, gCOX(ci) - 4, gCOY(ci) - 4, 8, 8
            GdipDeleteBrush brush
        ELSEIF gCOType(ci) = 5 THEN
            IF gCOW(ci) < 1 THEN gCOW(ci) = 50
            IF gCOBg(ci) = 0 OR gCOBg(ci) = -1 THEN
                color = &HFFB0D8F0
            ELSE
                color = ColToARGB(gCOBg(ci))
            END IF
            GdipCreateSolidFill color, brush
            GdipFillEllipse graphics, brush, gCOX(ci) - gCOW(ci) / 2, gCOY(ci) - gCOW(ci) / 2, gCOW(ci), gCOW(ci)
            GdipDeleteBrush brush
            GdipCreateSolidFill &H80FFFFFF, brush
            GdipFillEllipse graphics, brush, gCOX(ci) - gCOW(ci) / 3, gCOY(ci) - gCOW(ci) / 3, gCOW(ci) / 3, gCOW(ci) / 6
            GdipDeleteBrush brush
        END IF
    NEXT ci

    GdipDeleteGraphics graphics
    st = GdipCreateHBITMAPFromBitmap(bitmap, hbm, &HFFFFFFFF)
    GdipDisposeImage bitmap
    IF st <> 0 OR hbm = 0 THEN
        FUNCTION = -5
        EXIT FUNCTION
    END IF

    hdc = CreateCompatibleDC(0)
    IF hdc <> 0 THEN
        hOld = SelectObject(hdc, hbm)
        SetBkMode hdc, 1
        FOR ri = 0 TO gRegionCount - 1
            isPie = 0
            IF gRgnSeriesCount(ri) > 0 THEN
                si = ri * 4
                IF gSerType(si) = 3 THEN isPie = 1
            END IF
            ' caption
            IF LEN(gRgnCapText(ri)) > 0 THEN
                capSize = gRgnCapSize(ri)
                IF capSize < 8 THEN capSize = 8
                color = ColToARGB(gRgnCapColor(ri))
                s = gRgnCapText(ri)
                IF isPie <> 0 THEN
                    DrawGdiText hdc, gRgnLeft(ri) + gRgnW(ri) / 2, gRgnTop(ri) + 8, s, capSize * 4 / 3, color, gRgnCapBold(ri), 6, "Tahoma"
                ELSE
                    DrawGdiText hdc, gRgnLeft(ri) + gRgnW(ri) / 2, gRgnTop(ri) + 6, s, capSize * 4 / 3, color, gRgnCapBold(ri), 6, "Times New Roman"
                END IF
            END IF
            IF isPie <> 0 THEN
                si = ri * 4
                n = gSerDataCount(si)
                legendStr = gRgnLegend(ri)
                IF LEN(legendStr) > 0 THEN
                    legendSize = gRgnLegendSize(ri)
                    IF legendSize < 6 THEN legendSize = 8
                    IF legendSize >= 10 THEN
                        LayoutLegend ri, gRgnW(ri) - 16, 16, 6, 8
                    ELSE
                        LayoutLegend ri, gRgnW(ri) - 90, 16, 6, 7
                    END IF
                    vcount = CountTokens(legendStr, "*")
                    color = ColToARGB(gRgnLegendColor(ri))
                    FOR i = 0 TO vcount - 1
                        s = GetToken(legendStr, i, "*")
                        rowIdx = gLegItemRow(i)
                        lx = gRgnLeft(ri) + (gRgnW(ri) - gLegRowW(rowIdx)) / 2 + gLegItemX(i)
                        ly1 = gRgnTop(ri) + gRgnH(ri) - 50 - (gLegRows - 1) * 18 + rowIdx * 18
                        DrawGdiText hdc, lx + 18, ly1, s, legendSize * 8 / 5, color, gRgnLegendBold(ri), 0, "Tahoma"
                    NEXT i
                END IF
                IF gSerVLabel(si) <> 0 AND gPieD(ri) > 0 AND n > 0 THEN
                    total = 0
                    FOR i = 0 TO n - 1
                        total = total + gSerData(si * 64 + i)
                    NEXT i
                    IF total > 0 THEN
                        midA = -90.0 + gStartAngle
                        FOR i = 0 TO n - 1
                            sweep = 360.0 * gSerData(si * 64 + i) / total
                            pct = 100.0 * gSerData(si * 64 + i) / total
                            midA = midA + sweep / 2
                            rad = midA * 0.0174532925
                            tx = gPieCx(ri) + COS(rad) * (gPieD(ri) / 2 + 10)
                            ty = gPieCy(ri) + SIN(rad) * (gPieD(ri) / 2 + 10)
                            s = FORMAT$(gSerData(si * 64 + i), "0") & " (" & FORMAT$(pct, "0.00") & "%)"
                            IF tx >= gPieCx(ri) THEN
                                DrawGdiTextBox hdc, tx + 2, ty - 7, s, 10, &HFF000000, 0, "Tahoma"
                            ELSE
                                DrawGdiTextBox hdc, tx - 2, ty - 7, s, 10, &HFF000000, 2, "Tahoma"
                            END IF
                            midA = midA + sweep / 2
                        NEXT i
                    END IF
                END IF
            END IF
            IF gRgnHasGrid(ri) <> 0 THEN
                gx = gRgnLeft(ri) + gRgnGridLeft(ri)
                gy = gRgnTop(ri) + gRgnGridTop(ri)
                gw = gRgnGridW(ri)
                gh = gRgnGridH(ri)
                maxTick = RegionMaxTick(ri)
                intervals = 8
                px = gx + 1
                py = gy + 1
                plotW = gw - 2
                plotH = gh - 2
                ' legend above the grid
                legendStr = gRgnLegend(ri)
                IF LEN(legendStr) > 0 AND gRgnSeriesCount(ri) > 0 THEN
                    LayoutLegend ri, gw, 18, 8, 7
                vcount = CountTokens(legendStr, "*")
                    IF vcount > gRgnSeriesCount(ri) THEN vcount = gRgnSeriesCount(ri)
                    color = ColToARGB(gRgnLegendColor(ri))
                    legendSize = gRgnLegendSize(ri)
                    IF legendSize < 6 THEN legendSize = 8
                    FOR i = 0 TO vcount - 1
                        s = GetToken(legendStr, i, "*")
                        rowIdx = gLegItemRow(i)
                        lx = gx + (gw - gLegRowW(rowIdx)) / 2 + gLegItemX(i)
                        ly1 = gy - 26 - (gLegRows - 1 - rowIdx) * 16
                        DrawGdiText hdc, lx + 18, ly1, s, 11, color, gRgnLegendBold(ri), 0, "Tahoma"
                    NEXT i
                END IF
                ' y-axis labels
                FOR k = 0 TO intervals
                    y1 = gy + gh - gh * k / intervals
                    v = maxTick * k / intervals
                    s = FORMAT$(v, "0")
                    DrawGdiText hdc, gx - 5, y1 - 7, s, 11, &HFF000000, 0, 2, "Tahoma"
                NEXT k
                ' x-axis labels
                IF gRgnHasLA(ri) <> 0 AND gRegionCount > 0 THEN
                    n = gRgnSeriesCount(ri)
                    IF n > 0 THEN
                        si = ri * 4
                        n = gSerDataCount(si)
                    END IF
                    IF n < 1 THEN n = CountTokens(gRgnLAText(ri), "*")
                    slotW = plotW / n
                    color = ColToARGB(gRgnLATextColor(ri))
                    FOR i = 0 TO n - 1
                        s = GetToken(gRgnLAText(ri), i, "*")
                        DrawGdiText hdc, px + i * slotW + slotW / 2, gy + gh + 5, s, 11, color, 0, 6, "Tahoma"
                    NEXT i
                END IF
                ' bar and line value labels
                ns = gRgnSeriesCount(ri)
                IF ns < 1 THEN ns = 1
                FOR j = 0 TO gRgnSeriesCount(ri) - 1
                    si = ri * 4 + j
                    IF gSerType(si) = 1 AND gSerVLabel(si) <> 0 THEN
                        n = gSerDataCount(si)
                        IF n > 0 THEN
                            slotW = plotW / n
                            groupW = slotW * 0.50
                            barW = groupW / gRgnSeriesCount(ri)
                            FOR i = 0 TO n - 1
                                v = gSerData(si * 64 + i)
                                IF v > 0 THEN
                                    bh = v / maxTick * plotH
                                    slotLeft = px + i * slotW
                                    bx = slotLeft + (slotW - groupW) / 2 + j * barW
                                    by = py + plotH - bh
                                    s = FORMAT$(v, "0")
                                    DrawGdiText hdc, bx + barW / 2, by - 15, s, 11, &HFF000000, 1, 6, "Tahoma"
                                END IF
                            NEXT i
                        END IF
                    END IF
                    IF gSerType(si) = 2 AND gSerVLabel(si) <> 0 THEN
                        n = gSerDataCount(si)
                        IF n > 0 THEN
                            slotW = plotW / n
                            FOR i = 0 TO n - 1
                                v = gSerData(si * 64 + i)
                                IF v > 0 THEN
                                    lx1 = px + (i + 0.5) * slotW
                                    ly1 = py + plotH - v / maxTick * plotH
                                    s = FORMAT$(v, "0")
                                    DrawGdiText hdc, lx1, ly1 - 14, s, 10, &HFF000000, 0, 6, "Tahoma"
                                END IF
                            NEXT i
                        END IF
                    END IF
                NEXT j
            END IF
            ' region footer
            IF LEN(gRgnFooter(ri)) > 0 THEN
                s = gRgnFooter(ri)
                DrawGdiText hdc, gRgnLeft(ri) + gRgnW(ri) - 8, gRgnTop(ri) + gRgnH(ri) - 16, s, 11, &HFF404040, 0, 2, "Tahoma"
            END IF
        NEXT ri
        FOR ci = 0 TO 15
            IF gCOType(ci) = 1 AND LEN(gCOText(ci)) > 0 THEN
                color = ColToARGB(gCOTextColor(ci))
                s = gCOText(ci)
                DrawGdiText hdc, gCOX(ci) + gCOW(ci) / 2, gCOY(ci) + 6, s, 21, color, 1, 6, "Tahoma"
            END IF
        NEXT ci
        SelectObject hdc, hOld
        DeleteDC hdc
    END IF

    hbmOut = hbm
    FUNCTION = 1
END FUNCTION

FUNCTION RMC_Draw(BYVAL nCtrlID AS LONG) AS LONG
    LOCAL st AS LONG
    LOCAL hbm AS QUAD
    LOCAL oldBmp AS QUAD
    LOCAL w AS LONG
    LOCAL h AS LONG
    IF ghChart = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    w = gChartW
    h = gChartH
    st = RenderChart(w, h, hbm)
    IF st < 0 THEN
        FUNCTION = st
        EXIT FUNCTION
    END IF
    oldBmp = SendMessageA(ghChart, &H172, 0, hbm)
    ghBitmap = hbm
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_Draw2File(BYVAL nCtrlID AS LONG, BYVAL pFile AS QUAD) AS LONG
    LOCAL st AS LONG
    LOCAL hbm AS QUAD
    LOCAL image AS QUAD
    LOCAL w AS LONG
    LOCAL h AS LONG
    LOCAL enc AS RMCGUID
    LOCAL i AS LONG
    LOCAL b AS BYTE
    LOCAL s AS STRING
    LOCAL wpath AS WSTRING * 260
    w = gChartW
    h = gChartH
    IF w <= 0 THEN w = 600
    IF h <= 0 THEN h = 450
    st = RenderChart(w, h, hbm)
    IF st < 0 THEN
        FUNCTION = st
        EXIT FUNCTION
    END IF
    st = GdipCreateBitmapFromHBITMAP(hbm, 0, image)
    IF st <> 0 THEN
        DeleteObject hbm
        FUNCTION = -6
        EXIT FUNCTION
    END IF

    s = ReadAsciiz(pFile, 1024)
    enc.Data1 = &H557CF406
    IF UCASE$(RIGHT$(s, 4)) = ".JPG" OR UCASE$(RIGHT$(s, 5)) = ".JPEG" THEN
        enc.Data1 = &H557CF401
    ELSEIF UCASE$(RIGHT$(s, 4)) = ".BMP" THEN
        enc.Data1 = &H557CF400
    END IF
    enc.Data2 = &H1A04
    enc.Data3 = &H11D3
    enc.D0 = &H9A
    enc.D1 = &H73
    enc.D2 = &H00
    enc.D3 = &H00
    enc.D4 = &HF8
    enc.D5 = &H1E
    enc.D6 = &HF3
    enc.D7 = &H2E

    MEMORY FILL VARPTR(wpath), 520, BYTE 0
    i = MultiByteToWideChar(0, 0, s, LEN(s), VARPTR(wpath), 259)
    st = GdipSaveImageToFile(image, VARPTR(wpath), enc, 0)
    GdipDisposeImage image
    DeleteObject hbm
    IF st <> 0 THEN
        FUNCTION = -7
    ELSE
        FUNCTION = 0
    END IF
END FUNCTION

FUNCTION RMC_Draw2Printer(BYVAL nCtrlID AS LONG, BYVAL nPrinterDC AS QUAD, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG) AS LONG
    LOCAL st AS LONG
    LOCAL hbm AS QUAD
    LOCAL memdc AS QUAD
    LOCAL w AS LONG
    LOCAL h AS LONG
    LOCAL dw AS LONG
    LOCAL dh AS LONG
    LOCAL rows AS LONG
    LOCAL bmi AS RMC_BITMAPINFOHEADER
    REDIM bits(0 TO 1) AS BYTE
    IF nPrinterDC = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    w = gChartW
    h = gChartH
    IF w <= 0 THEN w = 600
    IF h <= 0 THEN h = 450
    dw = nWidth
    dh = nHeight
    IF dw <= 0 THEN dw = w
    IF dh <= 0 THEN dh = h
    st = RenderChart(w, h, hbm)
    IF st < 0 THEN
        FUNCTION = st
        EXIT FUNCTION
    END IF
    REDIM bits(0 TO w * h * 4 - 1) AS BYTE
    bmi.biSize = 40
    bmi.biWidth = w
    bmi.biHeight = -h
    bmi.biPlanes = 1
    bmi.biBitCount = 32
    bmi.biCompression = 0
    bmi.biSizeImage = 0
    bmi.biXPelsPerMeter = 0
    bmi.biYPelsPerMeter = 0
    bmi.biClrUsed = 0
    bmi.biClrImportant = 0
    memdc = CreateCompatibleDC(0)
    IF memdc = 0 THEN
        DeleteObject hbm
        FUNCTION = -8
        EXIT FUNCTION
    END IF
    rows = GetDIBits(memdc, hbm, 0, h, VARPTR(bits(0)), bmi, 0)
    DeleteDC memdc
    IF rows = 0 THEN
        DeleteObject hbm
        FUNCTION = -8
        EXIT FUNCTION
    END IF
    st = StretchDIBits(nPrinterDC, nLeft, nTop, dw, dh, 0, 0, w, h, VARPTR(bits(0)), bmi, 0, &H00CC0020)
    DeleteObject hbm
    IF st = 0 THEN
        FUNCTION = -8
    ELSE
        FUNCTION = 0
    END IF
END FUNCTION

' ---------------------------------------------------------------------------
' Non-I wrappers and additional public API (186-function contract)
' ---------------------------------------------------------------------------

FUNCTION RMC_CreateChart(BYVAL nParentHndl AS LONG, BYVAL nCtrlId AS LONG, BYVAL nX AS LONG, BYVAL nY AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL nBackColor AS LONG, BYVAL nCtrlStyle AS LONG, BYVAL nExportOnly AS LONG, BYREF sBgImage AS ASCIIZ, BYREF sFontName AS ASCIIZ, BYVAL nToolTipWidth AS LONG, BYVAL nBitmapBKColor AS LONG) AS LONG
    LOCAL T AS tRMC_CHART
    T.nLeft = nX
    T.nTop = nY
    T.nWidth = nWidth
    T.nHeight = nHeight
    T.nBackColor = nBackColor
    T.nCtrlStyle = nCtrlStyle
    T.nExportOnly = nExportOnly
    T.sBgImage = sBgImage
    T.sFontName = sFontName
    T.nToolTipWidth = nToolTipWidth
    T.nBitmapBKColor = nBitmapBKColor
    FUNCTION = RMC_CreateChartI(nParentHndl, nCtrlId, T)
END FUNCTION

FUNCTION RMC_AddRegion(BYVAL nCtrlID AS LONG, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYREF sFooter AS ASCIIZ, BYVAL nShowBorder AS LONG) AS LONG
    LOCAL T AS tRMC_REGION
    T.nLeft = nLeft
    T.nTop = nTop
    T.nWidth = nWidth
    T.nHeight = nHeight
    T.sFooter = sFooter
    T.nShowBorder = nShowBorder
    FUNCTION = RMC_AddRegionI(nCtrlID, T)
END FUNCTION

FUNCTION RMC_AddCaption(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sCaption AS ASCIZ, BYVAL nTitelBackColor AS LONG, BYVAL nTitelTextColor AS LONG, BYVAL nTitelFontSize AS LONG, BYVAL nTitelIsBold AS LONG) AS LONG
    LOCAL T AS tRMC_CAPTION
    T.nBackColor = nTitelBackColor
    T.nTextColor = nTitelTextColor
    T.nFontSize = nTitelFontSize
    T.nIsBold = nTitelIsBold
    T.sText = sCaption
    FUNCTION = RMC_AddCaptionI(nCtrlID, nRegion, T)
END FUNCTION

FUNCTION RMC_AddLegend(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sLegendText AS ASCIZ, BYVAL nLegendAlign AS LONG, BYVAL nLegendBackColor AS LONG, BYVAL nLegendStyle AS LONG, BYVAL nLegendTextColor AS LONG, BYVAL nLegendFontSize AS LONG, BYVAL nLegendIsBold AS LONG) AS LONG
    LOCAL T AS tRMC_LEGEND
    T.nLegendAlign = nLegendAlign
    T.nLegendBackColor = nLegendBackColor
    T.nLegendStyle = nLegendStyle
    T.nLegendTextColor = nLegendTextColor
    T.nLegendFontSize = nLegendFontSize
    T.nLegendIsBold = nLegendIsBold
    FUNCTION = RMC_AddLegendI(nCtrlID, nRegion, VARPTR(sLegendText), T)
END FUNCTION

FUNCTION RMC_AddGrid(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nBackColor AS LONG, BYVAL nAsGradient AS LONG, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL nBiColor AS LONG) AS LONG
    LOCAL T AS tRMC_GRID
    T.nGridBackColor = nBackColor
    T.nAsGradient = nAsGradient
    T.nBiColor = nBiColor
    T.nLeft = nLeft
    T.nTop = nTop
    T.nWidth = nWidth
    T.nHeight = nHeight
    FUNCTION = RMC_AddGridI(nCtrlID, nRegion, T)
END FUNCTION

FUNCTION RMC_AddDataAxis(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG, BYVAL nMinValue AS DOUBLE, BYVAL nMaxValue AS DOUBLE, BYVAL nTickCount AS LONG, BYVAL nFontsize AS LONG, BYVAL nTextColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nLineStyle AS LONG, BYVAL nDecimalDigits AS LONG, BYREF sUnit AS ASCIZ, BYREF sText AS ASCIZ, BYREF sLabels AS ASCIZ, BYVAL nLabelAlignment AS LONG) AS LONG
    LOCAL T AS tRMC_DATAAXIS
    T.nAlignment = nAlignment
    T.nMinValue = nMinValue
    T.nMaxValue = nMaxValue
    T.nTickCount = nTickCount
    T.nFontsize = nFontsize
    T.nTextColor = nTextColor
    T.nLineColor = nLineColor
    T.nLineStyle = nLineStyle
    T.nDecimalDigits = nDecimalDigits
    T.nLabelAlignment = nLabelAlignment
    T.sUnit = sUnit
    T.sText = sText
    T.sLabels = sLabels
    FUNCTION = RMC_AddDataAxisI(nCtrlID, nRegion, T)
END FUNCTION

FUNCTION RMC_AddLabelAxis(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sLabel AS ASCIZ, BYVAL nCount AS LONG, BYVAL nTickCount AS LONG, BYVAL nAlignment AS LONG, BYVAL nFontsize AS LONG, BYVAL nTextColor AS LONG, BYVAL nTextAlignment AS LONG, BYVAL nLineColor AS LONG, BYVAL nLineStyle AS LONG, BYREF sText AS ASCIZ) AS LONG
    LOCAL T AS tRMC_LABELAXIS
    T.nCount = nCount
    T.nTickCount = nTickCount
    T.nAlignment = nAlignment
    T.nFontsize = nFontsize
    T.nTextColor = nTextColor
    T.nTextAlignment = nTextAlignment
    T.nLineColor = nLineColor
    T.nLineStyle = nLineStyle
    T.sText = sText
    FUNCTION = RMC_AddLabelAxisI(nCtrlID, nRegion, VARPTR(sLabel), T)
END FUNCTION

FUNCTION RMC_AddBarSeries(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYVAL nType AS LONG, BYVAL nStyle AS LONG, BYVAL nIsLucent AS LONG, BYVAL nColor AS LONG, BYVAL nIsHorizontal AS LONG, BYVAL nWhichDataAxis AS LONG, BYVAL nValueLabelOn AS LONG, BYVAL nPointsPerColumn AS LONG, BYVAL nHatchMode AS LONG) AS LONG
    LOCAL T AS tRMC_BARSERIES
    T.nType = nType
    T.nStyle = nStyle
    T.nIsLucent = nIsLucent
    T.nColor = nColor
    T.nIsHorizontal = nIsHorizontal
    T.nWhichDataAxis = nWhichDataAxis
    T.nValueLabelOn = nValueLabelOn
    T.nPointsPerColumn = nPointsPerColumn
    T.nHatchMode = nHatchMode
    FUNCTION = RMC_AddBarSeriesI(nCtrlId, nRegion, nFirstDataValue, nDataValuesCount, T)
END FUNCTION

FUNCTION RMC_AddLineSeries(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYREF nFirstPPCValue AS LONG, BYVAL nPPCValuesCount AS LONG, BYVAL nChartType AS LONG, BYVAL nStyle AS LONG, BYVAL nLineStyle AS LONG, BYVAL nIsLucent AS LONG, BYVAL nColor AS LONG, BYVAL nChartSymbol AS LONG, BYVAL nWhichDataAxis AS LONG, BYVAL nValueLabelOn AS LONG, BYVAL nHatchMode AS LONG) AS LONG
    LOCAL T AS tRMC_LINESERIES
    T.nType = nChartType
    T.nStyle = nStyle
    T.nLineStyle = nLineStyle
    T.nIsLucent = nIsLucent
    T.nColor = nColor
    T.nSeriesSymbol = nChartSymbol
    T.nWhichDataAxis = nWhichDataAxis
    T.nValueLabelOn = nValueLabelOn
    T.nHatchMode = nHatchMode
    FUNCTION = RMC_AddLineSeriesI(nCtrlID, nRegion, nFirstDataValue, nDataValuesCount, nFirstPPCValue, nPPCValuesCount, T)
END FUNCTION

FUNCTION RMC_AddGridlessSeries(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYREF nFirstColorElement AS LONG, BYVAL nColorElementsCount AS LONG, BYVAL nStyle AS LONG, BYVAL nPieAlignment AS LONG, BYVAL nExplodemode AS LONG, BYVAL nIsLucent AS LONG, BYVAL nValueLabelOn AS LONG, BYVAL nHatchMode AS LONG, BYVAL nStartAngle AS LONG) AS LONG
    LOCAL T AS tRMC_GRIDLESSSERIES
    T.nStyle = nStyle
    T.nPieAlignment = nPieAlignment
    T.nExplodemode = nExplodemode
    T.nIsLucent = nIsLucent
    T.nValueLabelOn = nValueLabelOn
    T.nHatchMode = nHatchMode
    T.nStartAngle = nStartAngle
    FUNCTION = RMC_AddGridlessSeriesI(nCtrlID, nRegion, nFirstDataValue, nDataValuesCount, nFirstColorElement, nColorElementsCount, T)
END FUNCTION

FUNCTION RMC_SetCaptionText(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sText AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN
        gRgnCapText(ri) = sText
        gCaption = sText
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCaptionBGColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnCapBG(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCaptionTextColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnCapColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCaptionFontSize(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontSize AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnCapSize(ri) = nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCaptionFontBold(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontBold AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnCapBold(ri) = nFontBold
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCtrlBGColor(BYVAL nCtrlId AS LONG, BYVAL nColor AS LONG) AS LONG
    gChartBG = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCtrlFont(BYVAL nCtrlId AS LONG, BYREF sFontName AS ASCIIZ) AS LONG
    gChartFont = sFontName
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLegendAlign(ri) = nAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendBGColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLegendBG(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendFontBold(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontBold AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLegendBold(ri) = nFontBold
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendFontSize(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontSize AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLegendSize(ri) = nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendHide(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nHide AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLegendHide(ri) = nHide
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendStyle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nStyle AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLegendStyle(ri) = nStyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendText(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sLegendText AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN
        gRgnLegend(ri) = sLegendText
        gLegend = sLegendText
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLegendTextColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLegendColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetRegionMargin(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN
        gRgnLeft(ri) = nLeft
        gRgnTop(ri) = nTop
        gRgnW(ri) = nWidth
        gRgnH(ri) = nHeight
        gRgnMarginL(ri) = nLeft
        gRgnMarginT(ri) = nTop
        gRgnMarginW(ri) = nWidth
        gRgnMarginH(ri) = nHeight
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetRegionBorder(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nShowBorder AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnShowBorder(ri) = nShowBorder
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetGridBGColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnGridBack(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetGridBiColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nBiColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnGridBi(ri) = nBiColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetGridGradient(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nHasGradient AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnGridGrad(ri) = nHasGradient
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetGridMargin(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN
        gRgnGridLeft(ri) = nLeft
        gRgnGridTop(ri) = nTop
        gRgnGridW(ri) = nWidth
        gRgnGridH(ri) = nHeight
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetHelpingGrid(BYVAL nCtrlID AS LONG, BYVAL nSize AS LONG, BYVAL nGridColor AS LONG) AS LONG
    gGridHelpSize = nSize
    gGridHelpColor = nGridColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDAAalign(ri) = nAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXDecimalDigits(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nDecimalDigits AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDADecimals(ri) = nDecimalDigits
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXFontSize(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontSize AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDAFont(ri) = nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXLabelAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nLabelAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDAAalign(ri) = nLabelAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXLabels(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sLabels AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDALabels(ri) = sLabels
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXLineColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDALineColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXLineStyle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nStyle AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDALineStyle(ri) = nStyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXMaxValue(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nMaxValue AS DOUBLE) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDAMax(ri) = nMaxValue
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXMinValue(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nMinValue AS DOUBLE) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDAMin(ri) = nMinValue
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXText(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sText AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDAText(ri) = sText
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXTextColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDATextColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXTickcount(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nTickCount AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDATicks(ri) = nTickCount
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetDAXUnit(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sUnit AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnDAUnit(ri) = sUnit
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLAAlign(ri) = nAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXCount(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nLabelAxisCount AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLACount(ri) = nLabelAxisCount
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXFontSize(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontSize AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLAFont(ri) = nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXLabelAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLALabelAlign(ri) = nAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXLabels(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sLabels AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN
        gRgnLAText(ri) = sLabels
        gRgnLALabels(ri) = sLabels
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXLabelsFile(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYREF sFileName AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLALabels(ri) = sFileName
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXLabelsRange(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nFirst AS LONG, BYVAL nLast AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN
        gRgnLACount(ri) = nLast - nFirst + 1
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXLineColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLALineColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXLineStyle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nStyle AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLALineStyle(ri) = nStyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXText(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sText AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLAUnit(ri) = sText
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXTextColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLATextColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetLAXTickCount(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nTickCount AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gRgnLATick(ri) = nTickCount
    FUNCTION = 0
END FUNCTION

FUNCTION SeriesSlot(BYVAL nRegion AS LONG, BYVAL nSeries AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    si = ri * 4 + nSeries - 1
    IF si < 0 OR si > 23 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    FUNCTION = si
END FUNCTION

FUNCTION RMC_SetSeriesColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerColor(si) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesExplodeMode(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nExplodeMode AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerExplode(si) = nExplodeMode
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesDataAxis(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nWhichAxis AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerDataAxis(si) = nWhichAxis
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesDataFile(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYREF sFileName AS ASCIIZ) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerDataFile(si) = sFileName
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesDataRange(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nFirst AS LONG, BYVAL nLast AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN
        gSerFirst(si) = nFirst
        gSerLast(si) = nLast
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesHatchMode(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nHatchMode AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerHatch(si) = nHatchMode
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesHide(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nHide AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerHide(si) = nHide
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesHighLowColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nColorLow AS LONG, BYVAL nColorHigh AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN
        gSerLowColor(si) = nColorLow
        gSerHighColor(si) = nColorHigh
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesLinestyle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nLinestyle AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerLineStyle(si) = nLinestyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesLucent(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nLucent AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerLucent(si) = nLucent
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesPPColumn(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nPointsPerColumn AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerPPC(si) = nPointsPerColumn
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesPPColumnArray(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYREF nFirstPPCValue AS LONG, BYVAL nPPCValuesCount AS LONG) AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL p AS QUAD
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN
        n = nPPCValuesCount
        IF n > 64 THEN n = 64
        IF n < 0 THEN n = 0
        gSerPPCCount(si) = n
        p = VARPTR(nFirstPPCValue)
        FOR i = 0 TO n - 1
            gSerPPCVal(si * 64 + i) = PEEK(LONG, p + i * 4)
        NEXT i
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesSingleData(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nData AS DOUBLE, BYVAL nDataIndex AS LONG) AS LONG
    LOCAL si AS LONG
    LOCAL di AS LONG
    si = SeriesSlot(nRegion, nSeries)
    di = nDataIndex - 1
    IF si >= 0 AND di >= 0 AND di < 64 THEN gSerData(si * 64 + di) = nData
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesStartAngle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nStartAngle AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerStartAngle(si) = nStartAngle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesStyle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nStyle AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerBarStyle(si) = nStyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesSymbol(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nSymbol AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerSymbol(si) = nSymbol
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesValuelabel(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nValuelabel AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerVLabel(si) = nValuelabel
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesVertical(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nVertical AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerVertical(si) = nVertical
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesXAxis(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nWhichXAxis AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerXAxis(si) = nWhichXAxis
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSeriesYAxis(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nWhichYAxis AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si >= 0 THEN gSerYAxis(si) = nWhichYAxis
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetSingleBarColors(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstColorElement AS LONG, BYVAL nColorElementsCount AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL p AS QUAD
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN
        n = nColorElementsCount
        IF n > 64 THEN n = 64
        IF n < 0 THEN n = 0
        p = VARPTR(nFirstColorElement)
        FOR i = 0 TO n - 1
            gSerColors(ri * 4 * 64 + i) = PEEK(LONG, p + i * 4)
        NEXT i
        gSerColorCount(ri * 4) = n
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetToolTipWidth(BYVAL nCtrlID AS LONG, BYVAL nWidth AS LONG) AS LONG
    gToolTipW = nWidth
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetCustomToolTipText(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nDataIndex AS LONG, BYREF sText AS ASCIIZ) AS LONG
    LOCAL si AS LONG
    LOCAL di AS LONG
    si = SeriesSlot(nRegion, nSeries)
    di = nDataIndex - 1
    IF si >= 0 AND di >= 0 AND di < 64 THEN gCustomTip(si * 64 + di) = sText
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetRMCFile(BYVAL nCtrlID AS LONG, BYREF sRMCFile AS ASCIIZ) AS LONG
    gChartFile = sRMCFile
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisAlign(ri) = nAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisAlign(ri) = nAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXDecimalDigits(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nDecimalDigits AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisDecimals(ri) = nDecimalDigits
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXDecimalDigits(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nDecimalDigits AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisDecimals(ri) = nDecimalDigits
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXFontSize(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontSize AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisFont(ri) = nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXFontSize(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nFontSize AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisFont(ri) = nFontSize
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXLabels(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sLabels AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisLabels(ri) = sLabels
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXLabels(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sLabels AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisLabels(ri) = sLabels
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXLabelAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nLabelAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisLabelAlign(ri) = nLabelAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXLabelAlignment(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nLabelAlignment AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisLabelAlign(ri) = nLabelAlignment
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXLineColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisLineColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXLineColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisLineColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXLineStyle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nStyle AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisLineStyle(ri) = nStyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXLineStyle(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nStyle AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisLineStyle(ri) = nStyle
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXMaxValue(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nMaxValue AS DOUBLE) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisMax(ri) = nMaxValue
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXMaxValue(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nMaxValue AS DOUBLE) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisMax(ri) = nMaxValue
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXMinValue(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nMinValue AS DOUBLE) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisMin(ri) = nMinValue
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXMinValue(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nMinValue AS DOUBLE) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisMin(ri) = nMinValue
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXText(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sText AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisText(ri) = sText
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXText(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sText AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisText(ri) = sText
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXTextColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisTextColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXTextColor(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nColor AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisTextColor(ri) = nColor
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXTickcount(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nTickCount AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisTick(ri) = nTickCount
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXTickcount(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nTickCount AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisTick(ri) = nTickCount
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetXAXUnit(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sUnit AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gXAxisUnit(ri) = sUnit
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_SetYAXUnit(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF sUnit AS ASCIIZ) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri >= 0 AND ri <= 5 THEN gYAxisUnit(ri) = sUnit
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddXAxisI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF T AS tRMC_XYAXIS) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gXAxisAlign(ri) = T.nAlignment
    gXAxisMin(ri) = T.nMinValue
    gXAxisMax(ri) = T.nMaxValue
    gXAxisTick(ri) = T.nTickCount
    gXAxisFont(ri) = T.nFontsize
    gXAxisTextColor(ri) = T.nTextColor
    gXAxisLineColor(ri) = T.nLineColor
    gXAxisLineStyle(ri) = T.nLineStyle
    gXAxisDecimals(ri) = T.nDecimalDigits
    gXAxisLabelAlign(ri) = T.nLabelAlignment
    gXAxisUnit(ri) = T.sUnit
    gXAxisText(ri) = T.sText
    gXAxisLabels(ri) = T.sLabels
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddYAxisI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF T AS tRMC_XYAXIS) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gYAxisAlign(ri) = T.nAlignment
    gYAxisMin(ri) = T.nMinValue
    gYAxisMax(ri) = T.nMaxValue
    gYAxisTick(ri) = T.nTickCount
    gYAxisFont(ri) = T.nFontsize
    gYAxisTextColor(ri) = T.nTextColor
    gYAxisLineColor(ri) = T.nLineColor
    gYAxisLineStyle(ri) = T.nLineStyle
    gYAxisDecimals(ri) = T.nDecimalDigits
    gYAxisLabelAlign(ri) = T.nLabelAlignment
    gYAxisUnit(ri) = T.sUnit
    gYAxisText(ri) = T.sText
    gYAxisLabels(ri) = T.sLabels
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddXAxis(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG, BYVAL nMinValue AS DOUBLE, BYVAL nMaxValue AS DOUBLE, BYVAL nTickCount AS LONG, BYVAL nFontsize AS LONG, BYVAL nTextColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nLineStyle AS LONG, BYVAL nDecimalDigits AS LONG, BYREF sUnit AS ASCIZ, BYREF sText AS ASCIZ, BYREF sLables AS ASCIZ, BYVAL nLabelAlignment AS LONG) AS LONG
    LOCAL T AS tRMC_XYAXIS
    T.nAlignment = nAlignment
    T.nMinValue = nMinValue
    T.nMaxValue = nMaxValue
    T.nTickCount = nTickCount
    T.nFontsize = nFontsize
    T.nTextColor = nTextColor
    T.nLineColor = nLineColor
    T.nLineStyle = nLineStyle
    T.nDecimalDigits = nDecimalDigits
    T.nLabelAlignment = nLabelAlignment
    T.sUnit = sUnit
    T.sText = sText
    T.sLabels = sLables
    FUNCTION = RMC_AddXAxisI(nCtrlID, nRegion, T)
END FUNCTION

FUNCTION RMC_AddYAxis(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nAlignment AS LONG, BYVAL nMinValue AS DOUBLE, BYVAL nMaxValue AS DOUBLE, BYVAL nTickCount AS LONG, BYVAL nFontsize AS LONG, BYVAL nTextColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nLineStyle AS LONG, BYVAL nDecimalDigits AS LONG, BYREF sUnit AS ASCIZ, BYREF sText AS ASCIZ, BYREF sLables AS ASCIZ, BYVAL nLabelAlignment AS LONG) AS LONG
    LOCAL T AS tRMC_XYAXIS
    T.nAlignment = nAlignment
    T.nMinValue = nMinValue
    T.nMaxValue = nMaxValue
    T.nTickCount = nTickCount
    T.nFontsize = nFontsize
    T.nTextColor = nTextColor
    T.nLineColor = nLineColor
    T.nLineStyle = nLineStyle
    T.nDecimalDigits = nDecimalDigits
    T.nLabelAlignment = nLabelAlignment
    T.sUnit = sUnit
    T.sText = sText
    T.sLabels = sLables
    FUNCTION = RMC_AddYAxisI(nCtrlID, nRegion, T)
END FUNCTION

FUNCTION RMC_AddHighLowSeries(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYREF nFirstPPCValue AS LONG, BYVAL nPPCValuesCount AS LONG, BYVAL nStyle AS LONG, BYVAL nWhichDataAxis AS LONG, BYVAL nColorLow AS LONG, BYVAL nColorHigh AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL cnt AS LONG
    LOCAL pcnt AS LONG
    LOCAL pd AS QUAD
    LOCAL pp AS QUAD
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF gRgnSeriesCount(ri) >= 4 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    si = ri * 4 + gRgnSeriesCount(ri)
    gSerType(si) = 4
    gSerBarStyle(si) = nStyle
    gSerDataAxis(si) = nWhichDataAxis
    gSerLowColor(si) = nColorLow
    gSerHighColor(si) = nColorHigh
    cnt = nDataValuesCount
    IF cnt > 64 THEN cnt = 64
    IF cnt < 0 THEN cnt = 0
    gSerDataCount(si) = cnt
    pd = VARPTR(nFirstDataValue)
    FOR i = 0 TO cnt - 1
        IF pd <> 0 THEN gSerData(si * 64 + i) = PEEK(DOUBLE, pd + i * 8) ELSE gSerData(si * 64 + i) = 0
    NEXT i
    pcnt = nPPCValuesCount
    IF pcnt > 64 THEN pcnt = 64
    IF pcnt < 0 THEN pcnt = 0
    gSerPPCCount(si) = pcnt
    pp = VARPTR(nFirstPPCValue)
    FOR i = 0 TO pcnt - 1
        IF pp <> 0 THEN gSerPPCVal(si * 64 + i) = PEEK(LONG, pp + i * 4) ELSE gSerPPCVal(si * 64 + i) = 0
    NEXT i
    gRgnSeriesCount(ri) = gRgnSeriesCount(ri) + 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddVolumeBarSeries(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstDataValue AS DOUBLE, BYVAL nDataValuesCount AS LONG, BYREF nFirstPPCValue AS LONG, BYVAL nPPCValuesCount AS LONG, BYVAL nColor AS LONG, BYVAL nWhichDataAxis AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL cnt AS LONG
    LOCAL pcnt AS LONG
    LOCAL pd AS QUAD
    LOCAL pp AS QUAD
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF gRgnSeriesCount(ri) >= 4 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    si = ri * 4 + gRgnSeriesCount(ri)
    gSerType(si) = 5
    gSerColor(si) = nColor
    gSerDataAxis(si) = nWhichDataAxis
    cnt = nDataValuesCount
    IF cnt > 64 THEN cnt = 64
    IF cnt < 0 THEN cnt = 0
    gSerDataCount(si) = cnt
    pd = VARPTR(nFirstDataValue)
    FOR i = 0 TO cnt - 1
        IF pd <> 0 THEN gSerData(si * 64 + i) = PEEK(DOUBLE, pd + i * 8) ELSE gSerData(si * 64 + i) = 0
    NEXT i
    pcnt = nPPCValuesCount
    IF pcnt > 64 THEN pcnt = 64
    IF pcnt < 0 THEN pcnt = 0
    gSerPPCCount(si) = pcnt
    pp = VARPTR(nFirstPPCValue)
    FOR i = 0 TO pcnt - 1
        IF pp <> 0 THEN gSerPPCVal(si * 64 + i) = PEEK(LONG, pp + i * 4) ELSE gSerPPCVal(si * 64 + i) = 0
    NEXT i
    gRgnSeriesCount(ri) = gRgnSeriesCount(ri) + 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddXYSeriesI(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstXDataValue AS DOUBLE, BYVAL nDataXValuesCount AS LONG, BYREF nFirstYDataValue AS DOUBLE, BYVAL nDataYValuesCount AS LONG, BYREF T AS tRMC_XYSERIES) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL nx AS LONG
    LOCAL ny AS LONG
    LOCAL px AS QUAD
    LOCAL py AS QUAD
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF gRgnSeriesCount(ri) >= 4 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    si = ri * 4 + gRgnSeriesCount(ri)
    gSerType(si) = 6
    gSerColor(si) = T.nColor
    gSerBarStyle(si) = T.nStyle
    gSerLineStyle(si) = T.nLineStyle
    gSerSymbol(si) = T.nSeriesSymbol
    gSerXAxis(si) = T.nWhichXAxis
    gSerYAxis(si) = T.nWhichYAxis
    gSerVLabel(si) = T.nValueLabelOn
    nx = nDataXValuesCount
    IF nx > 64 THEN nx = 64
    IF nx < 0 THEN nx = 0
    ny = nDataYValuesCount
    IF ny > 64 THEN ny = 64
    IF ny < 0 THEN ny = 0
    gSerXDataCount(si) = nx
    gSerDataCount(si) = ny
    px = VARPTR(nFirstXDataValue)
    py = VARPTR(nFirstYDataValue)
    FOR i = 0 TO nx - 1
        IF px <> 0 THEN gSerXData(si * 64 + i) = PEEK(DOUBLE, px + i * 8) ELSE gSerXData(si * 64 + i) = 0
    NEXT i
    FOR i = 0 TO ny - 1
        IF py <> 0 THEN gSerData(si * 64 + i) = PEEK(DOUBLE, py + i * 8) ELSE gSerData(si * 64 + i) = 0
    NEXT i
    gRgnSeriesCount(ri) = gRgnSeriesCount(ri) + 1
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddXYSeries(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nFirstXDataValue AS DOUBLE, BYVAL nDataXValuesCount AS LONG, BYREF nFirstYDataValue AS DOUBLE, BYVAL nDataYValuesCount AS LONG, BYVAL nColor AS LONG, BYVAL nStyle AS LONG, BYVAL nLineStyle AS LONG, BYVAL nSymbolStyle AS LONG, BYVAL nWhichXAxis AS LONG, BYVAL nWhichYAxis AS LONG, BYVAL nValueLabelOn AS LONG) AS LONG
    LOCAL T AS tRMC_XYSERIES
    T.nColor = nColor
    T.nStyle = nStyle
    T.nLineStyle = nLineStyle
    T.nSeriesSymbol = nSymbolStyle
    T.nWhichXAxis = nWhichXAxis
    T.nWhichYAxis = nWhichYAxis
    T.nValueLabelOn = nValueLabelOn
    FUNCTION = RMC_AddXYSeriesI(nCtrlID, nRegion, nFirstXDataValue, nDataXValuesCount, nFirstYDataValue, nDataYValuesCount, T)
END FUNCTION

FUNCTION RMC_COBox(BYVAL nCtrlID AS LONG, BYVAL nCOIndex AS LONG, BYVAL nLeft AS LONG, BYVAL nTop AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL nStyle AS LONG, BYVAL nBGColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nTransparency AS LONG) AS LONG
    LOCAL idx AS LONG
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        gCOType(idx) = 8
        gCOX(idx) = nLeft
        gCOY(idx) = nTop
        gCOW(idx) = nWidth
        gCOH(idx) = nHeight
        gCOStyle(idx) = nStyle
        gCOBg(idx) = nBGColor
        gCOLine(idx) = nLineColor
        gCOTrans(idx) = nTransparency
        gCOVisible(idx) = 0
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_CODash(BYVAL nCtrlId AS LONG, BYVAL nCOIndex AS LONG, BYVAL nXStart AS LONG, BYVAL nYStart AS LONG, BYVAL nXEnd AS LONG, BYVAL nYEnd AS LONG, BYVAL nStyle AS LONG, BYVAL nColor AS LONG, BYVAL nAsSpline AS LONG, BYVAL nLineWidth AS LONG, BYVAL nStartCap AS LONG, BYVAL nEndCap AS LONG) AS LONG
    LOCAL idx AS LONG
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        gCOType(idx) = 7
        gCOX(idx) = nXStart
        gCOY(idx) = nYStart
        gCOW(idx) = nXEnd
        gCOH(idx) = nYEnd
        gCOPolyN(idx) = 2
        gCOPolyX(idx * 8) = nXStart
        gCOPolyY(idx * 8) = nYStart
        gCOPolyX(idx * 8 + 1) = nXEnd
        gCOPolyY(idx * 8 + 1) = nYEnd
        gCOStyle(idx) = nStyle
        gCOLine(idx) = nColor
        gCOAsSpline(idx) = nAsSpline
        gCOLineWidth(idx) = nLineWidth
        gCOStartCap(idx) = nStartCap
        gCOEndCap(idx) = nEndCap
        gCOVisible(idx) = 0
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COLine(BYVAL nCtrlId AS LONG, BYVAL nCOIndex AS LONG, BYREF nXPoints AS LONG, BYREF nYPoints AS LONG, BYVAL nPointsCount AS LONG, BYVAL nStyle AS LONG, BYVAL nColor AS LONG, BYVAL nAsSpline AS LONG, BYVAL nLineWidth AS LONG, BYVAL nStartCap AS LONG, BYVAL nEndCap AS LONG) AS LONG
    LOCAL idx AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL px AS QUAD
    LOCAL py AS QUAD
    idx = nCOIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        n = nPointsCount
        IF n > 16 THEN n = 16
        IF n < 0 THEN n = 0
        gCOType(idx) = 6
        gCOPolyN(idx) = n
        gCOPointsCount(idx) = n
        gCOStyle(idx) = nStyle
        gCOLine(idx) = nColor
        gCOAsSpline(idx) = nAsSpline
        gCOLineWidth(idx) = nLineWidth
        gCOStartCap(idx) = nStartCap
        gCOEndCap(idx) = nEndCap
        gCOVisible(idx) = 0
        px = VARPTR(nXPoints)
        py = VARPTR(nYPoints)
        FOR i = 0 TO n - 1
            gCOPolyX(idx * 8 + i) = PEEK(LONG, px + i * 4)
            gCOPolyY(idx * 8 + i) = PEEK(LONG, py + i * 4)
        NEXT i
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_CODelete(BYVAL nCtrlId AS LONG, BYVAL nIndex AS LONG) AS LONG
    LOCAL idx AS LONG
    idx = nIndex - 1
    IF idx >= 0 AND idx <= 15 THEN
        gCOType(idx) = 0
        gCOPolyN(idx) = 0
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COGetTextWH(BYVAL nCtrlID AS LONG, BYVAL nIndex AS LONG, BYREF nWH AS LONG) AS LONG
    LOCAL idx AS LONG
    LOCAL w AS LONG
    LOCAL h AS LONG
    idx = nIndex - 1
    w = 80
    h = 20
    IF idx >= 0 AND idx <= 15 THEN
        IF gCOW(idx) > 0 THEN w = gCOW(idx)
        IF gCOH(idx) > 0 THEN h = gCOH(idx)
    END IF
    POKE LONG, VARPTR(nWH), w
    POKE LONG, VARPTR(nWH) + 4, h
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_COVisible(BYVAL nCtrlId AS LONG, BYVAL nIndex AS LONG, BYVAL nHide AS LONG) AS LONG
    LOCAL idx AS LONG
    idx = nIndex - 1
    IF idx >= 0 AND idx <= 15 THEN gCOVisible(idx) = nHide
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_AddToolTips(BYVAL nCtrlID AS LONG, BYVAL hWnd AS LONG, BYVAL nToolTipWidth AS LONG) AS LONG
    gToolTipHWND = hWnd
    IF nToolTipWidth > 0 THEN gToolTipW = nToolTipWidth
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_ShowToolTips(BYVAL nCtrlID AS LONG, BYVAL nX AS LONG, BYVAL nY AS LONG) AS LONG
    FUNCTION = 0
END FUNCTION

FUNCTION EnsureGdiplus() AS LONG
    LOCAL gsi AS GdiplusStartupInput
    LOCAL st AS LONG
    IF gToken = 0 THEN
        gsi.GdiplusVersion = 1
        gsi.DebugEventCallback = 0
        gsi.SuppressBackgroundThread = 0
        gsi.SuppressExternalCodecs = 0
        st = GdiplusStartup(gToken, gsi, 0)
    END IF
    FUNCTION = gToken
END FUNCTION

SUB TokenizeToTmp(BYVAL s AS STRING)
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL ch AS STRING
    LOCAL sep AS STRING
    LOCAL tokCur AS STRING
    LOCAL tok AS STRING
    gTmpCount = 0
    n = LEN(s)
    IF n = 0 THEN EXIT SUB
    sep = " "
    FOR i = 1 TO n
        ch = MID$(s, i, 1)
        IF ch = "|" OR ch = ";" OR ch = "," OR ch = "*" OR ch = CHR$(9) THEN
            sep = ch
            EXIT FOR
        END IF
    NEXT i
    tokCur = ""
    FOR i = 1 TO n
        ch = MID$(s, i, 1)
        IF ch = sep THEN
            tok = TRIM$(tokCur)
            IF LEN(tok) > 0 AND gTmpCount < 4096 THEN
                gTmpStr(gTmpCount) = tok
                gTmpCount = gTmpCount + 1
            END IF
            tokCur = ""
        ELSE
            tokCur = tokCur + ch
        END IF
    NEXT i
    tok = TRIM$(tokCur)
    IF LEN(tok) > 0 AND gTmpCount < 4096 THEN
        gTmpStr(gTmpCount) = tok
        gTmpCount = gTmpCount + 1
    END IF
END SUB

FUNCTION ReadChartDimFromFile(BYVAL sFile AS STRING, BYREF w AS LONG, BYREF h AS LONG) AS LONG
    LOCAL f AS LONG
    LOCAL s1 AS STRING
    LOCAL s2 AS STRING
    LOCAL l1 AS LONG
    LOCAL l2 AS LONG
    IF LEN(DIR$(sFile)) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    f = FREEFILE
    OPEN sFile FOR INPUT AS #f
    LINE INPUT #f, s1
    LINE INPUT #f, s2
    CLOSE #f
    TokenizeToTmp s2
    IF gTmpCount >= 2 THEN
        l1 = VAL(gTmpStr(0))
        l2 = VAL(gTmpStr(1))
        IF l1 > 0 THEN w = l1
        IF l2 > 0 THEN h = l2
        FUNCTION = 0
    ELSE
        FUNCTION = -2
    END IF
END FUNCTION

FUNCTION RMC_GetCtrlLeft(BYVAL nCtrlID AS LONG) AS LONG
    FUNCTION = gChartX
END FUNCTION

FUNCTION RMC_GetCtrlTop(BYVAL nCtrlID AS LONG) AS LONG
    FUNCTION = gChartY
END FUNCTION

FUNCTION RMC_GetCtrlWidth(BYVAL nCtrlID AS LONG) AS LONG
    FUNCTION = gChartW
END FUNCTION

FUNCTION RMC_GetCtrlHeight(BYVAL nCtrlID AS LONG) AS LONG
    FUNCTION = gChartH
END FUNCTION

FUNCTION RMC_GetData(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeriesIndex AS LONG, BYVAL nDataIndex AS LONG, BYREF nData AS DOUBLE) AS LONG
    LOCAL si AS LONG
    LOCAL di AS LONG
    LOCAL cnt AS LONG
    si = SeriesSlot(nRegion, nSeriesIndex)
    IF si < 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    cnt = gSerDataCount(si)
    di = nDataIndex
    IF di < 0 OR di >= cnt THEN di = nDataIndex - 1
    IF di < 0 OR di >= cnt THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    nData = gSerData(si * 64 + di)
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_GetDataCount(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeriesIndex AS LONG, BYREF nDataCount AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeriesIndex)
    IF si < 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    nDataCount = gSerDataCount(si)
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_GetSeriesDataRange(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYREF nFirst AS LONG, BYREF nLast AS LONG) AS LONG
    LOCAL si AS LONG
    si = SeriesSlot(nRegion, nSeries)
    IF si < 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF gSerDataCount(si) > 0 THEN
        nFirst = 1
        nLast = gSerDataCount(si)
    ELSE
        nFirst = 0
        nLast = 0
    END IF
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_GetGridLocation(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYREF nLeft AS LONG, BYREF nTop AS LONG, BYREF nRight AS LONG, BYREF nBottom AS LONG) AS LONG
    LOCAL ri AS LONG
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 OR gRgnHasGrid(ri) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    nLeft = gRgnLeft(ri) + gRgnGridLeft(ri)
    nTop = gRgnTop(ri) + gRgnGridTop(ri)
    nRight = nLeft + gRgnGridW(ri)
    nBottom = nTop + gRgnGridH(ri)
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_GetImageSizeFromFile(BYREF sImagePath AS ASCIIZ, BYREF nWidth AS LONG, BYREF nHeight AS LONG) AS LONG
    LOCAL wpath AS WSTRING * 260
    LOCAL s AS STRING
    LOCAL i AS LONG
    LOCAL img AS QUAD
    LOCAL st AS LONG
    LOCAL w AS LONG
    LOCAL h AS LONG
    IF EnsureGdiplus() = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    s = sImagePath
    MEMORY FILL VARPTR(wpath), 520, BYTE 0
    i = MultiByteToWideChar(0, 0, s, LEN(s), VARPTR(wpath), 259)
    img = 0
    st = GdipLoadImageFromFile(VARPTR(wpath), img)
    IF st <> 0 OR img = 0 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    GdipGetImageWidth img, w
    GdipGetImageHeight img, h
    GdipDisposeImage img
    nWidth = w
    nHeight = h
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_CalcAverage(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeriesIndex AS LONG, BYREF nAverage AS DOUBLE, BYREF nXStart AS LONG, BYREF nYStart AS LONG, BYREF nXEnd AS LONG, BYREF nYEnd AS LONG) AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL cnt AS LONG
    LOCAL total AS DOUBLE
    si = SeriesSlot(nRegion, nSeriesIndex)
    IF si < 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    cnt = gSerDataCount(si)
    IF cnt <= 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    total = 0
    FOR i = 0 TO cnt - 1
        total = total + gSerData(si * 64 + i)
    NEXT i
    nAverage = total / cnt
    nXStart = 0
    nYStart = 0
    nXEnd = cnt - 1
    nYEnd = CLNG(nAverage)
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_CalcTrend(BYVAL nCtrlId AS LONG, BYVAL nRegion AS LONG, BYVAL nSeriesIndex AS LONG, BYREF nFirstValue AS DOUBLE, BYREF nLastValue AS DOUBLE, BYREF nXStart AS LONG, BYREF nYStart AS LONG, BYREF nXEnd AS LONG, BYREF nYEnd AS LONG) AS LONG
    LOCAL si AS LONG
    LOCAL i AS LONG
    LOCAL cnt AS LONG
    LOCAL sx AS DOUBLE
    LOCAL sy AS DOUBLE
    LOCAL sxx AS DOUBLE
    LOCAL sxy AS DOUBLE
    LOCAL den AS DOUBLE
    LOCAL b AS DOUBLE
    LOCAL a AS DOUBLE
    LOCAL xv AS DOUBLE
    LOCAL yv AS DOUBLE
    si = SeriesSlot(nRegion, nSeriesIndex)
    IF si < 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    cnt = gSerDataCount(si)
    IF cnt < 2 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    sx = 0
    sy = 0
    sxx = 0
    sxy = 0
    FOR i = 0 TO cnt - 1
        xv = i
        yv = gSerData(si * 64 + i)
        sx = sx + xv
        sy = sy + yv
        sxx = sxx + xv * xv
        sxy = sxy + xv * yv
    NEXT i
    den = cnt * sxx - sx * sx
    IF den = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    b = (cnt * sxy - sx * sy) / den
    a = (sy - b * sx) / cnt
    nFirstValue = a
    nLastValue = a + b * (cnt - 1)
    nXStart = 0
    nYStart = CLNG(a)
    nXEnd = cnt - 1
    nYEnd = CLNG(nLastValue)
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_RND(BYVAL n1 AS LONG, BYVAL n2 AS LONG) AS LONG
    LOCAL vLo AS LONG
    LOCAL vHi AS LONG
    vLo = n1
    vHi = n2
    IF vLo > vHi THEN
        vLo = n2
        vHi = n1
    END IF
    FUNCTION = vLo + CLNG(INT(RND * (vHi - vLo + 1)))
END FUNCTION

FUNCTION RMC_Reset(BYVAL nCtrlID AS LONG) AS LONG
    LOCAL x AS LONG
    LOCAL y AS LONG
    LOCAL w AS LONG
    LOCAL h AS LONG
    x = gChartX
    y = gChartY
    w = gChartW
    h = gChartH
    CreateChartState
    gChartX = x
    gChartY = y
    gChartW = w
    gChartH = h
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_DeleteChart(BYVAL nCtrlID AS LONG) AS LONG
    IF ghChart <> 0 THEN
        DestroyWindow ghChart
        ghChart = 0
    END IF
    ghBitmap = 0
    CreateChartState
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_CreateChartOnDCI(BYVAL nParentDC AS LONG, BYVAL nCtrlID AS LONG, BYREF T AS tRMC_CHART) AS LONG
    CreateChartState
    gParentDC = nParentDC
    gChartX = T.nLeft
    gChartY = T.nTop
    gChartW = T.nWidth
    gChartH = T.nHeight
    gChartFont = T.sFontName
    gChartBG = T.nBackColor
    gChartStyle = T.nCtrlStyle
    gBgImage = T.sBgImage
    gToolTipW = T.nToolTipWidth
    gChartOnDC = 1
    ghChart = 0
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_CreateChartOnDC(BYVAL nParentDC AS LONG, BYVAL nCtrlId AS LONG, BYVAL nX AS LONG, BYVAL nY AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL nBackColor AS LONG, BYVAL nCtrlStyle AS LONG, BYVAL nExportOnly AS LONG, BYREF sBgImage AS ASCIZ, BYREF sFontName AS ASCIZ) AS LONG
    LOCAL T AS tRMC_CHART
    T.nLeft = nX
    T.nTop = nY
    T.nWidth = nWidth
    T.nHeight = nHeight
    T.nBackColor = nBackColor
    T.nCtrlStyle = nCtrlStyle
    T.nExportOnly = nExportOnly
    IF VARPTR(sBgImage) <> 0 THEN T.sBgImage = sBgImage
    IF VARPTR(sFontName) <> 0 THEN T.sFontName = sFontName
    FUNCTION = RMC_CreateChartOnDCI(nParentDC, nCtrlId, T)
END FUNCTION

FUNCTION RMC_CreateChartFromFile(BYVAL nParentHndl AS LONG, BYVAL nCtrlId AS LONG, BYVAL nX AS LONG, BYVAL nY AS LONG, BYVAL nExportOnly AS LONG, BYREF sRMCFile AS ASCIIZ) AS LONG
    LOCAL T AS tRMC_CHART
    LOCAL w AS LONG
    LOCAL h AS LONG
    IF ReadChartDimFromFile(sRMCFile, w, h) <> 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    T.nLeft = nX
    T.nTop = nY
    T.nWidth = w
    T.nHeight = h
    T.nExportOnly = nExportOnly
    T.sFontName = "Tahoma"
    FUNCTION = RMC_CreateChartI(nParentHndl, nCtrlId, T)
END FUNCTION

FUNCTION RMC_CreateChartFromFileOnDC(BYVAL nParentDC AS LONG, BYVAL nCtrlId AS LONG, BYVAL nX AS LONG, BYVAL nY AS LONG, BYVAL nExportOnly AS LONG, BYREF sRMCFile AS ASCIIZ) AS LONG
    LOCAL T AS tRMC_CHART
    LOCAL w AS LONG
    LOCAL h AS LONG
    IF ReadChartDimFromFile(sRMCFile, w, h) <> 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    T.nLeft = nX
    T.nTop = nY
    T.nWidth = w
    T.nHeight = h
    T.nExportOnly = nExportOnly
    T.sFontName = "Tahoma"
    FUNCTION = RMC_CreateChartOnDCI(nParentDC, nCtrlId, T)
END FUNCTION

FUNCTION RMC_CreateChartOnDC_PB8(BYVAL nParentDC AS LONG, BYVAL nCtrlId AS LONG, BYVAL nX AS LONG, BYVAL nY AS LONG, BYVAL nWidth AS LONG, BYVAL nHeight AS LONG, BYVAL nBackColor AS LONG, BYVAL nCtrlStyle AS LONG, BYVAL nExportOnly AS LONG, BYREF sBgImage AS ASCIZ, BYREF sFontName AS ASCIZ) AS LONG
    FUNCTION = RMC_CreateChartOnDC(nParentDC, nCtrlId, nX, nY, nWidth, nHeight, nBackColor, nCtrlStyle, nExportOnly, sBgImage, sFontName)
END FUNCTION

FUNCTION RMC_CreateChartOnDCI_PB8(BYVAL nParentDC AS LONG, BYVAL nCtrlID AS LONG, BYREF T AS tRMC_CHART) AS LONG
    FUNCTION = RMC_CreateChartOnDCI(nParentDC, nCtrlID, T)
END FUNCTION

FUNCTION RMC_CreateChartFromFileOnDC_PB8(BYVAL nParentDC AS LONG, BYVAL nCtrlId AS LONG, BYVAL nX AS LONG, BYVAL nY AS LONG, BYVAL nExportOnly AS LONG, BYREF sRMCFile AS ASCIZ) AS LONG
    FUNCTION = RMC_CreateChartFromFileOnDC(nParentDC, nCtrlId, nX, nY, nExportOnly, sRMCFile)
END FUNCTION

FUNCTION RMC_GetChartsizeFromFile(BYREF sRMCFile AS ASCIIZ, BYREF nWidth AS LONG, BYREF nHeight AS LONG) AS LONG
    FUNCTION = ReadChartDimFromFile(sRMCFile, nWidth, nHeight)
END FUNCTION

FUNCTION RMC_WriteRMCFile(BYVAL nCtrlID AS LONG, BYREF sFileName AS ASCIIZ) AS LONG
    LOCAL f AS LONG
    LOCAL s AS STRING
    LOCAL i AS LONG
    s = sFileName
    f = FREEFILE
    OPEN s FOR OUTPUT AS #f
    PRINT #f, "RMC64"
    PRINT #f, LTRIM$(STR$(gChartW)) + " " + LTRIM$(STR$(gChartH))
    PRINT #f, LTRIM$(STR$(gRegionCount))
    FOR i = 0 TO gRegionCount - 1
        PRINT #f, LTRIM$(STR$(gRgnLeft(i))) + " " + LTRIM$(STR$(gRgnTop(i))) + " " + LTRIM$(STR$(gRgnW(i))) + " " + LTRIM$(STR$(gRgnH(i))) + " " + LTRIM$(STR$(gRgnSeriesCount(i)))
    NEXT i
    CLOSE #f
    gChartFile = s
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_Paint(BYVAL nCtrlID AS LONG) AS LONG
    IF gParentDC <> 0 THEN
        FUNCTION = RMC_Draw2Printer(nCtrlID, gParentDC, gChartX, gChartY, gChartW, gChartH)
    ELSE
        FUNCTION = RMC_Draw(nCtrlID)
    END IF
END FUNCTION

FUNCTION RMC_Zoom(BYVAL nCtrlID AS LONG, BYVAL nMode AS LONG, BYVAL nColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nTransparency AS LONG) AS LONG
    gZoomMode = nMode
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_Magnifier(BYVAL nCtrlID AS LONG, BYVAL nEnable AS LONG, BYVAL nSize AS LONG, BYVAL nColor AS LONG, BYVAL nLineColor AS LONG, BYVAL nTransparency AS LONG) AS LONG
    gMagnifierOn = nEnable
    gMagnifierSize = nSize
    gMagnifierColor = nColor
    gMagnifierLineColor = nLineColor
    gMagnifierTrans = nTransparency
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_GetDataLocation(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeriesIndex AS LONG, BYVAL nData AS DOUBLE, BYREF nXYPos AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL gx AS SINGLE
    LOCAL gy AS SINGLE
    LOCAL gw AS SINGLE
    LOCAL gh AS SINGLE
    LOCAL maxTick AS DOUBLE
    LOCAL x AS LONG
    LOCAL y AS LONG
    ri = nRegion - 1
    si = SeriesSlot(nRegion, nSeriesIndex)
    IF ri < 0 OR ri > 5 OR si < 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF gSerType(si) = 3 THEN
        x = gPieCx(ri)
        y = gPieCy(ri)
    ELSE
        IF gRgnHasGrid(ri) = 0 THEN
            FUNCTION = -1
            EXIT FUNCTION
        END IF
        gx = gRgnLeft(ri) + gRgnGridLeft(ri)
        gy = gRgnTop(ri) + gRgnGridTop(ri)
        gw = gRgnGridW(ri)
        gh = gRgnGridH(ri)
        maxTick = RegionMaxTick(ri)
        IF maxTick <= 0 THEN maxTick = 1
        x = CLNG(gx + gw / 2)
        y = CLNG(gy + gh - (nData / maxTick) * gh)
    END IF
    POKE LONG, VARPTR(nXYPos), x
    POKE LONG, VARPTR(nXYPos) + 4, y
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_GetDataLocationXY(BYVAL nCtrlID AS LONG, BYVAL nRegion AS LONG, BYVAL nSeriesIndex AS LONG, BYVAL nDataX AS DOUBLE, BYVAL nDataY AS DOUBLE, BYREF nXPos AS LONG, BYREF nYPos AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL gx AS SINGLE
    LOCAL gy AS SINGLE
    LOCAL gw AS SINGLE
    LOCAL gh AS SINGLE
    LOCAL minX AS DOUBLE
    LOCAL maxX AS DOUBLE
    LOCAL minY AS DOUBLE
    LOCAL maxY AS DOUBLE
    LOCAL px AS SINGLE
    LOCAL py AS SINGLE
    ri = nRegion - 1
    IF ri < 0 OR ri > 5 OR gRgnHasGrid(ri) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gx = gRgnLeft(ri) + gRgnGridLeft(ri)
    gy = gRgnTop(ri) + gRgnGridTop(ri)
    gw = gRgnGridW(ri)
    gh = gRgnGridH(ri)
    minX = gXAxisMin(ri)
    maxX = gXAxisMax(ri)
    minY = gYAxisMin(ri)
    maxY = gYAxisMax(ri)
    IF maxX <= minX THEN
        minX = 0
        maxX = gSerDataCount(SeriesSlot(nRegion, nSeriesIndex))
        IF maxX <= 0 THEN maxX = 1
    END IF
    IF maxY <= minY THEN
        minY = 0
        maxY = RegionMaxTick(ri)
    END IF
    IF maxY <= 0 THEN maxY = 1
    px = gx + (nDataX - minX) / (maxX - minX) * gw
    py = gy + gh - (nDataY - minY) / (maxY - minY) * gh
    nXPos = CLNG(px)
    nYPos = CLNG(py)
    FUNCTION = 0
END FUNCTION

FUNCTION RMC_GetINFO(BYVAL nCtrlID AS LONG, BYREF TINFO AS tRMC_INFO, BYVAL nRegion AS LONG, BYVAL nSeries AS LONG, BYVAL nIndex AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL si AS LONG
    LOCAL di AS LONG
    ri = nRegion - 1
    si = SeriesSlot(nRegion, nSeries)
    di = nIndex
    TINFO.nRegionIndex = nRegion
    TINFO.nSeriesIndex = nSeries
    TINFO.nDataIndex = nIndex
    IF ri >= 0 AND ri <= 5 THEN
        TINFO.nRLeft = gRgnLeft(ri)
        TINFO.nRTop = gRgnTop(ri)
        TINFO.nRRight = gRgnLeft(ri) + gRgnW(ri)
        TINFO.nRBottom = gRgnTop(ri) + gRgnH(ri)
        TINFO.nGLeft = gRgnLeft(ri) + gRgnGridLeft(ri)
        TINFO.nGTop = gRgnTop(ri) + gRgnGridTop(ri)
        TINFO.nGRight = TINFO.nGLeft + gRgnGridW(ri)
        TINFO.nGBottom = TINFO.nGTop + gRgnGridH(ri)
        IF si >= 0 THEN
            TINFO.nChartType = gSerType(si)
            IF di >= 0 AND di < gSerDataCount(si) THEN
                TINFO.nData1 = gSerData(si * 64 + di)
            ELSEIF di - 1 >= 0 AND di - 1 < gSerDataCount(si) THEN
                TINFO.nData1 = gSerData(si * 64 + di - 1)
            END IF
        END IF
        FUNCTION = 0
    ELSE
        FUNCTION = -1
    END IF
END FUNCTION

FUNCTION RMC_GetINFOXY(BYVAL nCtrlID AS LONG, BYREF TINFO AS tRMC_INFO, BYVAL nX AS LONG, BYVAL nY AS LONG) AS LONG
    LOCAL ri AS LONG
    LOCAL gx AS LONG
    LOCAL gy AS LONG
    TINFO.nXPos = nX
    TINFO.nYPos = nY
    FOR ri = 0 TO gRegionCount - 1
        IF nX >= gRgnLeft(ri) AND nX <= gRgnLeft(ri) + gRgnW(ri) AND nY >= gRgnTop(ri) AND nY <= gRgnTop(ri) + gRgnH(ri) THEN
            TINFO.nRegionIndex = ri + 1
            TINFO.nRLeft = gRgnLeft(ri)
            TINFO.nRTop = gRgnTop(ri)
            TINFO.nRRight = gRgnLeft(ri) + gRgnW(ri)
            TINFO.nRBottom = gRgnTop(ri) + gRgnH(ri)
            TINFO.nGLeft = gRgnLeft(ri) + gRgnGridLeft(ri)
            TINFO.nGTop = gRgnTop(ri) + gRgnGridTop(ri)
            TINFO.nGRight = TINFO.nGLeft + gRgnGridW(ri)
            TINFO.nGBottom = TINFO.nGTop + gRgnGridH(ri)
            IF gRgnHasGrid(ri) <> 0 AND gRgnGridW(ri) > 0 AND gRgnGridH(ri) > 0 THEN
                gx = TINFO.nGLeft
                gy = TINFO.nGTop
                TINFO.nGCol = CLNG((nX - gx) * 8.0 / gRgnGridW(ri))
                TINFO.nGRow = CLNG((gy + gRgnGridH(ri) - nY) * 8.0 / gRgnGridH(ri))
            END IF
            FUNCTION = 0
            EXIT FUNCTION
        END IF
    NEXT ri
    TINFO.nRegionIndex = -1
    FUNCTION = -1
END FUNCTION

FUNCTION RMC_Split(BYVAL sData AS STRING, BYREF asData() AS STRING) AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    TokenizeToTmp sData
    n = gTmpCount
    IF n > 0 THEN
        REDIM asData(0 TO n - 1)
        FOR i = 0 TO n - 1
            asData(i) = gTmpStr(i)
        NEXT i
    END IF
    FUNCTION = n
END FUNCTION

FUNCTION RMC_Split2Double(BYVAL sData AS STRING, BYREF aData() AS DOUBLE) AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    TokenizeToTmp sData
    n = gTmpCount
    IF n > 0 THEN
        REDIM aData(0 TO n - 1)
        FOR i = 0 TO n - 1
            aData(i) = VAL(gTmpStr(i))
        NEXT i
    END IF
    FUNCTION = n
END FUNCTION

FUNCTION RMC_Split2Long(BYVAL sData AS STRING, BYREF aData() AS LONG) AS LONG
    LOCAL i AS LONG
    LOCAL n AS LONG
    TokenizeToTmp sData
    n = gTmpCount
    IF n > 0 THEN
        REDIM aData(0 TO n - 1)
        FOR i = 0 TO n - 1
            aData(i) = CLNG(VAL(gTmpStr(i)))
        NEXT i
    END IF
    FUNCTION = n
END FUNCTION

FUNCTION RMC_ReadDataFromFile(BYREF aData() AS DOUBLE, BYVAL sFileName AS STRING) AS LONG
    LOCAL f AS LONG
    LOCAL lineStr AS STRING
    LOCAL i AS LONG
    LOCAL n AS LONG
    LOCAL total AS LONG
    IF LEN(DIR$(sFileName)) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gTmpCount = 0
    f = FREEFILE
    OPEN sFileName FOR INPUT AS #f
    DO WHILE NOT EOF(f)
        LINE INPUT #f, lineStr
        TokenizeToTmp lineStr
        FOR i = 0 TO gTmpCount - 1
            IF total < 4096 THEN
                gTmpStr(total) = gTmpStr(i)
                total = total + 1
            END IF
        NEXT i
    LOOP
    CLOSE #f
    n = total
    IF n > 0 THEN
        REDIM aData(0 TO n - 1)
        FOR i = 0 TO n - 1
            aData(i) = VAL(gTmpStr(i))
        NEXT i
    END IF
    FUNCTION = n
END FUNCTION

FUNCTION RMC_ReadStringFromFile(BYREF sValue() AS STRING, BYVAL sFileName AS STRING) AS LONG
    LOCAL f AS LONG
    LOCAL lineStr AS STRING
    LOCAL i AS LONG
    LOCAL n AS LONG
    IF LEN(DIR$(sFileName)) = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    gTmpCount = 0
    f = FREEFILE
    OPEN sFileName FOR INPUT AS #f
    DO WHILE NOT EOF(f)
        LINE INPUT #f, lineStr
        IF gTmpCount < 4096 THEN
            gTmpStr(gTmpCount) = lineStr
            gTmpCount = gTmpCount + 1
        END IF
    LOOP
    CLOSE #f
    n = gTmpCount
    IF n > 0 THEN
        REDIM sValue(0 TO n - 1)
        FOR i = 0 TO n - 1
            sValue(i) = gTmpStr(i)
        NEXT i
    END IF
    FUNCTION = n
END FUNCTION

FUNCTION RMC_SaveBMP(BYVAL hBmp AS LONG, BYREF sFileName AS ASCIIZ) AS LONG
    LOCAL image AS QUAD
    LOCAL st AS LONG
    LOCAL s AS STRING
    LOCAL wpath AS WSTRING * 260
    LOCAL i AS LONG
    LOCAL enc AS RMCGUID
    LOCAL hbm64 AS QUAD
    IF hBmp = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    IF EnsureGdiplus() = 0 THEN
        FUNCTION = -1
        EXIT FUNCTION
    END IF
    hbm64 = hBmp
    image = 0
    st = GdipCreateBitmapFromHBITMAP(hbm64, 0, image)
    IF st <> 0 OR image = 0 THEN
        FUNCTION = -2
        EXIT FUNCTION
    END IF
    enc.Data1 = &H557CF400
    enc.Data2 = &H1A04
    enc.Data3 = &H11D3
    enc.D0 = &H9A
    enc.D1 = &H73
    enc.D2 = &H00
    enc.D3 = &H00
    enc.D4 = &HF8
    enc.D5 = &H1E
    enc.D6 = &HF3
    enc.D7 = &H2E
    s = sFileName
    MEMORY FILL VARPTR(wpath), 520, BYTE 0
    i = MultiByteToWideChar(0, 0, s, LEN(s), VARPTR(wpath), 259)
    st = GdipSaveImageToFile(image, VARPTR(wpath), enc, 0)
    GdipDisposeImage image
    IF st = 0 THEN FUNCTION = 0 ELSE FUNCTION = -3
END FUNCTION

FUNCTION RMC_Draw2Clipboard(BYVAL nCtrlID AS LONG, BYVAL nType AS LONG) AS LONG
    LOCAL st AS LONG
    LOCAL hbm AS QUAD
    LOCAL w AS LONG
    LOCAL h AS LONG
    LOCAL ok AS LONG
    w = gChartW
    h = gChartH
    IF w <= 0 THEN w = 600
    IF h <= 0 THEN h = 450
    st = RenderChart(w, h, hbm)
    IF st < 0 THEN
        FUNCTION = st
        EXIT FUNCTION
    END IF
    ok = 0
    IF OpenClipboard(0) <> 0 THEN
        EmptyClipboard
        IF SetClipboardData(2, hbm) <> 0 THEN
            ok = 1
        ELSE
            DeleteObject hbm
        END IF
        CloseClipboard
    ELSE
        DeleteObject hbm
    END IF
    IF ok <> 0 THEN FUNCTION = 0 ELSE FUNCTION = -1
END FUNCTION
