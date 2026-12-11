# Paladin (beta)

![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)
![Android](https://img.shields.io/badge/platform-Android-informational)
![Status: beta](https://img.shields.io/badge/status-beta-orange)

Paladin blocks adult content on your Android phone and makes every way of loosening it wait. Blocking more applies at once. Unblocking, pausing or removing Paladin waits a time lock you choose, so a weak moment passes before anything changes.

It's free. There's no account and no server, and Paladin never records what you browse. It works for your own phone, or for your child's with a parent PIN.

> **Beta.** Paladin works and its author uses it every day, but it hasn't been tested on many phones yet. Expect rough edges, and please report what you find (More tab, Report a problem).

<p>
  <img src="docs/screenshots/phone-home.png" width="220" alt="Home screen: protection is on, and how long less strict changes wait">
  <img src="docs/screenshots/phone-rules.png" width="220" alt="Blocked apps, a browser and a VPN app among them, with how long each waits to unblock">
  <img src="docs/screenshots/phone-add-rule.png" width="220" alt="Blocking a site, with how long unblocking waits">
  <img src="docs/screenshots/phone-child.png" width="220" alt="A child's phone managed from the parent's phone: what's blocked, protected apps and blocked apps to allow">
</p>

## Install

Paladin isn't on Google Play yet.

1. On your phone, download `paladin-<version>.apk` from the [latest release](https://github.com/amrogad/paladin/releases/latest).
2. Open it. Android asks once to allow installs from your browser or file manager. If Play Protect warns about it, tap **More details**, then **Install anyway** (see [Is it safe?](#is-it-safe)).
3. Open Paladin and pick who it's for: you, or others (their phone, or your own phone to look after theirs). On Strong, setup shows which apps Paladin will hide, so you can untick any you need, and lets you pick the browser that opens links.

Then pick how strong it should be:

- **Standard** sets up in a few minutes on any phone. Someone determined can still switch it off in Android's settings, but it makes that slow and tells you when it happens.
- **Strong** can't be switched off or uninstalled. It needs a computer with a USB cable once, and a phone with no accounts signed in during setup. The app shows every step.

If Android won't let you turn on Paladin's accessibility setting ("restricted setting"), open Paladin's app info, tap the three dots, then **Allow restricted settings**.

## What it does

- Blocks adult sites in every browser and app. It does this by setting the phone's Private DNS to a free filtering service (pick one of five free safe filters, Mullvad Family recommended, or type your own, which has to block adult sites). Switching between the safe filters applies at once, so if one stops working you move to another.
- On Strong, it also:
  - switches off the tricks browsers use to go around the filter (their own secure DNS, proxies, VPNs) in Chrome, Brave, Vivaldi, Kiwi, Cromite and Quetta, turns on Google SafeSearch in them, and hides other browsers and VPN apps until you allow them;
  - hides new apps until you allow them, if you switch that on;
  - blocks any app or site you pick, with its own wait to unblock, from a day up to 30 days;
  - stops apps you pick from being uninstalled or reset.
- Locked notes: seal away a text, like a password, that opens only after a wait.
- Pairs phones over home Wi-Fi with a 6-digit code. A parent can manage a child's phone from their own, and two of your own phones share one set of rules. Nothing goes through the internet.
- Speaks English, Arabic, Spanish and French.

## The time lock

| Change | Applies |
| --- | --- |
| Block an app or site, make the lock longer, switch to another safe DNS filter | At once |
| Unblock an app or site, turn the adult filter off, use a DNS filter you typed, shorten the lock | After the lock |
| Pause Paladin | After the lock, then everything turns off by itself, with a notification |
| Remove Paladin | At once, but only while paused |

On a child's phone, the parent PIN replaces the wait.

## Standard or Strong

| | Standard | Strong |
| --- | --- | --- |
| Setup | Installs like any app | Once, from a computer over USB |
| Adult filter | You set Private DNS once in Android's settings, and Paladin keeps you from changing it | Paladin sets Private DNS and locks it |
| Turning it off | Possible for someone determined; slow, and Paladin tells you | Not possible, and it can't be uninstalled |
| New apps, other browsers, VPN apps | Work as usual (a VPN or a browser's own secure DNS can go around the filter) | Hidden until you allow them |
| Blocking single apps and sites | No | Yes |

## Is it safe?

Android or Play Protect may warn about Paladin. In some countries Google blocks installing apps from outside Play that use Android's accessibility setting.

### Why the warning

Paladin isn't on Google Play yet, and it asks for powerful permissions: accessibility (Standard uses it to step back from the settings screen that would switch Paladin off) and device owner (Strong uses it to lock Private DNS and hide apps). Android shows a general warning for any app from outside Play that asks for these. It's a routine check, and parental-control apps get it too.

### Why it's safe

- All of the code is public in this repository, under the GPL. Anyone can read what it does.
- It sends nothing about you anywhere. There's no account, no analytics and no server. See [Privacy](docs/PRIVACY.md).
- The accessibility service reads only the words on Settings and installer screens, to step back from a screen that would switch Paladin off. It never reads your messages, pages or passwords.
- Every release is signed with the same key, so Android refuses an update that didn't come from Paladin.
- Removing it always works: pause, wait the lock, remove. Nobody needs a factory reset.

## Known limitations

- The filter only sees a site's name. An adult page on a site that isn't adult as a whole, or an adult post inside an app, gets through. On Strong, block the site with a rule, which applies at once.
- The adult filter is a DNS someone else runs. Its list decides what's blocked, and it sees the name of every site the phone connects to (never the page), under its own privacy policy.
- Some Wi-Fi networks block Private DNS. Websites then don't load while the filter is on; mobile data or another Wi-Fi usually works. Paladin never falls back to a DNS that doesn't filter.
- VPN apps that come with the phone aren't hidden.
- Strong needs a phone with no accounts at setup. You sign out, set it up and sign back in. Apps that can't sign out (WhatsApp) are uninstalled with their data kept, then put back.
- Paladin doesn't sync with [Paladin for Windows](https://github.com/amrogad/paladin-pc) yet.

## Questions and help

- [FAQ](docs/FAQ.md): which DNS to use, children's phones, VPNs for work, sites that got through.
- Found a bug, a site that got through, or something blocked by mistake? Paladin's More tab has Report a problem, which opens the [issue forms](https://github.com/amrogad/paladin/issues/new/choose).
- Found a way around Paladin? Please report it [privately](https://github.com/amrogad/paladin/security/advisories/new), not in a public issue.

<details>
<summary><b>For developers</b></summary>

### Ways around it, and why they fail

Most blockers lose to the person who installed them, at 2 a.m., with the phone in hand.

| Trick | Why it fails |
| --- | --- |
| Move the clock | Strong locks the date settings. Paladin's time never runs earlier than what it has already seen, so a new request can't be made to look old. |
| Delete the rule | Removing or shortening a rule waits as long as the rule itself. |
| Android's `testOnly` flag | A device owner installed with it can be removed with one adb command. Release builds don't set it, and only the release key can replace the installed app. |
| Ask on the other phone | Paired phones share one log of changes, and the lock is checked when it's read. A request waits the same lock on both phones. |
| Pair a spare phone | Pairing two of your own phones waits the time lock on both, since joining merges their rules. A child's phone pairs only with the parent PIN, and two children's phones don't pair. |
| Damage the saved file | Protection stays on with the phone's own settings, and Paladin says something needs fixing. It never starts over with defaults. |
| Change Private DNS | Strong locks the setting. On Standard the guard backs out of Android's Private DNS choice, and Home says when it isn't set. |
| Switch to a DNS that doesn't filter | A DNS you type waits the time lock, since Paladin can't tell whether it filters. |
| A VPN, a proxy or a browser's own secure DNS | On Strong, VPN apps and browsers Paladin can't set up stay hidden until you allow them. The browsers it sets up have their own secure DNS, proxies and VPN switched off. |

### How it's built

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

Every rule change is an event in an append-only log. The rules come from folding that log, so two phones that were apart agree whatever order the events arrive in. The time lock lives in the fold: a looser change is ready only after the lock that was in force when it was asked.

| Part | Stack |
| --- | --- |
| Screens | Flutter (Dart), golden screenshots in light and dark; text in `lib/l10n` (ARB files, gen-l10n) |
| Device policy, adult filter | Kotlin, Android DevicePolicyManager: Private DNS, the browsers' managed configurations, hidden apps. Standard's guard is an AccessibilityService |
| Shared rules and notes | Kotlin, org.json, java.time; locked notes sealed with the Android keystore |
| Pairing and sync | J-PAKE (Bouncy Castle) over a 6-digit code, AES-256-GCM, UDP beacons on the local network |

### Repository layout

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

### Building

You need Flutter (stable) and the Android SDK.

```sh
flutter test --exclude-tags shots
cd android && ./gradlew :app:testDebugUnitTest && cd ..
flutter build apk
```

`flutter test --update-goldens --tags shots` renders every screen to `build/shots/`.

</details>

## Documents

[FAQ](docs/FAQ.md) · [Privacy](docs/PRIVACY.md) · [Third-party notices](docs/THIRD-PARTY-NOTICES.md) · [Security](.github/SECURITY.md) · [Contributing](.github/CONTRIBUTING.md)

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
