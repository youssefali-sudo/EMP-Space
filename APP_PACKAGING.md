# EMP Space — native app packaging

## Shared application

The Next.js app is exported as static files in `out/`. Capacitor wraps that output for Android; Tauri 2 wraps the same output for Windows and macOS.

## Android

The GitHub Actions workflow creates the Capacitor Android project in the runner, syncs the static web build, and produces a **debug APK**. The debug APK is for installation/testing only; it is not a Play Store release and is not a signed production AAB.

Local commands after installing dependencies and Android Studio:

```bash
npm install
npm run build:static
npx cap add android
npx cap sync android
npx cap open android
```

## Windows and macOS

Tauri 2 builds Windows MSI/NSIS installers and an unsigned macOS DMG in GitHub Actions. macOS release distribution still requires Apple Developer signing and notarization. Windows production distribution should also be signed.

```bash
npm install
npx tauri icon public/emp-icon.svg
npm run desktop:dev
npm run desktop:build
```

## CI artifacts

Workflow: `.github/workflows/app-builds.yml`

- Android: `emp-space-android-debug` (debug APK)
- Windows: `emp-space-windows` (MSI/NSIS installer output)
- macOS: `emp-space-macos-unsigned` (unsigned DMG)

Artifacts are build outputs attached to the GitHub Actions run. This workflow does not publish to Vercel, create a GitHub Release, or connect Supabase.

## Release limitations

- The first packaging pass is a shell around the existing web prototype. It does not turn local browser storage into synchronized accounts or real-time messaging.
- Native push notifications, deep links, media permissions, background behavior, offline synchronization, and platform-specific QA still need implementation and testing.
- The Android debug APK is not a store-ready signed build.
- The macOS DMG is unsigned and cannot be treated as a notarized public release.
- No native binary should be described as built until the corresponding CI job succeeds and the artifact is inspected on a real device/OS.
