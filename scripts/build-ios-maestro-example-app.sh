#!/usr/bin/env bash
# Builds example-app (FirebaseAuthentication with the local plugin source) for the iOS Simulator.
# Usage: scripts/build-ios-maestro-example-app.sh [derived-data-dir]
# Prints the path of the built App.app on the last line.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
derived_data="${1:-$repo_root/example-app/ios/DerivedData}"
if [[ "$derived_data" != /* ]]; then
  derived_data="$(cd "$repo_root" && cd "$(dirname "$derived_data")" && pwd)/$(basename "$derived_data")"
fi

cd "$repo_root/example-app"
bun install
bunx cap sync ios

xcodebuild \
  -project ios/App/App.xcodeproj \
  -scheme App \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$derived_data" \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=NO \
  COMPILER_INDEX_STORE_ENABLE=NO \
  CODE_SIGNING_ALLOWED=NO \
  build >&2

app_path="$derived_data/Build/Products/Debug-iphonesimulator/App.app"
test -d "$app_path"
echo "$app_path"
