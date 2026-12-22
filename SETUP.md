# Setup and submission: mini_shop

## 1. Run the app

Requirements: Flutter 3.x stable (Dart 3) and an Android device or emulator.

```bash
flutter pub get
flutter run
```

No API key, `.env` file, Firebase project or code generation step is needed. Data comes from the public DummyJSON API, so the device needs internet.

---

## 2. One-time developer steps (commit the results)

### Platform folders

If `android/` does not exist yet:

```bash
flutter create . --project-name mini_shop --org com.app
```

Add `ios` to `--platforms` only if you will support iOS. Then check `test/widget_test.dart` and remove or replace the template test.

### Android permission

In `android/app/src/main/AndroidManifest.xml`, inside `<manifest>` and above `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

This is required in the **main** manifest, otherwise the release APK cannot reach the API. No camera, storage or location permissions are needed.

### Localization keys

After editing `assets/translations/*.json`:

```bash
dart run easy_localization:generate -S assets/translations -O lib/src/core/i18n -f keys -o locale_keys.g.dart
```

Commit the generated file.

### Splash screen (optional, not part of the assignment)

If used, set `color: "#6750A4"` (one `#`) in `flutter_native_splash.yaml`, then:

```bash
dart run flutter_native_splash:create --path=flutter_native_splash.yaml
```

---

## 3. Checks before submitting

```bash
dart format .
flutter analyze   # no errors
flutter test
```

Then clone the repository into a new folder and confirm that `flutter pub get` and `flutter run` work.

---

## 4. Release APK (bonus)

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`. Install it on a phone and test it. Attach it to a **GitHub Release** (or the submission email). Do not commit the `build/` folder.

---

## 5. README.md must include

- [ ] Flutter version (copy from `flutter --version`)
- [ ] How to run
- [ ] State management chosen (Riverpod) **and why**
- [ ] Folder structure
- [ ] Anything left incomplete (say "nothing" only if true)
- [ ] **3 to 5 screenshots**, or a short screen recording (GIF/MP4)

Keep screenshots in a `screenshots/` folder and link them with relative paths.

---

## 6. Submission checklist

- [ ] **Public** GitHub repository (open the link in a private window to check)
- [ ] Commit history shows step-by-step work, not a single commit
- [ ] No `build/`, `.dart_tool/` or IDE files in the repository
- [ ] Runs with `flutter pub get` and `flutter run`, no extra setup
- [ ] `flutter analyze` shows no errors
- [ ] README complete, with screenshots or recording
- [ ] Release APK attached (bonus)
- [ ] Repository link emailed **within 72 hours** of receiving the task
- [ ] Email subject: `Flutter Assignment — [Your Full Name]`

### What the reviewers look for

- All required features working
- Clean, readable code with a sensible folder structure
- Correct loading, error and empty states
- A tidy, usable UI on small and large phones

Documentation and AI tools are allowed, but you must be able to **explain and change any part of your code** in the on-site interview.