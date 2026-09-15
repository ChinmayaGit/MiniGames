#!/usr/bin/env bash
# Build an itch.io HTML5 zip (index.html at zip root).
# Docs: https://itch.io/docs/creators/html5
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$ROOT/dist"
STAGE="$OUT_DIR/itch-stage"
ZIP="$OUT_DIR/minigames-itch.zip"

rm -rf "$STAGE" "$ZIP"
mkdir -p "$STAGE"

# Playable site only — skip README screenshots, git, docs, editor junk
rsync -a \
  --exclude '.git/' \
  --exclude '.cursor/' \
  --exclude '.DS_Store' \
  --exclude 'Pics/' \
  --exclude 'docs/' \
  --exclude 'dist/' \
  --exclude 'scripts/' \
  --exclude 'netlify.toml' \
  --exclude '_redirects' \
  --exclude 'README.md' \
  --exclude 'ITCH.md' \
  --exclude '**/README.md' \
  --exclude '**/.DS_Store' \
  "$ROOT/" "$STAGE/"

# Optional cover suggestion for the itch page (not required inside the play zip)
if [[ -f "$ROOT/Pics/Desktop/dashboard1.png" ]]; then
  cp "$ROOT/Pics/Desktop/dashboard1.png" "$OUT_DIR/itch-cover-suggestion.png"
fi

# Zip contents of stage (not the stage folder) so index.html is at archive root
(
  cd "$STAGE"
  # Prefer ditto on macOS for clean paths; zip -r works too
  if command -v ditto >/dev/null 2>&1; then
    ditto -c -k --sequesterRsrc --keepParent . ../_itch_tmp.zip 2>/dev/null || true
  fi
  zip -r -X "$ZIP" . \
    -x '*.DS_Store' \
    -x '*/.DS_Store'
)

# If ditto created nested junk, remove and keep zip from zip command
rm -f "$OUT_DIR/_itch_tmp.zip"
rm -rf "$STAGE"

echo "Built: $ZIP"
unzip -l "$ZIP" | head -40
echo "..."
echo "Size: $(du -h "$ZIP" | awk '{print $1}')"
echo "Files: $(unzip -l "$ZIP" | tail -1)"
