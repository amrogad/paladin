class Offer {
  const Offer(this.name, this.ip, this.port, [this.role = '']);
  final String name;
  final String ip;
  final int port;

  /// What the phone showing the code is for: self, child or parent (empty from an older Paladin).
  final String role;
}

class App {
  const App(this.pkg, this.label, {this.ruled = false, this.browser = false});
  final String pkg;
  final String label;

  /// Hidden by one of the person's app rules, so it's shown as that rule.
  final bool ruled;

  /// A browser other than the allowed one: hidden without any rule.
  final bool browser;
}

/// One of the person's own rules: an app, site or word whose unblocking waits [hours] (never at [ruleNever]).
class Rule {
  const Rule(this.kind, this.name, this.hours, [this.label]);
  final String kind;
  final String name;
  final int hours;

  /// The app's name, when the rule holds a package name picked from the list.
  final String? label;
  String get key => '$kind:$name';
  bool get never => hours >= ruleNever;
  String get title => kind == 'app' ? (label ?? capitalized(name)) : name;

  factory Rule.from(Map<dynamic, dynamic> r) => Rule(r['kind'] as String, r['name'] as String, (r['hours'] as num).toInt(), r['label'] as String?);
}

const ruleNever = 100000;

/// The longest a rule's removal waits, whatever the rule says (the core's RULE_MAX_HOURS): 30 days. An older
/// "never" rule waits this long too.
const ruleMaxHours = 720;

/// "7 days", "36 hours", "never".
String ruleWait(int hours) => switch (hours) {
  >= ruleNever => 'never',
  24 => '1 day',
  1 => '1 hour',
  _ when hours % 24 == 0 => '${hours ~/ 24} days',
  _ => '$hours hours',
};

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

  String get when => switch (ago) {
    null => 'Not synced since Paladin started',
    < 90 => 'Synced just now',
    < 3600 => 'Synced ${ago! ~/ 60} min ago',
    _ => 'Synced ${ago! ~/ 3600} h ago',
  };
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

  /// The site filter is needed but switched off in Android's accessibility settings.
  bool get shieldOff => _m['shieldOff'] == true;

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
  List<ChildPhone> get children => [for (final c in (_m['children'] as List? ?? const [])) ChildPhone.from(c as Map)];
  bool get on => _m['on'] == true;
  bool get paused => _m['paused'] == true;
  int get passUntil => _m['passUntil'] as int? ?? 0;
  Map<String, dynamic> get rules => Map<String, dynamic>.from(_m['rules'] as Map<dynamic, dynamic>);
  bool get blockInstalls => rules['blockInstalls'] == true;
  bool get dnsFilter => rules['dnsFilter'] == true;
  int get delayMinutes => rules['delayMinutes'] as int;
  List<App> get protectedApps => [for (final a in _m['protected'] as List) App(a['pkg'] as String, a['label'] as String)];
  List<App> get trusted => [for (final a in (_m['trusted'] as List? ?? const [])) App(a['pkg'] as String, a['label'] as String)];
  List<App> get blocked => [
    for (final a in _m['blocked'] as List) App(a['pkg'] as String, a['label'] as String, ruled: a['ruled'] == true, browser: a['browser'] == true),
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

/// "Heard from just now", "Heard from 5 min ago", or "Not heard from yet".
String heardText(int? ms) {
  if (ms == null) return 'Not heard from yet';
  final s = (DateTime.now().millisecondsSinceEpoch - ms) ~/ 1000;
  return switch (s) {
    < 90 => 'Heard from just now',
    < 3600 => 'Heard from ${s ~/ 60} min ago',
    < 86400 => 'Heard from ${s ~/ 3600} h ago',
    _ => 'Heard from ${s ~/ 86400} d ago',
  };
}

String waitText(int readyMs) {
  final left = Duration(milliseconds: readyMs - DateTime.now().millisecondsSinceEpoch);
  if (left.isNegative) return 'now';
  String unit(int n, String one, String many) => '$n ${n == 1 ? one : many}';
  // Whole minutes, rounded up, so the last minute shows as "1 minute" and an hour never as "60 min".
  final mins = (left.inSeconds + 59) ~/ 60;
  final (d, h, m) = (mins ~/ 1440, mins ~/ 60 % 24, mins % 60);
  if (d > 0) return 'in ${unit(d, 'day', 'days')}${h > 0 ? ' ${unit(h, 'hour', 'hours')}' : ''}';
  if (mins >= 60) return 'in ${unit(mins ~/ 60, 'hour', 'hours')}${m > 0 ? ' $m min' : ''}';
  return 'in ${unit(m, 'minute', 'minutes')}';
}

/// The time lock inside a sentence ("waits 2 hours"); an instant lock reads "0 minutes".
String delayText(int minutes) => switch (minutes) {
  <= 0 => '0 minutes',
  1 => '1 minute',
  _ when minutes % 1440 == 0 => minutes == 1440 ? '1 day' : '${minutes ~/ 1440} days',
  _ when minutes % 60 == 0 => minutes == 60 ? '1 hour' : '${minutes ~/ 60} hours',
  _ => '$minutes minutes',
};

String capitalized(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// A short title for a pending change: "Remove rule: Snapchat", "Time lock: 2 hours", "Allow InstaPay".
String requestTitle(String what) {
  final w = what.trim();
  final l = w.toLowerCase();
  RegExpMatch? m = RegExp(r'^remove the rule for the (app|site|word) (\S+)$').firstMatch(l);
  if (m != null) return 'Unblock ${m.group(1) == 'app' ? capitalized(m.group(2)!) : m.group(2)!}';
  m = RegExp(r'^the (app|site|word) (\S+) waits (.+) to unblock$').firstMatch(l);
  if (m != null) return '${m.group(1) == 'app' ? capitalized(m.group(2)!) : m.group(2)!} rule: ${m.group(3)}';
  m = RegExp(r'^the (app|site|word) (\S+) never unblocks$').firstMatch(l);
  if (m != null) return '${m.group(1) == 'app' ? capitalized(m.group(2)!) : m.group(2)!} rule: never';
  m = RegExp(r'^passes lift the rule for the (app|site|word) (\S+)$').firstMatch(l);
  if (m != null) return 'Let passes lift: ${m.group(1) == 'app' ? capitalized(m.group(2)!) : m.group(2)!}';
  m = RegExp(r'^read the note "(.+)"$').firstMatch(l);
  if (m != null) return 'Read note: ${RegExp(r'"(.+)"$').firstMatch(w)!.group(1)}';
  m = RegExp(r'^a (\d+)-hour time lock$').firstMatch(l);
  if (m != null) return 'Time lock: ${hoursText(int.parse(m.group(1)!))}';
  m = RegExp(r'^a time lock of (.+)$').firstMatch(l);
  if (m != null) return 'Time lock: ${m.group(1)}';
  if (l == 'an instant time lock') return 'Time lock: instant';
  m = RegExp(r'^passes of (\d+) minutes$').firstMatch(l);
  if (m != null) return 'Pass length: ${minutesText(int.parse(m.group(1)!))}';
  m = RegExp(r'^(\d+) passes a week$').firstMatch(l);
  if (m != null) return 'Passes per week: ${m.group(1)}';
  if (l.startsWith('passes reset ')) return 'Passes reset: ${w.substring(13)}';
  if (l.startsWith('site filter ')) return 'Site filter ${w.substring(12)}';
  return capitalized(w);
}

String hoursText(int h) => h % 24 == 0 ? '${h ~/ 24} day${h == 24 ? '' : 's'}' : '$h hour${h == 1 ? '' : 's'}';

String minutesText(int m) => m % 60 == 0 ? '${m ~/ 60} hour${m == 60 ? '' : 's'}' : '$m minutes';
