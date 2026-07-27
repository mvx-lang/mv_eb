* ev_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* EB — Edit Basic: a nano-like full-screen editor for a MultiValue record
* (each attribute is one source line).  Portable BASIC: it reads keys, draws,
* and edits only through EBAPPLY (the edit engine) and EBTERM (the per-platform
* terminal shim), so the same source runs on any MV system that ships an
* EBTERM.
*
*   EB filename record
*
* Keys: arrows/Home/End/PgUp/PgDn move, printable inserts, Enter splits (with
* auto-indent), Backspace/Delete remove, Tab indents, ^S saves, ^Q/ESC quits.
   S = SENTENCE()
   FN = FIELD(S, " ", 2)
   ID = FIELD(S, " ", 3)
   IF FN = "" OR ID = "" THEN
      PRINT "usage: EB filename record"
      STOP
   END
   OPEN FN TO F ELSE
      PRINT "cannot open ":FN
      STOP
   END
   READ BUF FROM F, ID ELSE BUF = ""
   IF BUF = "" THEN BUF = ""              ;* a new record is one empty line

   ST = ""
   ST<1> = 1                              ;* CY  current line
   ST<2> = 1                              ;* CX  cursor column
   ST<3> = 1                              ;* TOP first visible line
   ST<4> = 1                              ;* ROWS text-window height (set below)
   ST<5> = 0                              ;* MODIFIED
   ST<6> = 3                              ;* TABW
   MSG = "^S save   ^Q quit"

   CALL EBTERM("INIT", "", "", "")
   DONE = 0
   LOOP
      GOSUB 300
      CALL EBTERM("KEY", K, "", "")
      CALL EBAPPLY(BUF, ST, K, ACTION)
      BEGIN CASE
      CASE ACTION = 1
         GOSUB 100
      CASE ACTION = 2
         GOSUB 200
      END CASE
   UNTIL DONE DO
   REPEAT
   CALL EBTERM("END", "", "", "")
   STOP

* ---- save ---------------------------------------------------------------
100 WRITE BUF ON F, ID
   ST<5> = 0
   MSG = "saved ":ID
   RETURN

* ---- quit (guard unsaved edits) -----------------------------------------
200 IF ST<5> = 0 THEN
      DONE = 1
      RETURN
   END
   GOSUB 300
   CALL EBTERM("AT", 0, H - 1, "")
   CALL EBTERM("COLOR", "BLACK", "YELLOW", "")
   CALL EBTERM("PUT", " modified — (s)ave  (d)iscard  (c)ancel ", "", "")
   CALL EBTERM("COLOR", "OFF", "", "")
   CALL EBTERM("EOL", "", "", "")
   CALL EBTERM("KEY", ANS, "", "")
   BEGIN CASE
   CASE ANS = "s" OR ANS = "S"
      GOSUB 100
      DONE = 1
   CASE ANS = "d" OR ANS = "D"
      DONE = 1
   CASE 1
      MSG = "^S save   ^Q quit"
   END CASE
   RETURN

* ---- draw the screen ----------------------------------------------------
300 CALL EBTERM("SIZE", W, H, "")
   IF W < 1 THEN W = 80
   IF H < 2 THEN H = 24
   ROWS = H - 1
   ST<4> = ROWS
   CY = ST<1> ; CX = ST<2> ; TOP = ST<3>
   NL = DCOUNT(BUF, @AM) ; IF NL < 1 THEN NL = 1
   GW = LEN(NL) + 1                       ;* line-number gutter width
   FOR R = 0 TO ROWS - 1
      CALL EBTERM("AT", 0, R, "")
      LNO = TOP + R
      IF LNO <= NL THEN
         CALL EBTERM("COLOR", "BRIGHT BLACK", "", "")
         CALL EBTERM("PUT", FMT(LNO, GW - 1 : "R"):" ", "", "")
         CALL EBTERM("COLOR", "OFF", "", "")
         TXT = BUF<LNO>
         CALL EBTERM("PUT", TXT[1, W - GW], "", "")
      END ELSE
         CALL EBTERM("COLOR", "BRIGHT BLACK", "", "")
         CALL EBTERM("PUT", "~", "", "")
         CALL EBTERM("COLOR", "OFF", "", "")
      END
      CALL EBTERM("EOL", "", "", "")
   NEXT R
   * status line
   CALL EBTERM("AT", 0, H - 1, "")
   CALL EBTERM("COLOR", "BLACK", "CYAN", "")
   MOD = ""
   IF ST<5> THEN MOD = "*"
   BAR = " ":FN:" ":ID:" ":MOD:"  L":CY:" C":CX:"  ":MSG
   BAR = BAR[1, W]
   CALL EBTERM("PUT", BAR, "", "")
   FOR P = LEN(BAR) TO W - 1
      CALL EBTERM("PUT", " ", "", "")
   NEXT P
   CALL EBTERM("COLOR", "OFF", "", "")
   * place the hardware cursor (no horizontal scroll yet: clamp to the window)
   SCOL = GW + CX - 1
   IF SCOL > W - 1 THEN SCOL = W - 1
   CALL EBTERM("AT", SCOL, CY - TOP, "")
   RETURN
