#!/bin/bash
# usage: curl -sf https://raw.githubusercontent.com/dre698/blossom_release/main/upload_release.sh | bash
set -e
REPO="dre698/blossom_release"
OUT="$HOME/dre/out/target/product/blossom"
TAG="$1"
command -v gh >/dev/null || { echo "error: gh not installed"; exit 1; }
[ -d "$OUT" ] || { echo "error: output dir not found: $OUT"; exit 1; }
ZIP=$(ls -t "$OUT"/*.zip 2>/dev/null | grep -v -- '-ota\.zip$' | head -n1)
[ -z "$ZIP" ] && { echo "error: no zip found in $OUT"; exit 1; }
[ -z "$TAG" ] && TAG=$(basename "$ZIP" .zip)
BASE="$TAG"; N=0
while gh api "repos/$REPO/git/ref/tags/$TAG" >/dev/null 2>&1 || gh release view "$TAG" -R "$REPO" >/dev/null 2>&1; do
  N=$((N+1)); TAG="$BASE-$N"
done
echo "zip: $ZIP"
echo "tag: $TAG"
gh release create "$TAG" -R "$REPO" --title "Release $TAG" --notes "Build $(basename "$ZIP")"
gh release upload "$TAG" "$ZIP" -R "$REPO" --clobber
echo "done: https://github.com/$REPO/releases/tag/$TAG"
