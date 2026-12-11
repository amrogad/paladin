import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'dns.dart';
import 'help.dart';
import 'intro.dart';
import 'pair.dart';
import 'phone.dart';
import 'standard.dart';
import 'tier.dart';

class Home extends StatefulWidget {
  const Home({super.key, this.onReload, this.group});

  /// Runs when this phone's setup changes, so the app can show the setup tour again.
  final VoidCallback? onReload;

  /// A child's phone managed from here, by its group: the same screens, for that phone's rules.
  final String? group;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  PaladinState? s;
  Timer? timer;

  /// The tab on screen, by what it is: 0 Home, 1 Rules, 2 Apps, 3 Pending, 4 More.
  int section = 0;

  /// Showing the other devices paired with this one instead of this phone's own Paladin.
  bool others = false;

  bool get managed => widget.group != null;

  AppLocalizations get l => context.l;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
    timer = Timer.periodic(const Duration(seconds: 30), (_) => refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    super.dispose();
  }

  // Back from Android's settings (Private DNS, the guard, uninstall protection): show what changed now.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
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
      reply = l.didntWork;
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said(l, reply))));
    await refresh();
  }

  /// Runs an action. On a child's phone, a loosening action asks for the parent PIN and tries again.
  /// Strong: which of the browsers that take Paladin's settings opens links. Any of them is as strict as the
  /// others, so it changes at once.
  Future<void> pickBrowser() async {
    final (list, current) = await Paladin.browsers();
    if (!mounted) return;
    final app = await pickApp(context, from: list, exclude: {?current}, title: l.yourBrowser);
    if (app != null) await act('setBrowser', {'pkg': app.pkg});
  }

  Future<void> act(String method, [Map<String, Object?> args = const {}]) async {
    if (managed) return actFor(method, args);
    String reply;
    try {
      reply = await Paladin.call(method, args);
    } catch (_) {
      reply = l.didntWork;
    }
    if (reply.contains('parent PIN') && mounted) {
      final pin = await askPin(context);
      if (pin == null) return;
      reply = await Paladin.call(method, {...args, 'pin': pin});
      if (reply.contains('parent PIN') && mounted) reply = l.wrongPin;
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said(l, reply))));
    await refresh();
  }

  void snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void change(String key, Object value) => act('change', {'key': key, 'value': '$value'});

  /// A ready Remove or Pause needs a second, deliberate yes.
  Future<void> goWithConfirm(Request r) async {
    final w = r.what.toLowerCase();
    final warn = w == 'remove paladin'
        ? ((s?.notes.isNotEmpty ?? false) ? l.warnRemoveNotes : l.warnRemove)
        : w.contains('pause')
        ? l.warnPause
        : null;
    if (warn != null) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.areYouSure),
          content: Text(warn),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.notNow)),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.yesDoIt)),
          ],
        ),
      );
      if (yes != true) return;
    }
    await act('go', {'id': r.id});
  }

  /// Removing is only offered while paused, since the pause already waited the time lock. It still asks once.
  Future<void> removeWithConfirm() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.removeTitle),
        content: Text((s?.notes.isNotEmpty ?? false) ? l.removeBodyNotes : l.removeBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.notNow)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.remove)),
        ],
      ),
    );
    if (yes == true) await act('remove');
  }

  /// [purpose]: 'child' to add a child's phone, 'own' for another of the owner's phones, 'parent' on a child's phone.
  Future<void> openPair(String purpose, PaladinState st) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PairScreen(purpose: purpose, pairOpen: st.pairOpen, delayMinutes: st.delayMinutes),
      ),
    );
    await refresh();
  }

  Future<void> openScreen(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    await refresh();
  }

  /// The tour's pages again, from More.
  Future<void> openTour() async {
    await Navigator.push(context, MaterialPageRoute(builder: (c) => Intro(onDone: () => Navigator.pop(c))));
    await refresh();
  }

  Future<void> setTourAtStart(bool on) async {
    await Paladin.call('tourAtStart', {'on': on});
    await refresh();
  }

  /// Help, the tour, the tour at startup and Report a problem: the same rows on every phone.
  List<MoreRow> helpRows(PaladinState st) => [
    MoreRow(l.help, onTap: () => openScreen(const HelpScreen())),
    MoreRow(l.showTour, onTap: openTour),
    MoreRow(
      l.tourAtStart,
      onTap: () => setTourAtStart(!st.tourAtStart),
      trailing: PSwitch(value: st.tourAtStart, onChanged: setTourAtStart),
    ),
    MoreRow(l.reportProblem, onTap: report),
  ];

  /// A child's phone: the current PIN, then the new one twice.
  Future<void> changePin() async {
    final current = await askPin(context);
    if (current == null || !mounted) return;
    if (await Paladin.call('checkPin', {'pin': current}) != 'ok') {
      if (mounted) snack(l.wrongPin);
      return;
    }
    if (!mounted) return;
    final next = await askPin(context, title: l.newPinTitle, note: l.setPinNote, setting: true);
    if (next == null || !mounted) return;
    final again = await askPin(context, title: l.samePinAgain, note: l.setPinNote, setting: true);
    if (again == null || !mounted) return;
    if (again != next) {
      snack(l.pinsDidntMatchNothing);
      return;
    }
    final reply = await Paladin.call('changePin', {'pin': current, 'newPin': next});
    if (mounted) snack(said(l, reply));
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
  /// Another phone shares this one's rules, or a child's phone is managed from here.
  bool paired(PaladinState st) => st.devices.isNotEmpty || st.children.isNotEmpty;

  Widget devicesPage(PaladinState st, {required bool parentOnly}) {
    final rows = <Widget>[
      for (final d in st.devices)
        PhoneRow(
          title: d.title,
          sub: [l.yourPhone, if (d.title != d.name) d.name, l.sharesYourRules, syncedText(l, d.ago)].join(' · '),
          onTap: () => openPhone(d.id),
        ),
      for (final k in st.children)
        PhoneRow(
          title: k.phone.title,
          sub: [l.childsPhone, if (k.phone.title != k.phone.name) k.phone.name, k.paused ? l.paused : syncedText(l, k.phone.ago)].join(' · '),
          icon: Icons.child_care_rounded,
          onTap: () => openChild(k.group),
        ),
    ];
    final page = Backdrop(
      child: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            if (!parentOnly && !paired(st)) ...[
              BackLink(onTap: () => setState(() => others = false)),
              const SizedBox(height: 16),
              Text(l.otherDevices, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4)),
            ] else
              const Header(),
            if (!parentOnly && paired(st)) ...[const SizedBox(height: 12), ModeSwitch(others: true, onChanged: (v) => setState(() => others = v))],
            const SizedBox(height: 16),
            PCard(
              title: parentOnly ? l.childrensPhones : null,
              children: [
                if (rows.isEmpty) Text(l.nonePaired, style: soft(context, 15)),
                for (final (i, r) in rows.indexed) ...[if (i > 0) const Line(), r],
                const SizedBox(height: 12),
                PButton(l.addChildPhone, look: Look.secondary, height: 48, onTap: () => openPair('child', st)),
                if (!parentOnly) ...[const SizedBox(height: 10), PButton(l.addOwnPhone, look: Look.secondary, height: 48, onTap: () => openPair('own', st))],
              ],
            ),
            if (parentOnly)
              MoreList(
                rows: [
                  MoreRow(l.protectThisToo, onTap: protectThisToo),
                  ...helpRows(st),
                  MoreRow(l.removePaladin, onTap: removeWithConfirm),
                ],
              ),
          ],
        ),
      ),
    );
    if (parentOnly) return page;
    // Back goes to this phone's own screens, not out of Paladin.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => others = false);
      },
      child: page,
    );
  }

  /// Opens the issue forms on GitHub in the browser. Paladin sends nothing itself.
  Future<void> report() async {
    final opened = await Paladin.ask('openIssues');
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.noBrowser)));
    }
  }

  /// A parent's phone starts protecting itself too, through the setup tour.
  Future<void> protectThisToo() async {
    final reply = await Paladin.call('useForMyself');
    if (reply == 'ok') {
      widget.onReload?.call();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said(l, reply))));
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
            title: p?.title ?? l.childsPhone,
            sub: [if (p != null && p.title != p.name) p.name, heardText(l, st.heard)].join(' · '),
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
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said(l, reply))));
    await refresh();
  }

  Future<void> stopManaging() async {
    final who = s?.phone?.title ?? l.thisPhone;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.stopManagingTitle(who)),
        content: Text(l.stopManagingBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.notNow)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.stop)),
        ],
      ),
    );
    if (yes != true) return;
    final reply = await Paladin.call('unmanage', {'group': widget.group});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said(l, reply))));
    Navigator.pop(context);
  }

  Future<void> pauseChild() async {
    final who = s?.phone?.title ?? l.thisPhone;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.pauseWho(who)),
        content: Text(l.childPausedNote),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.notNow)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.pause)),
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
        title: Text(l.stopProtectingTitle),
        content: Text(l.stopProtectingBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.notNow)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.stopProtecting)),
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
    // Apps needs Strong: without it Paladin can't hide or protect apps. A child's phone never waits, since
    // less strict changes there need the PIN, so it has no Pending.
    final shown = [0, 1, if (st == null || st.owner) 2, if (!managed && !(st?.child ?? false)) 3, 4];
    final current = shown.contains(section) ? section : 0;
    final switcher = st != null && !managed && !st.child && paired(st);
    return Backdrop(
      bottom: NavigationBar(
        selectedIndex: shown.indexOf(current),
        onDestinationSelected: (i) => setState(() => section = shown[i]),
        backgroundColor: pal.card,
        indicatorColor: pal.chip,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const ImageIcon(AssetImage('assets/helmet.png')),
            selectedIcon: const ImageIcon(AssetImage('assets/helmet.png')),
            label: l.navHome,
          ),
          NavigationDestination(icon: const Icon(Icons.rule_rounded), selectedIcon: const Icon(Icons.rule_rounded), label: l.navRules),
          NavigationDestination(icon: const Icon(Icons.apps_rounded), selectedIcon: const Icon(Icons.apps_rounded), label: l.navApps),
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
            label: l.navPending,
          ),
          NavigationDestination(icon: const Icon(Icons.more_horiz_rounded), selectedIcon: const Icon(Icons.more_horiz_rounded), label: l.navMore),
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
            if (st != null) ...sections(st)[current],
          ],
        ),
      ),
    );
  }

  /// The widgets of each tab: Home, Rules, Apps, Waiting, More.
  List<List<Widget>> sections(PaladinState st) {
    final wait = delayText(l, st.delayMinutes);
    final needs = st.child ? l.needsPin : l.waitsTime(wait);
    final ready = st.requests.where((r) => r.isReady && !r.auto).length;
    final home = [
      statusCard(st),
      if (!managed && !st.child)
        PCard(
          title: l.pendingChanges,
          children: [
            Text(switch ((st.requests.length, ready)) {
              (0, _) => l.nothingWaiting,
              (final n, 0) => l.countingDown(n),
              (final n, final r) => l.pendingSummary(n, r),
            }, style: soft(context, 15)),
            if (st.requests.isNotEmpty) ...[
              const SizedBox(height: 14),
              PButton(l.seePending, look: Look.secondary, height: 48, onTap: () => setState(() => section = 3)),
            ],
          ],
        ),
    ];
    final List<Widget> rules = [
      PCard(
        title: l.blocking,
        children: [
          // Hiding new apps needs Strong.
          if (st.owner) ...[
            SettingRow(
              title: l.blockNewApps,
              trailing: PSwitch(value: st.blockInstalls, onChanged: (v) => change('blockInstalls', v)),
            ),
            const Line(space: 12),
          ],
          SettingRow(
            title: l.filterAdultSites,
            note: st.owner && st.dnsFilter && !managed ? l.filterBlocksNote : null,
            trailing: PSwitch(value: st.dnsFilter, onChanged: (v) => change('dnsFilter', v)),
          ),
          // A child's phone managed from here keeps the DNS it was set up with.
          if (!managed) ...[
            const Line(space: 12),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final host = await pickDns(context, st.dnsHost);
                if (host != null) change('dnsHost', host);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SettingRow(
                  title: l.dnsFilterRow,
                  note: st.dnsHost,
                  trailing: Icon(Icons.chevron_right_rounded, color: Pal.of(context).soft),
                ),
              ),
            ),
          ],
        ],
      ),
      ruleCard(st, apps: false),
      if (!st.child && !managed)
        PCard(
          title: l.timeLock,
          children: [
            ValueRow(
              title: l.looserWait,
              value: wait,
              onTap: () async {
                final v = await editLength(context, l.timeLock, st.delayMinutes, lockUnits(l), note: l.timeLockNote(wait));
                if (v != null) change('delayMinutes', v);
              },
            ),
          ],
        ),
    ];
    final apps = [
      ruleCard(st, apps: true),
      PCard(
        title: l.protectedApps,
        note: managed ? l.protectedNoteChild : l.protectedNote,
        children: [
          for (final (i, a) in st.protectedApps.indexed) ...[
            if (i > 0) const Line(),
            appRow(
              a,
              IconButton(
                tooltip: l.stopProtecting,
                onPressed: () => change('unprotect', a.pkg),
                icon: const Icon(Icons.verified_user_rounded, color: blue, size: 22),
              ),
            ),
          ],
          const SizedBox(height: 12),
          PButton(
            l.protectApp,
            look: Look.secondary,
            height: 48,
            onTap: () async {
              final app = await pickApp(context, exclude: {for (final a in st.protectedApps) a.pkg}, from: managed ? st.apps : null);
              if (app != null) change('protect', app.pkg);
            },
          ),
        ],
      ),
      // Apps that pass Block new apps and, while the adult filter is on, VPN apps and browsers it can't set up.
      if (!managed)
        PCard(
          title: l.allowedApps,
          note: l.allowedNote,
          children: [
            for (final (i, a) in st.allowList.indexed) ...[
              if (i > 0) const Line(),
              appRow(
                a,
                IconButton(
                  tooltip: l.stopAllowing,
                  onPressed: () => act('unlist', {'pkg': a.pkg}),
                  icon: const Icon(Icons.check_circle_rounded, color: blue, size: 22),
                ),
                sub: a.installed ? null : l.notInstalled,
              ),
            ],
            const SizedBox(height: 12),
            PButton(
              l.allowApp,
              look: Look.secondary,
              height: 48,
              onTap: () async {
                final app = await pickApp(context, exclude: {for (final a in st.allowList) a.pkg}, title: l.pickAppToAllow, typed: true);
                if (app != null) await act('allowList', {'pkg': app.pkg});
              },
            ),
          ],
        ),
    ];
    final waitingTab = [
      PCard(
        title: l.pendingChanges,
        children: [
          if (st.requests.isEmpty) Text(l.nothingWaiting, style: soft(context, 15)),
          for (final (i, r) in st.requests.indexed) ...[if (i > 0) const Line(), waitingRow(r)],
        ],
      ),
    ];
    final more = managed
        ? <Widget>[
            MoreList(
              rows: [
                MoreRow(l.rename, onTap: renameChild),
                MoreRow(l.stopManaging, onTap: stopManaging),
              ],
            ),
          ]
        : [
            notesCard(st),
            if (st.child)
              PCard(
                title: l.parentsPhones,
                children: [
                  for (final (i, d) in st.devices.indexed) ...[
                    if (i > 0) const Line(),
                    PhoneRow(title: d.title, sub: [if (d.title != d.name) d.name, syncedText(l, d.ago)].join(' · '), onTap: () => openPhone(d.id)),
                  ],
                  if (st.devices.isNotEmpty) const SizedBox(height: 12),
                  PButton(l.pairWithParent, look: Look.secondary, height: 48, onTap: () => openPair('parent', st)),
                ],
              ),
            MoreList(
              rows: [
                MoreRow(l.pausePaladin, sub: needs, onTap: () => act('pause')),
                if (st.child) MoreRow(l.changePin, onTap: changePin),
                MoreRow(l.tierRow, sub: st.owner ? l.strong : l.standard, onTap: () => openScreen(const TierScreen())),
                if (st.owner) MoreRow(l.yourBrowser, sub: st.browser?.label, onTap: pickBrowser),
                if (!st.child && !paired(st)) MoreRow(l.otherDevices, sub: l.otherDevicesNote, onTap: () => setState(() => others = true)),
              ],
            ),
            MoreList(rows: helpRows(st)),
          ];
    return [home, rules, apps, waitingTab, more];
  }

  /// Blocked apps (the person's app rules, then apps hidden here that no rule covers), or blocked sites. Sites are
  /// handed to the browsers Paladin sets up, which needs Strong.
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
    final canAdd = apps || st.owner;
    return PCard(
      title: apps ? l.blockedApps : l.blockedSites,
      note: apps && managed && st.heard == null ? l.appsShowOnceSync : (canAdd ? null : l.sitesNeedStrong),
      children: [
        if (rules.isEmpty && hidden.isEmpty) Text(l.nothingYet, style: soft(context, 15)),
        for (final (i, r) in rules.indexed) ...[if (i > 0) const Line(), ruleRow(r, waiting)],
        for (final (i, a) in hidden.indexed) ...[
          if (i > 0 || rules.isNotEmpty) const Line(),
          appRow(
            a,
            unblockButton(() => act('ask', {'pkg': a.pkg})),
            sub: managed
                ? null
                : [if (a.vpn) l.vpnApp else if (a.browser) l.browser, st.child ? l.unblockNeedsPin : l.unblockWaits(delayText(l, st.delayMinutes))].join(' · '),
          ),
        ],
        if (canAdd) ...[
          const SizedBox(height: 12),
          PButton(
            apps ? l.blockAnApp : l.blockSite,
            look: Look.secondary,
            height: 48,
            onTap: () async {
              App? app;
              if (apps) {
                app = await pickApp(context, title: l.pickAnApp, from: managed ? st.apps : null, word: true);
                if (app == null || !mounted) return;
              }
              final rule = await addRule(
                context,
                kind: apps ? 'app' : 'site',
                app: app,
                child: managed ? (st.phone?.title ?? l.thisPhone) : null,
                apps: managed ? st.apps : null,
                hidden: managed ? const [] : st.blocked,
                noWait: st.child,
                lockMinutes: st.delayMinutes,
              );
              if (rule == null) return;
              if (rule.$4 != null) await Paladin.call('ruleLabel', {'name': rule.$1, 'label': rule.$4});
              await act('rule', {'name': rule.$1, 'wait': rule.$2, 'keep': rule.$3});
            },
          ),
        ],
      ],
    );
  }

  /// One of the person's rules, with its wait and an X to take it off (which waits as long as the rule).
  Widget ruleRow(Rule r, List<String> waiting) {
    final leaving = waiting.contains('remove the rule for the ${r.kind} ${r.name}');
    final sub = leaving
        ? l.removalPending
        : managed
        ? null
        : s?.child == true
        ? l.unblockNeedsPin
        : '${l.unblockWaits(delayText(l, max(min(r.hours, ruleMaxHours) * 60, s?.delayMinutes ?? 0)))} · ${r.kept ? l.onInPause : l.offInPause}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          IconTile(r.kind == 'site' ? Icons.language_rounded : appIcon(App(r.name, r.title))),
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

  Widget unblockButton(VoidCallback onTap) => PButton(l.unblock, look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: onTap);

  /// A pending change names an app rule by its package when the app was picked from the list; this shows its name.
  String named(String what) {
    for (final r in s?.customRules ?? const <Rule>[]) {
      // The shared rules write an app rule's name with a capital first letter.
      if (r.label != null) what = what.replaceAll('app ${r.name}', 'app ${r.label}').replaceAll('app ${capitalized(r.name)}', 'app ${r.label}');
    }
    return what;
  }

  /// Locked notes: texts sealed away, each readable only after its own wait.
  Widget notesCard(PaladinState st) {
    return PCard(
      title: l.lockedNotes,
      note: l.lockedNotesNote,
      children: [
        if (st.notesBroken) ...[Text(l.notesBroken, style: ink(context, 15)), const SizedBox(height: 12)],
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
                        'waiting' => l.noteOpensIn(leftText(l, n.until) ?? l.now),
                        'open' => l.noteOpenFor(leftText(l, n.until) ?? l.now),
                        _ => l.noteLockedWaits(ruleWait(l, n.hours)),
                      }, style: soft(context, 13.5)),
                    ],
                  ),
                ),
                if (n.state == 'open')
                  PButton(l.show, height: 44, wide: false, radius: 12, size: 15, onTap: () => showNote(n))
                else if (n.state == 'sealed')
                  PButton(l.ask, look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('noteAsk', {'id': n.id}))
                else
                  // Stops the wait; the note stays locked.
                  PButton(l.cancel, look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('noteClose', {'id': n.id})),
                IconButton(
                  tooltip: l.deleteNoteTip,
                  onPressed: () => deleteNote(n),
                  icon: Icon(Icons.close_rounded, color: Pal.of(context).soft, size: 22),
                ),
              ],
            ),
          ),
        ],
        if (st.notes.isNotEmpty) const SizedBox(height: 12),
        PButton(
          l.lockNote,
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
        title: Text(l.deleteNoteTitle(n.title)),
        content: Text(l.deleteNoteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keepIt)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.delete)),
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.noteLockedAgain)));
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
              Text(n.title, style: ink(c, 22, FontWeight.w600)),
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
                        copied ? l.copied : l.copy,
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
                  Expanded(child: PButton(l.lockItAgain, height: 48, onTap: () => Navigator.pop(c, true))),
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
                    Text(requestTitle(l, named(r.what)), style: ink(context, 17, FontWeight.w600)),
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
                          Text(l.readyNow, style: ink(context, 14)),
                        ],
                      )
                    else
                      Text(l.timeLeft(leftText(l, r.ready) ?? l.now), style: soft(context, 14)),
                  ],
                ),
              ),
              if (r.isReady && !r.auto) ...[
                PButton(l.doIt, height: 44, wide: false, radius: 12, size: 15, onTap: () => goWithConfirm(r)),
                const SizedBox(width: 4),
              ],
              PButton(l.cancel, look: Look.plain, height: 44, wide: false, radius: 12, size: 15, onTap: () => act('cancel', {'id': r.id})),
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
      title = l.paused;
      note = l.pausedNote;
    } else if (!st.on) {
      // A pass started on an older version runs to its end.
      title = l.offForPass;
      note = l.passNote(waitText(l, st.passUntil));
    } else if (st.problems.isNotEmpty) {
      // "On" only when it was checked just now; otherwise what isn't working and what happens next.
      title = l.somethingNeedsYou;
      note = said(l, st.problems.first);
    } else {
      title = l.protectionOn;
      note = st.child ? l.looseningNeedsPin : l.looserWaitTime(delayText(l, st.delayMinutes));
    }
    return PCard(
      padding: const EdgeInsets.all(22),
      children: [
        const Logo(height: 46),
        const SizedBox(height: 18),
        Text(title, style: ink(context, 28, FontWeight.w600).copyWith(letterSpacing: -0.4)),
        const SizedBox(height: 4),
        Text(note, style: soft(context, 15)),
        if (st.paused) ...[
          const SizedBox(height: 20),
          PButton(l.turnBackOn, onTap: () => act('resume')),
          const SizedBox(height: 10),
          if (!st.child && st.children.isNotEmpty) ...[PButton(l.stopProtectingPhone, look: Look.secondary, onTap: stopProtecting), const SizedBox(height: 10)],
          PButton(l.removePaladin, look: Look.secondary, onTap: removeWithConfirm),
        ] else if (st.on && st.dnsMissing) ...[
          const SizedBox(height: 20),
          PButton(l.setPrivateDns, onTap: () => showDnsHelp(context, st.dnsHost)),
        ] else if (st.on && st.shieldOff) ...[
          const SizedBox(height: 20),
          PButton(
            l.turnOnGuard,
            onTap: () async {
              await askToTurnOnGuard(context);
              await refresh();
            },
          ),
        ] else if (st.on && st.protectionOff) ...[
          const SizedBox(height: 20),
          PButton(
            l.turnOnProtection,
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
        ? (l.paused, l.childPausedNote)
        : st.problems.isNotEmpty
        ? (l.somethingNeedsYou, said(l, st.problems.first))
        : st.heard == null
        ? (l.protectionOn, l.notHeardYet)
        : (l.protectionOn, l.changesApplyAtOnce);
    return PCard(
      padding: const EdgeInsets.all(22),
      children: [
        const Logo(height: 46),
        const SizedBox(height: 18),
        Text(title, style: ink(context, 28, FontWeight.w600).copyWith(letterSpacing: -0.4)),
        const SizedBox(height: 4),
        Text(note, style: soft(context, 15)),
        const SizedBox(height: 20),
        if (st.paused) PButton(l.turnBackOn, onTap: () => act('resume')) else PButton(l.pauseThisPhone, look: Look.secondary, onTap: pauseChild),
      ],
    );
  }
}

/// A line icon that roughly matches what the app is, for the app lists.
IconData appIcon(App a) {
  if (a.vpn) return Icons.vpn_lock_rounded;
  final name = '${a.pkg} ${a.label}'.toLowerCase();
  if (['browser', 'chrome', 'firefox', 'quetta', 'emmx', 'brave'].any(name.contains)) return Icons.language_rounded;
  if (['video', 'youtube', 'player', 'tube'].any(name.contains)) return Icons.play_circle_outline_rounded;
  if (['chat', 'messenger', 'whatsapp', 'telegram', 'reddit', 'continuum'].any(name.contains)) return Icons.chat_bubble_outline_rounded;
  return Icons.apps_rounded;
}
