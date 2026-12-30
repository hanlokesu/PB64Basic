#COMPILE SLL "PBUtils.sll"
#EXPORT PBMsgbox, PBRemoveString
#INCLUDE "PBUtils_body.bas"


' === PB64_LINK_PROTO_BEGIN ===
' DECLARE FUNCTION PBMsgbox LIB "PBUtils.sll" ALIAS "PBMsgbox" (hApp AS LONG, strTitle AS STRING, strMessage AS STRING, strButtons AS STRING, lngIcon AS LONG, lngDefaultButton AS LONG, OPTIONAL strURL AS STRING) AS STRING
' DECLARE FUNCTION PBRemoveString LIB "PBUtils.sll" ALIAS "PBRemoveString" (strString AS STRING, strCharacter AS STRING) AS STRING
' === PB64_LINK_PROTO_END ===
