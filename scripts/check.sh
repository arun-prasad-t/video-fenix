#!/usr/bin/env bash
# Fast checks for this fork layer. Does not download Firefox or build an APK.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() {
  echo "check: $*" >&2
  exit 1
}

for script in scripts/*.sh; do
  bash -n "$script"
done

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -x -P SCRIPTDIR scripts/*.sh
else
  echo "check: shellcheck not installed, syntax only"
fi

while IFS= read -r path; do
  case "$path" in
    signing/video-fenix-debug.keystore)
      # Shared debug key, store password "android". It is not an upload key.
      # Every APK must use it or Android refuses the update.
      ;;
    external/* | outputs/* | *.apk | .env | .env.* | *.pem | *.keystore | *.jks | *.p12 | local.properties)
      fail "do not commit $path"
      ;;
  esac
done < <(git ls-files)

for required in \
  LICENSE \
  NOTICE.md \
  scripts/versions.sh \
  .github/CODEOWNERS \
  .github/pull_request_template.md \
  .github/workflows/ci.yml \
  .github/workflows/debug-apk.yml
do
  [[ -f "$required" ]] || fail "missing $required"
done

# shellcheck source=versions.sh
source "$ROOT/scripts/versions.sh"
[[ -n "$VIDEOFEN_GECKO_VERSION" && -n "$VIDEOFEN_GECKO_TAG" && -n "$VIDEOFEN_GECKO_COMMIT" && -n "$VIDEOFEN_VERSION_BASE" ]] \
  || fail "versions.sh is incomplete"
[[ "$VIDEOFEN_VERSION_BASE" =~ ^[0-9]+\.[0-9]+$ ]] \
  || fail "VIDEOFEN_VERSION_BASE must look like 0.3"
[[ "${#VIDEOFEN_GECKO_COMMIT}" -eq 40 ]] || fail "VIDEOFEN_GECKO_COMMIT must be a 40-character sha"

shopt -s nullglob
mapfile -t patches < <(printf '%s\n' patches/*.patch | LC_ALL=C sort)
[[ ${#patches[@]} -gt 0 ]] || fail "no patches"

expected=1
for patch in "${patches[@]}"; do
  base="$(basename "$patch")"
  [[ "$base" =~ ^[0-9]{4}-[a-z0-9.-]+\.patch$ ]] \
    || fail "patch name must be NNNN-slug.patch: $base"
  num=$((10#${base:0:4}))
  [[ "$num" -eq "$expected" ]] \
    || fail "patch numbers must be contiguous from 0001, expected $(printf '%04d' "$expected"), got $base"
  expected=$((expected + 1))
  [[ -s "$patch" ]] || fail "empty patch $base"
  grep -q '^diff --git ' "$patch" || fail "patch has no diff header: $base"
done

grep -q 'org.arunprasad.videofen' patches/0001-video-fenix-identity-and-watch-mode.patch \
  || fail "application id missing from the identity patch"

for script in scripts/apply.sh scripts/build-debug.sh scripts/fetch-upstream.sh scripts/check.sh; do
  if git ls-files --error-unmatch "$script" >/dev/null 2>&1; then
    mode="$(git ls-files -s "$script" | awk '{print $1}')"
    [[ "$mode" == "100755" ]] || fail "$script must be executable in git (mode $mode)"
  elif [[ ! -x "$script" ]]; then
    fail "$script must be executable"
  fi
done

echo "check: ok"
