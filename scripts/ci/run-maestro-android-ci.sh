#!/usr/bin/env bash
set -euo pipefail

apk="${MAESTRO_ANDROID_APK:-example-app/android/app/build/outputs/apk/debug/app-debug.apk}"
flow="${1:-${MAESTRO_ANDROID_FLOW:-firebase-android.yaml}}"
test -f "$apk"
if [[ ! -x "${HOME}/.maestro/bin/maestro" ]]; then
  MAESTRO_VERSION="${MAESTRO_VERSION:-2.12.1}" bash "$(dirname "$0")/install-maestro.sh"
fi
export PATH="${HOME}/.bun/bin:${HOME}/.maestro/bin:${PATH}"
export MAESTRO_LOG_DIR="${MAESTRO_LOG_DIR:-$PWD/maestro-results/android}"
mkdir -p "$MAESTRO_LOG_DIR"
bash scripts/run-android-maestro-firebase.sh "$apk" "$flow"