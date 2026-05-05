#!/usr/bin/env bash
# Publish a new mushaf data release.
#
# Usage:  ./scripts/publish.sh mushaf-vN
#
# Steps:
#   1. SHA-256 hash the raw pages.json (uncompressed, source-of-truth).
#   2. gzip -9 → pages.json.gz (release asset).
#   3. gh release create <tag> with both assets attached.
#   4. App reads the SHA file at launch to decide whether to re-download.

set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 <tag>  (e.g. mushaf-v2)"
  exit 64
fi

TAG="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DATA="$ROOT/data/mushaf"

if [ ! -f "$DATA/pages.json" ]; then
  echo "missing: $DATA/pages.json"
  exit 1
fi

# 1. Hash the uncompressed file. The app verifies after gunzipping the
#    download, so this hash matches the bytes in memory at runtime.
shasum -a 256 "$DATA/pages.json" | awk '{print $1}' > "$DATA/pages.sha256"

# 2. gzip at maximum compression. -k keeps the original.
gzip -kf -9 "$DATA/pages.json"
mv "$DATA/pages.json.gz" "$DATA/pages.json.gz"

echo "=== built ==="
echo "  raw:    $(wc -c < "$DATA/pages.json") bytes"
echo "  gzip:   $(wc -c < "$DATA/pages.json.gz") bytes"
echo "  sha256: $(cat "$DATA/pages.sha256")"

# 3. Create the release with both assets.
gh release create "$TAG" \
  "$DATA/pages.json.gz" \
  "$DATA/pages.sha256" \
  --title "Mushaf data $TAG" \
  --notes "Automated release. SHA-256 of uncompressed pages.json: $(cat "$DATA/pages.sha256")"

echo "=== published ==="
echo "  tag: $TAG"
echo "  URL: https://github.com/arainz/taleemquran-data/releases/tag/$TAG"
