# Privacy

Paladin collects nothing. There is no account, no server and no analytics.

## What stays on the phone

- Your settings, waiting requests and rules, in the app's private storage.
- Locked notes. Their text is encrypted with a key that never leaves the phone's keystore, and removing Paladin deletes them.
- Paladin keeps no log of the sites you visit or the searches you make.

## The site filter

The site filter uses Android's accessibility service to read the address bar of your browsers. It checks the address and any search words against a list built into the app, on the phone, and forgets them at once. It never reads the pages themselves, your messages or other apps. While its blocked page is showing, it also checks which app is in front, only to take the page away when you leave the browser. On the Standard setup it also reads the words on Settings screens, only to step back from one that would switch Paladin off.

## What leaves the phone

- Wi-Fi sync between paired phones. It stays on your local network and is encrypted with a key only those phones hold. A parent's phone gets the child's phone's rules, its model name, the names of its apps (so the parent can block, protect or allow them) and anything that isn't working on it, never what the child browses. A child's phone never gets the parent's own rules.
- Nothing else. The site filter needs no internet.

## Questions

Open an issue on GitHub. Don't paste anything personal; what Paladin shows on its home screen never includes sites.
