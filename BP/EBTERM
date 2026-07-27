* ev_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* EBTERM — the MVX terminal shim.  This is the ONE file that is platform
* specific: EB and EBAPPLY are portable BASIC and touch the terminal only
* through CALL EBTERM(...).  To port EB to another MultiValue system, write
* an EBTERM for it (see platform/universe/EBTERM.b) implementing the same
* operations against that system's terminal primitives.
*
* CALL EBTERM(OP, P1, P2, P3)
*   "INIT"          enter the full-screen (alternate) view, hide the cursor
*   "END"           restore the normal screen and cursor
*   "KEY"   P1=out  read one decoded keystroke (blocking); the shared key
*                   vocabulary is: printable glyphs; UP DOWN LEFT RIGHT HOME
*                   END PGUP PGDN DEL INS ENTER TAB BS ESC BTAB F1..F12;
*                   "^A".."^Z" controls
*   "AT"    P1=col P2=row   position the cursor (0-based, classic @(col,row))
*   "PUT"   P1=text         write text at the cursor, no newline
*   "EOL"                   clear from the cursor to end of line
*   "CLS"                   clear the screen, cursor home
*   "COLOR" P1=fg P2=bg     set colour ("OFF" resets; empty bg = fg only)
*   "SIZE"  P1=out P2=out   current terminal width and depth
   SUBROUTINE EBTERM(OP, P1, P2, P3)
   BEGIN CASE
   CASE OP = "INIT"
      PRINT @(-5):@(-7):
   CASE OP = "END"
      PRINT COLOR("OFF"):@(-8):@(-6):
   CASE OP = "KEY"
      P1 = KEYIN()
   CASE OP = "AT"
      PRINT @(P1, P2):
   CASE OP = "PUT"
      PRINT P1:
   CASE OP = "EOL"
      PRINT @(-4):
   CASE OP = "CLS"
      PRINT @(-1):
   CASE OP = "COLOR"
      IF P1 = "OFF" OR P1 = "" THEN
         PRINT COLOR("OFF"):
      END ELSE
         IF P2 = "" THEN
            PRINT COLOR(P1):
         END ELSE
            PRINT COLOR(P1, P2):
         END
      END
   CASE OP = "SIZE"
      P1 = SYSTEM(2)
      P2 = SYSTEM(3)
   END CASE
   RETURN
