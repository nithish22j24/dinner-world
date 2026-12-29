# Dinner Idea Wheel

A Flutter app for saving favourite dinners, spinning a random suggestion, and
planning meals for Monday through Sunday. Saved dishes and the weekly plan stay
on the device or in the browser using local storage.

## Run locally

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome
```

Run `flutter analyze`, `flutter test`, or `flutter build web --release` from
`Source-Code`. GitHub Actions runs these checks for pushes and pull requests to
`main`, and creates a release APK.

## Download the Android APK

After a workflow run completes, open the repository's **Actions** tab, select
the **Flutter CI** run, and download the `dinner-idea-wheel-apk` artifact. Unzip
it to get `app-release.apk`. The workflow also supports manual runs from the
Actions tab using **Run workflow**.