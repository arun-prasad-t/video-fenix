#!/usr/bin/env bash
# Download the pinned Firefox source into external/firefox. Not committed.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=versions.sh
source "$ROOT/scripts/versions.sh"

DEST="$ROOT/external/firefox"
mkdir -p "$ROOT/external"

if [[ -d "$DEST/.git" ]]; then
  echo "upstream already present at $DEST"
  exit 0
fi

echo "Cloning Firefox ${VIDEOFEN_GECKO_VERSION} (${VIDEOFEN_GECKO_TAG})."
echo "The working tree is several gigabytes."
git clone \
  --depth 1 \
  --branch "$VIDEOFEN_GECKO_TAG" \
  https://github.com/mozilla-firefox/firefox.git \
  "$DEST"

HEAD="$(git -C "$DEST" rev-parse HEAD)"
if [[ "$HEAD" != "$VIDEOFEN_GECKO_COMMIT" ]]; then
  echo "expected $VIDEOFEN_GECKO_COMMIT, cloned $HEAD" >&2
  exit 1
fi

echo "upstream ready at $DEST"
