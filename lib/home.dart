import 'dart:async';

import 'package:flutter/material.dart';

import 'pair.dart';
import 'paladin.dart';
import 'widgets.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  PaladinState? s;
  Timer? timer;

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
    final next = await Paladin.state();
    if (mounted) setState(() => s = next);
  }

  /// Runs an action. On a child's phone, a loosening action asks for the parent PIN and tries again.
  Future<void> act(String method, [Map<String, Object?> args = const {}]) async {
    var reply = await Paladin.call(method, args);
    if (reply.contains('parent PIN') && mounted) {
      final pin = await askPin(context);
      if (pin == null) return;
      reply = await Paladin.call(method, {...args, 'pin': pin});
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reply)));
    await refresh();
  }

  void change(String key, Object value) => act('change', {'key': key, 'value': '$value'});

  @override
  Widget build(BuildContext context) {
    final st = s;
    return Backdrop(
      child: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const Header(),
            const SizedBox(height: 16),
            if (st != null) ...sections(st),
          ],
        ),
      ),
    );
  }

  List<Widget> sections(PaladinState st) {
    final wait = delayText(st.delayHours);
    final lock = st.child ? 'Looser changes need the parent PIN.' : 'Stricter changes apply right away. Looser ones wait $wait.';
    final needs = st.child ? 'Needs the parent PIN' : 'Waits $wait';
    return [
      if (!st.owner)
        const PCard(
          title: 'Paladin is not in charge of this phone',
          note: 'It needs a one-time setup from a computer before it can block anything. See the setup guide.',
          children: [],
        ),
      statusCard(st),
      PCard(title: 'Rules', children: [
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
        Text('Pass length', style: ink(context, 17, FontWeight.w600)),
        const SizedBox(height: 10),
        Choices<int>(values: const [30, 60, 90, 120], selected: st.passMinutes, label: (m) => '$m min', onPick: (m) => change('passMinutes', m)),
        if (!st.child) ...[
          const SizedBox(height: 18),
          Text('Time lock', style: ink(context, 17, FontWeight.w600)),
          const SizedBox(height: 10),
          Choices<int>(values: const [1, 24, 72, 168], selected: st.delayHours, label: delayText, onPick: (h) => change('delayHours', h)),
        ],
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Icon(Icons.schedule_rounded, size: 16, color: Pal.of(context).soft)),
          const SizedBox(width: 8),
          Expanded(child: Text(lock, style: soft(context, 14))),
        ]),
      ]),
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
          PButton('+  Protect an app', look: Look.secondary, height: 48, onTap: () async {
            final app = await pickApp(context, exclude: {for (final a in st.protectedApps) a.pkg});
            if (app != null) change('protect', app.pkg);
          }),
        ],
      ),
      PCard(title: 'Blocked apps', note: st.child ? 'Allowing an app needs the parent PIN.' : 'Allowing an app waits $wait.', children: [
        if (st.blocked.isEmpty) Text('Nothing blocked.', style: soft(context, 15)),
        for (final (i, a) in st.blocked.indexed) ...[
          if (i > 0) const Line(),
          appRow(
            a,
            PButton('Allow', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('ask', {'pkg': a.pkg})),
            sub: 'Hidden until allowed',
          ),
        ],
      ]),
      PCard(title: 'Waiting', note: 'Looser changes count down here.', children: [
        if (st.requests.isEmpty) Text('Nothing is waiting.', style: soft(context, 15)),
        for (final (i, r) in st.requests.indexed) ...[
          if (i > 0) const Line(),
          waitingRow(r),
        ],
      ]),
      PCard(
        title: 'Other devices',
        note: st.paired
            ? (st.peers > 0
                ? 'Synced over Wi-Fi with ${st.peers} other device${st.peers == 1 ? '' : 's'}: passes and rules are shared.'
                : 'Ready to sync. Pair a device to share passes and rules.')
            : 'Pair your computer or another phone to share passes and rules over your home Wi-Fi.',
        children: [
          PButton('Pair a device', look: Look.secondary, height: 48, onTap: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const PairScreen()));
            refresh();
          }),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 0, 8),
        child: Text('More', style: soft(context, 14).copyWith(fontWeight: FontWeight.w600)),
      ),
      MoreList(rows: [
        ('Pause Paladin', needs, () => act('pause')),
        ('Remove Paladin', needs, () => act('remove')),
      ]),
      const SizedBox(height: 28),
      const Footer(),
    ];
  }

  Widget appRow(App a, Widget trailing, {String? sub}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          IconTile(appIcon(a)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.label, style: ink(context, 17)),
              if (sub != null) Text(sub, style: soft(context, 13.5)),
            ]),
          ),
          trailing,
        ]),
      );

  Widget waitingRow(Request r) {
    final progress = r.progress;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.what, style: ink(context, 17, FontWeight.w600)),
              const SizedBox(height: 2),
              if (r.isReady)
                Row(children: [
                  Container(width: 7, height: 7, decoration: const BoxDecoration(color: blue, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text('Ready now', style: ink(context, 14)),
                ])
              else
                Text('${waitText(r.ready).replaceFirst('in ', '')} left', style: soft(context, 14)),
            ]),
          ),
          if (r.isReady && !r.auto) ...[
            PButton('Do it', height: 44, wide: false, radius: 12, size: 15, onTap: () => act('go', {'id': r.id})),
            const SizedBox(width: 4),
          ],
          PButton('Cancel', look: Look.plain, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('cancel', {'id': r.id})),
        ]),
        if (!r.isReady && progress != null) ...[const SizedBox(height: 12), Progress(value: progress)],
      ]),
    );
  }

  Widget statusCard(PaladinState st) {
    final String title;
    final String note;
    if (st.paused) {
      title = 'Paused';
      note = 'Everything is off until you turn it back on.';
    } else if (!st.on) {
      title = 'Pass running';
      note = 'Everything is off ${waitText(st.passUntil).replaceFirst('in', 'for another')}.';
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
