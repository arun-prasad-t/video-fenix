#!/usr/bin/env bash
# Apply Video Fenix patches onto external/firefox.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/external/firefox"
if [[ ! -d "$DEST/.git" ]]; then
  echo "missing upstream. Run scripts/fetch-upstream.sh first." >&2
  exit 1
fi

shopt -s nullglob
patches=("$ROOT"/patches/*.patch)
if [[ ${#patches[@]} -eq 0 ]]; then
  echo "no patches in $ROOT/patches" >&2
  exit 1
fi

for patch in "${patches[@]}"; do
  name="$(basename "$patch")"
  if git -C "$DEST" apply --check "$patch" 2>/dev/null; then
    git -C "$DEST" apply "$patch"
    echo "applied $name"
  elif git -C "$DEST" apply --reverse --check "$patch" 2>/dev/null; then
    echo "already applied $name"
  else
    echo "failed to apply $name" >&2
    exit 1
  fi
done
