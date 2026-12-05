# Privacy

Paladin collects nothing. There is no account, no server and no analytics.

## What stays on the phone

- Your settings, waiting requests and rules, in the app's private storage.
- Locked notes. Their text is encrypted with a key that never leaves the phone's keystore, and removing Paladin deletes them.
- Paladin keeps no log of the sites you visit or the searches you make.

## The adult filter

The adult filter is Android's Private DNS, set to a filtering DNS: the recommended one or one you typed. Like any DNS, it gets the name of every site and server the phone connects to, such as example.com, but never the page or what you search. It answers under its own privacy policy. The recommended filter is run by CleanBrowsing, whose [privacy policy](https://cleanbrowsing.org/privacy/) says it doesn't store your IP address for its free filters and may keep the lookups themselves without it. Paladin never sees these lookups.

## The guard on Standard

On the Standard setup, Paladin's guard uses Android's accessibility service to read the words on Settings screens, only to step back from one that would switch Paladin off or change Private DNS. It never reads browsers, pages, messages or other apps, and keeps nothing it reads. Strong doesn't use it.

## What leaves the phone

- DNS lookups, to the filter you picked. That's how it blocks adult sites.
- Wi-Fi sync between paired phones. It stays on your local network and is encrypted with a key only those phones hold. A parent's phone gets the child's phone's rules, its model name, the names of its apps (so the parent can block, protect or allow them) and anything that isn't working on it, never what the child browses. A child's phone never gets the parent's own rules.
- Nothing else.

## Questions

Open an issue on GitHub. Don't paste anything personal; what Paladin shows on its home screen never includes sites.
