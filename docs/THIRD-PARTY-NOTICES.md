# Third-party notices

Paladin is free software under the GNU General Public License, version 3 or later.

## Bundled

- **Nunito** font, by Vernon Adams, Cyreal and Jacques Le Bailly. SIL Open Font License 1.1, in `assets/fonts/OFL.txt`.
- **Bouncy Castle** (`org.bouncycastle:bcprov-jdk18on`), for J-PAKE pairing. MIT-style Bouncy Castle License. https://www.bouncycastle.org/licence.html
- **Flutter** and the Dart packages listed in `pubspec.lock`, under their own licenses (mostly BSD-3-Clause).

## Services Paladin asks

- Family DNS services answer site lookups, the same way any DNS does: Mullvad's family filter as Private DNS on the Strong tier (AdGuard Family as the backup), and Cloudflare Family, then AdGuard Family, behind the Standard tier's VPN.
