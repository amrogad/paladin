class Offer {
  const Offer(this.name, this.ip, this.port, [this.role = '']);
  final String name;
  final String ip;
  final int port;

  /// What the phone showing the code is for: self, child or parent (empty from an older Paladin).
  final String role;
}

class App {
  const App(this.pkg, this.label, {this.ruled = false, this.browser = false, this.vpn = false, this.installed = true});
  final String pkg;
  final String label;

  /// Hidden by one of the person's app rules, so it's shown as that rule.
  final bool ruled;

  /// A browser Paladin can't set up: blocked while the adult filter is on, until it's allowed.
  final bool browser;

  /// A VPN app, which would take the phone around the adult filter: blocked while it's on, until it's allowed.
  final bool vpn;

  /// On the allowed list but not on the phone yet.
  final bool installed;
}

/// One of the person's own rules: an app, site or word whose unblocking waits [hours] (never at [ruleNever]).
class Rule {
  const Rule(this.kind, this.name, this.hours, [this.label, this.kept = false]);
  final String kind;
  final String name;
  final int hours;

  /// Stays on during a pause; otherwise a pause lifts it like everything else.
  final bool kept;

  /// The app's name, when the rule holds a package name picked from the list.
  final String? label;
  String get key => '$kind:$name';
  bool get never => hours >= ruleNever;
  String get title => kind == 'app' ? (label ?? capitalized(name)) : name;

  factory Rule.from(Map<dynamic, dynamic> r) =>
      Rule(r['kind'] as String, r['name'] as String, (r['hours'] as num).toInt(), r['label'] as String?, r['kept'] == true);
}

const ruleNever = 100000;

/// The adult filter Paladin recommends: Mullvad's family filter (the same as Dns.RECOMMENDED).
const recommendedDns = 'family.dns.mullvad.net';

/// Free filtering DNS services that block adult sites, the recommended one first (the same list as Dns.SAFE).
/// Moving between them applies at once; a DNS the person types waits the time lock.
const safeDns = [
  (host: recommendedDns, name: 'Mullvad Family'),
  (host: 'adult-filter-dns.cleanbrowsing.org', name: 'CleanBrowsing Adult'),
  (host: 'child.joindns4.eu', name: 'DNS4EU Child'),
  (host: 'family.cloudflare-dns.com', name: 'Cloudflare Family'),
  (host: 'family.adguard-dns.com', name: 'AdGuard Family'),
];

bool isSafeDns(String host) => safeDns.any((d) => d.host == host);

/// A DNS host name like dns.example.com, as Android's Private DNS takes it (the same test as Dns.valid).
bool validDns(String host) => host.length <= 253 && RegExp(r'^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]([a-z0-9-]*[a-z0-9])?$').hasMatch(host);

/// The longest a rule's removal waits, whatever the rule says (the core's RULE_MAX_HOURS): 30 days. An older
/// "never" rule waits this long too.
const ruleMaxHours = 720;

/// A text sealed away. [state] is sealed, waiting or open; [until] is when it opens (waiting) or seals itself
/// again (open), in milliseconds.
class LockedNote {
  const LockedNote(this.id, this.title, this.hours, this.state, this.until);
  final int id;
  final String title;
  final int hours;
  final String state;
  final int until;
}

class Device {
  const Device(this.name, this.ago, {this.id = '', this.label, this.role});
  final String id;

  /// The name the phone gives itself: its model.
  final String name;

  /// The name given to it on this phone, like a child's name.
  final String? label;

  /// What it's for: self, child or parent, when it said.
  final String? role;

  /// Seconds since the last sync, or null when it hasn't synced since the app started.
  final int? ago;

  String get title => (label?.isNotEmpty ?? false) ? label! : name;

  factory Device.from(Map<dynamic, dynamic> d) => Device(
    d['name'] as String? ?? 'Another device',
    d['ago'] as int?,
    id: d['id'] as String? ?? '',
    label: d['label'] as String?,
    role: d['role'] as String?,
  );
}

/// A child's phone managed from this one, with its rules as this phone last heard them.
class ChildPhone {
  const ChildPhone(this.group, this.phone, this.paused, this.siteFilter, this.rules);
  final String group;
  final Device phone;
  final bool paused;
  final bool siteFilter;
  final List<Rule> rules;

  factory ChildPhone.from(Map<dynamic, dynamic> c) => ChildPhone(c['group'] as String, Device.from(c), c['paused'] == true, c['siteFilter'] != false, [
    for (final r in (c['rules'] as List? ?? const [])) Rule.from(r as Map),
  ]);
}

class Request {
  const Request(this.id, this.what, this.ready, this.auto, [this.created = 0]);
  final String id;
  final bool auto;
  final String what;
  final int ready;
  final int created;
  bool get isReady => ready <= DateTime.now().millisecondsSinceEpoch;

  /// How much of the wait has passed, or null when the start isn't known (requests from another device).
  double? get progress {
    if (created <= 0 || ready <= created) return null;
    return ((DateTime.now().millisecondsSinceEpoch - created) / (ready - created)).clamp(0.0, 1.0);
  }
}

class PaladinState {
  PaladinState(this._m);
  final Map<String, dynamic> _m;

  bool get owner => _m['owner'] == true;
  Map<String, Object?> get standard => Map<String, Object?>.from(_m['standard'] as Map? ?? const {});
  List<String> get problems => [for (final p in (_m['problems'] as List? ?? const [])) '$p'];

  /// Standard: Paladin's guard (Android's accessibility service) is switched off.
  bool get shieldOff => _m['shieldOff'] == true;

  /// Standard: the adult filter is on, but Android's Private DNS isn't set to it.
  bool get dnsMissing => !owner && standard['dnsMissing'] == true;

  /// Standard only: device admin, which keeps Paladin from being uninstalled, is off.
  bool get protectionOff => !owner && standard['protection'] == false && standard['released'] != true;
  bool get setupDone => _m['setupDone'] == true;
  bool get child => _m['mode'] == 'child';

  /// A parent's phone: it blocks nothing itself and manages the children's phones.
  bool get parent => _m['mode'] == 'parent';

  /// A child's phone, seen from a phone that manages it: every change applies at once.
  bool get managed => _m['mode'] == 'managed';

  /// The managed child's phone itself.
  Device? get phone => _m['phone'] == null ? null : Device.from(_m['phone'] as Map);

  /// When the managed child's phone last reported, in milliseconds, or null before it ever did.
  int? get heard => _m['heard'] as int?;

  /// The managed child's apps, as it last reported them.
  List<App> get apps => [for (final a in (_m['apps'] as List? ?? const [])) App(a['pkg'] as String, a['label'] as String)];

  /// Another phone of the owner's may pair and share the rules now (its request waited the time lock).
  bool get pairOpen => _m['pairOpen'] == true;

  /// The tour's pages show each time Paladin opens.
  bool get tourAtStart => _m['tourAtStart'] == true;
  List<ChildPhone> get children => [for (final c in (_m['children'] as List? ?? const [])) ChildPhone.from(c as Map)];
  bool get on => _m['on'] == true;
  bool get paused => _m['paused'] == true;
  int get passUntil => _m['passUntil'] as int? ?? 0;
  Map<String, dynamic> get rules => Map<String, dynamic>.from(_m['rules'] as Map<dynamic, dynamic>);
  bool get blockInstalls => rules['blockInstalls'] == true;
  bool get dnsFilter => rules['dnsFilter'] == true;

  /// The DNS the adult filter uses.
  String get dnsHost => rules['dnsHost'] as String? ?? recommendedDns;
  int get delayMinutes => rules['delayMinutes'] as int;

  /// Strong: the browser that opens links, when it's one of those that take Paladin's settings.
  App? get browser => switch (_m['browser']) {
    final Map<dynamic, dynamic> b => App(b['pkg'] as String, b['label'] as String),
    _ => null,
  };

  List<App> get protectedApps => [for (final a in _m['protected'] as List) App(a['pkg'] as String, a['label'] as String)];

  /// Apps that are never blocked as new, VPN apps and browsers included; some aren't installed yet.
  List<App> get allowList => [
    for (final a in (_m['allowList'] as List? ?? const [])) App(a['pkg'] as String, a['label'] as String, installed: a['installed'] != false),
  ];
  List<App> get blocked => [
    for (final a in _m['blocked'] as List)
      App(a['pkg'] as String, a['label'] as String, ruled: a['ruled'] == true, browser: a['browser'] == true, vpn: a['vpn'] == true),
  ];
  List<Rule> get customRules => [for (final r in (_m['customRules'] as List? ?? const [])) Rule.from(r as Map)];
  bool get notesBroken => _m['notesBroken'] == true;
  List<LockedNote> get notes => [
    for (final n in (_m['notes'] as List? ?? const []))
      LockedNote(n['id'] as int, n['title'] as String, (n['hours'] as num).toInt(), n['state'] as String, (n['until'] as num).toInt()),
  ];
  List<Request> get requests => [
    for (final r in _m['requests'] as List) Request('${r['id']}', r['what'] as String, r['ready'] as int, r['auto'] == true, r['created'] as int? ?? 0),
  ];
  bool get paired => _m['paired'] == true;
  List<Device> get devices => [for (final d in (_m['devices'] as List? ?? const [])) Device.from(d as Map)];
  int get peers => _m['peers'] as int? ?? 0;
}

String capitalized(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
