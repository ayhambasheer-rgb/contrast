#!/usr/bin/env bash
# Builds the real Flutter gallery (example/) for the web and copies it into
# site/public/flutter/, where the "Live Flutter gallery" page embeds it.
#
#   FLUTTER=/opt/flutter/bin/flutter site/scripts/build-flutter.sh
#
# Needs Flutter >= 3.35 on PATH (or FLUTTER set). The output is committed so
# hosts without Flutter (Vercel) can serve it as static files.
set -euo pipefail

SITE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_DIR="$(cd "$SITE_DIR/.." && pwd)"
FLUTTER="${FLUTTER:-flutter}"
if ! command -v "$FLUTTER" >/dev/null 2>&1; then
  if [ -x /opt/flutter/bin/flutter ]; then FLUTTER=/opt/flutter/bin/flutter; else
    echo "flutter not found; set FLUTTER=/path/to/flutter" >&2; exit 1; fi
fi

cd "$REPO_DIR/example"
"$FLUTTER" pub get
"$FLUTTER" build web --release --no-web-resources-cdn --pwa-strategy=none --base-href /flutter/

rm -rf "$SITE_DIR/public/flutter"
mkdir -p "$SITE_DIR/public/flutter"
cp -R build/web/. "$SITE_DIR/public/flutter/"
# Drop what a dart2js + CanvasKit build never loads (the wasm renderers,
# debug symbols and source maps) so the committed output stays small.
OUT="$SITE_DIR/public/flutter"
rm -f "$OUT/.last_build_id" "$OUT/flutter.js.map"
rm -rf "$OUT/canvaskit/webparagraph"
rm -f "$OUT"/canvaskit/skwasm* "$OUT"/canvaskit/wimp*
find "$OUT/canvaskit" -name '*.symbols' -delete
du -sh "$SITE_DIR/public/flutter"
