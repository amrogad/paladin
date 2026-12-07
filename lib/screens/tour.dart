import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'dns.dart';
import 'home.dart' show appIcon;
import 'intro.dart';
import 'standard.dart';

/// First run: the tour's pages that explain Paladin, then the setup: who the phone is for, how less strict changes
/// are guarded, and what to block. Everything chosen here can be changed later in Rules, Apps and More.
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
  int delayMinutes = 24 * 60;
  bool blockInstalls = true;
  bool dnsFilter = true;

  /// The adult filter's DNS, and whether what's typed for it is one yet.
  String dnsHost = recommendedDns;
  bool dnsValid = true;
  final protectedApps = <App>[];
  String? firstPin;
  String? pin;
  String? pinError;
  String? error;
  bool standardReady = false;

  void go(int to) => setState(() {
    error = null;
    page = to;
    // The DNS page starts again from the last real address.
    if (to == 3) dnsValid = true;
  });

  Future<void> finish() async {
    final reply = await Paladin.call('finishSetup', {
      'mode': mode,
      'pin': mode == 'child' ? pin : null,
      'delayMinutes': delayMinutes,
      'blockInstalls': blockInstalls,
      'dnsFilter': dnsFilter,
      'dnsHost': dnsHost,
      'protectedApps': [for (final a in protectedApps) a.pkg],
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
    final (body, button) = switch (page) {
      0 => (welcome(), null),
      1 when mode == 'child' => (pinPage(), null),
      1 => (guard(), (context.l.continueButton, () => go(2))),
      // Blocking new apps and protecting apps need device owner, so Standard skips that page. It set the adult
      // filter in its own setup.
      2 when !widget.owner => (ready(), (context.l.turnPaladinOn, finish)),
      2 => (blocks(), (context.l.continueButton, () => go(dnsFilter ? 3 : 4))),
      3 => (dnsPage(), (context.l.continueButton, dnsValid ? () => go(4) : null)),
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
              // Strong shows the filter page only with the filter on; Standard skips the blocking and filter pages.
              // Standard counts its own pages after the first question: who (1), its setup (2 to 5), the time lock
              // or PIN (6) and the summary (7).
              StepHeader(
                step: widget.owner ? (page == 4 && !dnsFilter ? 4 : page + 1) : (page == 0 ? 1 : page + 5),
                total: widget.owner ? (dnsFilter ? 5 : 4) : 7,
                onBack: back,
              ),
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
    // Back from the first question goes to the tour's pages.
    if (page == 0) {
      setState(() => introDone = false);
      return;
    }
    if (page == 1 && mode == 'child' && firstPin != null) {
      setState(() {
        firstPin = null;
        pinError = null;
      });
      return;
    }
    go(page == 4 && !dnsFilter ? 2 : page - 1);
  }

  Widget title(String t) => Text(t, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4, height: 1.15));

  Widget body(String t) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(t, style: soft(context, 17)),
  );

  Widget welcome() {
    Widget who(String value, IconData icon, String name, String note) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Pal.of(context).card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Pal.of(context).border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            setState(() => mode = value);
            if (value == 'parent') {
              finish();
            } else {
              go(1);
            }
          },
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
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        title(context.l.howUse),
        const SizedBox(height: 24),
        who('self', Icons.person_outline_rounded, context.l.forMe, context.l.forMeNote),
        who('child', Icons.family_restroom_rounded, context.l.forChild, context.l.forChildNote),
        who('parent', Icons.supervisor_account_rounded, context.l.manageChildren, context.l.manageChildrenNote),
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
          page = 2;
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

  Widget ready() {
    // Standard can't hide or protect apps, so it never asked about them.
    final rows = [
      if (mode == 'child') (context.l.looserChanges, context.l.needPin) else (context.l.timeLock, lengthText(context.l, delayMinutes)),
      if (widget.owner) (context.l.blockNewApps, capitalized(blockInstalls ? context.l.on : context.l.off)),
      (context.l.adultFilter, dnsFilter ? dnsHost : capitalized(context.l.off)),
      if (widget.owner && protectedApps.isNotEmpty) (context.l.protectedApps, protectedApps.map((a) => a.label).join(', ')),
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
