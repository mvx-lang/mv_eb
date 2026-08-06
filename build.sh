#!/bin/sh
# mv_eb — build the MVX account: compile + catalog EB and its subroutines.
# Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only.
#
#   MVX_HOME=/path/to/mvx-lang ./build.sh
#
# The repository IS the MVX account: VOC and BP are directory files, so every
# record is a plain tracked file and there is nothing to import — the working
# tree is the live account. Needs an mvx-lang checkout with a built toolchain.
# Leaves CATALOG/ and LIB/ in place (git-ignored, derived). Then:
#   mvx -a . -c 'EB <file> <record>'
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
: "${MVX_HOME:?set MVX_HOME to your mvx-lang checkout (with a built toolchain)}"
MVX="$MVX_HOME/build/bin/mvx"
[ -x "$MVX" ] || { echo "mvx not found under $MVX_HOME/build/bin" >&2; exit 1; }
export MVX_DRIVERS="$MVX_HOME/build/lib"

# compile + catalog the subroutines (EB* engines), then the verbs (EB editor,
# CHECK linter, TIDY formatter) — developer privilege
for it in EBAPPLY EBLEX EBSTDCFG EBSTD EBTERM EB CHECK TIDY; do
  MVXPRIV=developer "$MVX" -a "$HERE" -c "CATALOG BP $it"
done
echo "mv_eb built.  run:  '$MVX' -a '$HERE' -c 'EB <file> <record>'"
echo "            lint:  '$MVX' -a '$HERE' -c 'CHECK <file> <record>'"
echo "            fmt :  '$MVX' -a '$HERE' -c 'TIDY  <file> <record>'"
