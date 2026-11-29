# Privacy

Paladin collects nothing. There is no account, no server and no analytics.

## What stays on the phone

- Your settings, passes, waiting requests and rules, in the app's private storage.
- Locked notes. Their text is encrypted with a key that never leaves the phone's keystore, and removing Paladin deletes them.
- Paladin keeps no log of the sites you visit or the searches you make.

## What leaves the phone

- **Site names, for filtering.** On the Strong tier, Private DNS points at Mullvad's family filter (AdGuard Family if that's down). On the Standard tier, a DNS-only VPN sends each lookup to Cloudflare Family, then AdGuard Family. That's the same as any DNS: the service sees the name being looked up, not the page.
- **Wi-Fi sync** between your own paired phones stays on your local network and is encrypted with a key only those phones hold.

## Questions

Open an issue on GitHub. Don't paste anything personal: what Paladin shows on its home screen never includes sites.
