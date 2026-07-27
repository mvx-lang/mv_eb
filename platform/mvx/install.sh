#!/bin/sh
# ev_eb — install EB into an MVX account as a linked package.
# Copyright (C) 2026 Gordon Heydon.  GPL-2.0-only.
#
# Assembles the portable editor (src/) plus the MVX terminal shim
# (platform/mvx/EBTERM.b) into an MVX package, builds it with the mvx
# toolchain's mkpkg, and links it into the target account so `EB` is a verb.
#
#   MVX_HOME=/path/to/mvx-lang platform/mvx/install.sh <account-dir>
#
# MVX_HOME must point at an mvx-lang checkout with a built toolchain
# (build/bin/mvx, build/bin/mvx-basic, scripts/mkpkg.sh).
set -e

HERE="$(cd "$(dirname "$0")/../.." && pwd)"
ACCT="${1:?usage: install.sh <account-dir>}"
: "${MVX_HOME:?set MVX_HOME to your mvx-lang checkout (with a built toolchain)}"

MKPKG="$MVX_HOME/scripts/mkpkg.sh"
MVX="$MVX_HOME/build/bin/mvx"
[ -x "$MKPKG" ] || { echo "not found: $MKPKG" >&2; exit 1; }
[ -x "$MVX" ]   || { echo "not found: $MVX" >&2; exit 1; }

# A persistent build location: LINK-PKG records the package by PATH in the
# account's PACKAGES record, so the built package must outlive this script.
STAGE="$HERE/build/mvx-pkg"
rm -rf "$STAGE"
mkdir -p "$STAGE/BP" "$STAGE/VOC"
cp "$HERE/src/EB.b"            "$STAGE/BP/EB"
cp "$HERE/src/EBAPPLY.b"       "$STAGE/BP/EBAPPLY"
cp "$HERE/platform/mvx/EBTERM.b" "$STAGE/BP/EBTERM"
cp "$HERE/platform/mvx/PKG"    "$STAGE/PKG"
cp "$HERE/platform/mvx/VOC.EB" "$STAGE/VOC/EB"

"$MKPKG" "$STAGE"
"$MVX" -a "$ACCT" -c "LINK-PKG $STAGE" >/dev/null

echo "EB installed into $ACCT"
echo "run:  $MVX -a $ACCT -c 'EB <filename> <record>'"
