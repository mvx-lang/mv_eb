# The terminal shim contract

EB and EBAPPLY are portable MultiValue BASIC. Everything platform-specific —
reading keys, moving the cursor, colour, screen size — is reached through a
single subroutine, `EBTERM`. To bring EB to a new MV system you write one
`EBTERM` for it; nothing else changes.

```
CALL EBTERM(OP, P1, P2, P3)
```

`OP` selects the operation. Arguments are by reference; some are inputs, some
are outputs, as noted. Unused arguments are passed as `""`.

| OP | Args | Direction | Meaning |
|----|------|-----------|---------|
| `INIT` | — | — | Enter the full-screen view (alternate screen if available), hide the cursor |
| `END` | — | — | Restore the normal screen and cursor |
| `KEY` | `P1` | out | Read one decoded keystroke, blocking |
| `AT` | `P1`=col `P2`=row | in | Position the cursor (0-based, classic `@(col,row)`) |
| `PUT` | `P1`=text | in | Write text at the cursor, no newline |
| `EOL` | — | — | Clear from the cursor to end of line |
| `CLS` | — | — | Clear the screen, cursor home |
| `COLOR` | `P1`=fg `P2`=bg | in | Set colour; `P1="OFF"` (or `""`) resets; empty `bg` = foreground only |
| `SIZE` | `P1`,`P2` | out | Current terminal width and depth |
| `REV` | `P1` | in | Reverse video: `"1"` on, `"0"` off (used to show a selection) |
| `MOUSEON` / `MOUSEOFF` | — | — | Enable / disable mouse click + drag reporting |
| `MOUSE` | `P1` | out | Read the mouse event that produced a `MOUSE` key: `col : @VM : row : @VM : button : @VM : event` (1-based cells; button `LEFT`/`WHEELUP`/`WHEELDOWN`/…; event `DOWN`/`UP`/`DRAG`) |

A platform with no mouse leaves `MOUSEON`/`MOUSEOFF`/`MOUSE` as no-ops (and
never delivers a `MOUSE` key); one with no reverse video can make `REV` a
no-op — the editor stays fully usable, it just won't highlight selections.

## Shared key vocabulary

`KEY` must return keystrokes in this normalized vocabulary — never raw escape
bytes. A shim on a platform whose input is raw is responsible for decoding CSI
and SS3 sequences into these tokens.

- **Printable**: the glyph itself — a single ASCII char, or a whole UTF-8
  character. Anything that is not one of the names below and whose first byte
  is `>= CHAR(32)` is treated as text to insert.
- **Movement**: `UP DOWN LEFT RIGHT HOME END PGUP PGDN`
- **Editing**: `ENTER` (or `CR`), `BS` (backspace), `DEL`, `TAB`, `INS`
- **Control**: `^A` .. `^Z` — in particular EB uses `^S` (save) and `^Q` (quit)
- **Escape**: `ESC` (also quits)
- Others EB currently ignores but a shim may emit: `BTAB F1`..`F12`

## Colour

Colour names follow the MVX `COLOR()` set: `BLACK RED GREEN YELLOW BLUE
MAGENTA CYAN WHITE`, an optional `BRIGHT` prefix, and `OFF`/`RESET`. A platform
with no colour support may make `COLOR` a no-op — EB stays fully usable in
monochrome (the colour is decoration, never information).

## Reference and ports

- `platform/mvx/EBTERM.b` — the reference implementation, on the MVX terminal
  primitives (`KEYIN`, `@(col,row)`, `@(-n)` screen codes, `COLOR()`,
  `SYSTEM(2)`/`SYSTEM(3)`).
- `platform/universe/EBTERM.b` — a UniVerse/UniData starting point (stub).