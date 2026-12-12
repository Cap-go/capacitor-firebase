#!/usr/bin/env bash
# Boots an iOS Simulator and runs the Firebase Authentication Maestro default variant.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
log_dir="${MAESTRO_LOG_DIR:-$repo_root/maestro-results/ios}"
mkdir -p "$log_dir"

export PATH="${HOME}/.maestro/bin:${PATH}"

preferred_json="$(if [[ -n "${MAESTRO_IOS_DEVICE:-}" ]]; then
  node -e 'console.log(JSON.stringify([process.argv[1]]))' "$MAESTRO_IOS_DEVICE"
else
  echo '["iPhone 15","iPhone 16","iPhone 14"]'
fi)"
udid="$(xcrun simctl list devices available -j | node -e "
const preferred = JSON.parse(process.argv[1]);
const data = JSON.parse(require('fs').readFileSync(0, 'utf8')).devices;
const iosRuntimes = Object.keys(data)
  .filter(r => r.includes('iOS'))
  .sort((a, b) => b.localeCompare(a));
for (const runtime of iosRuntimes) {
  for (const name of preferred) {
    const device = data[runtime].find(d => d.name === name && d.isAvailable);
    if (device) {
      console.log(device.udid);
      process.exit(0);
    }
  }
}
for (const runtime of iosRuntimes) {
  const device = data[runtime].find(d => d.name.startsWith('iPhone') && d.isAvailable);
  if (device) {
    console.log(device.udid);
    process.exit(0);
  }
}
process.exit(1);
" "$preferred_json")"

export IOS_SIMULATOR_UDID="$udid"
xcrun simctl boot "$udid" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$udid" -b >/dev/null

if [[ -n "${MAESTRO_IOS_APP_PATH:-}" ]]; then
  app_path="${MAESTRO_IOS_APP_PATH}"
else
  app_path="$(bash "$repo_root/scripts/build-ios-maestro-example-app.sh" | tail -n 1)"
fi
test -d "$app_path"
export MAESTRO_LOG_DIR="$log_dir"
bash "$repo_root/scripts/run-ios-maestro-firebase-auth.sh" default "$app_path"