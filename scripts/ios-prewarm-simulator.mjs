#!/usr/bin/env node
// Boots the iOS Simulator that scripts/ios-test.mjs will pick, ahead of time.
// CI runs the CocoaPods install step for several minutes (network bound) before the first
// simulator test. A cold simulator boot takes about 100s, so starting it here hides that wait
// behind the pod install instead of adding it to the build step. ios-test.mjs prefers an
// already booted iPhone, so it reuses this device and `simctl bootstatus -b` returns at once.
// Best effort only: any failure is logged and the script still exits 0.
import { spawnSync } from 'node:child_process';
import { listAvailablePhones, pickSimulator } from './ios-simulator.mjs';

try {
  if (process.platform !== 'darwin') {
    process.exit(0);
  }
  const udid = pickSimulator();
  const device = listAvailablePhones().find(phone => phone.udid === udid);
  if (device?.state === 'Booted') {
    console.log(`ios-prewarm: simulator ${udid} already booted`);
  } else {
    const started = Date.now();
    const boot = spawnSync('xcrun', ['simctl', 'boot', udid], {
      encoding: 'utf8',
    });
    const took = ((Date.now() - started) / 1000).toFixed(1);
    console.log(
      boot.status === 0
        ? `ios-prewarm: booting simulator ${udid} in the background (simctl boot ${took}s)`
        : `ios-prewarm: simctl boot skipped: ${boot.stderr.trim()}`,
    );
  }
} catch (error) {
  console.log(`ios-prewarm: skipped: ${error.message}`);
}
