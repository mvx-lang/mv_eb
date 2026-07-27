* ev_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* EBAPPLY — the edit engine.  Applies ONE decoded key to the buffer + cursor
* state, with no terminal I/O, so the whole editing model is unit-testable off
* a tty (see test/TESTEB.b).  The full-screen driver (EB) only reads a key,
* calls here, and repaints.
*
* CALL EBAPPLY(BUF, ST, KEY, ACTION)
*   BUF    each attribute (@AM) is one text line; edited in place
*   ST     packed state, @AM: <1>CY line <2>CX col <3>TOP <4>ROWS
*          <5>MODIFIED <6>TABW <7>MSG  (all 1-based; CX in 1..len+1)
*   KEY    a decoded key token (see docs/terminal-shim.md vocabulary)
*   ACTION out: 0 continue, 1 save requested, 2 quit requested
   SUBROUTINE EBAPPLY(BUF, ST, KEY, ACTION)
   ACTION = 0
   CY = ST<1> ; CX = ST<2> ; TOP = ST<3> ; ROWS = ST<4>
   TABW = ST<6> ; IF TABW < 1 THEN TABW = 3
   NL = DCOUNT(BUF, @AM) ; IF NL < 1 THEN NL = 1
   IF CY < 1 THEN CY = 1
   IF CY > NL THEN CY = NL
   CL = BUF<CY>
   LL = LEN(CL)
   IF CX < 1 THEN CX = 1
   IF CX > LL + 1 THEN CX = LL + 1

   DIRTY = 0
   BEGIN CASE
   CASE KEY = "UP"
      IF CY > 1 THEN CY = CY - 1
   CASE KEY = "DOWN"
      IF CY < NL THEN CY = CY + 1
   CASE KEY = "LEFT"
      IF CX > 1 THEN
         CX = CX - 1
      END ELSE
         IF CY > 1 THEN
            CY = CY - 1
            CX = LEN(BUF<CY>) + 1
         END
      END
   CASE KEY = "RIGHT"
      IF CX <= LL THEN
         CX = CX + 1
      END ELSE
         IF CY < NL THEN
            CY = CY + 1
            CX = 1
         END
      END
   CASE KEY = "HOME"
      CX = 1
   CASE KEY = "END"
      CX = LL + 1
   CASE KEY = "PGUP"
      CY = CY - ROWS ; IF CY < 1 THEN CY = 1
   CASE KEY = "PGDN"
      CY = CY + ROWS ; IF CY > NL THEN CY = NL
   CASE KEY = "ENTER" OR KEY = "CR"
      LEFT = CL[1, CX - 1]
      RIGHT = CL[CX, LL]
      IND = ""
      FOR P = 1 TO LEN(LEFT)
         IF LEFT[P, 1] = " " THEN IND = IND:" " ELSE P = LEN(LEFT) + 1
      NEXT P
      BUF<CY> = LEFT
      CY = CY + 1
      BUF = INSERT(BUF, CY, 0, 0, IND:RIGHT)
      CX = LEN(IND) + 1
      DIRTY = 1
   CASE KEY = "BS"
      IF CX > 1 THEN
         BUF<CY> = CL[1, CX - 2]:CL[CX, LL]
         CX = CX - 1
         DIRTY = 1
      END ELSE
         IF CY > 1 THEN
            PL = BUF<CY - 1>
            CX = LEN(PL) + 1
            BUF<CY - 1> = PL:CL
            BUF = DELETE(BUF, CY, 0, 0)
            CY = CY - 1
            DIRTY = 1
         END
      END
   CASE KEY = "DEL"
      IF CX <= LL THEN
         BUF<CY> = CL[1, CX - 1]:CL[CX + 1, LL]
         DIRTY = 1
      END ELSE
         IF CY < NL THEN
            BUF<CY> = CL:BUF<CY + 1>
            BUF = DELETE(BUF, CY + 1, 0, 0)
            DIRTY = 1
         END
      END
   CASE KEY = "TAB"
      PAD = STR(" ", TABW)
      BUF<CY> = CL[1, CX - 1]:PAD:CL[CX, LL]
      CX = CX + TABW
      DIRTY = 1
   CASE KEY = "^S"
      ACTION = 1
   CASE KEY = "^Q" OR KEY = "ESC"
      ACTION = 2
   CASE 1
      * printable text: a single glyph (ASCII or a whole UTF-8 char),
      * never a named special or a "^X" control token
      IF KEY # "" AND KEY[1, 1] # "^" AND SEQ(KEY[1, 1]) >= 32 THEN
         BUF<CY> = CL[1, CX - 1]:KEY:CL[CX, LL]
         CX = CX + 1
         DIRTY = 1
      END
   END CASE

   * keep the cursor on the (possibly changed) current line
   NL = DCOUNT(BUF, @AM) ; IF NL < 1 THEN NL = 1
   IF CY > NL THEN CY = NL
   LL = LEN(BUF<CY>)
   IF CX > LL + 1 THEN CX = LL + 1
   IF CX < 1 THEN CX = 1

   * vertical scroll so the cursor stays within the text window
   IF ROWS >= 1 THEN
      IF CY < TOP THEN TOP = CY
      IF CY > TOP + ROWS - 1 THEN TOP = CY - ROWS + 1
      IF TOP < 1 THEN TOP = 1
   END

   IF DIRTY THEN ST<5> = 1
   ST<1> = CY ; ST<2> = CX ; ST<3> = TOP
   RETURN
