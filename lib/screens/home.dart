import 'dart:async';

import 'package:flutter/material.dart';

import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'pair.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  PaladinState? s;
  Timer? timer;
  int tab = 0;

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
      final next = await Paladin.state();
      if (mounted) setState(() => s = next);
    } catch (_) {
      // The last good state stays on screen; the next refresh tries again.
    }
  }

  /// Runs an action. On a child's phone, a loosening action asks for the parent PIN and tries again.
  Future<void> act(String method, [Map<String, Object?> args = const {}]) async {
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
    final warn = w.contains('remove')
        ? 'This removes Paladin from this phone for good.'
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

  @override
  Widget build(BuildContext context) {
    final st = s;
    final pal = Pal.of(context);
    final waiting = st?.requests.length ?? 0;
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
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield_rounded, color: blue),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            selectedIcon: Icon(Icons.tune_rounded, color: blue),
            label: 'Rules',
          ),
          const NavigationDestination(
            icon: Icon(Icons.apps_rounded),
            selectedIcon: Icon(Icons.apps_rounded, color: blue),
            label: 'Apps',
          ),
          NavigationDestination(
            icon: Badge(isLabelVisible: waiting > 0, label: Text('$waiting'), backgroundColor: blue, child: const Icon(Icons.schedule_rounded)),
            selectedIcon: Badge(
              isLabelVisible: waiting > 0,
              label: Text('$waiting'),
              backgroundColor: blue,
              child: const Icon(Icons.schedule_rounded, color: blue),
            ),
            label: 'Pending',
          ),
          const NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded),
            selectedIcon: Icon(Icons.more_horiz_rounded, color: blue),
            label: 'More',
          ),
        ],
      ),
      child: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [const Header(), const SizedBox(height: 16), if (st != null) ...sections(st)[tab]],
        ),
      ),
    );
  }

  /// The widgets of each tab: Home, Rules, Apps, Waiting, More.
  List<List<Widget>> sections(PaladinState st) {
    final wait = delayText(st.delayHours);
    final lock = st.child ? 'Looser changes need the parent PIN.' : 'Stricter changes apply right away. Looser ones wait $wait.';
    final needs = st.child ? 'Needs the parent PIN' : 'Waits $wait';
    final ready = st.requests.where((r) => r.isReady && !r.auto).length;
    final notOwner = [
      if (!st.owner)
        const PCard(
          title: 'Paladin is not in charge of this phone',
          note: 'It needs a one-time setup from a computer before it can block anything. See the setup guide.',
          children: [],
        ),
    ];
    final home = [
      ...notOwner,
      statusCard(st),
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
    final rules = [
      PCard(
        title: 'Rules',
        children: [
          SettingRow(
            title: 'Block new apps',
            note: 'Blocked until you allow them.',
            trailing: PSwitch(value: st.blockInstalls, onChanged: (v) => change('blockInstalls', v)),
          ),
          const Line(space: 14),
          SettingRow(
            title: 'Filter adult sites',
            note: 'Checked on this phone, offline.',
            trailing: PSwitch(value: st.dnsFilter, onChanged: (v) => change('dnsFilter', v)),
          ),
          const Line(space: 14),
          SettingRow(
            title: 'Passes per week',
            trailing: Counter(value: st.passesPerWeek, onChanged: (v) => change('passesPerWeek', v)),
          ),
          const Line(space: 14),
          LengthPicker(
            title: 'Pass length',
            note: 'How long a pass lasts.',
            value: st.passMinutes,
            units: const [('minutes', 1), ('hours', 60)],
            onSet: (m) => change('passMinutes', m),
          ),
          const Line(space: 14),
          WeekStartPicker(note: "When the week's passes come back.", value: st.weekStart, onSet: (v) => change('weekStart', v)),
          if (!st.child) ...[
            const Line(space: 14),
            LengthPicker(
              title: 'Time lock',
              note: 'How long looser changes wait first.',
              value: st.delayHours,
              units: const [('hours', 1), ('days', 24)],
              onSet: (h) => change('delayHours', h),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(Icons.schedule_rounded, size: 16, color: Pal.of(context).soft),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(lock, style: soft(context, 14))),
            ],
          ),
        ],
      ),
    ];
    final apps = [
      rulesCard(st),
      PCard(
        title: 'Protected apps',
        note: 'They can\'t have their data cleared, be force stopped or be uninstalled.',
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
              final app = await pickApp(context, exclude: {for (final a in st.protectedApps) a.pkg});
              if (app != null) change('protect', app.pkg);
            },
          ),
        ],
      ),
      PCard(
        title: 'Trusted apps',
        note: 'For apps you build or reinstall often. A reinstall signed with the same key passes at once; a fake with the same name still waits.',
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
      PCard(
        title: 'Blocked apps',
        note: st.child ? 'Allowing an app needs the parent PIN.' : 'Allowing an app waits $wait.',
        children: [
          if (st.blocked.isEmpty) Text('Nothing blocked.', style: soft(context, 15)),
          for (final (i, a) in st.blocked.indexed) ...[
            if (i > 0) const Line(),
            appRow(
              a,
              PButton('Allow', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('ask', {'pkg': a.pkg})),
              sub: 'Hidden until allowed',
            ),
          ],
        ],
      ),
    ];
    final waitingTab = [
      PCard(
        title: 'Pending changes',
        note: 'Changes that loosen Paladin wait out your time lock here.',
        children: [
          if (st.requests.isEmpty) Text('Nothing is waiting.', style: soft(context, 15)),
          for (final (i, r) in st.requests.indexed) ...[if (i > 0) const Line(), waitingRow(r)],
        ],
      ),
    ];
    final more = [
      PCard(
        title: 'Other devices',
        note: st.paired
            ? (st.peers > 0
                  ? 'Synced over Wi-Fi with ${st.peers} other device${st.peers == 1 ? '' : 's'}: passes and rules are shared.'
                  : 'Ready to sync. Pair a device to share passes and rules.')
            : 'Pair your computer or another phone to share passes and rules over your home Wi-Fi.',
        children: [
          for (final (i, d) in st.devices.indexed) ...[
            if (i > 0) const Line(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  IconTile(d.name.toLowerCase().contains('phone') ? Icons.smartphone_rounded : Icons.computer_rounded),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.name, style: ink(context, 17)),
                        Text(d.when, style: soft(context, 13.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (st.devices.isNotEmpty) const SizedBox(height: 12),
          PButton(
            'Pair a device',
            look: Look.secondary,
            height: 48,
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const PairScreen()));
              await refresh();
            },
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 0, 8),
        child: Text('More', style: soft(context, 14).copyWith(fontWeight: FontWeight.w600)),
      ),
      MoreList(rows: [('Pause Paladin', needs, () => act('pause')), ('Remove Paladin', needs, () => act('remove'))]),
    ];
    return [home, rules, apps, waitingTab, more];
  }

  /// The person's own rules: apps or sites whose unblocking waits longer than the time lock, or never.
  Widget rulesCard(PaladinState st) {
    final waiting = [for (final r in st.requests) r.what.toLowerCase()];
    return PCard(
      title: 'Your own rules',
      note: st.child
          ? 'Unblocking these waits longer, or never. A new or longer rule applies now; removing one needs the parent PIN.'
          : 'Unblocking these waits longer than the time lock, or never. A new or longer rule applies now; removing or shortening one waits as long as the rule (30 days at most).',
      children: [
        if (st.customRules.isEmpty) Text('No rules yet.', style: soft(context, 15)),
        for (final (i, r) in st.customRules.indexed) ...[
          if (i > 0) const Line(),
          Builder(
            builder: (context) {
              final leaving = waiting.contains('remove the rule for the ${r.kind} ${r.name}');
              final sub = leaving
                  ? 'Removal is waiting (see Pending)'
                  : r.never
                  ? 'Never unblocks'
                  : 'Unblocking waits ${ruleWait(r.hours)}';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    IconTile(r.kind == 'site' ? Icons.language_rounded : Icons.apps_rounded),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.kind == 'app' && r.name.isNotEmpty ? r.name[0].toUpperCase() + r.name.substring(1) : r.name, style: ink(context, 17)),
                          Text(sub, style: soft(context, 13.5)),
                        ],
                      ),
                    ),
                    if (!leaving)
                      IconButton(
                        tooltip: 'Remove rule',
                        onPressed: () => act('rule', {'name': r.key, 'wait': 'off'}),
                        icon: Icon(Icons.close_rounded, color: Pal.of(context).soft, size: 22),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 12),
        PButton(
          '+  Add a rule',
          look: Look.secondary,
          height: 48,
          onTap: () async {
            final rule = await addRule(context);
            if (rule != null) await act('rule', {'name': rule.$1, 'wait': rule.$2});
          },
        ),
      ],
    );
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
                    Text(requestTitle(r.what), style: ink(context, 17, FontWeight.w600)),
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
    final String title;
    final String note;
    if (st.paused) {
      title = 'Paused';
      note = 'Everything is off until you turn it back on.';
    } else if (!st.on) {
      title = 'Off for a pass';
      note = 'Everything comes back on ${waitText(st.passUntil)}.';
    } else if (st.problems.isNotEmpty) {
      // "On" only when it was checked just now; otherwise what isn't working and what happens next.
      title = 'On, but something needs you';
      note = st.problems.first;
    } else {
      title = 'Protection is on';
      note = st.child ? 'A pass needs the parent PIN.' : '${st.passesLeft} of ${st.passesPerWeek} passes left this week';
    }
    return PCard(
      padding: const EdgeInsets.all(22),
      children: [
        const Logo(height: 46),
        const SizedBox(height: 18),
        Text(title, style: ink(context, 28, FontWeight.w800).copyWith(letterSpacing: -0.4)),
        const SizedBox(height: 4),
        Text(note, style: soft(context, 15)),
        const SizedBox(height: 20),
        if (st.on && !st.paused)
          PButton('Start a ${st.passMinutes}-minute pass', onTap: () => act('pass'))
        else
          PButton('Turn everything back on', onTap: () => act('resume')),
      ],
    );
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
