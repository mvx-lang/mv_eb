#!/bin/sh
# mv_eb — integration test for the CHECK linter and TIDY formatter verbs.
# Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only.
#
# Unlike the off-tty unit tests (test/run.sh), this drives the cataloged verbs
# end to end in the built account: it seeds a deliberately messy record, then
# checks CHECK's report + exit code, TIDY's rewrite, and that CHECK is clean
# afterwards (and TIDY idempotent).  Needs a built mvx toolchain via MVX_HOME.
#
# No `set -e`: CHECK exits non-zero by design, and the test asserts on those
# codes itself (RC), so an early abort would defeat the point.

HERE="$(cd "$(dirname "$0")/.." && pwd)"
: "${MVX_HOME:?set MVX_HOME to your mvx-lang checkout (with a built toolchain)}"
MVX="$MVX_HOME/build/bin/mvx"
MVXB="$MVX_HOME/build/bin/mvx-basic"
export MVX_DRIVERS="$MVX_HOME/build/lib"
RC=0

# build/catalog the account (EB*, CHECK, TIDY)
MVX_HOME="$MVX_HOME" "$HERE/build.sh" >/dev/null

# a scratch directory file for the test record (git-ignored; removed at the end)
MVXPRIV=developer "$MVX" -a "$HERE" -c 'CREATE-FILE TSTSRC DIR' >/dev/null 2>&1 || true
cleanup() {
  MVXPRIV=developer "$MVX" -a "$HERE" -c 'DELETE-FILE TSTSRC' >/dev/null 2>&1 || true
  rm -f "$HERE/TSTSRC.seed" "$HERE/TSTSRC.seed.o" 2>/dev/null || true
}
trap cleanup EXIT

# seed a messy record: lowercase keywords + trailing whitespace
cat > "$HERE/TSTSRC.seed.b" <<'BAS'
OPEN "TSTSRC" TO F ELSE STOP
R = "if x then y = 1   " : @AM : "   gosub done  " : @AM : "FOR I = 1 TO 3"
WRITE R ON F, "P"
BAS
"$MVXB" "$HERE/TSTSRC.seed.b" -o "$HERE/TSTSRC.seed" >/dev/null
MVXACCOUNT="$HERE" "$HERE/TSTSRC.seed"
rm -f "$HERE/TSTSRC.seed.b"

expect() { # what got-exit want-exit
  if [ "$2" = "$3" ]; then echo "PASS  $1 (exit $2)"; else
    echo "FAIL  $1 (exit $2, want $3)" >&2; RC=1; fi
}

# 1. CHECK a messy record: reports violations, exits 1
out="$(MVXPRIV=developer "$MVX" -a "$HERE" -c 'CHECK TSTSRC P' 2>&1)"; ec=$?
echo "$out" | grep -q "keyword.case" || { echo "FAIL  CHECK missing keyword.case" >&2; RC=1; }
echo "$out" | grep -q "indentation" || { echo "FAIL  CHECK missing indentation" >&2; RC=1; }
echo "$out" | grep -q "violation" || { echo "FAIL  CHECK no summary: $out" >&2; RC=1; }
expect "CHECK messy -> non-zero" "$ec" 1

# 2. TIDY rewrites it
MVXPRIV=developer "$MVX" -a "$HERE" -c 'TIDY TSTSRC P' >/dev/null; ec=$?
expect "TIDY -> ok" "$ec" 0

# 3. CHECK is now clean, exits 0
MVXPRIV=developer "$MVX" -a "$HERE" -c 'CHECK TSTSRC P' >/dev/null; ec=$?
expect "CHECK clean -> zero" "$ec" 0

# 4. TIDY again is a no-op (idempotent)
out="$(MVXPRIV=developer "$MVX" -a "$HERE" -c 'TIDY TSTSRC P' 2>&1)"
if echo "$out" | grep -q "already clean"; then echo "PASS  TIDY idempotent"
else echo "FAIL  TIDY not idempotent: $out" >&2; RC=1; fi

# 5. usage / not-found exit codes
MVXPRIV=developer "$MVX" -a "$HERE" -c 'CHECK TSTSRC' >/dev/null 2>&1; expect "CHECK usage -> 2" "$?" 2

exit $RC
