* mv_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* TESTSTD — drives the coding-standard config loader (EBSTDCFG) and rule engine
* (EBSTD) over representative lines in both modes, with no terminal.  Shows the
* CHECK violations and the TIDY rewrite for each, and asserts TIDY is
* idempotent.  Deterministic output, diffed against test/TESTSTD.expected.
   CFGT = "keyword.case = upper" : @AM : "trailing.whitespace = trim"
   CFGT := @AM : "max.line.length = 30   # short, to exercise the check"
   CALL EBSTDCFG(CFGT, CFG)
   PRINT "CFG: case=" : CFG<1> : " maxlen=" : CFG<2> : " tws=" : CFG<3>
   PRINT ""

   LINE = "if x then y = 1   "         ;* lowercase keywords + trailing spaces
   GOSUB SHOW
   LINE = "FOR I = 1 TO 10"            ;* already conforms — no changes
   GOSUB SHOW
   LINE = "   gosub save"              ;* keyword case only (indent kept as-is)
   GOSUB SHOW
   LINE = "PRINT 'this line is over the thirty char limit'"
   GOSUB SHOW

   * idempotency: TIDY output, re-tidied, must be byte-identical
   ST = 0
   LINE = "loop while a do  "
   CALL EBLEX(LINE, ST, TOKS) ; CALL EBSTD(TOKS, CFG, "TIDY", ONCE, V)
   ST = 0
   CALL EBLEX(ONCE, ST, TOKS) ; CALL EBSTD(TOKS, CFG, "TIDY", TWICE, V)
   IDEM = "ok" ; IF ONCE # TWICE THEN IDEM = "DIFFERS"
   PRINT "IDEMPOTENT: once=[" : ONCE : "] twice=[" : TWICE : "] " : IDEM
   STOP

SHOW:
   ST = 0
   CALL EBLEX(LINE, ST, TOKS)
   CALL EBSTD(TOKS, CFG, "CHECK", OUT, VIOL)
   PRINT "IN   : [" : LINE : "]"
   NVV = DCOUNT(VIOL, @VM)
   FOR V = 1 TO NVV
      PRINT "  viol: col " : VIOL<1, V, 1> : " " : VIOL<1, V, 2> : " -- " : VIOL<1, V, 3>
   NEXT V
   ST = 0
   CALL EBLEX(LINE, ST, TOKS)
   CALL EBSTD(TOKS, CFG, "TIDY", FIXED, VIOL)
   PRINT "TIDY : [" : FIXED : "]"
   PRINT ""
   RETURN
