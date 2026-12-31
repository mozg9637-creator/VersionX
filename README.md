# VersionX

A rootless jailbreak package for iOS 15.8.8 with a small UIKit manager app and a MobileGestalt version-query hook.

## What it does

VersionX overrides `ProductVersion` and `ProductBuildVersion` values returned through `MGCopyAnswer` for processes listed in `VersionX.plist`. It does **not** change the installed firmware, kernel, SDK availability, or the actual OS build. Apps can use other APIs or server checks to identify the real OS.

## Build

Requirements: Theos, an iOS SDK, and a rootless-capable toolchain.

```sh
make package
```

The package is built for rootless and targets arm64/arm64e. Install the resulting `.deb` with Sileo.

## GitHub Actions

Push to GitHub. The workflow builds the package and uploads the `.deb` as an artifact.

## Notes / limitations

- This is a starter implementation. MobileGestalt is a private API and its behavior can vary between iOS releases.
- The app writes its preference file under `/var/mobile/Library/Preferences`.
- If a process caches MobileGestalt values, restart that process or respring.
- The package does not spoof every API that reports an OS version.
- Test on a device with a recovery path. Do not use version spoofing to bypass security, compatibility, or eligibility checks.

## Project layout

- `Tweak.xm` — MobileGestalt hook
- `VersionX.plist` — process filter
- `AppDelegate.m`, `ViewController.m` — manager app
- `control` — Debian package metadata
- `.github/workflows/build.yml` — CI build

## App permissions

The manager app is signed with jailbreak-oriented platform/no-container entitlements so it can write the shared preference file read by the tweak. Exact entitlement handling differs by jailbreak and signing setup; if the app launches but cannot save, inspect the device's signing/entitlement behavior and adjust the signing flags for your environment.
