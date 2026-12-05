# Paladin

![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)
![Android](https://img.shields.io/badge/platform-Android-informational)

An Android app that blocks adult content and puts every way of loosening it behind a time lock.

- Free, with no account and no server of its own.
- The adult filter is the phone's Private DNS, so it covers every browser and app. Paladin recommends a free filtering DNS, or you type your own.
- It never records what you browse.
- For your own phone, or your child's, with a parent PIN instead of the lock. Your phone can manage your children's phones over home Wi-Fi.
- In English, Arabic, Spanish and French. It follows the phone's language, or the one you pick for Paladin in Android's settings.

<p>
  <img src="docs/screenshots/phone-home.png" width="220" alt="Home screen: protection is on, and how long less strict changes wait">
  <img src="docs/screenshots/phone-rules.png" width="220" alt="Blocked apps, a browser and a VPN app among them, with how long each waits to unblock">
  <img src="docs/screenshots/phone-add-rule.png" width="220" alt="Blocking a site, with how long unblocking waits">
  <img src="docs/screenshots/phone-child.png" width="220" alt="A child's phone managed from the parent's phone: what's blocked, protected apps and blocked apps to allow">
</p>

## Install

Paladin is in beta. It isn't on Google Play yet.

1. On your Android phone, download `paladin-<version>.apk` from the [latest release](https://github.com/amrogad/paladin/releases/latest).
2. Open it. Android asks you to allow installs from your browser or file manager once.
3. Open Paladin and pick who it's for. On your own phone, Standard sets up in a few minutes; Strong needs a computer once (the app shows the steps).

Found a bug, a site that got through, or something blocked by mistake? Paladin's More tab has Report a problem, which opens the [issue forms](https://github.com/amrogad/paladin/issues/new/choose). Security problems go through [private reporting](https://github.com/amrogad/paladin/security/advisories/new) instead.

## The time lock

Blocking more applies at once. Anything looser waits, so a weak moment has time to pass.

| Change | Applies |
| --- | --- |
| Block an app or site, make the lock longer, go back to the recommended DNS filter | At once |
| Unblock an app or site, turn the adult filter off, use a DNS filter you typed, shorten the lock | After the lock |
| Pause Paladin | After the lock |
| Remove Paladin | At once, but only while paused |

## Features

| Feature | What it does |
| --- | --- |
| Adult filter | Points the phone's Private DNS at a filtering DNS, which blocks adult sites in every browser and app. The recommended one is CleanBrowsing's free adult filter, which also turns on SafeSearch in Google and Bing. You can type your own instead. Strong sets it and locks it. On Standard you set it once in Android's settings, and Paladin shows how and checks that it stays set. |
| Browsers and VPN apps | Strong only. Chrome, Brave, Vivaldi, Kiwi, Cromite and Quetta get their own secure DNS, proxies, VPN and most extensions switched off, and Google SafeSearch on. Other browsers and VPN apps would go around the filter, so they stay hidden until you allow them. |
| App lock | Strong only. Hides new apps until you allow them. Apps you pick can't be uninstalled or reset. |
| Allowed apps | Strong only. Apps that always pass, like your own builds or a VPN you need for work. Paladin remembers each one's signing key, so a reinstall passes at once and a fake with the same name waits. Adding an app that's blocked or not installed yet waits the time lock once. |
| Blocked apps and sites | Strong only. Block an app (Apps tab) or a site (Rules tab) with its own wait to unblock: a day up to 30 days. Sites are blocked in the browsers Paladin sets up. An app can be typed by name before it's installed. Removing one waits as long as its rule. |
| Locked notes | Seal away a text, like a password. It opens after its own wait and seals itself again a day later. |
| Pairing | Pair phones over Wi-Fi with a 6-digit code. A child's phone shows the code after the parent PIN, and the parent's phone types it. Two of your own phones share one set of rules once the time lock has passed on both. Nothing goes through the internet. |
| Help and tour | A four-page tour on first run, again from More whenever you want, or at every start if you switch that on. Help in More explains each part. |
| Other devices | A switch at the top, This device or Other devices, lists your paired phones and your children's phones, each by the name you give it. Tap one and it opens the same screens as your own Paladin, for that phone: pause it, its adult filter, blocking new apps, what's blocked, protected apps, and allowing a blocked app. Changes apply at once. A phone set up only to manage children blocks nothing itself. |
| Pause and removal | A pause turns everything off until you resume, except rules you chose to keep on during a pause. While paused, Paladin can remove itself cleanly. |

## Standard or Strong

| | Standard | Strong |
| --- | --- | --- |
| Setup | Installs like any app | One-time setup as device owner, from a computer over USB |
| Adult filter | You set Private DNS once in Android's settings. After that, Paladin's guard backs out of that setting whenever it's opened | Paladin sets Private DNS and locks it |
| Turning it off | Possible in Settings for someone determined. The guard (an accessibility service) and device admin make it slow, and Paladin says when it happens. | Not possible, and it can't be uninstalled |
| New apps | Open as usual | Hidden until you allow them, if you switch that on |
| Browsers and VPN apps | Any, though a browser's own secure DNS or a VPN can go around the filter | The browsers Paladin sets up, and any app you allow |
| Blocked apps and sites | Not available | Yes |

## Ways around it, and why they fail

Most blockers lose to the person who installed them, at 2 a.m., with the phone in hand.

| Trick | Why it fails |
| --- | --- |
| Move the clock | Strong locks the date settings. Paladin's time never runs earlier than what it has already seen, so a new request can't be made to look old. |
| Delete the rule | Removing or shortening a rule waits as long as the rule itself. |
| Android's `testOnly` flag | A device owner installed with it can be removed with one adb command. Release builds don't set it, and only the release key can replace the installed app. |
| Ask on the other phone | Your paired phones share one log of changes, and the lock is checked when it's read. A request waits the same lock on both phones. |
| Pair a spare phone | Pairing two of your own phones waits the time lock on both, since joining merges their rules. A child's phone pairs only with the parent PIN, and two children's phones don't pair. Unpairing your own phone is instant: each phone keeps the rules it has. |
| Damage the saved file | Protection stays on with the phone's own settings, and Paladin says something needs fixing. It never starts over with defaults. |
| Change Private DNS | Strong locks the setting. On Standard the guard backs out of Android's Private DNS choice, and Home says when it isn't set. |
| Switch to a DNS that doesn't filter | A DNS you type waits the time lock, since Paladin can't tell whether it filters. |
| A VPN, a proxy or a browser's own secure DNS | On Strong, VPN apps and browsers Paladin can't set up stay hidden until you allow them. The browsers it sets up have their own secure DNS, proxies and VPN switched off. |

## Known limitations

- Strong needs a phone with no accounts at setup. You sign out, set it up and sign back in. Apps that can't sign out (WhatsApp) get uninstalled with their data kept, then put back.
- The adult filter is a DNS someone else runs. Its list decides what's blocked, and it sees the name of every site and server the phone connects to (never the page), under its own privacy policy. On Strong, a site it misses can be blocked with a rule.
- The filter only sees a site's name, so an adult page on a site that isn't adult as a whole, or an adult post inside an app, gets through.
- A network that blocks Private DNS loads no websites while the filter is on. Paladin never falls back to a DNS that doesn't filter. It tells you instead, and mobile data or another Wi-Fi usually works.
- VPN apps that come with the phone aren't hidden.
- Standard can be switched off by someone determined. It makes that slow; only Strong stops it.

## How it's built

```mermaid
flowchart LR
  UI[Flutter UI] -- method channel --> KT
  subgraph KT[Kotlin]
    GUARD[Device owner guard:<br/>Private DNS, browser settings,<br/>hidden apps]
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
| Screens | Flutter (Dart), golden screenshots in light and dark; text in `lib/l10n` (ARB files, gen-l10n) |
| Device policy, adult filter | Kotlin, Android DevicePolicyManager: Private DNS, the browsers' managed configurations, hidden apps. Standard's guard is an AccessibilityService |
| Shared rules and notes | Kotlin, org.json, java.time; locked notes sealed with the Android keystore |
| Pairing and sync | J-PAKE (Bouncy Castle) over a 6-digit code, AES-256-GCM, UDP beacons on the local network |

## Repository layout

```
lib/screens/           home tabs, first-run tour, pairing, a paired phone's page, Standard setup
lib/widgets/           theme and shared widgets
lib/platform/          the method channel to Kotlin and the state models
lib/l10n/              the app's text in each language, and the wording of times and replies
android/app/src/main/kotlin/com/amrogad/paladin/
                       device owner guard, rules, adult filter, Standard's guard
  core/                shared rules, store, locked notes, Wi-Fi sync
android/app/src/test/  JVM tests for the core, with recorded fixtures
test/                  widget tests and screenshots
scripts/               QR provisioning for the Strong tier (not offered in the app until an APK is hosted)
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
