# Paladin

![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)
![Android](https://img.shields.io/badge/platform-Android-informational)

An Android app that blocks adult content and puts every way of loosening it behind a time lock.

- Free and offline, with no account and no server.
- It never records what you browse.
- For your own phone, or your child's, with a parent PIN instead of the lock. Your phone can manage your children's phones over home Wi-Fi.
- In English, Arabic, Spanish and French. It follows the phone's language, or the one you pick for Paladin in Android's settings.

<p>
  <img src="docs/screenshots/phone-home.png" width="220" alt="Home screen: protection is on, and how long looser changes wait">
  <img src="docs/screenshots/phone-rules.png" width="220" alt="Blocked apps, with how long each waits to unblock">
  <img src="docs/screenshots/phone-add-rule.png" width="220" alt="Blocking a word, with how long unblocking waits">
  <img src="docs/screenshots/phone-child.png" width="220" alt="A child's phone managed from the parent's phone: what's blocked, protected apps and blocked apps to allow">
</p>

## Install

Paladin is in beta. It isn't on Google Play yet.

1. On your Android phone, download `paladin-<version>.apk` from the [latest release](https://github.com/amrogad/paladin/releases/latest).
2. Open it. Android asks you to allow installs from your browser or file manager once.
3. Open Paladin and pick who it's for. On your own phone, Standard sets up in a minute; Strong needs a computer once (the app shows the steps).

Found a bug, a site that got through, or something blocked by mistake? Paladin's More tab has Report a problem, which opens the [issue forms](https://github.com/amrogad/paladin/issues/new/choose). Security problems go through [private reporting](https://github.com/amrogad/paladin/security/advisories/new) instead.

## The time lock

Blocking more applies at once. Anything looser waits, so a weak moment has time to pass.

| Change | Applies |
| --- | --- |
| Block an app, site or word, make the lock longer | At once |
| Unblock an app, shorten the lock | After the lock |
| Pause Paladin | After the lock |
| Remove Paladin | At once, but only while paused |

## Features

| Feature | What it does |
| --- | --- |
| Site filter | Reads your browsers' address bar on the phone and puts a blocked page over adult sites and searches. It knows about 100,000 adult sites, and adult search words in English and Arabic. |
| App lock | Strong only. Hides new apps until you allow them. Apps you pick can't be cleared, stopped or uninstalled. |
| Blocked apps, sites and words | Block an app (Apps tab) or a site or word (Rules tab) with its own wait to unblock: a day up to 30 days. An app can be typed by name before it's installed. A word is blocked in addresses and searches. Removing one waits as long as its rule. |
| Locked notes | Seal away a text, like a password. It opens after its own wait and seals itself again a day later. |
| Pairing | Pair phones over Wi-Fi with a 6-digit code. A child's phone shows the code after the parent PIN, and the parent's phone types it. Two of your own phones share one set of rules once the time lock has passed on both. Nothing goes through the internet. |
| Help and tour | A four-page tour on first run, again from More whenever you want, or at every start if you switch that on. Help in More explains each part. |
| Other devices | A switch at the top, This device or Other devices, lists your paired phones and your children's phones, each by the name you give it. Tap one and it opens the same screens as your own Paladin, for that phone: pause it, its site filter, blocking new apps, what's blocked, protected apps, and allowing a blocked app. Changes apply at once. A phone set up only to manage children blocks nothing itself. |
| Pause and removal | A pause turns everything off until you resume. While paused, Paladin can remove itself cleanly. |

## Standard or Strong

| | Standard | Strong |
| --- | --- | --- |
| Setup | Installs like any app | One-time setup as device owner, from a computer over USB |
| Site filter | Through Android's accessibility service | The same |
| Turning it off | Possible in Settings for someone determined. Accessibility and device admin make it slow, and Paladin says when it happens. | Not possible, and it can't be uninstalled. Switching the site filter off in Settings hides the browsers until it's back on. |
| New apps | Open as usual | Hidden until you allow them |
| Browser | Any browser | Chrome and the browsers built on it. Others stay hidden unless you allow them. |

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
| Change the DNS or use a VPN | The filter reads the address in the browser, so the network doesn't matter. |

## Known limitations

- Strong needs a phone with no accounts at setup. You sign out, set it up and sign back in. Apps that can't sign out (WhatsApp) get uninstalled with their data kept, then put back.
- The filter reads the address bar of the browsers it knows: Chrome and the browsers built on it, Samsung Internet, Firefox, Opera, DuckDuckGo and Yandex. Apps with a browser of their own inside aren't checked.
- An adult page on a general site gets through unless its address, its search words or a rule of yours catches it. A blocked page can show for a moment before Paladin covers it, and its sound can still play behind the cover.
- Standard can be switched off by someone determined. It makes that slow; only Strong stops it.

## How it's built

```mermaid
flowchart LR
  UI[Flutter UI] -- method channel --> KT
  subgraph KT[Kotlin]
    GUARD[Device owner guard,<br/>site filter]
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
| Device policy, site filter | Kotlin, Android DevicePolicyManager and AccessibilityService; the adult site list is HaGeZi's NSFW list |
| Shared rules and notes | Kotlin, org.json, java.time; locked notes sealed with the Android keystore |
| Pairing and sync | J-PAKE (Bouncy Castle) over a 6-digit code, AES-256-GCM, UDP beacons on the local network |

## Repository layout

```
lib/screens/           home tabs, first-run tour, pairing, a paired phone's page, Standard setup
lib/widgets/           theme and shared widgets
lib/platform/          the method channel to Kotlin and the state models
lib/l10n/              the app's text in each language, and the wording of times and replies
android/app/src/main/kotlin/com/amrogad/paladin/
                       device owner guard, rules, site filter
  core/                shared rules, store, locked notes, Wi-Fi sync
android/app/src/test/  JVM tests for the core, with recorded fixtures
test/                  widget tests and screenshots
scripts/               QR provisioning for the Strong tier (not offered in the app until an APK is hosted), the adult site list's update
docs/                  FAQ, privacy, notices, screenshots
```

## Building

You need Flutter (stable) and the Android SDK.

```sh
flutter test --exclude-tags shots
cd android && ./gradlew :app:testDebugUnitTest && cd ..
flutter build apk
```

`flutter test --update-goldens --tags shots` renders every screen to `build/shots/`. `scripts/update-adult-sites.sh` refreshes the built-in adult site list before a release.

## Documents

[FAQ](docs/FAQ.md) · [Privacy](docs/PRIVACY.md) · [Third-party notices](docs/THIRD-PARTY-NOTICES.md) · [Security](.github/SECURITY.md) · [Contributing](.github/CONTRIBUTING.md)

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
