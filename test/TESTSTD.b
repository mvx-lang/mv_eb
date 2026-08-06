* mv_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* TESTSTD — drives the coding-standard config loader (EBSTDCFG) and rule engine
* (EBSTD) over representative lines in both modes, with no terminal.  Shows the
* CHECK violations and the TIDY rewrite for each, and asserts TIDY is
* idempotent — including a whole nested block reformatted line by line.
   CFGT = "keyword.case = upper" : @AM : "trailing.whitespace = trim"
   CFGT := @AM : "max.line.length = 40   # short, to exercise the check"
   CFGT := @AM : "indent.width = 3"
   CALL EBSTDCFG(CFGT, CFG)
   PRINT "CFG: case=" : CFG<1> : " maxlen=" : CFG<2> : " tws=" : CFG<3>
   PRINT "     iw=" : CFG<4> : " opspace=" : CFG<5> : " indent=" : CFG<6>
   PRINT ""

   * per-line rules (each line lexed fresh; indentation uses DEPTH below)
   LINE = "if x then y = 1   " ; GOSUB SHOW      ;* case + trailing ws
   LINE = "X=1" ; GOSUB SHOW                     ;* operator.spacing around '='
   LINE = "A  =  B  #  C" ; GOSUB SHOW           ;* collapse + '=' '#' spacing
   LINE = "PRINT 'a string that pushes over the forty char limit'" ; GOSUB SHOW

   * whole-block indentation: feed the lines in order, threading DEPTH (RS), and
   * show the reindented result — then feed the result back to prove idempotency
   PRINT "---- block reindent (TIDY) ----"
   SRC = "FOR I = 1 TO 3"
   SRC := @AM : "if i then"
   SRC := @AM : "y = i"
   SRC := @AM : "end"
   SRC := @AM : "next i"
   GOSUB TIDYBLOCK ; OUT1 = OUT
   PRINT CHANGE(OUT1, @AM, CHAR(10))
   SRC = OUT1 ; GOSUB TIDYBLOCK ; OUT2 = OUT
   IDEM = "ok" ; IF OUT1 # OUT2 THEN IDEM = "DIFFERS"
   PRINT "idempotent: " : IDEM
   STOP

* reformat a whole @AM block, threading the indent DEPTH (RS) across lines
TIDYBLOCK:
   NL = DCOUNT(SRC, @AM)
   ST = 0 ; RS = 0
   RES = ""
   FOR I = 1 TO NL
      LN = SRC<I>
      CALL EBLEX(LN, ST, TOKS)
      CALL EBSTD(TOKS, CFG, "TIDY", RS, FX, VIOL)
      IF I = 1 THEN RES = FX ELSE RES = RES : @AM : FX
   NEXT I
   OUT = RES
   RETURN

SHOW:
   ST = 0 ; RS = 0
   CALL EBLEX(LINE, ST, TOKS)
   CALL EBSTD(TOKS, CFG, "CHECK", RS, OUT, VIOL)
   PRINT "IN   : [" : LINE : "]"
   NVV = DCOUNT(VIOL, @VM)
   FOR V = 1 TO NVV
      PRINT "  viol: col " : VIOL<1, V, 1> : " " : VIOL<1, V, 2> : " -- " : VIOL<1, V, 3>
   NEXT V
   ST = 0 ; RS = 0
   CALL EBLEX(LINE, ST, TOKS)
   CALL EBSTD(TOKS, CFG, "TIDY", RS, FIXED, VIOL)
   PRINT "TIDY : [" : FIXED : "]"
   PRINT ""
   RETURN
