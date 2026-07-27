# mv_eb — Edit Basic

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

The repository **is itself an MVX account**, in the git-legible form the
MVX record-git tools use (a "pure mvx-git" repo) — so `mvx-git` manages the
program records directly and there is no separate export step:

```
.mvx                account descriptor
BP/EB               the editor: parse args, load the record, draw, dispatch keys
BP/EBAPPLY          the edit engine: applies one key to the buffer + cursor,
                    with no terminal I/O — so it is unit-testable off a tty
BP/EBTERM           the MVX terminal shim (the only platform-specific program)
BP.DICT/%FILE%      declares BP a directory file (records are the BP/ files)
VOC/EB              the EB verb record
VOC.DICT/%FILE%     declares VOC a directory file too
ports/universe/     a UniVerse/UniData shim (starting stub, plain source)
build.sh            compile + catalog the records (the account is the repo)
test/               the edit-engine test (TESTEB) + runner
```

Documentation lives in the [wiki](https://github.com/mvx-lang/mv_eb/wiki):
[Building](https://github.com/mvx-lang/mv_eb/wiki/Building) ·
[Keys](https://github.com/mvx-lang/mv_eb/wiki/Keys) ·
[Architecture](https://github.com/mvx-lang/mv_eb/wiki/Architecture) ·
[Terminal shim](https://github.com/mvx-lang/mv_eb/wiki/terminal-shim).

`VOC` and `BP` are both **directory files**, so every record is a plain
newline-per-line text file — legible on GitHub, portable to any MV system, and
the git working tree *is* the live account (nothing to import). Only the
compiled `CATALOG/` and `LIB/` are derived (git-ignored) and rebuilt by
`build.sh`.

The split — a portable **engine** (`EBAPPLY`), a portable **driver** (`EB`),
and a thin **shim** (`EBTERM`) — keeps the terminal quirks of each MV platform
in one small, well-specified place. See the
[Terminal shim](https://github.com/mvx-lang/mv_eb/wiki/terminal-shim) page.

## Build and run on MVX

Needs an [mvx-lang](https://github.com/mvx-lang/mvx) checkout with a built
toolchain. The repo is the account, so build it in place:

```sh
MVX_HOME=/path/to/mvx-lang ./build.sh
mvx -a . -c 'EB BP EB'          # e.g. edit EB's own source
```

`build.sh` compiles + catalogs `EB` and its subroutines, so `EB` is a verb in
the account. Because the records are directory files, there is nothing to
import first — the checked-out tree is the live account.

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
