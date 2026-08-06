* mv_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* TESTLEX — drives the lexer (EBLEX) over representative BASIC lines and prints
* the token stream, with no terminal.  Deterministic output, diffed against
* test/TESTLEX.expected.  Also checks EBLEX's lossless guarantee: the tokens'
* text, rejoined, must reproduce the input line exactly.
   ST = 0

   * keywords, identifier, operators, number, string, and a ;* inline comment
   LINE = "   IF X > 10 THEN Y = 'hi'  ;* note" ; GOSUB LEX

   * a full-line star comment, and a REM comment
   LINE = "* a banner comment" ; GOSUB LEX
   LINE = "REM old-style remark" ; GOSUB LEX

   * a named label and a numeric label (both at statement start)
   LINE = "SAVE:" ; GOSUB LEX
   LINE = "100 GOSUB SAVE" ; GOSUB LEX

   * relational operators (two-char) and concatenation ':'
   LINE = "IF A <= B AND C <> D THEN E = F : G" ; GOSUB LEX

   * REMOVE must stay a keyword (not the REM comment), '#' is not-equal
   LINE = "REMOVE V FROM L SETTING P" ; GOSUB LEX

   * a block comment opened, continued, and closed across three lines — the
   * caller carries ST between calls so multi-line /* */ lexes correctly
   ST = 0
   LINE = "A = 1 /* opens here" ; GOSUB LEX
   LINE = "inside the block" ; GOSUB LEX
   LINE = "closes */ B = 2" ; GOSUB LEX

   STOP

LEX:
   CALL EBLEX(LINE, ST, TOKS)
   N = DCOUNT(TOKS<1>, @VM)
   OUT = ""
   JOIN = ""
   FOR K = 1 TO N
      OUT := TOKS<1, K> : "[" : TOKS<2, K> : "] "
      JOIN := TOKS<2, K>
   NEXT K
   LOSS = "ok" ; IF JOIN # LINE THEN LOSS = "LOSSY"
   PRINT "IN : " : LINE
   PRINT "TOK: " : TRIM(OUT)
   PRINT "chk: join=" : LOSS : " state=" : ST
   PRINT ""
   RETURN
