#!/usr/bin/env bash
# Runs the FirebaseAuthentication iOS Maestro flow (plugin default config).
# Usage: scripts/run-ios-maestro-firebase-auth.sh <path/to/App.app>
# Env: IOS_SIMULATOR_UDID (defaults to the first booted simulator).
#
# capacitor.config.json keeps the default FirebaseAuthentication plugin settings.
# The native log must not contain any App Check for Google Sign-In line.
# The Maestro flow must see the real getCurrentUser() result {"user":null}.
set -euo pipefail

app_src="${1:-}"
test -d "$app_src" || { echo "Usage: $0 <path/to/App.app>" >&2; exit 2; }

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bundle_id="app.capgo.firebase.auth.maestro"
udid="${IOS_SIMULATOR_UDID:-$(xcrun simctl list devices booted -j | node -e 'const d=JSON.parse(require("fs").readFileSync(0,"utf8")).devices;for(const k in d)for(const x of d[k])if(x.state==="Booted"){console.log(x.udid);process.exit(0)}process.exit(1)')}"
if [ -n "${IOS_SIMULATOR_UDID:-}" ]; then
  xcrun simctl boot "$udid" >/dev/null 2>&1 || true
fi
xcrun simctl bootstatus "$udid" -b >/dev/null
work="$(mktemp -d)"
log="$work/app-console.log"
console_pid=""
cleanup() {
  if [ -n "$console_pid" ]; then kill "$console_pid" 2>/dev/null || true; fi
  xcrun simctl terminate "$udid" "$bundle_id" >/dev/null 2>&1 || true
  if [ -n "${MAESTRO_LOG_DIR:-}" ]; then
    mkdir -p "$MAESTRO_LOG_DIR"
    if [ -f "$log" ]; then cp "$log" "$MAESTRO_LOG_DIR/"; fi
    # takeScreenshot in the flow writes into the Maestro test output directory.
    shot="$(find "$work" -name 'firebase-auth-ios-result.png' | head -1)"
    if [ -n "$shot" ]; then cp "$shot" "$MAESTRO_LOG_DIR/ios-default.png"; fi
  fi
  rm -rf "$work"
}
trap cleanup EXIT

cp -R "$app_src" "$work/App.app"

xcrun simctl terminate "$udid" "$bundle_id" >/dev/null 2>&1 || true
xcrun simctl uninstall "$udid" "$bundle_id" >/dev/null 2>&1 || true
xcrun simctl install "$udid" "$work/App.app"

# --console-pty keeps the app stdout line buffered so CAPLog lines reach the log right away.
xcrun simctl launch --console-pty --terminate-running-process "$udid" "$bundle_id" > "$log" 2>&1 &
console_pid=$!

maestro --device "$udid" test --test-output-dir "$work/maestro-out" "$repo_root/.maestro/firebase-auth-ios.yaml"

wait_for() {
  local pattern="$1" seconds="$2"
  for _ in $(seq 1 "$seconds"); do
    if grep -Eq "$pattern" "$log"; then return 0; fi
    sleep 1
  done
  return 1
}

fail() {
  echo "FAIL: $1" >&2
  echo "--- app console ---" >&2
  cat "$log" >&2 || true
  exit 1
}

wait_for '\[maestro\] getCurrentUser resolved \{"user":null\}' 10 || fail "native console does not show the getCurrentUser result"

app_check_line='\[FirebaseAuthentication\] (Failed to configure App Check for Google Sign-In|App Check for Google Sign-In requires)'
sleep 15
if grep -Eq "$app_check_line" "$log"; then fail "unexpected App Check for Google Sign-In log line"; fi
echo "no App Check for Google Sign-In line (default config)"
echo "PASS (ios-auth)"