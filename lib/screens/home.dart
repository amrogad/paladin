import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'pair.dart';
import 'phone.dart';
import 'standard.dart';

class Home extends StatefulWidget {
  const Home({super.key, this.onReload, this.group});

  /// Runs when this phone's setup changes, so the app can show the setup tour again.
  final VoidCallback? onReload;

  /// A child's phone managed from here, by its group: the same screens, for that phone's rules.
  final String? group;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  PaladinState? s;
  Timer? timer;
  int tab = 0;

  /// Showing the other devices paired with this one instead of this phone's own Paladin.
  bool others = false;

  bool get managed => widget.group != null;

  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 30), (_) => refresh());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    try {
      final next = await Paladin.state(group: widget.group);
      if (mounted) setState(() => s = next);
    } catch (_) {
      // The last good state stays on screen; the next refresh tries again.
    }
  }

  /// On a child's phone's screens, an action changes that phone's rules, at once.
  Future<void> actFor(String method, Map<String, Object?> args) async {
    final (action, value) = switch (method) {
      'change' => (args['key'] == 'dnsFilter' ? 'siteFilter' : '${args['key']}', '${args['value']}'),
      'rule' => ('rule', '${args['name']} ${args['wait']}'),
      'ask' => ('allow', '${args['pkg']}'),
      _ => (method, ''),
    };
    String reply;
    try {
      reply = await Paladin.call('kid', {'group': widget.group, 'action': action, 'value': value});
    } catch (_) {
      reply = "That didn't work. Nothing was changed; try again.";
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reply)));
    await refresh();
  }

  /// Runs an action. On a child's phone, a loosening action asks for the parent PIN and tries again.
  Future<void> act(String method, [Map<String, Object?> args = const {}]) async {
    if (managed) return actFor(method, args);
    String reply;
    try {
      reply = await Paladin.call(method, args);
    } catch (_) {
      reply = "That didn't work. Nothing was changed; try again.";
    }
    if (reply.contains('parent PIN') && mounted) {
      final pin = await askPin(context);
      if (pin == null) return;
      reply = await Paladin.call(method, {...args, 'pin': pin});
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reply)));
    await refresh();
  }

  void change(String key, Object value) => act('change', {'key': key, 'value': '$value'});

  /// A ready Remove or Pause needs a second, deliberate yes.
  Future<void> goWithConfirm(Request r) async {
    final w = r.what.toLowerCase();
    final warn = w == 'remove paladin'
        ? 'This removes Paladin from this phone for good.${(s?.notes.isNotEmpty ?? false) ? ' Uninstalling it deletes your locked notes.' : ''}'
        : w.contains('pause')
        ? 'This switches everything off until you resume.'
        : null;
    if (warn != null) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Are you sure?'),
          content: Text(warn),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Yes, do it')),
          ],
        ),
      );
      if (yes != true) return;
    }
    await act('go', {'id': r.id});
  }

  /// Removing is only offered while paused, since the pause already waited the time lock. It still asks once.
  Future<void> removeWithConfirm() async {
    final notes = (s?.notes.isNotEmpty ?? false) ? ' Uninstalling it deletes your locked notes, so open any you still need first.' : '';
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Remove Paladin?'),
        content: Text('Paladin lets go of this phone now, and you can uninstall it.$notes'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Remove')),
        ],
      ),
    );
    if (yes == true) await act('remove');
  }

  Future<void> openPair(PaladinState st) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PairScreen(mode: st.child ? 'child' : (st.parent ? 'parent' : 'self'), pairOpen: st.pairOpen, delayMinutes: st.delayMinutes),
      ),
    );
    await refresh();
  }

  Future<void> openPhone(String id) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => PhoneScreen(id: id)));
    await refresh();
  }

  /// A child's phone opens the same screens as this phone's own Paladin, with that phone's rules.
  Future<void> openChild(String group) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => Home(group: group)));
    await refresh();
  }

  /// Every phone paired with this one: the owner's other phones, which share its rules, and the children's phones,
  /// each opening its own rules. On a parent's phone it's the whole app, since nothing is blocked there.
  Widget devicesPage(PaladinState st, {required bool parentOnly}) {
    final rows = <Widget>[
      for (final d in st.devices)
        PhoneRow(title: d.title, sub: ['Your phone', if (d.title != d.name) d.name, 'Shares your rules', d.when].join(' · '), onTap: () => openPhone(d.id)),
      for (final k in st.children)
        PhoneRow(
          title: k.phone.title,
          sub: ["Child's phone", if (k.phone.title != k.phone.name) k.phone.name, k.paused ? 'Paused' : k.phone.when].join(' · '),
          icon: Icons.child_care_rounded,
          onTap: () => openChild(k.group),
        ),
    ];
    return Backdrop(
      child: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const Header(),
            if (!parentOnly) ...[const SizedBox(height: 12), ModeSwitch(others: true, onChanged: (v) => setState(() => others = v))],
            const SizedBox(height: 16),
            PCard(
              title: parentOnly ? 'Other devices' : null,
              children: [
                if (rows.isEmpty) Text('None paired yet.', style: soft(context, 15)),
                for (final (i, r) in rows.indexed) ...[if (i > 0) const Line(), r],
                const SizedBox(height: 12),
                PButton('+  Pair a device', look: Look.secondary, height: 48, onTap: () => openPair(st)),
              ],
            ),
            if (parentOnly)
              MoreList(
                rows: [('Protect this device too', null, protectThisToo), ('Report a problem', null, report), ('Remove Paladin', null, removeWithConfirm)],
              ),
          ],
        ),
      ),
    );
  }

  /// Opens the issue forms on GitHub in the browser. Paladin sends nothing itself.
  Future<void> report() async {
    final opened = await Paladin.ask('openIssues');
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No browser opened it. Go to github.com/amrogad/paladin/issues.')));
    }
  }

  /// A parent's phone starts protecting itself too, through the setup tour.
  Future<void> protectThisToo() async {
    final reply = await Paladin.call('useForMyself');
    if (reply == 'ok') {
      widget.onReload?.call();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reply)));
    }
  }

  /// The top of a child's phone's screens: its name (renamable), its model and when it was last heard from.
  Widget childTop(PaladinState st) {
    final p = st.phone;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackLink(),
          const SizedBox(height: 8),
          PhoneTitle(
            title: p?.title ?? "Child's phone",
            sub: [if (p != null && p.title != p.name) p.name, heardText(st.heard)].join(' · '),
            onRename: renameChild,
          ),
        ],
      ),
    );
  }

  Future<void> renameChild() async {
    final p = s?.phone;
    if (p == null) return;
    final name = await askPhoneName(context, p);
    if (name == null) return;
    final reply = await Paladin.call('rename', {'id': p.id, 'name': name});
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reply)));
    await refresh();
  }

  Future<void> stopManaging() async {
    final who = s?.phone?.title ?? 'this phone';
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Stop managing $who?'),
        content: const Text('That phone keeps its rules. To manage it again, pair the two phones again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Stop')),
        ],
      ),
    );
    if (yes != true) return;
    final reply = await Paladin.call('unmanage', {'group': widget.group});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reply)));
    Navigator.pop(context);
  }

  Future<void> pauseChild() async {
    final who = s?.phone?.title ?? 'this phone';
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Pause $who?'),
        content: const Text('Everything is off on that phone until you turn it back on.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Pause')),
        ],
      ),
    );
    if (yes == true) await act('pause');
  }

  /// While paused: this phone stops protecting itself and stays a parent's phone for the children's phones.
  Future<void> stopProtecting() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Stop protecting this phone?'),
        content: const Text("Paladin lets go of this phone and leaves your other phones' rules. It keeps managing your children's phones."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Stop protecting')),
        ],
      ),
    );
    if (yes == true) await act('stopProtecting');
  }

  @override
  Widget build(BuildContext context) {
    final st = s;
    if (st != null && !managed && st.parent) return devicesPage(st, parentOnly: true);
    if (st != null && !managed && !st.child && others) return devicesPage(st, parentOnly: false);
    final pal = Pal.of(context);
    final waiting = st?.requests.length ?? 0;
    // A child's phone never waits, so its screens have no Pending tab.
    final shown = managed ? const [0, 1, 2, 4] : const [0, 1, 2, 3, 4];
    final switcher = st != null && !managed && !st.child;
    return Backdrop(
      bottom: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        backgroundColor: pal.card,
        indicatorColor: pal.chip,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          const NavigationDestination(
            icon: ImageIcon(AssetImage('assets/helmet.png')),
            selectedIcon: ImageIcon(AssetImage('assets/helmet.png')),
            label: 'Home',
          ),
          const NavigationDestination(icon: Icon(Icons.rule_rounded), selectedIcon: Icon(Icons.rule_rounded), label: 'Rules'),
          const NavigationDestination(icon: Icon(Icons.apps_rounded), selectedIcon: Icon(Icons.apps_rounded), label: 'Apps'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: waiting > 0,
              label: Text('$waiting'),
              backgroundColor: blue,
              textColor: Colors.white,
              child: const Icon(Icons.schedule_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: waiting > 0,
              label: Text('$waiting'),
              backgroundColor: blue,
              textColor: Colors.white,
              child: const Icon(Icons.schedule_rounded),
            ),
            label: 'Pending',
          ),
          const NavigationDestination(icon: Icon(Icons.more_horiz_rounded), selectedIcon: Icon(Icons.more_horiz_rounded), label: 'More'),
        ].indexed.where((d) => shown.contains(d.$1)).map((d) => d.$2).toList(),
      ),
      child: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            if (managed && st != null) childTop(st) else const Header(),
            if (switcher) ...[const SizedBox(height: 12), ModeSwitch(others: false, onChanged: (v) => setState(() => others = v))],
            const SizedBox(height: 16),
            if (st != null) ...sections(st)[shown[tab]],
          ],
        ),
      ),
    );
  }

  /// The widgets of each tab: Home, Rules, Apps, Waiting, More.
  List<List<Widget>> sections(PaladinState st) {
    final wait = delayText(st.delayMinutes);
    final needs = st.child ? 'Needs the parent PIN' : 'Waits $wait';
    final ready = st.requests.where((r) => r.isReady && !r.auto).length;
    final home = [
      statusCard(st),
      if (!managed)
        PCard(
          title: 'Pending changes',
          children: [
            Text(switch ((st.requests.length, ready)) {
              (0, _) => 'Nothing is waiting.',
              (final n, 0) => '$n change${n == 1 ? '' : 's'} counting down.',
              (final n, final r) => '$n change${n == 1 ? '' : 's'} waiting, $r ready now.',
            }, style: soft(context, 15)),
            if (st.requests.isNotEmpty) ...[
              const SizedBox(height: 14),
              PButton('See pending changes', look: Look.secondary, height: 48, onTap: () => setState(() => tab = 3)),
            ],
          ],
        ),
    ];
    final List<Widget> rules = [
      PCard(
        title: 'Blocking',
        children: [
          SettingRow(
            title: 'Block new apps',
            trailing: PSwitch(value: st.blockInstalls, onChanged: (v) => change('blockInstalls', v)),
          ),
          const Line(space: 12),
          SettingRow(
            title: 'Filter adult sites',
            trailing: PSwitch(value: st.dnsFilter, onChanged: (v) => change('dnsFilter', v)),
          ),
        ],
      ),
      ruleCard(st, apps: false),
      if (!st.child && !managed)
        PCard(
          title: 'Time lock',
          children: [
            ValueRow(
              title: 'Looser changes wait',
              value: wait,
              onTap: () async {
                final v = await editLength(context, 'Time lock', st.delayMinutes, lockUnits, note: 'Raising it applies now. Lowering it waits $wait.');
                if (v != null) change('delayMinutes', v);
              },
            ),
          ],
        ),
    ];
    final apps = [
      ruleCard(st, apps: true),
      PCard(
        title: 'Protected apps',
        note: managed ? "Can't be cleared, stopped or uninstalled on that phone." : 'Can\'t be cleared, stopped or uninstalled.',
        children: [
          for (final (i, a) in st.protectedApps.indexed) ...[
            if (i > 0) const Line(),
            appRow(
              a,
              IconButton(
                tooltip: 'Stop protecting',
                onPressed: () => change('unprotect', a.pkg),
                icon: const Icon(Icons.verified_user_rounded, color: blue, size: 22),
              ),
            ),
          ],
          const SizedBox(height: 12),
          PButton(
            '+  Protect an app',
            look: Look.secondary,
            height: 48,
            onTap: () async {
              final app = await pickApp(context, exclude: {for (final a in st.protectedApps) a.pkg}, from: managed ? st.apps : null);
              if (app != null) change('protect', app.pkg);
            },
          ),
        ],
      ),
      if (!managed)
        PCard(
          title: 'Trusted apps',
          note: 'Reinstalls from the same developer pass at once.',
          children: [
            for (final (i, a) in st.trusted.indexed) ...[
              if (i > 0) const Line(),
              appRow(
                a,
                IconButton(
                  tooltip: 'Stop trusting',
                  onPressed: () => act('untrust', {'pkg': a.pkg}),
                  icon: const Icon(Icons.key_rounded, color: blue, size: 22),
                ),
              ),
            ],
            const SizedBox(height: 12),
            PButton(
              '+  Trust an app',
              look: Look.secondary,
              height: 48,
              onTap: () async {
                final app = await pickApp(context, exclude: {for (final a in st.trusted) a.pkg}, title: 'Pick an app to trust');
                if (app != null) await act('trust', {'pkg': app.pkg});
              },
            ),
          ],
        ),
    ];
    final waitingTab = [
      PCard(
        title: 'Pending changes',
        children: [
          if (st.requests.isEmpty) Text('Nothing is waiting.', style: soft(context, 15)),
          for (final (i, r) in st.requests.indexed) ...[if (i > 0) const Line(), waitingRow(r)],
        ],
      ),
    ];
    final more = managed
        ? <Widget>[
            MoreList(rows: [('Rename', null, renameChild), ('Stop managing this phone', null, stopManaging)]),
          ]
        : [
            notesCard(st),
            if (st.child)
              PCard(
                title: "Parents' phones",
                children: [
                  for (final (i, d) in st.devices.indexed) ...[
                    if (i > 0) const Line(),
                    PhoneRow(title: d.title, sub: [if (d.title != d.name) d.name, d.when].join(' · '), onTap: () => openPhone(d.id)),
                  ],
                  if (st.devices.isNotEmpty) const SizedBox(height: 12),
                  PButton("Pair with a parent's phone", look: Look.secondary, height: 48, onTap: () => openPair(st)),
                ],
              ),
            MoreList(rows: [('Pause Paladin', needs, () => act('pause')), ('Report a problem', null, report)]),
          ];
    return [home, rules, apps, waitingTab, more];
  }

  /// Blocked apps (the person's app rules, then apps hidden here that no rule covers), or blocked sites and words.
  Widget ruleCard(PaladinState st, {required bool apps}) {
    final waiting = [for (final r in st.requests) r.what.toLowerCase()];
    final rules = [
      for (final r in st.customRules)
        if ((r.kind == 'app') == apps) r,
    ];
    final hidden = [
      if (apps)
        for (final a in st.blocked)
          if (!a.ruled) a,
    ];
    return PCard(
      title: apps ? 'Blocked apps' : 'Blocked sites and words',
      note: apps && managed && st.heard == null ? 'Its apps show here once it syncs over your home Wi-Fi.' : null,
      children: [
        if (rules.isEmpty && hidden.isEmpty) Text('Nothing yet.', style: soft(context, 15)),
        for (final (i, r) in rules.indexed) ...[if (i > 0) const Line(), ruleRow(r, waiting)],
        for (final (i, a) in hidden.indexed) ...[
          if (i > 0 || rules.isNotEmpty) const Line(),
          appRow(
            a,
            unblockButton(() => act('ask', {'pkg': a.pkg})),
            sub: managed
                ? null
                : [if (a.browser) 'Browser', st.child ? 'Unblocking needs the parent PIN' : 'Unblocking waits ${delayText(st.delayMinutes)}'].join(' · '),
          ),
        ],
        const SizedBox(height: 12),
        PButton(
          apps ? '+  Block an app' : '+  Block a site or word',
          look: Look.secondary,
          height: 48,
          onTap: () async {
            final rule = await addRule(
              context,
              kinds: apps ? const ['app'] : const ['site', 'word'],
              child: managed ? (st.phone?.title ?? 'this phone') : null,
              apps: managed ? st.apps : null,
            );
            if (rule != null) await act('rule', {'name': rule.$1, 'wait': rule.$2});
          },
        ),
      ],
    );
  }

  /// One of the person's rules, with its wait and an X to take it off (which waits as long as the rule).
  Widget ruleRow(Rule r, List<String> waiting) {
    final leaving = waiting.contains('remove the rule for the ${r.kind} ${r.name}');
    final sub = leaving
        ? 'Removal pending'
        : managed
        ? null
        : s?.child == true
        ? 'Unblocking needs the parent PIN'
        : 'Unblocking waits ${delayText(max(min(r.hours, ruleMaxHours) * 60, s?.delayMinutes ?? 0))}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          IconTile(switch (r.kind) {
            'site' => Icons.language_rounded,
            'word' => Icons.text_fields_rounded,
            _ => appIcon(App(r.name, r.title)),
          }),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: ink(context, 17)),
                if (sub != null) Text(sub, style: soft(context, 13.5)),
              ],
            ),
          ),
          if (!leaving) unblockButton(() => act('rule', {'name': r.key, 'wait': 'off'})),
        ],
      ),
    );
  }

  Widget unblockButton(VoidCallback onTap) => PButton('Unblock', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: onTap);

  /// A pending change names an app rule by its package when the app was picked from the list; this shows its name.
  String named(String what) {
    for (final r in s?.customRules ?? const <Rule>[]) {
      if (r.label != null) what = what.replaceAll('app ${r.name}', 'app ${r.label}');
    }
    return what;
  }

  /// Locked notes: texts sealed away, each readable only after its own wait.
  Widget notesCard(PaladinState st) {
    return PCard(
      title: 'Locked notes',
      note: 'Read only after a wait you pick.',
      children: [
        if (st.notesBroken) ...[
          Text('Your locked notes can\'t be read right now. Nothing was deleted; reopen Paladin to try again.', style: ink(context, 15)),
          const SizedBox(height: 12),
        ],
        for (final (i, n) in st.notes.indexed) ...[
          if (i > 0) const Line(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                IconTile(n.state == 'open' ? Icons.lock_open_rounded : Icons.lock_rounded),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.title, style: ink(context, 17)),
                      Text(switch (n.state) {
                        'waiting' => 'Opens ${waitText(n.until)}',
                        'open' => 'Open for ${waitText(n.until).replaceFirst('in ', '')}',
                        _ => 'Locked · waits ${ruleWait(n.hours)}',
                      }, style: soft(context, 13.5)),
                    ],
                  ),
                ),
                if (n.state == 'open')
                  PButton('Show', height: 44, wide: false, radius: 12, size: 15, onTap: () => showNote(n))
                else if (n.state == 'sealed')
                  PButton('Ask', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('noteAsk', {'id': n.id}))
                else
                  // Stops the wait; the note stays locked.
                  PButton('Cancel', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('noteClose', {'id': n.id})),
                IconButton(
                  tooltip: 'Delete note',
                  onPressed: () => deleteNote(n),
                  icon: Icon(Icons.close_rounded, color: Pal.of(context).soft, size: 22),
                ),
              ],
            ),
          ),
        ],
        if (st.notes.isNotEmpty) const SizedBox(height: 12),
        PButton(
          '+  Lock a note',
          look: Look.secondary,
          height: 48,
          onTap: () async {
            // Nothing typed into the lock sheet shows up in screenshots or screen recordings.
            await Paladin.call('secure', {'on': true});
            final (String, String, int)? n;
            try {
              if (!mounted) return;
              n = await sealNote(context);
            } finally {
              await Paladin.call('secure', {'on': false});
            }
            if (n != null) await act('noteSeal', {'title': n.$1, 'text': n.$2, 'hours': n.$3});
          },
        ),
      ],
    );
  }

  Future<void> deleteNote(LockedNote n) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Delete "${n.title}"?'),
        content: const Text('It\'s gone for good, and nobody can read it after. Keep a paper copy of anything you can\'t lose.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) await act('noteDelete', {'id': n.id});
  }

  /// Shows an open note. Screenshots and screen recording show nothing while it's on screen.
  Future<void> showNote(LockedNote n) async {
    String text;
    try {
      text = await Paladin.call('noteText', {'id': n.id});
    } catch (_) {
      text = '';
    }
    if (!mounted) return;
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('That note is locked again.')));
      await refresh();
      return;
    }
    await Paladin.call('secure', {'on': true});
    bool? again;
    var copied = false;
    try {
      if (!mounted) return;
      final pal = Pal.of(context);
      again = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: pal.card,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (c) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 28 + bottomInset(c)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n.title, style: ink(c, 22, FontWeight.w800)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: pal.chip, borderRadius: BorderRadius.circular(12)),
                child: Text(text, style: ink(c, 17)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: StatefulBuilder(
                      builder: (c2, set) => PButton(
                        copied ? 'Copied' : 'Copy',
                        look: Look.secondary,
                        height: 48,
                        onTap: () async {
                          // Marked as sensitive, so the keyboard's clipboard history and previews don't keep it.
                          await Paladin.call('copySecret', {'text': text});
                          set(() => copied = true);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: PButton('Lock it again', height: 48, onTap: () => Navigator.pop(c, true))),
                ],
              ),
            ],
          ),
        ),
      );
    } finally {
      await Paladin.call('secure', {'on': false});
    }
    if (again == true) {
      if (copied) await Paladin.call('clearSecret');
      await act('noteClose', {'id': n.id});
    }
  }

  Widget appRow(App a, Widget trailing, {String? sub}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        IconTile(appIcon(a)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.label, style: ink(context, 17)),
              if (sub != null) Text(sub, style: soft(context, 13.5)),
            ],
          ),
        ),
        trailing,
      ],
    ),
  );

  Widget waitingRow(Request r) {
    final progress = r.progress;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(requestTitle(named(r.what)), style: ink(context, 17, FontWeight.w600)),
                    const SizedBox(height: 2),
                    if (r.isReady)
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(color: blue, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text('Ready now', style: ink(context, 14)),
                        ],
                      )
                    else
                      Text('${waitText(r.ready).replaceFirst('in ', '')} left', style: soft(context, 14)),
                  ],
                ),
              ),
              if (r.isReady && !r.auto) ...[
                PButton('Do it', height: 44, wide: false, radius: 12, size: 15, onTap: () => goWithConfirm(r)),
                const SizedBox(width: 4),
              ],
              PButton('Cancel', look: Look.plain, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('cancel', {'id': r.id})),
            ],
          ),
          if (!r.isReady && progress != null) ...[const SizedBox(height: 12), Progress(value: progress)],
        ],
      ),
    );
  }

  Widget statusCard(PaladinState st) {
    if (managed) return childStatus(st);
    final String title;
    final String note;
    if (st.paused) {
      title = 'Paused';
      note = 'Everything is off until you turn it back on.';
    } else if (!st.on) {
      // A pass started on an older version runs to its end.
      title = 'Off for a pass';
      note = 'Everything comes back on ${waitText(st.passUntil)}.';
    } else if (st.problems.isNotEmpty) {
      // "On" only when it was checked just now; otherwise what isn't working and what happens next.
      title = 'On, but something needs you';
      note = st.problems.first;
    } else {
      title = 'Protection is on';
      note = st.child ? 'Loosening needs the parent PIN.' : 'Looser changes wait ${delayText(st.delayMinutes)}.';
    }
    return PCard(
      padding: const EdgeInsets.all(22),
      children: [
        const Logo(height: 46),
        const SizedBox(height: 18),
        Text(title, style: ink(context, 28, FontWeight.w800).copyWith(letterSpacing: -0.4)),
        const SizedBox(height: 4),
        Text(note, style: soft(context, 15)),
        if (st.paused) ...[
          const SizedBox(height: 20),
          PButton('Turn everything back on', onTap: () => act('resume')),
          const SizedBox(height: 10),
          if (!st.child && st.children.isNotEmpty) ...[
            PButton('Stop protecting this phone', look: Look.secondary, onTap: stopProtecting),
            const SizedBox(height: 10),
          ],
          PButton('Remove Paladin', look: Look.secondary, onTap: removeWithConfirm),
        ] else if (st.on && st.shieldOff) ...[
          const SizedBox(height: 20),
          PButton('Turn on the site filter', onTap: () => turnOnFilter(standard: !st.owner)),
        ] else if (st.on && st.protectionOff) ...[
          const SizedBox(height: 20),
          PButton(
            'Turn on uninstall protection',
            onTap: () async {
              await Paladin.ask('allowProtection');
              await refresh();
            },
          ),
        ],
      ],
    );
  }

  /// A child's phone, seen from here: on or paused, what isn't working on it, and the switch between the two.
  Widget childStatus(PaladinState st) {
    final (title, note) = st.paused
        ? ('Paused', 'Everything is off on that phone until you turn it back on.')
        : st.problems.isNotEmpty
        ? ('On, but something needs you', st.problems.first)
        : st.heard == null
        ? ('Protection is on', 'Not heard from yet. Its apps show here once it syncs over your home Wi-Fi.')
        : ('Protection is on', 'Changes you make here apply at once.');
    return PCard(
      padding: const EdgeInsets.all(22),
      children: [
        const Logo(height: 46),
        const SizedBox(height: 18),
        Text(title, style: ink(context, 28, FontWeight.w800).copyWith(letterSpacing: -0.4)),
        const SizedBox(height: 4),
        Text(note, style: soft(context, 15)),
        const SizedBox(height: 20),
        if (st.paused) PButton('Turn everything back on', onTap: () => act('resume')) else PButton('Pause this phone', look: Look.secondary, onTap: pauseChild),
      ],
    );
  }

  /// Says what the filter reads before sending anyone to Android's setting, as on the setup page.
  Future<void> turnOnFilter({required bool standard}) async {
    final yes = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Pal.of(context).card,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset(c)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Turn on the site filter', style: ink(c, 22, FontWeight.w800)),
            ...shieldDisclosure(c, standard: standard),
            const SizedBox(height: 24),
            PButton('Agree and turn on', onTap: () => Navigator.pop(c, true)),
            const SizedBox(height: 4),
            PButton('Not now', look: Look.plain, onTap: () => Navigator.pop(c, false)),
          ],
        ),
      ),
    );
    if (yes == true) await Paladin.ask('openShield');
  }
}

/// A line icon that roughly matches what the app is, for the app lists.
IconData appIcon(App a) {
  final name = '${a.pkg} ${a.label}'.toLowerCase();
  if (['browser', 'chrome', 'firefox', 'quetta', 'emmx', 'brave'].any(name.contains)) return Icons.language_rounded;
  if (['video', 'youtube', 'player', 'tube'].any(name.contains)) return Icons.play_circle_outline_rounded;
  if (['chat', 'messenger', 'whatsapp', 'telegram', 'reddit', 'continuum'].any(name.contains)) return Icons.chat_bubble_outline_rounded;
  return Icons.apps_rounded;
}
