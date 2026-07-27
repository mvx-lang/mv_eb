* ev_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* TESTEB — drives the edit engine (EBAPPLY) with key sequences and prints the
* resulting buffer + cursor, with no terminal.  Deterministic output, diffed
* against test/TESTEB.expected.  Buffer lines are shown separated by "/".
   MSG = ""
   CLIP = ""

   * scenario A: type an indented line, split it — auto-indent carries over
   BUF = "" ; GOSUB RESET
   TYPS = "   IF X THEN" ; GOSUB TYPEIN
   PRINT "A typed  : ":CHANGE(BUF, @AM, "/"):"  C=":ST<2>
   K = "ENTER" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   TYPS = "Y = 1" ; GOSUB TYPEIN
   PRINT "A split  : ":CHANGE(BUF, @AM, "/"):"  L=":ST<1>:" C=":ST<2>

   * scenario B: backspace within a line, then backspace-join lines
   BUF = "ABC":@AM:"DEF" ; GOSUB RESET
   ST<1> = 2 ; ST<2> = 2                  ;* line 2, before "E"
   K = "BS" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "B delchar: ":CHANGE(BUF, @AM, "/"):"  L=":ST<1>:" C=":ST<2>
   K = "BS" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)   ;* at col 1 -> join to prev
   PRINT "B join   : ":CHANGE(BUF, @AM, "/"):"  L=":ST<1>:" C=":ST<2>

   * scenario C: forward delete, then delete-join at end of line
   BUF = "ABC":@AM:"DEF" ; GOSUB RESET
   ST<1> = 1 ; ST<2> = 1
   K = "DEL" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)  ;* remove "A"
   PRINT "C del    : ":CHANGE(BUF, @AM, "/"):"  C=":ST<2>
   ST<2> = 3                              ;* end of "BC"
   K = "DEL" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)  ;* join next line
   PRINT "C deljoin: ":CHANGE(BUF, @AM, "/"):"  L=":ST<1>

   * scenario D: navigation clamps to line ends and buffer ends
   BUF = "hello":@AM:"hi" ; GOSUB RESET
   ST<1> = 1 ; ST<2> = 6                  ;* end of "hello"
   K = "DOWN" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)  ;* C clamps to len("hi")+1
   PRINT "D down   : L=":ST<1>:" C=":ST<2>
   K = "RIGHT" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT) ;* at buffer end, no move
   PRINT "D rightnb: L=":ST<1>:" C=":ST<2>
   K = "HOME" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   K = "LEFT" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)  ;* wraps to end of prev line
   PRINT "D leftwrp: L=":ST<1>:" C=":ST<2>

   * scenario E: tab inserts spaces; ^S / ^Q raise actions
   BUF = "x" ; GOSUB RESET
   ST<2> = 1
   K = "TAB" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "E tab    : '":BUF:"'  C=":ST<2>
   K = "^S" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "E save   : ACT=":ACT
   K = "^Q" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "E quit   : ACT=":ACT

   * scenario F: selection (anchor ST<7>/<8>) with copy / paste
   BUF = "Hello" ; GOSUB RESET
   ST<7> = 1 ; ST<8> = 1 ; ST<1> = 1 ; ST<2> = 4    ;* select "Hel"
   K = "^C" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "F copy   : clip=[":CLIP:"]  anchor=":ST<7>
   ST<2> = 6                                        ;* cursor at end
   K = "^V" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "F paste  : ":BUF:"  C=":ST<2>

   * scenario G: multi-line cut then paste (region spans lines)
   BUF = "abc":@AM:"def":@AM:"ghi" ; GOSUB RESET
   ST<7> = 1 ; ST<8> = 2 ; ST<1> = 3 ; ST<2> = 2    ;* region (1,2)..(3,2)
   K = "^X" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "G cut    : ":CHANGE(BUF, @AM, "/"):"  clip=":CHANGE(CLIP, @AM, "/"):"  L=":ST<1>:" C=":ST<2>
   K = "END" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   K = "^V" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "G pastemv: ":CHANGE(BUF, @AM, "/"):"  L=":ST<1>:" C=":ST<2>

   * scenario H: typing over a selection replaces it; MARK sets the anchor
   BUF = "keepXXXdrop" ; GOSUB RESET
   ST<7> = 1 ; ST<8> = 5 ; ST<1> = 1 ; ST<2> = 8    ;* select "XXX"
   K = "Z" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "H replace: ":BUF:"  C=":ST<2>
   BUF = "onetwo" ; GOSUB RESET
   K = "MARK" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT) ;* anchor at (1,1)
   ST<2> = 4                                        ;* extend over "one"
   K = "^C" ; CALL EBAPPLY(BUF, ST, CLIP, K, ACT)
   PRINT "H mark   : clip=[":CLIP:"]  anchor=":ST<7>
   STOP

* reset the editor state for a fresh scenario
RESET:
   ST = ""
   ST<1> = 1 ; ST<2> = 1 ; ST<3> = 1 ; ST<4> = 10 ; ST<5> = 0 ; ST<6> = 3
   ST<7> = 0 ; ST<8> = 0
   CLIP = ""
   RETURN

* type the printable string in TYPS, char by char
TYPEIN:
   FOR TI = 1 TO LEN(TYPS)
      TK = TYPS[TI, 1]
      CALL EBAPPLY(BUF, ST, CLIP, TK, ACT)
   NEXT TI
   RETURN