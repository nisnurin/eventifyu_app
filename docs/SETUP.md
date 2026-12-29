# Setup guide

Estimated time: 20-30 minutes. Needs: Flutter (stable, 3.24 or newer), Android Studio or VS Code, a Firebase project (you can reuse the CSC660 one).

## 1. Create platform folders and add the code
This zip contains only `lib/`, `test/`, config and docs (no `android/` / `ios/`).

```bash
flutter create --org my.uitm --project-name eventifyu eventifyu_app
# copy everything from this zip over eventifyu_app (replace pubspec.yaml, analysis_options.yaml, lib/, test/)
cd eventifyu_app
flutter pub get
```
Alternative: copy `lib/`, `test/`, `pubspec.yaml` and `firestore.rules` into your existing CSC660 repo (keeps your `android/`, `ios/` and `google-services.json`). Delete the old `lib/` first.

## 2. Firebase
```bash
dart pub global activate flutterfire_cli
flutterfire configure        # overwrites lib/firebase_options.dart
```
Firebase console:
1. Authentication -> Sign-in method -> enable **Email/Password** and **Google**.
2. Firestore Database -> create (test mode is fine while developing), then paste `firestore.rules` and publish.
3. Cloud Messaging is on by default.

## 3. Google Sign-In + Google Calendar API
1. Add your debug **SHA-1** in Firebase project settings (`cd android && ./gradlew signingReport`), re-download `google-services.json`.
2. Google Cloud console (same project) -> APIs & Services -> enable **Google Calendar API**.
3. OAuth consent screen: add the scope `.../auth/calendar.events`; while the app is in "Testing", add every tester's Gmail as a **Test user**.
4. iOS only: add the `REVERSED_CLIENT_ID` URL scheme (see step 5).

## 4. Android (`android/app/build.gradle(.kts)` and manifest)
* `minSdk = 24` (matches CSC660), `compileSdk = 35`.
* flutter_local_notifications needs desugaring:
  ```kotlin
  compileOptions { isCoreLibraryDesugaringEnabled = true }
  dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
  ```
* `AndroidManifest.xml`, inside `<manifest>`:
  ```xml
  <uses-permission android:name="android.permission.INTERNET"/>
  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
  <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
  <uses-permission android:name="android.permission.CAMERA"/>
  <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
  <queries>
    <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
  </queries>
  ```
* Inside `<application>` (for scheduled reminders):
  ```xml
  <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
  <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
      <action android:name="android.intent.action.BOOT_COMPLETED"/>
      <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    </intent-filter>
  </receiver>
  ```

## 5. iOS (`ios/Runner/Info.plist`)
```xml
<key>NSLocationWhenInUseUsageDescription</key><string>Find campus events near you.</string>
<key>NSCameraUsageDescription</key><string>Scan student QR codes for attendance.</string>
<key>LSApplicationQueriesSchemes</key><array><string>https</string></array>
<key>CFBundleURLTypes</key><array><dict><key>CFBundleURLSchemes</key>
  <array><string>YOUR_REVERSED_CLIENT_ID</string></array></dict></array>
```
Push on iOS also needs an APNs key uploaded in Firebase (physical device only).

## 6. Run
```bash
flutter analyze
flutter test          # 12 algorithm tests
flutter run
```

## 7. Create demo data
1. Sign up as **Organizer** -> Create event (use "Use my current location" while on campus; pick a future date). Make one event capacity 1-2 for the waiting-list demo, and tag events with interests.
2. Sign up as **Student** (second device/emulator or after sign-out) -> complete the profile with interests + free time slots.
3. See Home carousel, Timetable, Register.

## 8. Manual test script (for your report)

| # | Steps | Expected |
|---|---|---|
| 1 | Student sets interests Football + Coding, category Sports | Matching event appears in "Recommended for you" with % and reason |
| 2 | Open two overlapping events, register for one | Timetable keeps registered one; the other is under "Not suggested: Clashes with ..." |
| 3 | Set free slot Monday 14:00-18:00 only | Events outside it show "Outside your available time slots" |
| 4 | Tap Nearby (allow GPS) | List limited to 5 km; distance on cards |
| 5 | Event detail -> Open in Google Maps | Maps opens at venue |
| 6 | Timetable -> Add to Google Calendar (twice) | First adds, second says already there |
| 7 | Register on a full event | "Join waiting list"; status Waiting list |
| 8 | Cancel a registered student | Oldest waiting student becomes Registered |
| 9 | Organizer scans student QR (within 1 h of start) | Green banner + vibration; student status Attended |
| 10 | Scan same QR again | Red banner: already checked in |
| 11 | Organizer -> Certificates | Student sees "Download certificate"; PDF opens in share sheet |
| 12 | Organizer -> Export CSV / PDF | Attendance report shared |
| 13 | Register, wait for 1 hour before start | Local notification |

Tip for test 9 without waiting: create an event that starts within the next hour.

## 9. Known version notes
* If `flutter analyze` warns that `DropdownButtonFormField.value` is deprecated, rename it to `initialValue`.
* If a package major version moved on (e.g. `flutter_local_notifications`, `csv`), keep the pinned ranges in `pubspec.yaml`; they match the code.
