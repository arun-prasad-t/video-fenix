#!/usr/bin/env bash
# Apply Video Fenix patches onto external/firefox.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/external/firefox"
PATCH="$ROOT/patches/0001-video-fenix-identity-and-watch-mode.patch"
MARKER="$DEST/mobile/android/fenix/app/src/main/java/org/mozilla/fenix/video/WatchMode.kt"

if [[ ! -d "$DEST/.git" ]]; then
  echo "missing upstream. Run scripts/fetch-upstream.sh first." >&2
  exit 1
fi

if [[ -f "$MARKER" ]]; then
  echo "patches already applied"
  exit 0
fi

git -C "$DEST" apply --check "$PATCH"
git -C "$DEST" apply "$PATCH"
echo "applied $PATCH"
