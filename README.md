# YouTube Diamond MOD — Flutter starter

AMOLED Black + Cyan Flutter starter for Android and iOS.

## Included
- AMOLED black and cyan interface
- Official YouTube IFrame player integration
- Paste a YouTube video URL and play embeddable videos
- Playback speed selection
- Saved preferences for compact UI, Shorts visibility, PiP and background playback
- Settings screen

## Platform limitations
This project does not bypass YouTube ads, subscriptions, authentication, regional restrictions, or playback policies. It does not extract streams or download videos.
Background playback and Picture-in-Picture preferences do not activate those features by themselves. Availability depends on YouTube, the operating system, platform configuration, and account entitlements. The embedded player may stop when the app is backgrounded.
The Shorts option is an app preference only; it does not modify the official YouTube app or remove Shorts from YouTube.

## Build
Install Flutter stable, then run:
```bash
flutter pub get
flutter run
```

Android release APK:
```bash
flutter build apk --release
```
Artifact path: `build/app/outputs/flutter-apk/app-release.apk`.

## GitHub Actions
Open the repository's **Actions** tab, choose **YouTube Diamond MOD builds**, and select **Run workflow**. Download the Android APK artifact when the run completes.

The iOS workflow produces an unsigned inspection package only. It cannot be installed on an iPhone as-is. A real installable IPA requires legitimate Apple signing credentials and provisioning.
