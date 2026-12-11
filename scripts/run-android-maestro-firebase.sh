#!/usr/bin/env bash
# Runs the Android Maestro flow for example-app (app-check, messaging, performance, auth error codes).
# Usage: scripts/run-android-maestro-firebase.sh <path/to/app-debug.apk>
# Build the APK first: cd example-app && bun install && bunx cap sync android && (cd android && ./gradlew assembleDebug)
# Starts a local Firebase Auth emulator (npx firebase-tools, project demo-capgo-maestro, port 9099) for the
# bad credential check; the app reaches it at 10.0.2.2:9099.
# Env: ANDROID_SERIAL (defaults to the only connected device), MAESTRO_LOG_DIR (keeps logcat and screenshots).
set -euo pipefail

apk="${1:-}"
flow="${2:-firebase-android.yaml}"
test -f "$apk" || { echo "Usage: $0 <path/to/app-debug.apk> [maestro-flow.yaml]" >&2; exit 2; }
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
flow_path="$repo_root/.maestro/$flow"
test -f "$flow_path" || { echo "Maestro flow not found: $flow_path" >&2; exit 2; }
apk="$(cd "$(dirname "$apk")" && pwd)/$(basename "$apk")"
app_id="app.capgo.firebase.auth.maestro"
work="$(mktemp -d)"
out="${MAESTRO_LOG_DIR:-$work}"
mkdir -p "$out"
emulator_pid=""
cleanup() {
  adb shell cmd connectivity airplane-mode disable >/dev/null 2>&1 || true
  adb shell am force-stop "$app_id" >/dev/null 2>&1 || true
  if [ -n "$emulator_pid" ]; then
    kill "$emulator_pid" 2>/dev/null || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT

echo "sha=$(git -C "$repo_root" rev-parse HEAD) dirty=$(git -C "$repo_root" status --porcelain | wc -l | tr -d ' ')"
echo "device=$(adb shell getprop ro.product.model | tr -d '\r') api=$(adb shell getprop ro.build.version.sdk | tr -d '\r')"
needs_auth_emulator=0
case "$flow" in
  firebase-android-auth.yaml | firebase-android.yaml) needs_auth_emulator=1 ;;
esac
if [[ "$needs_auth_emulator" == "1" ]]; then
  if curl -fs -o /dev/null http://127.0.0.1:9099/; then
    if [[ "${MAESTRO_SKIP_AUTH_EMULATOR_START:-}" != "1" ]]; then
      echo "FAIL: auth emulator already listening on 9099 (set MAESTRO_SKIP_AUTH_EMULATOR_START=1 to reuse)" >&2
      exit 1
    fi
  elif [[ "${MAESTRO_SKIP_AUTH_EMULATOR_START:-}" != "1" ]]; then
    (cd "$repo_root/example-app" && exec bunx firebase emulators:start --only auth --project demo-capgo-maestro) \
      > "$out/auth-emulator.log" 2>&1 < /dev/null &
    emulator_pid=$!
    wait_iters="${MAESTRO_AUTH_EMULATOR_WAIT_ITERS:-120}"
    for _ in $(seq 1 "$wait_iters"); do
      if curl -fs -o /dev/null http://127.0.0.1:9099/; then break; fi
      sleep 2
    done
  fi
  curl -fs -o /dev/null http://127.0.0.1:9099/ || {
    echo "FAIL: auth emulator did not start" >&2
    tail -80 "$out/auth-emulator.log" >&2 || true
    exit 1
  }
fi
adb uninstall "$app_id" >/dev/null 2>&1 || true
adb install -r "$apk"
adb logcat -c
rc=0
maestro test --test-output-dir "$work/maestro-out" "$flow_path" || rc=$?
adb logcat -d -v time > "$work/logcat-full.txt" || true
# Keep the plugin result lines, plugin errors and crashes.
grep -E '\[maestro\]|Capacitor/Console|FirebaseAuthentication|FirebaseAppCheck|FirebaseMessaging|FirebasePerformance|AndroidRuntime|FATAL' \
  "$work/logcat-full.txt" > "$out/android-logcat.txt" || true
find "$work/maestro-out" -name 'android-*.png' -exec cp {} "$out/" \; 2>/dev/null || true
grep -E '\[maestro\]' "$out/android-logcat.txt" || true
if grep -Eq 'FATAL EXCEPTION' "$work/logcat-full.txt" \
  && grep -Fq "Process: $app_id" "$work/logcat-full.txt"; then
  echo "FAIL: app crashed" >&2
  exit 1
fi
case "$flow" in
  firebase-android-auth.yaml | firebase-android.yaml)
    if ! grep -Eq '\[maestro\] getCurrentUser resolved \{"user":null\}' "$out/android-logcat.txt"; then
      echo "FAIL: no getCurrentUser result in logcat" >&2
      exit 1
    fi
    ;;
esac
if [ "$rc" -ne 0 ]; then echo "FAIL: maestro rc=$rc" >&2; exit "$rc"; fi
echo "PASS (android)"
