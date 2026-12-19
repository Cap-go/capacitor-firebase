// Shared iOS Simulator helpers for scripts/ios-test.mjs and scripts/ios-prewarm-simulator.mjs.
import { spawnSync } from 'node:child_process';

export const listAvailablePhones = () => {
  const listed = spawnSync(
    'xcrun',
    ['simctl', 'list', 'devices', 'available', '-j'],
    { encoding: 'utf8' },
  );
  if (listed.status !== 0) {
    throw new Error(`simctl list failed: ${listed.stderr}`);
  }
  const devices = JSON.parse(listed.stdout).devices;
  const version = runtime =>
    runtime
      .replace(/^.*iOS-/, '')
      .split('-')
      .map(Number);
  const compare = (a, b) => {
    for (let i = 0; i < Math.max(a.length, b.length); i++) {
      if ((a[i] ?? 0) !== (b[i] ?? 0)) {
        return (b[i] ?? 0) - (a[i] ?? 0);
      }
    }
    return 0;
  };
  const runtimes = Object.keys(devices)
    .filter(key => key.includes('SimRuntime.iOS-'))
    .sort((a, b) => compare(version(a), version(b)));
  const phones = [];
  for (const runtime of runtimes) {
    for (const device of devices[runtime]) {
      if (device.isAvailable && device.name.startsWith('iPhone')) {
        phones.push(device);
      }
    }
  }
  return phones;
};

export const pickSimulator = () => {
  if (process.env.IOS_TEST_UDID) {
    return process.env.IOS_TEST_UDID;
  }
  const phones = listAvailablePhones();
  const booted = phones.find(device => device.state === 'Booted');
  if (booted) {
    return booted.udid;
  }
  if (phones[0]) {
    return phones[0].udid;
  }
  throw new Error('No available iPhone simulator found');
};
