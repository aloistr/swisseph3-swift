#!/bin/sh
# Build the DocC documentation of the module Swisseph3 as a static website.
# Usage: tools/build-docs.sh OUTDIR [HOSTING_BASE_PATH]
#   e.g. tools/build-docs.sh /wwd/swisseph/bindings/swift swisseph/bindings/swift
#   (www.astro.com/swisseph/bindings/swift/; build it from the release clone
#   at the release tag)
# Uses docc and the symbol graph of the Swift compiler of the toolchain; no
# package plugin. The catalog is Sources/Swisseph3/Swisseph3.docc (if any).
set -e
OUT=${1:?usage: tools/build-docs.sh OUTDIR [HOSTING_BASE_PATH]}
BASE=${2:-}
TOP=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
cd "$TOP"
swift build --target Swisseph3 -Xswiftc -emit-symbol-graph -Xswiftc -emit-symbol-graph-dir -Xswiftc "$TMP/sg" > "$TMP/build.log" 2>&1 || { cat "$TMP/build.log"; exit 1; }
CATALOG=""
[ -d Sources/Swisseph3/Swisseph3.docc ] && CATALOG=Sources/Swisseph3/Swisseph3.docc
docc convert $CATALOG --additional-symbol-graph-dir "$TMP/sg" --output-path "$TMP/site" \
  --fallback-display-name Swisseph3 --fallback-bundle-identifier com.astro.swisseph3 \
  --transform-for-static-hosting --experimental-enable-custom-templates ${BASE:+--hosting-base-path "$BASE"} > "$TMP/docc.log" 2>&1 || { cat "$TMP/docc.log"; exit 1; }
grep -E 'warning:|error:' "$TMP/docc.log" || true
mkdir -p "$OUT"
# OUT becomes exactly the new site (pages of a previous build are removed)
rsync -a --delete "$TMP/site/" "$OUT/"
# Apache (AllowOverride All on as80): an explicit .../index.html in the
# address is redirected to .../ (the DocC page itself treats "index.html"
# as an unknown page); only requests from the browser (THE_REQUEST), not
# the internal DirectoryIndex lookup
if [ -n "$BASE" ]; then
  cat > "$OUT/.htaccess" <<HT
Options +FollowSymLinks
DirectoryIndex index.htm index.html
RewriteEngine On
RewriteCond %{THE_REQUEST} \s/[^?\s]*/index\.html[\s?]
RewriteRule ^(.*/)?index\.html$ /$BASE/\$1 [R=302,L]
HT
  # the top directory (/BASE/) has no DocC page: index.htm (served before
  # index.html by the DirectoryIndex above) leads to the start page; the
  # DocC directories have only index.html
  cat > "$OUT/index.htm" <<HT
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta http-equiv="refresh" content="0; url=documentation/swisseph3/">
<title>Swisseph3 - Swift binding for Swiss Ephemeris 3</title>
</head>
<body>
<p><a href="documentation/swisseph3/">Swisseph3 documentation</a></p>
</body>
</html>
HT
fi
echo "documentation in $OUT"
