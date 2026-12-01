#!/usr/bin/env bash
# Artifact debug build of Video Fenix. Downloads a prebuilt GeckoView
# instead of compiling the engine. Still needs several gigabytes and a
# long Gradle run.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/external/firefox"

if [[ ! -d "$DEST/.git" ]]; then
  echo "missing upstream. Run scripts/fetch-upstream.sh first." >&2
  exit 1
fi

# Local machines use the system JDK. GitHub Actions sets JAVA_HOME itself.
if [[ -z "${JAVA_HOME:-}" && -d /usr/lib/jvm/java-25-openjdk ]]; then
  export JAVA_HOME=/usr/lib/jvm/java-25-openjdk
fi
if [[ -n "${JAVA_HOME:-}" ]]; then
  export PATH="$JAVA_HOME/bin:$PATH"
fi
# The cmdline-tools stub downloads a second binary over IPv6 and fails on
# this network. Use a copy fetched over IPv4.
if [[ -x "${HOME}/.mozbuild/android-cli/android-cli" ]]; then
  export ANDROID_CLI_BIN="${HOME}/.mozbuild/android-cli/android-cli"
fi
# This machine has 8 GB of RAM. Keep Gradle and the Mozilla build from
# taking all of it.
export GRADLE_OPTS="${GRADLE_OPTS:--Dorg.gradle.jvmargs=-Xmx2g -XX:MaxMetaspaceSize=512m -Dorg.gradle.workers.max=2}"
export MOZ_PARALLEL_BUILD="${MOZ_PARALLEL_BUILD:-2}"

"$ROOT/scripts/apply.sh"

cd "$DEST"

if [[ ! -f mozconfig ]]; then
  ./mach bootstrap \
    --application-choice mobile_android_artifact_mode \
    --no-system-changes \
    --no-agentic-tools
fi

if ! grep -q 'MOZ_PARALLEL_BUILD' mozconfig; then
  printf '\nmk_add_options MOZ_PARALLEL_BUILD=%s\n' "$MOZ_PARALLEL_BUILD" >> mozconfig
fi

# Release tags do not turn toolchain bootstrap on by themselves, so configure
# stops and asks for an Android SDK path. Enable it explicitly.
if ! grep -q -- '--enable-bootstrap' mozconfig; then
  printf '\nac_add_options --enable-bootstrap\n' >> mozconfig
fi

# Default artifact builds target the PC (x86_64). A phone needs ARM64 Gecko.
if ! grep -q -- '--target=' mozconfig; then
  printf '\nac_add_options --target=aarch64\n' >> mozconfig
fi

./mach build

mkdir -p "$ROOT/outputs"
./mach gradle fenix:assembleDebug

# Gradle writes app/outputs/apk/debug, under the objdir. The old pattern
# required the directory to be named fenix/outputs, so the copy never ran
# and the workflow's ARM64 check failed on a build that had succeeded.
found=()
while IFS= read -r -d '' apk; do
  found+=("$apk")
done < <(find "$DEST" \
  \( -path '*/fenix/app/outputs/apk/debug/*.apk' -o -path '*/fenix/outputs/apk/debug/*.apk' \) \
  -type f -print0)

if [[ ${#found[@]} -eq 0 ]]; then
  echo "no fenix debug apk under $DEST" >&2
  find "$DEST" -name '*.apk' -print >&2 || true
  exit 1
fi

arm64=""
for apk in "${found[@]}"; do
  base="$(basename "$apk")"
  cp -f "$apk" "$ROOT/outputs/$base"
  echo "apk: $ROOT/outputs/$base"
  if [[ "$base" == *arm64-v8a*debug*.apk ]]; then
    arm64="$ROOT/outputs/$base"
  fi
done

if [[ -z "$arm64" ]]; then
  echo "arm64 debug apk was not produced" >&2
  exit 1
fi

expected="$ROOT/outputs/fenix-arm64-v8a-debug.apk"
if [[ "$arm64" != "$expected" ]]; then
  cp -f "$arm64" "$expected"
  echo "apk: $expected"
fi
