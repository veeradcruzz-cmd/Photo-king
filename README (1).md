# Photo King — starter project

This is the first Flutter MVP for Android and iPhone. It includes:
- Pick a photo from the device gallery
- Apply Original, B&W, Sepia, Warm and Cool filters
- Reset the edit
- Save the edited JPEG in the app's documents folder

## Requirements
- Flutter SDK (stable channel)
- Android Studio for Android builds
- Xcode on a Mac for iPhone/iOS builds

## Run it
1. Install Flutter and verify with `flutter doctor`.
2. In this folder, run `flutter create .`
3. Run `flutter pub get`
4. Run `flutter run`

For iOS, open/build on macOS with Xcode. iOS simulator/device builds cannot be made on Windows or Linux.

## Important next steps
- Add gallery/photo-library permission descriptions to the iOS Runner `Info.plist` if required by your image_picker version.
- Add proper Android/iOS app icons, privacy policy, support contact, and store screenshots before publishing.
- AI editing is not connected yet. Real AI background replacement/enhancement needs an AI model or hosted API; free tiers and usage limits vary. This starter does not upload photos anywhere.
- Saving currently writes to app-private storage. Add a user-facing export/share flow before store release.

## Build an Android APK from your phone using GitHub Actions
1. Create a GitHub account and a new repository named `photo-king`.
2. Upload the contents of this project ZIP to the repository (keep the `.github/workflows/android.yml` file and its folders).
3. Open the repository's **Actions** tab and allow workflows if GitHub asks.
4. Select **Build Photo King APK** and tap **Run workflow** (or push a commit to `main`).
5. When the run finishes, open it and download the `photo-king-release-apk` artifact. GitHub may require signing in to download it.
6. Download the APK to your Android phone and install it only if you trust the build and understand Android's install-from-browser/files permission prompt.

This workflow builds an installable APK for testing. It does not sign an app bundle for Play Store release, and it does not build iOS. Do not publish until permissions, privacy policy, export/save behavior, testing, app signing, and store requirements are completed.

## Cinematic effects update
The starter now includes offline looks: Cinematic, Teal & Orange, Noir, Golden Hour, Moody, B&W and Sepia. These are image-processing filters, not generative AI. The original image is retained so users can switch looks without stacking effects.
