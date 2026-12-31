#!/usr/bin/env node
// Runs the PluginTests XCTest bundle of the package in the current directory on an iOS Simulator.
// This replaces the old compile-only `xcodebuild -destination generic/platform=iOS` step: the
// simulator build compiles the same Swift sources and then runs the tests.
//
// Speed notes for CI:
// - Pin arm64 only (ONLY_ACTIVE_ARCH) so xcodebuild does not also compile x86_64.
// - Disable the compiler index store; it is unused in this smoke test and adds compile time.
// - Compile Swift in whole-module mode and skip debug symbols / clang module debug info: a clean
//   build has no incremental benefit from per-file batches (about 20% less CPU on authentication).
// - Reuse IOS_TEST_UDID when set, otherwise prefer an already-booted iPhone (CI boots one early
//   in scripts/ios-prewarm-simulator.mjs), else the newest one.
// - Simulator signing is skipped (CODE_SIGNING_ALLOWED=NO).
// - IPHONEOS_DEPLOYMENT_TARGET=15.0 so older pod targets still compile on Xcode 27.
// IOS_TEST_DERIVED_DATA optionally sets xcodebuild's -derivedDataPath.
import { spawnSync } from 'node:child_process';
import { pickSimulator } from './ios-simulator.mjs';

const run = (cmd, args, options = {}) =>
  spawnSync(cmd, args, { stdio: 'inherit', ...options });

const elapsed = started => `${((Date.now() - started) / 1000).toFixed(1)}s`;

const started = Date.now();
const udid = pickSimulator();
console.log(`ios-test: simulator ${udid}`);
const bootStarted = Date.now();
if (run('xcrun', ['simctl', 'bootstatus', udid, '-b']).status !== 0) {
  process.exit(1);
}
console.log(`ios-test: simulator ready in ${elapsed(bootStarted)}`);

const destination = `platform=iOS Simulator,id=${udid},arch=arm64`;
// `--spm <scheme>` tests the package through its Package.swift instead of the CocoaPods
// workspace. Firebase then comes in as prebuilt SPM binaries (FirebaseFirestoreInternal, gRPC,
// abseil), while the CocoaPods workspace compiles gRPC/BoringSSL/abseil from source.
const spmIndex = process.argv.indexOf('--spm');
const spmScheme = spmIndex === -1 ? undefined : process.argv[spmIndex + 1];
if (spmIndex !== -1 && !spmScheme) {
  console.error('ios-test: --spm needs a scheme name');
  process.exit(1);
}
const project = spmScheme
  ? ['-scheme', spmScheme]
  : ['-workspace', 'Plugin.xcworkspace', '-scheme', 'Plugin'];
const args = [
  ...project,
  '-destination',
  destination,
  '-parallel-testing-enabled',
  'NO',
  'ONLY_ACTIVE_ARCH=YES',
  'COMPILER_INDEX_STORE_ENABLE=NO',
  'GCC_GENERATE_DEBUGGING_SYMBOLS=NO',
  'CLANG_ENABLE_MODULE_DEBUGGING=NO',
  'SWIFT_COMPILATION_MODE=wholemodule',
  'CODE_SIGNING_ALLOWED=NO',
  'IPHONEOS_DEPLOYMENT_TARGET=15.0',
];
if (process.env.IOS_TEST_DERIVED_DATA) {
  args.push('-derivedDataPath', process.env.IOS_TEST_DERIVED_DATA);
}
args.push('test');
console.log(`ios-test: xcodebuild ${args.join(' ')}`);
const testStarted = Date.now();
const result = run('xcodebuild', args, { cwd: spmScheme ? '.' : 'ios' });
console.log(
  `ios-test: xcodebuild test finished in ${elapsed(testStarted)} (total ${elapsed(started)})`,
);
process.exit(result.status ?? 1);
