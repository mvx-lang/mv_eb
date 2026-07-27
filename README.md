# ev_eb — Edit Basic

A portable, full-screen terminal editor for **MultiValue** BASIC source,
written in MultiValue BASIC. `EB filename record` opens a record — each
attribute is one source line — in a nano-like screen editor: line numbers,
auto-indent, insert/delete, search-and-save workflow, on any MV platform.

It began as the editor component of the [MVX](https://github.com/mvx-lang/mvx)
tooling epic and lives in its own repository so it can be compiled and run on
**different MultiValue systems** — MVX today, UniVerse/UniData, jBASE, and
others as shims are added.

## How portability works

Almost all of EB is portable BASIC. The only platform-specific code is the
**terminal shim** — one subroutine, `EBTERM`, that reads keys and drives the
screen. Port that one file and the editor comes with it.

```
src/EB.b            the editor: parse args, load the record, draw, dispatch keys
src/EBAPPLY.b       the edit engine: applies one key to the buffer + cursor,
                    with no terminal I/O — so it is unit-testable off a tty
platform/mvx/       the MVX terminal shim + package (PKG, VOC/EB, install.sh)
platform/universe/  a UniVerse/UniData shim (starting stub)
docs/terminal-shim.md   the EBTERM contract + the shared key vocabulary
test/               the edit-engine test (TESTEB) + runner
```

The split — a portable **engine** (`EBAPPLY`), a portable **driver** (`EB`),
and a thin **shim** (`EBTERM`) — keeps the terminal quirks of each MV platform
in one small, well-specified place. See
[docs/terminal-shim.md](docs/terminal-shim.md).

## Build and run on MVX

Needs an [mvx-lang](https://github.com/mvx-lang/mvx) checkout with a built
toolchain.

```sh
MVX_HOME=/path/to/mvx-lang platform/mvx/install.sh /path/to/account
mvx -a /path/to/account -c 'EB BP HELLO'
```

`install.sh` assembles `src/` + the MVX shim into an MVX package, builds it,
and links it into the account so `EB` is a verb.

## Test

```sh
MVX_HOME=/path/to/mvx-lang test/run.sh
```

Drives the edit engine with key sequences (typing, auto-indent split,
backspace/delete joins, navigation clamps, tab, save/quit) and diffs the
result against `test/TESTEB.expected` — no terminal required.

## Keys

Arrows / Home / End / PgUp / PgDn move · printable inserts · Enter splits
(auto-indent) · Backspace / Delete remove (and join lines) · Tab indents ·
`^S` save · `^Q` or `Esc` quit (with an unsaved-changes guard).

## Status

Early. The edit engine, the MVX shim, the editor loop, packaging, and the
engine test are in place. Not yet done (tracked upstream in
[mvx#20](https://github.com/mvx-lang/mvx/issues/20)): syntax highlighting and
the shared BASIC lexer, search / go-to-line / cut-paste, horizontal scroll for
long lines, editing OS files as well as records, and more platform shims.

## Licence

GPL-2.0-only. See [LICENSE](LICENSE).
