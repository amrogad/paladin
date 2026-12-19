# Questions

## Standard or Strong?

Standard sets up in minutes and works on any phone, but someone determined can switch it off in Android's Settings, and Paladin says so when that happens. Strong makes Paladin the phone's device owner, so it can't be switched off or uninstalled on a whim. It needs a computer once. Only Strong can hide apps, block single apps and sites, and keep VPN apps and other browsers from going around the filter.

## Which DNS filter should I use?

Paladin lists four free filters that block adult sites: DNS4EU Child (recommended), CleanBrowsing Adult, Cloudflare Family and AdGuard Family. Each one says what else it blocks; some also block piracy or streaming sites. Moving between them applies at once, so if one stops working you can switch to another right away (on a child's phone, with the parent PIN). Any other filter that works with Android's Private DNS (DNS over TLS) will do too: type its address under Rules, DNS filter. Paladin tests a typed DNS first: it asks it for a few known adult sites and refuses it if it answers them. One that passes still waits your time lock, and Paladin tests it again every few hours. If it stops blocking, Paladin goes back to DNS4EU Child and tells you. Mullvad Family was the recommended filter until Mullvad's public DNS stopped answering in December 2026; a phone still set to it moves to DNS4EU Child.

## Why won't websites load on some networks?

Some Wi-Fi networks and mobile carriers block Private DNS, and a filter can stop answering. Paladin never falls back to a DNS that doesn't filter, so websites don't load there, and Paladin shows a notice. Try another Wi-Fi or mobile data. If nothing works anywhere, the filter may be down: change it under Rules, DNS filter.

## Can I use it on my child's phone?

Yes. Pick "For others" when you set it up, then "Their phone", and choose a parent PIN. Less strict changes on that phone then need the PIN instead of waiting the time lock, so it has no Pending tab. You can change the PIN later in More, Change parent PIN. Write it down: Paladin can't reset a forgotten PIN.

To manage it from your own phone, install Paladin there too. Pick "For me" if you use Paladin yourself, or "For others" and then "My phone" if you don't. Then pair the two (see below). On your phone, switch to Other devices at the top. Tap your child's phone, give it your child's name, and you get the same screens as your own Paladin for that phone: pause it, switch its adult filter or new-app blocking, block apps and sites, protect apps, or allow a blocked app. Changes apply at once and reach it over your home Wi-Fi. Switching between This device and Other devices never waits; your own rules and lock stay as they are.

## Can a phone that only manages children use Paladin too?

Yes. It blocks nothing at first. Tap "Protect this device too" in More to set it up for yourself; it keeps managing the children's phones. To go back, pause Paladin (that waits your time lock), then tap "Stop protecting".

## I need a VPN for work. Can I keep it?

Yes. On Strong, VPN apps stay hidden while the adult filter is on, since a VPN can send the phone's traffic around it. Add yours under Apps, Allowed apps; that waits your time lock once. Tailscale is set up so it can't take over the phone's DNS, and the filter keeps working while it's connected. Other VPNs can go around the filter while they're on.

## I build or reinstall my own apps. Do they wait every time?

No. Add them under Apps, Allowed apps. Paladin remembers each one's signing key, so a reinstall signed with that key passes at once. An app with the same name and a different key waits like any new app.

## One app or site pulls me in more than the rest. Can it wait longer?

Yes, on Strong. Block an app under Apps, or a site under Rules, and choose how long unblocking it waits: a day up to 30 days. A site is blocked in the browsers Paladin sets up. A new or longer rule applies at once. Removing or shortening one waits as long as the rule itself, so a week rule can't be dropped on a two-hour lock. A paired phone follows your rules too. You can type an app's name before it's installed: when an app with that name arrives, it's blocked.

## An adult site got through

The adult filter's list belongs to the DNS you picked, so Paladin can't add to it. On Strong, block the site under Rules, which applies at once. You can also report it in an issue if you're comfortable naming it; it helps us choose the recommended filter.

## Why do less strict changes wait?

Urges pass. The wait moves the decision to later, when your head is clear. Tightening never waits.

## How do I get out if I really need to?

Pause Paladin under More. The pause waits your time lock. Once it's paused, Home shows Remove Paladin, which stops protecting the phone at once so you can uninstall it. On a child's phone, removing needs the parent PIN instead. You never need a factory reset.

## What is a locked note for?

Something you want to reach, just not on impulse, like a password. Locking is instant. To read it, tap Ask and wait the time you picked; it then stays open for a day.

## How do two phones pair?

Put both on the same Wi-Fi. There are two kinds:

- A child's phone: On the child's phone, open More and tap Pair with a parent's phone. It asks for the parent PIN, then shows a 6-digit code. On your phone, switch to Other devices, tap Add a child's phone, tap the child's phone in the list and type the code.
- Another phone of yours: both phones then share one set of rules, so this waits your time lock first. On each phone, switch to Other devices, tap Add another phone of yours, then Ask to pair my own phone. When the wait is over, pairing opens by itself on both. Then one phone shows a code and the other types it.

To unpair one of your own phones, tap it under Other devices, then Unpair. That works at once.

## Why does Paladin need accessibility?

Only on Standard, where it's Paladin's guard. It reads the words on Settings screens, only to step back from one that would switch Paladin off or change Private DNS away from the filter. It never reads browsers, pages, messages or other apps, and keeps nothing it reads. Strong doesn't need it, because device owner locks those settings.

## Does Paladin see what I browse?

No. Paladin never reads your browsers. Like any DNS, the filter you picked gets the name of every site and server the phone connects to, under its own privacy policy. See [PRIVACY.md](PRIVACY.md).

## Which languages does it speak?

English, Arabic, Spanish and French. Paladin follows the phone's language. To use another one for Paladin only, open Android's Settings, then Apps, Paladin, Language. A message the app hasn't got a translation for yet shows in English; Report a problem says which one.

## Where do I learn how it works?

The tour explains it in four short pages when you first open Paladin. Show it again any time from More, Show the tour, and turn on "Show this tour when Paladin opens" if you want it every time. More, Help, explains each part in a line or two.

## Something is broken

The home screen says what isn't working. Tap Report a problem in the More tab and copy that into the form; it never includes sites.
