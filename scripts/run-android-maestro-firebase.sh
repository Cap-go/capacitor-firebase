#!/usr/bin/env bash
# Runs the Android Maestro flow for example-app (app-check, messaging, performance, auth error codes).
# Usage: scripts/run-android-maestro-firebase.sh <path/to/app-debug.apk>
# Build the APK first: cd example-app && bun install && bunx cap sync android && (cd android && ./gradlew assembleDebug)
# Starts a local Firebase Auth emulator (bunx firebase-tools, project demo-capgo-maestro, port 9099) for the
# bad credential check; the app reaches it at 10.0.2.2:9099.
# Env: ANDROID_SERIAL (defaults to the only connected device), MAESTRO_LOG_DIR (keeps logcat and screenshots).
set -euo pipefail

apk="${1:-}"
test -f "$apk" || { echo "Usage: $0 <path/to/app-debug.apk>" >&2; exit 2; }
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
apk="$(cd "$(dirname "$apk")" && pwd)/$(basename "$apk")"
app_id="app.capgo.firebase.auth.maestro"
work="$(mktemp -d)"
out="${MAESTRO_LOG_DIR:-$work}"
mkdir -p "$out"
emulator_pid=""
airplane_mode_initial=""
read_airplane_mode() {
  adb shell settings get global airplane_mode_on 2>/dev/null | tr -d '\r'
}
restore_airplane_mode() {
  if [ -z "$airplane_mode_initial" ]; then
    return
  fi
  local current
  current="$(read_airplane_mode)"
  if [ "$current" = "$airplane_mode_initial" ]; then
    return
  fi
  adb shell settings put global airplane_mode_on "$airplane_mode_initial" >/dev/null 2>&1 || true
  if [ "$airplane_mode_initial" = "1" ]; then
    adb shell cmd connectivity airplane-mode enable >/dev/null 2>&1 \
      || adb shell am broadcast -a android.intent.action.AIRPLANE_MODE --ez state true >/dev/null 2>&1 \
      || true
  else
    adb shell cmd connectivity airplane-mode disable >/dev/null 2>&1 \
      || adb shell am broadcast -a android.intent.action.AIRPLANE_MODE --ez state false >/dev/null 2>&1 \
      || true
  fi
}
cleanup() {
  restore_airplane_mode
  adb shell am force-stop "$app_id" >/dev/null 2>&1 || true
  if [ -n "$emulator_pid" ]; then
    kill -TERM "-$emulator_pid" 2>/dev/null || kill -TERM "$emulator_pid" 2>/dev/null || true
    wait "$emulator_pid" 2>/dev/null || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT

echo "sha=$(git -C "$repo_root" rev-parse HEAD) dirty=$(git -C "$repo_root" status --porcelain | wc -l | tr -d ' ')"
echo "device=$(adb shell getprop ro.product.model | tr -d '\r') api=$(adb shell getprop ro.build.version.sdk | tr -d '\r')"
setsid bash -c "cd \"$repo_root/example-app\" && exec bunx firebase-tools@14 emulators:start --only auth --project demo-capgo-maestro" \
  > "$out/auth-emulator.log" 2>&1 < /dev/null &
emulator_pid=$!
for _ in $(seq 1 90); do
  if curl -fs -o /dev/null http://127.0.0.1:9099/; then break; fi
  sleep 2
done
curl -fs -o /dev/null http://127.0.0.1:9099/ || { echo "FAIL: auth emulator did not start" >&2; exit 1; }
adb uninstall "$app_id" >/dev/null 2>&1 || true
adb install -r "$apk"
adb logcat -c
airplane_mode_initial="$(read_airplane_mode)"
rc=0
maestro_cmd=(maestro test --test-output-dir "$work/maestro-out")
if [ -n "${ANDROID_SERIAL:-}" ]; then
  maestro_cmd=(maestro --device "$ANDROID_SERIAL" test --test-output-dir "$work/maestro-out")
fi
"${maestro_cmd[@]}" "$repo_root/.maestro/firebase-android.yaml" || rc=$?
adb logcat -d -v time > "$work/logcat-full.txt" || true
# Keep the plugin result lines, plugin errors and crashes.
grep -E '\[maestro\]|Capacitor/Console|FirebaseAuthentication|FirebaseAppCheck|FirebaseMessaging|FirebasePerformance|AndroidRuntime|FATAL' \
  "$work/logcat-full.txt" > "$out/android-logcat.txt" || true
find "$work/maestro-out" -name 'android-*.png' -exec cp {} "$out/" \; 2>/dev/null || true
grep -E '\[maestro\]' "$out/android-logcat.txt" || true
if grep -Eq 'FATAL EXCEPTION' "$work/logcat-full.txt"; then echo "FAIL: app crashed" >&2; exit 1; fi
if ! grep -Eq '\[maestro\] getCurrentUser resolved \{"user":null\}' "$out/android-logcat.txt"; then echo "FAIL: no getCurrentUser result in logcat" >&2; exit 1; fi
if [ "$rc" -ne 0 ]; then echo "FAIL: maestro rc=$rc" >&2; exit "$rc"; fi
echo "PASS (android)"