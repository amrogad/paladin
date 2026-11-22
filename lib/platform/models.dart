class Offer {
  const Offer(this.name, this.ip, this.port);
  final String name;
  final String ip;
  final int port;
}

class App {
  const App(this.pkg, this.label);
  final String pkg;
  final String label;
}

/// One of the person's own rules: an app or site whose unblocking waits [hours] (never at [ruleNever]).
class Rule {
  const Rule(this.kind, this.name, this.hours);
  final String kind;
  final String name;
  final int hours;
  String get key => '$kind:$name';
  bool get never => hours >= ruleNever;
}

const ruleNever = 100000;

/// "7 days", "36 hours", "never".
String ruleWait(int hours) => switch (hours) {
  >= ruleNever => 'never',
  24 => '1 day',
  1 => '1 hour',
  _ when hours % 24 == 0 => '${hours ~/ 24} days',
  _ => '$hours hours',
};

class Device {
  const Device(this.name, this.ago);
  final String name;

  /// Seconds since the last sync, or null when it hasn't synced since the app started.
  final int? ago;

  String get when => switch (ago) {
    null => 'Not synced since Paladin started',
    < 90 => 'Synced just now',
    < 3600 => 'Synced ${ago! ~/ 60} min ago',
    _ => 'Synced ${ago! ~/ 3600} h ago',
  };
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
  bool get setupDone => _m['setupDone'] == true;
  bool get child => _m['mode'] == 'child';
  bool get on => _m['on'] == true;
  bool get paused => _m['paused'] == true;
  int get passUntil => _m['passUntil'] as int? ?? 0;
  int get passesLeft => _m['passesLeft'] as int? ?? 0;
  Map<String, dynamic> get rules => Map<String, dynamic>.from(_m['rules'] as Map<dynamic, dynamic>);
  bool get blockInstalls => rules['blockInstalls'] == true;
  bool get dnsFilter => rules['dnsFilter'] == true;
  int get passesPerWeek => rules['passesPerWeek'] as int;
  int get passMinutes => rules['passMinutes'] as int;
  int get delayHours => rules['delayHours'] as int;
  int get weekStart => rules['weekStart'] as int? ?? 24;
  List<App> get protectedApps => [for (final a in _m['protected'] as List) App(a['pkg'] as String, a['label'] as String)];
  List<App> get trusted => [for (final a in (_m['trusted'] as List? ?? const [])) App(a['pkg'] as String, a['label'] as String)];
  List<App> get blocked => [for (final a in _m['blocked'] as List) App(a['pkg'] as String, a['label'] as String)];
  List<Rule> get customRules => [
    for (final r in (_m['customRules'] as List? ?? const [])) Rule(r['kind'] as String, r['name'] as String, (r['hours'] as num).toInt()),
  ];
  List<Request> get requests => [
    for (final r in _m['requests'] as List) Request('${r['id']}', r['what'] as String, r['ready'] as int, r['auto'] == true, r['created'] as int? ?? 0),
  ];
  bool get paired => _m['paired'] == true;
  List<Device> get devices => [for (final d in (_m['devices'] as List? ?? const [])) Device(d['name'] as String? ?? 'Another device', d['ago'] as int?)];
  int get peers => _m['peers'] as int? ?? 0;
}

String waitText(int readyMs) {
  final left = Duration(milliseconds: readyMs - DateTime.now().millisecondsSinceEpoch);
  if (left.isNegative) return 'now';
  if (left.inDays > 0) return 'in ${left.inDays}d ${left.inHours % 24}h';
  if (left.inHours > 0) return 'in ${left.inHours}h ${left.inMinutes % 60}m';
  return 'in ${left.inMinutes + 1}m';
}

String delayText(int hours) => switch (hours) {
  1 => '1 hour',
  < 24 => '$hours hours',
  24 => '24 hours',
  _ when hours % 24 == 0 => '${hours ~/ 24} days',
  _ => '$hours hours',
};

/// A short title for a waiting change, like "Passes" or "Time lock".
String requestTitle(String what) {
  final w = what.toLowerCase();
  if (w.contains('pass-minutes') || w.startsWith('passes of') || w.contains('pass length')) return 'Passes';
  if (w.contains('passes-per-week') || w.endsWith('passes a week')) return 'Passes per week';
  if (w.contains('delay-hours') || w.endsWith('time lock')) return 'Time lock';
  return what;
}
