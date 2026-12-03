# Third-party notices

Paladin is free software under the GNU General Public License, version 3 or later.

## Bundled

- The Nunito font, by Vernon Adams, Cyreal and Jacques Le Bailly. SIL Open Font License 1.1, in `assets/fonts/OFL.txt`.
- Bouncy Castle (`org.bouncycastle:bcprov-jdk18on`), for J-PAKE pairing. MIT-style Bouncy Castle License: https://www.bouncycastle.org/licence.html
- Flutter and the Dart packages listed in `pubspec.lock`, under their own licenses (mostly BSD-3-Clause).

## Services Paladin uses

- Family DNS services answer site lookups, the same way any DNS does. The Strong tier uses Mullvad's family filter as Private DNS, with AdGuard Family as the backup. The Standard tier's VPN uses Cloudflare Family, then AdGuard Family.
