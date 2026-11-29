# Paladin

![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)
![Android](https://img.shields.io/badge/platform-Android-informational)

Paladin is an Android app that blocks adult content and puts every way of loosening it behind a time lock. It's free and works offline. There's no account and no server, and it doesn't record what you browse.

Blocking more takes effect at once. Anything looser waits out your time lock first: unblocking an app, a shorter lock, more passes, pausing, or removing Paladin. The wait gives a weak moment time to pass. You can use it on your own phone, or on your child's phone with a parent PIN instead of the lock.

<p>
  <img src="docs/screenshots/phone-home.png" width="220" alt="Home screen: protection is on, passes left this week">
  <img src="docs/screenshots/phone-rules.png" width="220" alt="Your own rules for apps and sites">
  <img src="docs/screenshots/phone-add-rule.png" width="220" alt="Adding a rule with how long unblocking waits">
</p>

## What it does

- Filters adult sites by name for every app, through a family DNS filter.
- On the Strong tier, hides new apps until you allow them and keeps the apps you pick from being cleared, stopped or uninstalled.
- Gives you a few passes a week once the lock is 12 hours or more. A pass switches everything off for a while and puts it all back after. Passes never add up to more than 12 hours a week.
- Lets you add your own rules: an app or site whose unblocking waits a day, a week, 30 days, or never. A new rule applies at once. Removing one waits as long as the rule itself.
- Keeps locked notes: a text you seal away, like a password, that opens only after its own wait and seals itself again a day later.
- Pairs two phones over Wi-Fi with a 6-digit code, so they share rules and passes. Nothing goes through the internet.
- Removes itself cleanly when you ask, after the lock.

### Standard and Strong

Standard installs like any app. A DNS-only VPN filters site names, and Android's accessibility and device admin settings keep it from being switched off on a whim. Someone determined can still turn it off in Settings, and Paladin says so when that happens.

Strong makes Paladin the phone's device owner. It can't be switched off or uninstalled, keeps Private DNS on a family filter, locks the browser down and hides new apps until you allow them. Android only allows this through a one-time setup: from a computer over USB, or by scanning a code on a freshly reset phone.

## Ways around it, and how they're closed

Most blockers fail against the person who installed them, at 2 a.m., with the phone in hand. Each case below starts from that person wanting protection off right now.

- Moving the clock. A time lock that trusts the clock opens the moment the date moves forward. The Strong tier locks the date settings, and Paladin's time never runs earlier than the history it has already seen, so setting the clock back can't make a new request look old.
- Removing a rule. If deleting a "wait 7 days" rule took effect at once, the 7 days would mean nothing, so removing or shortening a rule waits as long as the rule itself.
- Android's debug flag. A device owner installed with `testOnly` can be removed with one adb command, and Android caches that flag at setup time, so a later build can't clear it. Release builds don't set it, and only an APK signed with the release key can replace the installed one.
- Asking on the other phone. Paired phones share one log of changes, and the lock is checked when the log is read. A pass or a shorter lock asked for on one phone waits the same lock on the other.
- A damaged file. If the saved rules can't be read, Paladin keeps protection on with the phone's own settings and says something needs fixing. It never starts over with defaults.

## How it's built

```mermaid
flowchart LR
  UI[Flutter UI] -- method channel --> KT
  subgraph KT[Kotlin]
    GUARD[Device owner guard,<br/>DNS VPN, accessibility]
    CORE[Shared rules:<br/>event log, time lock,<br/>locked notes]
    SYNC[Wi-Fi sync]
    GUARD --> CORE
    SYNC --> CORE
  end
  SYNC <-. paired phone, encrypted .-> OTHER[Another phone]
```

Every change to the rules is an event in an append-only log. Two phones that were apart end up with the same rules whatever order the events arrive in, because the result comes from folding the log. That fold is also where the time lock is enforced: a looser change is ready only after the lock that was in force when it was asked.

| Part | Stack |
| --- | --- |
| Screens | Flutter (Dart), golden screenshots in light and dark |
| Device policy, VPN, accessibility | Kotlin, Android DevicePolicyManager, VpnService |
| Shared rules and notes | Kotlin, org.json, java.time; locked notes sealed with the Android keystore |
| Pairing and sync | J-PAKE (Bouncy Castle) over a 6-digit code, AES-256-GCM, UDP beacons on the local network |

## Known limitations

- Strong needs a phone with no accounts signed in at setup. You sign out, set it up and sign back in. Some apps (WhatsApp) can't be signed out and have to be uninstalled with their data kept, then put back.
- Filtering works on site names. An adult page on a general site can get through unless a rule catches it.
- Standard can be switched off by someone determined enough. Its job is to make that slow; only Strong stops it.

## Repository layout

```
lib/screens/           home tabs, first-run tour, pairing, Standard setup
lib/widgets/           theme and shared widgets
lib/platform/          the method channel to Kotlin and the state models
android/app/src/main/kotlin/com/amrogad/paladin/
                       device owner guard, rules, DNS VPN, accessibility shield
  core/                shared rules, store, locked notes, Wi-Fi sync
android/app/src/test/  JVM tests for the core, with recorded fixtures
test/                  widget tests and screenshots
scripts/               QR provisioning for the Strong tier
docs/                  FAQ, privacy, notices, screenshots
```

## Building

You need Flutter (stable) and the Android SDK.

```sh
flutter test --exclude-tags shots
cd android && ./gradlew :app:testDebugUnitTest && cd ..
flutter build apk
```

`flutter test --update-goldens --tags shots` renders every screen to `build/shots/`.

## Documents

[FAQ](docs/FAQ.md) · [Privacy](docs/PRIVACY.md) · [Third-party notices](docs/THIRD-PARTY-NOTICES.md) · [Security](.github/SECURITY.md) · [Contributing](.github/CONTRIBUTING.md)

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
