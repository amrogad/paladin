# Contributing to Paladin

Thanks for helping. Paladin protects people at a weak moment, so a change that makes it easier to loosen by accident is a bug, even when it looks like a convenience. Please read the rules below before you write code.

## The rules every change keeps

1. Stricter applies at once. Looser waits the time lock (or needs the parent PIN in parent mode). This holds for every setting, request and rule, on every paired phone.
2. Nothing records what the person browses. No logs of sites or searches, and no analytics.
3. Paladin blocks adult content only. Don't add blocks for other kinds of sites.
4. Removing Paladin always works after its wait, cleanly, with no factory reset.

If your change touches one of these, say how in the pull request.

## Setting up

You need Flutter (stable), the Android SDK and JDK 17.

```sh
flutter pub get && flutter analyze && flutter test --exclude-tags shots
cd android && ./gradlew :app:testDebugUnitTest
```

## Where things are

- Screens are in `lib/screens`, shared widgets in `lib/widgets`, and everything that talks to Kotlin goes through `lib/platform/paladin.dart`.
- Device policy (Private DNS, browser settings, hidden apps) and the Standard tier's guard (an accessibility service) are Kotlin, in `android/app/src/main/kotlin/com/amrogad/paladin`. The shared rules, locked notes and Wi-Fi sync are in its `core` package.
- Only a device-owner build can test the Strong tier: use an emulator with no accounts and `adb shell dpm set-device-owner com.amrogad.paladin/.Admin`.
- `flutter test --update-goldens --tags shots` renders every screen in light and dark to `build/shots/`, which is the quickest way to check a UI change.

## Style

- `flutter analyze` must be clean. Dart lines go up to 160 characters (`dart format` reads the setting from `analysis_options.yaml`).
- Write messages the person will read in plain, short sentences that say what happened and what to do next.
- Comments explain why, not what.
- Each behaviour change comes with a test. Rule and time-lock changes need a test in `android/app/src/test/kotlin/com/amrogad/paladin/core`.

## Pull requests

Keep a pull request to one change, describe what a user notices, and fill in the checklist in the template.

## Reporting a way around Paladin

Please don't open a public issue for a bypass. See [SECURITY.md](SECURITY.md).
