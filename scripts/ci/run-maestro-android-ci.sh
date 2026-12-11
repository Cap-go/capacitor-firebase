#!/usr/bin/env bash
set -euo pipefail

apk="${MAESTRO_ANDROID_APK:-example-app/android/app/build/outputs/apk/debug/app-debug.apk}"
flow="${MAESTRO_ANDROID_FLOW:-firebase-android.yaml}"
test -f "$apk"
export PATH="${HOME}/.bun/bin:${HOME}/.maestro/bin:${PATH}"
export MAESTRO_LOG_DIR="${MAESTRO_LOG_DIR:-$PWD/maestro-results/android}"
mkdir -p "$MAESTRO_LOG_DIR"
bash scripts/run-android-maestro-firebase.sh "$apk" "$flow"