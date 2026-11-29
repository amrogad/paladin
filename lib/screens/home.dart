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
    final wait = delayText(st.delayMinutes);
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
      PCard(
        title: 'Passes',
        children: [
          SettingRow(
            title: 'Per week',
            trailing: Counter(value: st.passesPerWeek, onChanged: (v) => change('passesPerWeek', v)),
          ),
          const Line(space: 12),
          ValueRow(
            title: 'Length',
            value: lengthText(st.passMinutes, minutesUnits),
            onTap: () async {
              final v = await editLength(context, 'Pass length', st.passMinutes, minutesUnits);
              if (v != null) change('passMinutes', v);
            },
          ),
          const Line(space: 12),
          ValueRow(
            title: 'Resets',
            value: weekStartText(st.weekStart),
            onTap: () async {
              final v = await editWeekStart(context, st.weekStart);
              if (v != null) change('weekStart', v);
            },
          ),
        ],
      ),
      if (!st.child)
        PCard(
          title: 'Time lock',
          note: 'Stricter changes apply now. Looser ones wait.',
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
      rulesCard(st),
      PCard(
        title: 'Protected apps',
        note: 'Can\'t be cleared, stopped or uninstalled.',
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
      PCard(
        title: 'Blocked apps',
        note: st.child ? 'Allowing one needs the parent PIN.' : 'Allowing one waits $wait.',
        children: [
          if (st.blocked.isEmpty) Text('Nothing blocked.', style: soft(context, 15)),
          for (final (i, a) in st.blocked.indexed) ...[
            if (i > 0) const Line(),
            appRow(a, PButton('Allow', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('ask', {'pkg': a.pkg}))),
          ],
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
    final more = [
      notesCard(st),
      PCard(
        title: 'Other phones',
        note: st.paired
            ? (st.peers > 0 ? 'Synced over Wi-Fi.' : 'Ready to sync.')
            : "Pair another phone (yours, or your child's) to share rules and passes over Wi-Fi.",
        children: [
          for (final (i, d) in st.devices.indexed) ...[
            if (i > 0) const Line(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const IconTile(Icons.smartphone_rounded),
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
            'Pair a phone',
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
          ? 'Removing one needs the parent PIN. Passes lift your rules; tap the lock icon on one to keep it blocked in passes too.'
          : 'Removing one waits as long as the rule. Passes lift your rules; tap the lock icon on one to keep it blocked in passes too.',
      children: [
        if (st.customRules.isEmpty) Text('No rules yet.', style: soft(context, 15)),
        for (final (i, r) in st.customRules.indexed) ...[
          if (i > 0) const Line(),
          Builder(
            builder: (context) {
              final leaving = waiting.contains('remove the rule for the ${r.kind} ${r.name}');
              final lifting = waiting.contains('passes lift the rule for the ${r.kind} ${r.name}');
              final sub = [
                leaving
                    ? 'Removal pending'
                    : r.never
                    ? 'Never unblocks'
                    : 'Waits ${ruleWait(r.hours)}',
                if (r.keep) lifting ? 'blocked in passes until Pending ends' : 'blocked in passes too',
              ].join(' · ');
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
                          Text(r.kind == 'app' ? capitalized(r.name) : r.name, style: ink(context, 17)),
                          Text(sub, style: soft(context, 13.5)),
                        ],
                      ),
                    ),
                    if (!leaving && !lifting)
                      IconButton(
                        tooltip: r.keep ? 'Let passes lift this rule' : 'Block in passes too',
                        onPressed: () => keepInPasses(r),
                        icon: Icon(r.keep ? Icons.lock_clock_rounded : Icons.lock_clock_outlined, color: r.keep ? blue : Pal.of(context).soft, size: 22),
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

  /// Keeping a rule in passes applies now; letting passes lift it again waits like removing it, so it asks first.
  Future<void> keepInPasses(Rule r) async {
    final name = r.kind == 'app' ? capitalized(r.name) : r.name;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(r.keep ? 'Let passes lift $name?' : 'Block $name in passes too?'),
        content: Text(
          r.keep
              ? 'This waits as long as removing the rule. Until then, $name stays blocked during passes.'
              : '$name stays blocked during passes, like the rest of the week. This applies now. Undoing it later waits as long as removing the rule.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(r.keep ? 'Ask' : 'Block in passes')),
        ],
      ),
    );
    if (yes == true) await act('keep', {'name': r.key, 'on': !r.keep});
  }

  /// Locked notes: texts sealed away, each readable only after its own wait. Passes never open one.
  Widget notesCard(PaladinState st) {
    return PCard(
      title: 'Locked notes',
      note: 'Lock away a text, like a password. To read it, tap Ask and wait the time you picked. It then stays open for a day. Passes never open it.',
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
