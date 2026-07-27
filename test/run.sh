#!/bin/sh
# ev_eb — run the edit-engine tests.
# Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only.
#
# The engine (EBAPPLY) has no terminal I/O, so it is tested off a tty: the
# subroutine is linked straight into the test program and driven with key
# sequences, its output diffed against test/TESTEB.expected.
#
# Needs the mvx compiler.  Point at it with MVX_BASIC, or set MVX_HOME to an
# mvx-lang checkout, or have `mvx-basic` on PATH.
set -e

HERE="$(cd "$(dirname "$0")/.." && pwd)"
if [ -n "$MVX_BASIC" ]; then MVXB="$MVX_BASIC"
elif [ -n "$MVX_HOME" ]; then MVXB="$MVX_HOME/build/bin/mvx-basic"
else MVXB="mvx-basic"
fi
command -v "$MVXB" >/dev/null 2>&1 || [ -x "$MVXB" ] || {
  echo "mvx-basic not found (set MVX_BASIC or MVX_HOME)" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
"$MVXB" -c "$HERE/src/EBAPPLY.b" -o "$TMP/ebapply.o"
"$MVXB" "$HERE/test/TESTEB.b" "$TMP/ebapply.o" -o "$TMP/testeb"
"$TMP/testeb" > "$TMP/out"

if diff -u "$HERE/test/TESTEB.expected" "$TMP/out"; then
  echo "PASS  edit engine"
else
  echo "FAIL  edit engine (output differs from test/TESTEB.expected)" >&2
  exit 1
fi
