* ev_eb — a portable full-screen BASIC editor for MultiValue systems.
* Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only (see LICENSE).
*
* EBTERM — Rocket UniVerse / UniData terminal shim.  STUB / STARTING POINT.
* EB and EBAPPLY are portable; only this file is platform specific.  Fill in
* each operation with U2's terminal primitives and this editor runs there
* unchanged.  See platform/mvx/EBTERM.b for the reference implementation and
* docs/terminal-shim.md for the contract (operations + shared key vocabulary).
*
* U2 notes (to implement):
*   INIT/END  — @(-1) clears; there is no alternate screen, so save/restore
*               is best-effort.  Consider PRINTER OFF / cursor via @(-3..).
*   KEY       — read one keystroke without echo.  UniVerse: `IN key` reads a
*               raw byte; decode CSI/SS3 escape sequences into the shared
*               vocabulary (UP/DOWN/…); or use INPUTIF / a keyboard table.
*   AT        — PRINT @(P1, P2) : positions the cursor (same as MVX).
*   PUT       — PRINT P1 :
*   EOL       — PRINT @(-4) :   (clear to end of line; verify the code on U2)
*   CLS       — PRINT @(-1) :
*   COLOR     — U2 has no COLOR(); emit SGR escapes directly, e.g.
*               PRINT CHAR(27):"[":code:"m": , or no-op to run monochrome.
*   SIZE      — P1 = @(-1)?/SYSTEM(2) width, P2 = depth; on U2 use @CRTHIGH /
*               @CRTWIDE or the TERM settings.
   SUBROUTINE EBTERM(OP, P1, P2, P3)
   BEGIN CASE
   CASE OP = "INIT"
      PRINT @(-1):
   CASE OP = "END"
      PRINT @(-1):
   CASE OP = "KEY"
      P1 = ""                             ;* TODO: read + decode one keystroke
   CASE OP = "AT"
      PRINT @(P1, P2):
   CASE OP = "PUT"
      PRINT P1:
   CASE OP = "EOL"
      PRINT @(-4):
   CASE OP = "CLS"
      PRINT @(-1):
   CASE OP = "COLOR"
      NULL                                ;* TODO: SGR escapes, or leave mono
   CASE OP = "SIZE"
      P1 = 80                             ;* TODO: @CRTWIDE / SYSTEM(2)
      P2 = 24                             ;* TODO: @CRTHIGH / SYSTEM(3)
   END CASE
   RETURN
