import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'dns.dart';
import 'home.dart' show appIcon;
import 'intro.dart';
import 'standard.dart';

/// The browser Paladin suggests first: it takes all of Paladin's settings.
const _quetta = 'net.quetta.browser';

/// First run: the tour's pages that explain Paladin, then the setup: who the phone is for, how less strict changes
/// are guarded, what to block, what Paladin hides and which browser opens links. Everything chosen here can be
/// changed later in Rules, Apps and More; what would loosen then waits like any other change.
class Tour extends StatefulWidget {
  const Tour({super.key, required this.owner, required this.onDone, this.forMe = false});

  final bool owner;
  final VoidCallback onDone;

  /// A parent's phone that starts protecting itself: straight to the "For me" setup.
  final bool forMe;

  @override
  State<Tour> createState() => _TourState();
}

class _TourState extends State<Tour> {
  late bool introDone = widget.forMe;
  late int page = widget.forMe ? 1 : 0;
  String mode = 'self';

  /// "For others" was picked: the first page asks whose phone this is.
  bool others = false;
  int delayMinutes = 24 * 60;
  bool blockInstalls = true;
  bool dnsFilter = true;

  /// The adult filter's DNS, and whether what's typed for it is one yet.
  String dnsHost = recommendedDns;
  bool dnsValid = true;
  final protectedApps = <App>[];

  /// Strong: the apps here Paladin hides while the adult filter is on, and the ones unchecked, which it allows.
  List<App> hides = const [];
  final allowApps = <String>{};

  /// Strong: the browsers here that take Paladin's settings, and the one picked to open links.
  List<App> browsers = const [];
  String? browser;
  bool checking = false;
  String? firstPin;
  String? pin;
  String? pinError;
  String? error;
  bool standardReady = false;

  @override
  void initState() {
    super.initState();
    if (widget.owner) load();
  }

  Future<void> load() async {
    try {
      final found = await Paladin.bypassApps();
      final (list, current) = await Paladin.browsers();
      if (!mounted) return;
      final chosen = current ?? (list.any((a) => a.pkg == _quetta) ? _quetta : list.firstOrNull?.pkg);
      setState(() {
        hides = found;
        browsers = list;
        browser = chosen;
      });
    } catch (_) {}
  }

  /// The setup's pages in order. They follow what's picked on the way: Standard can't hide apps, and with the
  /// adult filter off there's no filter to pick and nothing hidden for it.
  List<String> get steps => [
    'who',
    mode == 'child' ? 'pin' : 'lock',
    if (widget.owner) ...['blocks', if (dnsFilter) 'dns', if (dnsFilter && hides.isNotEmpty) 'hides'],
    'browser',
    'ready',
  ];

  void go(int to) => setState(() {
    error = null;
    page = to;
    // The DNS page starts again from the last real address.
    if (steps[to] == 'dns') dnsValid = true;
  });

  void next() => go(page + 1);

  /// Leaves the DNS page once a typed filter is checked to block adult sites.
  Future<void> dnsNext() async {
    setState(() {
      checking = true;
      error = null;
    });
    final problem = await dnsProblem(dnsHost);
    if (!mounted) return;
    setState(() {
      checking = false;
      error = problem;
    });
    if (problem == null) next();
  }

  Future<void> finish() async {
    final reply = await Paladin.call('finishSetup', {
      'mode': mode,
      'pin': mode == 'child' ? pin : null,
      'delayMinutes': delayMinutes,
      'blockInstalls': blockInstalls,
      'dnsFilter': dnsFilter,
      'dnsHost': dnsHost,
      'protectedApps': [for (final a in protectedApps) a.pkg],
      'allowApps': steps.contains('hides') ? [...allowApps] : <String>[],
      'browser': widget.owner ? browser : null,
    });
    if (reply == 'Paladin is on.') {
      widget.onDone();
    } else {
      setState(() => error = reply);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!introDone) return Intro(firstRun: true, onDone: () => setState(() => introDone = true));
    // Who the phone is for comes first. A parent's phone needs no permissions; otherwise, without device owner,
    // the Standard permissions (or the Strong steps) come next, then the rest of the tour.
    if (!widget.owner && !standardReady && page > 0) {
      return StandardSetup(
        onReady: (host) => setState(() {
          dnsHost = host;
          standardReady = true;
        }),
        onBack: () => go(0),
        child: mode == 'child',
      );
    }
    final all = steps;
    final (body, button) = switch (all[page.clamp(0, all.length - 1)]) {
      'who' => (welcome(), null),
      'pin' => (pinPage(), null),
      'lock' => (guard(), (context.l.continueButton, next)),
      // Blocking new apps and protecting apps need device owner, so Standard skips that page. It set the adult
      // filter in its own setup.
      'blocks' => (blocks(), (context.l.continueButton, next)),
      'dns' => (dnsPage(), (context.l.continueButton, dnsValid && !checking ? dnsNext : null)),
      'hides' => (hidesPage(), (context.l.continueButton, next)),
      'browser' => (browserPage(), (context.l.continueButton, next)),
      _ => (ready(), (context.l.turnPaladinOn, finish)),
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Backdrop(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Standard counts its own pages after the first question: who (1), its setup (2 to 5), then the time
              // lock or PIN, the browser and the summary.
              StepHeader(step: widget.owner ? page + 1 : (page == 0 ? 1 : page + 5), total: widget.owner ? all.length : all.length + 4, onBack: back),
              const SizedBox(height: 24),
              Expanded(child: body),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(said(context.l, error!), style: const TextStyle(color: Color(0xFFDC2626))),
                ),
              if (button != null) ...[const SizedBox(height: 12), PButton(button.$1, onTap: button.$2)],
            ],
          ),
        ),
      ),
    );
  }

  void back() {
    // Back from whose phone it is goes to the first question, and from there to the tour's pages.
    if (page == 0) {
      setState(() {
        if (others) {
          others = false;
        } else {
          introDone = false;
        }
      });
      return;
    }
    if (steps[page] == 'pin' && firstPin != null) {
      setState(() {
        firstPin = null;
        pinError = null;
      });
      return;
    }
    go(page - 1);
  }

  Widget title(String t) => Text(t, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4, height: 1.15));

  Widget body(String t) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(t, style: soft(context, 17)),
  );

  void pick(String value) {
    setState(() => mode = value);
    if (value == 'parent') {
      finish();
    } else {
      go(1);
    }
  }

  Widget welcome() {
    Widget option(IconData icon, String name, String note, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Pal.of(context).card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Pal.of(context).border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                IconTile(icon),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: ink(context, 18, FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(note, style: soft(context, 15)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Pal.of(context).soft),
              ],
            ),
          ),
        ),
      ),
    );
    final l = context.l;
    return ListView(
      padding: EdgeInsets.zero,
      children: others
          ? [
              title(l.whosePhone),
              const SizedBox(height: 24),
              option(Icons.smartphone_rounded, l.theirPhone, l.theirPhoneNote, () => pick('child')),
              option(Icons.supervisor_account_rounded, l.myPhone, l.myPhoneNote, () => pick('parent')),
            ]
          : [
              title(l.howUse),
              const SizedBox(height: 24),
              option(Icons.person_outline_rounded, l.forMe, l.forMeNote, () => pick('self')),
              option(Icons.family_restroom_rounded, l.forOthers, l.forOthersNote, () => setState(() => others = true)),
            ],
    );
  }

  Widget pinPage() {
    final confirming = firstPin != null;
    return PinPad(
      title: context.l.setPin,
      note: context.l.setPinNote,
      hint: confirming ? context.l.samePinAgain : null,
      error: pinError,
      setting: true,
      onDone: (digits) => setState(() {
        if (!confirming) {
          firstPin = digits;
          pinError = null;
        } else if (digits == firstPin) {
          pin = digits;
          pinError = null;
          firstPin = null;
          page++;
        } else {
          firstPin = null;
          pinError = context.l.pinsDidntMatch;
        }
      }),
    );
  }

  Widget guard() => ListView(
    padding: EdgeInsets.zero,
    children: [
      title(context.l.timeLock),
      body(context.l.stricterAtOnce),
      const SizedBox(height: 24),
      PCard(
        children: [
          ValueRow(
            title: context.l.looserWait,
            value: lengthText(context.l, delayMinutes),
            onTap: () async {
              final v = await editLength(context, context.l.timeLock, delayMinutes, lockUnits(context.l));
              if (v != null) setState(() => delayMinutes = v);
            },
          ),
        ],
      ),
    ],
  );

  Widget blocks() {
    final pal = Pal.of(context);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        title(context.l.whatToBlock),
        const SizedBox(height: 24),
        PCard(
          children: [
            SettingRow(
              title: context.l.blockNewApps,
              trailing: PSwitch(value: blockInstalls, onChanged: (v) => setState(() => blockInstalls = v)),
            ),
            const Line(space: 14),
            SettingRow(
              title: context.l.filterAdultSites,
              trailing: PSwitch(value: dnsFilter, onChanged: (v) => setState(() => dnsFilter = v)),
            ),
          ],
        ),
        PCard(
          title: context.l.protectApps,
          note: context.l.protectedNote,
          children: [
            for (final a in protectedApps) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    IconTile(appIcon(a)),
                    const SizedBox(width: 14),
                    Expanded(child: Text(a.label, style: ink(context, 17))),
                    Checkbox(
                      value: true,
                      activeColor: blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onChanged: (_) => setState(() => protectedApps.remove(a)),
                    ),
                  ],
                ),
              ),
              const Line(),
            ],
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final app = await pickApp(context, exclude: {for (final a in protectedApps) a.pkg});
                if (app != null) setState(() => protectedApps.add(app));
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: pal.chip, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.add_rounded, color: pal.ink),
                    ),
                    const SizedBox(width: 14),
                    Text(protectedApps.isEmpty ? context.l.pickApps : context.l.pickOtherApps, style: ink(context, 17)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Strong: which DNS the adult filter uses. Paladin sets and locks it, so there's nothing to do in Android.
  Widget dnsPage() => ListView(
    padding: EdgeInsets.zero,
    children: [
      title(context.l.adultFilter),
      body(context.l.dnsStrongBody),
      const SizedBox(height: 24),
      DnsPicker(
        host: dnsHost,
        onChanged: (h) => setState(() {
          dnsValid = h != null;
          if (h != null) dnsHost = h;
        }),
      ),
      const SizedBox(height: 20),
      Text(context.l.filterBlocksNote, style: soft(context, 15)),
    ],
  );

  /// Strong with the adult filter on: the apps here Paladin will hide, each checked. Unchecking one allows it.
  Widget hidesPage() => ListView(
    padding: EdgeInsets.zero,
    children: [
      title(context.l.whatPaladinHides),
      body(context.l.hidesBody),
      const SizedBox(height: 24),
      PCard(
        children: [
          for (final (i, a) in hides.indexed) ...[
            if (i > 0) const Line(),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => allowApps.contains(a.pkg) ? allowApps.remove(a.pkg) : allowApps.add(a.pkg)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    IconTile(appIcon(a)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.label, style: ink(context, 17)),
                          Text(a.vpn ? context.l.hidesVpn : context.l.hidesBrowser, style: soft(context, 14)),
                        ],
                      ),
                    ),
                    Checkbox(
                      value: !allowApps.contains(a.pkg),
                      activeColor: blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onChanged: (v) => setState(() => v == true ? allowApps.remove(a.pkg) : allowApps.add(a.pkg)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 4),
      Text(mode == 'child' ? context.l.hidesLaterChild : context.l.hidesLater, style: soft(context, 15)),
    ],
  );

  /// Which browser opens links. Strong makes it the default itself, from the browsers that take Paladin's settings;
  /// Standard sends the person to Android's own setting.
  Widget browserPage() => ListView(
    padding: EdgeInsets.zero,
    children: [
      title(context.l.yourBrowser),
      body(widget.owner ? context.l.browserBody : context.l.browserBodyStandard),
      const SizedBox(height: 24),
      if (!widget.owner)
        PButton(context.l.chooseInAndroid, look: Look.secondary, height: 48, onTap: () => Paladin.ask('openDefaultApps'))
      else if (browsers.isEmpty)
        Text(context.l.noBrowserHere, style: soft(context, 15))
      else
        for (final a in browsers) ...[
          _PickRow(icon: appIcon(a), label: a.label, picked: a.pkg == browser, onTap: () => setState(() => browser = a.pkg)),
          const SizedBox(height: 8),
        ],
    ],
  );

  Widget ready() {
    // Standard can't hide or protect apps, so it never asked about them.
    final allowed = [
      for (final a in hides)
        if (allowApps.contains(a.pkg)) a.label,
    ];
    final picked = browsers.where((a) => a.pkg == browser).firstOrNull;
    final rows = [
      if (mode == 'child') (context.l.looserChanges, context.l.needPin) else (context.l.timeLock, lengthText(context.l, delayMinutes)),
      if (widget.owner) (context.l.blockNewApps, capitalized(blockInstalls ? context.l.on : context.l.off)),
      (context.l.adultFilter, dnsFilter ? dnsHost : capitalized(context.l.off)),
      if (widget.owner && protectedApps.isNotEmpty) (context.l.protectedApps, protectedApps.map((a) => a.label).join(', ')),
      if (steps.contains('hides') && allowed.isNotEmpty) (context.l.allowedApps, allowed.join(', ')),
      if (widget.owner && picked != null) (context.l.yourBrowser, picked.label),
    ];
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 16),
        const Align(alignment: Alignment.centerLeft, child: Logo(height: 50)),
        const SizedBox(height: 36),
        title(context.l.readyTitle),
        body(mode == 'child' ? context.l.readyBodyChild : context.l.readyBody),
        const SizedBox(height: 24),
        PCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          children: [
            for (final (i, (k, v)) in rows.indexed) ...[
              if (i > 0) const Line(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k, style: soft(context, 16)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(v, textAlign: TextAlign.end, style: ink(context, 16, FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const Footer(),
      ],
    );
  }
}

/// One choice in a short list, outlined in blue when picked.
class _PickRow extends StatelessWidget {
  const _PickRow({required this.icon, required this.label, required this.picked, required this.onTap});

  final IconData icon;
  final String label;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          decoration: BoxDecoration(
            color: picked ? pal.chip : null,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: picked ? blue : pal.border, width: picked ? 1.5 : 1),
          ),
          child: Row(
            children: [
              IconTile(icon),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: ink(context, 17))),
              if (picked) const Icon(Icons.check_circle_rounded, color: blue, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
