#!/bin/sh
# Copy the Swiss Ephemeris 3 C sources of a release into the package
# (decision D3b, Alois 18-dec-2026: copy instead of a git submodule, which
# SwiftPM fetches with the full history of swisseph3).
# Usage: tools/import-se.sh REPO TAG     e.g. tools/import-se.sh /home/swe3home v3.02.00
# Takes the files from the tag with git archive (not from a working tree);
# only reads the repository. Records repository, tag and commit in
# Sources/_CSwisseph3/SE_SOURCE. Then run tools/gen-constants.sh.
set -e
REPO=${1:?usage: tools/import-se.sh REPO TAG}
TAG=${2:?usage: tools/import-se.sh REPO TAG}
TOP=$(cd "$(dirname "$0")/.." && pwd)
DST=$TOP/Sources/_CSwisseph3/swisseph3
# library sources: SWEOBJ of the SE3 makefile (3.02.00), the headers they
# include, LICENSE
CFILES="swecl.c sweph.c swephlib.c swejpl.c swemmoon.c swemplan.c swedate.c swehouse.c swehel.c swecross.c swefixstar.c swesid.c swefile.c sweapp.c sepl_18.c sepl_12.c sefstars_dat.c seorbel_dat.c"
HFILES="swephexp.h sweodef.h swedll.h sweph.h swephlib.h swejpl.h swehouse.h swenut2000a.h"
# the list must match SWEOBJ of the makefile of that tag
SWEOBJ=$(git -C "$REPO" show "$TAG:makefile" | sed -n 's/^SWEOBJ *= *//p' | sed 's/\.o/.c/g')
for f in $SWEOBJ; do
  case " $CFILES " in *" $f "*) ;; *) echo "SWEOBJ of $TAG has $f, not in CFILES" >&2; exit 1 ;; esac
done
mkdir -p "$DST"
git -C "$REPO" archive "$TAG" $CFILES $HFILES LICENSE | tar -x -C "$DST"
{
  echo "SE_VERSION=$(sed -n 's/^#define SE_VERSION *"\([^"]*\)".*/\1/p' "$DST/sweph.h")"
  echo "REPOSITORY=$REPO"
  echo "TAG=$TAG"
  echo "COMMIT=$(git -C "$REPO" rev-parse "$TAG^{commit}")"
  echo "IMPORTED=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$TOP/Sources/_CSwisseph3/SE_SOURCE"
cat "$TOP/Sources/_CSwisseph3/SE_SOURCE"
