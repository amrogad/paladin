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
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Header(),
              const SizedBox(height: 16),
              if (st != null) ...sections(st),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> sections(PaladinState st) {
    final lock = st.child ? 'Looser changes need the parent PIN.' : 'Looser changes wait ${delayText(st.delayHours)}. Stricter ones apply right away.';
    return [
      if (!st.owner)
        const Section(
          title: 'Paladin is not in charge of this phone',
          note: 'It needs a one-time setup from a computer before it can block anything. See the setup guide.',
          children: [],
        ),
      statusSection(st),
      Section(title: 'Rules', note: lock, children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Block new apps'),
          subtitle: const Text('New apps stay hidden until they are allowed.', style: TextStyle(color: soft)),
          value: st.blockInstalls,
          onChanged: (v) => change('blockInstalls', v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Filter adult sites'),
          subtitle: const Text('Every app on the phone goes through a family DNS filter.', style: TextStyle(color: soft)),
          value: st.dnsFilter,
          onChanged: (v) => change('dnsFilter', v),
        ),
        const SizedBox(height: 4),
        Row(children: [
          const Expanded(child: Text('Passes per week')),
          Counter(value: st.passesPerWeek, onChanged: (v) => change('passesPerWeek', v)),
        ]),
        const SizedBox(height: 4),
        const Text('Pass length'),
        const SizedBox(height: 6),
        Choices<int>(values: const [30, 60, 90, 120], selected: st.passMinutes, label: (m) => '$m min', onPick: (m) => change('passMinutes', m)),
        if (!st.child) ...[
          const SizedBox(height: 12),
          const Text('Time lock'),
          const SizedBox(height: 6),
          Choices<int>(values: const [1, 24, 72, 168], selected: st.delayHours, label: delayText, onPick: (h) => change('delayHours', h)),
        ],
      ]),
      Section(
        title: 'Protected apps',
        note: 'These can\'t have their data cleared, be force stopped or be uninstalled.',
        children: [
          for (final a in st.protectedApps)
            Row(children: [
              Expanded(child: Text(a.label)),
              IconButton(tooltip: 'Stop protecting', onPressed: () => change('unprotect', a.pkg), icon: const Icon(Icons.close, size: 18)),
            ]),
          TextButton.icon(
            onPressed: () async {
              final app = await pickApp(context, exclude: {for (final a in st.protectedApps) a.pkg});
              if (app != null) change('protect', app.pkg);
            },
            icon: const Icon(Icons.add),
            label: const Text('Protect an app'),
          ),
        ],
      ),
      Section(title: 'Blocked apps', note: 'Apps installed since Paladin started.', children: [
        if (st.blocked.isEmpty) const Text('Nothing blocked.', style: TextStyle(color: soft)),
        for (final a in st.blocked)
          Row(children: [
            Expanded(child: Text(a.label)),
            TextButton(onPressed: () => act('ask', {'pkg': a.pkg}), child: const Text('Allow')),
          ]),
      ]),
      Section(title: 'Waiting', note: 'Requests waiting out the time lock.', children: [
        if (st.requests.isEmpty) const Text('Nothing is waiting.', style: TextStyle(color: soft)),
        for (final r in st.requests)
          Row(children: [
            Expanded(child: Text('${r.what}  ·  ${r.isReady ? 'ready' : waitText(r.ready)}')),
            if (r.isReady && !r.auto) FilledButton(onPressed: () => act('go', {'id': r.id}), child: const Text('Do it')),
            TextButton(onPressed: () => act('cancel', {'id': r.id}), child: const Text('Cancel')),
          ]),
      ]),
      Section(
        title: 'Other devices',
        note: st.paired
            ? (st.peers > 0 ? 'Synced over Wi-Fi with ${st.peers} other device${st.peers == 1 ? '' : 's'}: passes and rules are shared.' : 'Ready to sync. Pair a device to share passes and rules.')
            : 'Pair your computer or another phone to share passes and rules over your home Wi-Fi.',
        children: [
          TextButton(
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const PairScreen()));
              refresh();
            },
            child: const Text('Pair a device'),
          ),
        ],
      ),
      Section(title: 'More', children: [
        TextButton(onPressed: () => act('pause'), child: const Text('Pause Paladin')),
        TextButton(onPressed: () => act('remove'), child: const Text('Remove Paladin from this phone')),
      ]),
    ];
  }

  Widget statusSection(PaladinState st) {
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
      note = st.child ? 'A pass needs the parent PIN.' : '${st.passesLeft} of ${st.passesPerWeek} passes left this week. They come back Saturday at 08:00.';
    }
    return Section(title: title, note: note, children: [
      if (st.on && !st.paused)
        FilledButton(onPressed: () => act('pass'), child: Text('Start a ${st.passMinutes}-minute pass'))
      else
        FilledButton(onPressed: () => act('resume'), child: const Text('Turn everything back on')),
    ]);
  }
}
