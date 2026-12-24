# FIELD MONITOR — Online APK Build

The project is ready for cloud APK building.

## GitHub Actions (recommended)
1. Create a new GitHub repository, e.g. `field-monitor`.
2. Upload the contents of this folder to the repository (not the ZIP itself).
3. Open the repository's **Actions** tab.
4. Select **Build Field Monitor APK**.
5. Click **Run workflow**.
6. When complete, open the workflow run and download the **field-monitor-apk** artifact.
7. Extract the downloaded artifact and install `app-release.apk` on Android.

## Codemagic alternative
The included `codemagic.yaml` can be used after connecting the GitHub repository to Codemagic. Start the `field-monitor-android` workflow and download the generated APK artifact.

## Important
This is a testing APK build. A Google Play release should use a protected signing key. The current app uses a demo login and local SQLite storage; cloud sync, real authentication, GPS and camera are planned for V2.
