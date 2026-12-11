#!/usr/bin/env bash
# Boots an iOS Simulator and runs the Firebase Authentication Maestro default variant.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
log_dir="${MAESTRO_LOG_DIR:-$repo_root/maestro-results/ios}"
mkdir -p "$log_dir"

export PATH="${HOME}/.maestro/bin:${PATH}"

device_name="${MAESTRO_IOS_DEVICE:-iPhone 15}"
udid="$(xcrun simctl list devices available -j | node -e "
const name = process.argv[1];
const data = JSON.parse(require('fs').readFileSync(0, 'utf8')).devices;
for (const runtime of Object.keys(data)) {
  if (!runtime.includes('iOS')) continue;
  for (const device of data[runtime]) {
    if (device.name === name && device.isAvailable) {
      console.log(device.udid);
      process.exit(0);
    }
  }
}
process.exit(1);
" "$device_name")"

export IOS_SIMULATOR_UDID="$udid"
xcrun simctl boot "$udid" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$udid" -b >/dev/null

if [[ -n "${MAESTRO_IOS_APP_PATH:-}" ]]; then
  app_path="${MAESTRO_IOS_APP_PATH}"
else
  app_path="$(bash "$repo_root/scripts/build-ios-maestro-example-app.sh")"
fi
test -d "$app_path"
export MAESTRO_LOG_DIR="$log_dir"
bash "$repo_root/scripts/run-ios-maestro-firebase-auth.sh" default "$app_path"