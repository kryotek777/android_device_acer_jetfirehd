# Acer Iconia One 10 (B3-A30)

Device tree and build configuration for the Acer Iconia One 10 B3-A30 on AOSP Android 6.0.1 (tag android-6.0.1_r81).

This is a personal project to get a clean AOSP Android 6 build running on this old tablet. It's mostly a learning experience and something I wanted to do for fun.

> [!CAUTION]
> Android 6 is obsolete and contains numerous unpatched security vulnerabilities.
> **Do not use this device for anything involving personal data. Do not log into accounts, access sensitive information, or visit untrusted websites.**
> Use it at your own risk.

A Dockerfile is provided in `tools/Dockerfile` to set up the build environment. The `repo` tool is not included and must be installed separately.

## Prebuilt image

The prebuilt image that can be downloaded from the [Releases section](https://github.com/kryotek777/android_device_acer_jetfirehd/releases) includes a few modifications:

- Updated certificates from [googlesource](https://android.googlesource.com/platform/system/ca-certificates/+/refs/heads/main/files/)
- The developer options "Show CPU Usage" has a custom overlay.
- Recovery includes a couple of leftover options for brightness control and battery information.

## Working

- Wi-Fi
- Bluetooth
- Audio
- Auto-rotate

## Not working

- GPS
- Camera

## Known issues

- Volume Down does not work on the launcher. It works normally when an app or the notification shade is open.
- The bundled Android System WebView is very outdated (version 44). Updating it to version 106 is recommended.

### Updating WebView

Download [Android System WebView 106.0.5249.126](https://www.apkmirror.com/apk/lineageos/android-system-webview-2/android-system-webview-2-106-0-5249-126-release/android-system-webview-106-0-5249-126-12-android-apk-download/) and replace the existing APK:

```bash
adb remount
adb push webview.apk /system/app/webview/webview.apk
adb reboot
```
