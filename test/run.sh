#!/bin/sh
# mv_eb — run the tests.
# Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only.
#
# The engine (EBAPPLY) and the lexer (EBLEX) have no terminal I/O, so they are
# tested off a tty: each subroutine is linked straight into a driver program and
# exercised, its output diffed against the matching test/*.expected fixture.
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
RC=0

# compile each subroutine the tests link against, once.
for sub in EBAPPLY EBLEX EBSTD EBSTDCFG; do
  "$MVXB" -c "$HERE/BP/$sub" -o "$TMP/$sub.o"
done

# run_case <label> <driver.b> <expected> <sub.o...>
run_case() {
  label="$1"; drv="$2"; exp="$3"; shift 3
  objs=""
  for s in "$@"; do objs="$objs $TMP/$s.o"; done
  # shellcheck disable=SC2086
  "$MVXB" "$HERE/test/$drv" $objs -o "$TMP/t"
  "$TMP/t" > "$TMP/out"
  if diff -u "$exp" "$TMP/out"; then
    echo "PASS  $label"
  else
    echo "FAIL  $label (output differs from $exp)" >&2
    RC=1
  fi
}

run_case "edit engine"   TESTEB.b  "$HERE/test/TESTEB.expected"  EBAPPLY
run_case "lexer"         TESTLEX.b "$HERE/test/TESTLEX.expected" EBLEX
run_case "standard rules" TESTSTD.b "$HERE/test/TESTSTD.expected" EBLEX EBSTD EBSTDCFG

exit $RC