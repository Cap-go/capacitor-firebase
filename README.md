# Proof assets for Cap-go/capacitor-firebase#38

Only test evidence lives on this branch (orphan, no code).

- `a5d49c93/`: mac20 run at `a5d49c937d371da1af868acd025267dc92294149` (fresh clone, `git rev-parse HEAD` printed in `run-log.txt`), Xcode 27.2, Maestro 2.12.1.
  - `ios/`: example app iOS 27 simulator, `default` and `app-check` variants of `.maestro/firebase-auth-ios.yaml`.
  - `android/`: own API 36 google_apis arm64 AVD (Pixel 7), `.maestro/firebase-android.yaml` through `scripts/run-android-maestro-firebase.sh`, logcat excerpt.
