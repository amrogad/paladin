# Paladin

![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)
![Android](https://img.shields.io/badge/platform-Android-informational)

An Android app that blocks adult content and puts every way of loosening it behind a time lock.

- Free and offline, with no account and no server.
- It never records what you browse.
- For your own phone, or your child's, with a parent PIN instead of the lock.

<p>
  <img src="docs/screenshots/phone-home.png" width="220" alt="Home screen: protection is on, passes left this week">
  <img src="docs/screenshots/phone-rules.png" width="220" alt="Your own rules for apps and sites">
  <img src="docs/screenshots/phone-add-rule.png" width="220" alt="Adding a rule with how long unblocking waits">
</p>

## The time lock

Blocking more applies at once. Anything looser waits, so a weak moment has time to pass.

| Change | Applies |
| --- | --- |
| Block an app or site, make the lock longer | At once |
| Unblock an app, shorten the lock, get more passes | After the lock |
| Pause or remove Paladin | After the lock |

## Features

| Feature | What it does |
| --- | --- |
| Site filter | Blocks adult sites by name in every app, through a family DNS filter. |
| App lock | Strong only. Hides new apps until you allow them. Apps you pick can't be cleared, stopped or uninstalled. |
| Passes | A few a week once the lock is 12 hours or more. A pass turns protection off for a while and then puts it back, except rules you mark to stay on. 12 hours a week at most. |
| Your own rules | Block an app or site with its own wait to unblock: a day, a week, 30 days or never. Removing a rule waits as long as the rule. |
| Locked notes | Seal away a text, like a password. It opens after its own wait and seals itself again a day later. |
| Pairing | Two phones share rules and passes over Wi-Fi, with a 6-digit code. Nothing goes through the internet. |
| Removal | Paladin removes itself cleanly when you ask, after the lock. |

## Standard or Strong

| | Standard | Strong |
| --- | --- | --- |
| Setup | Installs like any app | One-time setup as device owner, over USB or with a QR code on a freshly reset phone |
| Site filter | A DNS-only VPN | Private DNS, locked to a family filter |
| Turning it off | Possible in Settings for someone determined. Accessibility and device admin make it slow, and Paladin says when it happens. | Not possible. It can't be uninstalled either. |
| New apps | Open as usual | Hidden until you allow them |
| Browser | As it is | Locked down |

## Ways around it, and why they fail

Most blockers lose to the person who installed them, at 2 a.m., with the phone in hand.

| Trick | Why it fails |
| --- | --- |
| Move the clock | Strong locks the date settings. Paladin's time never runs earlier than what it has already seen, so a new request can't be made to look old. |
| Delete the rule | Removing or shortening a rule waits as long as the rule itself. |
| Android's `testOnly` flag | A device owner installed with it can be removed with one adb command. Release builds don't set it, and only the release key can replace the installed app. |
| Ask on the other phone | Paired phones share one log of changes, and the lock is checked when it's read. A request waits the same lock on both phones. |
| Damage the saved file | Protection stays on with the phone's own settings, and Paladin says something needs fixing. It never starts over with defaults. |

## Known limitations

- Strong needs a phone with no accounts at setup. You sign out, set it up and sign back in. Apps that can't sign out (WhatsApp) get uninstalled with their data kept, then put back.
- The filter works on site names. An adult page on a general site gets through unless a rule catches it.
- Standard can be switched off by someone determined. It makes that slow; only Strong stops it.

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

- Every rule change is an event in an append-only log.
- The rules come from folding that log, so two phones that were apart agree whatever order the events arrive in.
- The time lock lives in the fold: a looser change is ready only after the lock that was in force when it was asked.

| Part | Stack |
| --- | --- |
| Screens | Flutter (Dart), golden screenshots in light and dark |
| Device policy, VPN, accessibility | Kotlin, Android DevicePolicyManager, VpnService |
| Shared rules and notes | Kotlin, org.json, java.time; locked notes sealed with the Android keystore |
| Pairing and sync | J-PAKE (Bouncy Castle) over a 6-digit code, AES-256-GCM, UDP beacons on the local network |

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
