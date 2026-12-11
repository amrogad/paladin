import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'dns.dart';

/// Before the tour on a phone where Paladin isn't device owner: pick Standard (set up here, from Google
/// Play or a download) or Strong (device owner, needs a computer once). Standard sets one thing per screen: the
/// adult filter in Android's Private DNS, then the guard and uninstall protection, each with the reason.
class StandardSetup extends StatefulWidget {
  const StandardSetup({super.key, required this.onReady, this.onBack, this.child = false});

  /// Called with the adult filter picked, when the Standard steps are done and the normal tour can carry on.
  final ValueChanged<String> onReady;

  /// Back from the first page, to the question before it.
  /// A child's phone: removing it needs the parent PIN.
  final bool child;

  final VoidCallback? onBack;

  @override
  State<StandardSetup> createState() => _StandardSetupState();
}

class _StandardSetupState extends State<StandardSetup> with WidgetsBindingObserver {
  int page = 0;
  bool strong = false;
  String dnsHost = recommendedDns;
  Map<String, Object?> st = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Coming back from Android's Settings: read what changed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    try {
      final s = await Paladin.state();
      if (mounted) setState(() => st = s.standard);
    } catch (_) {}
  }

  bool get protectionOk => st['protection'] == true;

  @override
  Widget build(BuildContext context) {
    final (content, button) = switch (page) {
      0 => (choose(), null),
      _ when strong => (strongSteps(), null),
      1 => (DnsStep(host: dnsHost, onHost: (h) => dnsHost = h, onDone: () => setState(() => page = 2)), null),
      2 => (ShieldStep(onDone: () => setState(() => page = 3)), null),
      3 => (
        ListView(
          padding: EdgeInsets.zero,
          children: [
            stepTitle(context, context.l.uninstallProtection),
            stepBody(context, widget.child ? context.l.uninstallBodyChild : context.l.uninstallBody),
            if (protectionOk) doneRow(context, context.l.uninstallOn),
          ],
        ),
        protectionOk
            ? (context.l.continueButton, () => widget.onReady(dnsHost))
            : (
                context.l.turnItOn,
                () async {
                  await Paladin.ask('allowProtection');
                  await refresh();
                },
              ),
      ),
      _ => (const SizedBox.shrink(), null),
    };
    return PopScope(
      canPop: page == 0 && widget.onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (page == 0) {
          widget.onBack?.call();
        } else {
          setState(() => page = strong ? 0 : page - 1);
        }
      },
      child: Backdrop(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepHeader(step: page + 2, total: strong ? 3 : 7, onBack: page == 0 ? widget.onBack : () => setState(() => page = strong ? 0 : page - 1)),
              const SizedBox(height: 24),
              Expanded(child: content),
              if (button != null) ...[const SizedBox(height: 12), PButton(button.$1, onTap: button.$2)],
            ],
          ),
        ),
      ),
    );
  }

  Widget choose() {
    Widget option(bool isStrong, IconData icon, String name, String note) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Pal.of(context).card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Pal.of(context).border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => setState(() {
            strong = isStrong;
            page = 1;
          }),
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
        const SizedBox(height: 16),
        const Align(alignment: Alignment.centerLeft, child: Logo(height: 50)),
        const SizedBox(height: 36),
        stepTitle(context, context.l.howFirm),
        const SizedBox(height: 32),
        option(false, Icons.shield_outlined, context.l.standard, context.l.standardNote),
        option(true, Icons.lock_outline_rounded, context.l.strong, context.l.strongNote),
      ],
    );
  }

  Widget strongSteps() => ListView(
    padding: EdgeInsets.zero,
    children: [
      stepTitle(context, context.l.strongTitle),
      stepBody(context, context.l.strongBody),
      const SizedBox(height: 20),
      PCard(children: strongStepList(context)),
    ],
  );
}

/// The one-time steps that make Paladin Strong, from a computer: in the setup, and later under More. The command is
/// the same on Windows, Mac and Linux; only getting adb differs.
List<Widget> strongStepList(BuildContext context) {
  final l = context.l;
  Widget line(String text) => Text(text, style: soft(context, 15));
  return [
    Text(l.fromComputer, style: ink(context, 16, FontWeight.w600)),
    const SizedBox(height: 6),
    line(l.strongStep1),
    line(l.strongStep2),
    const SizedBox(height: 8),
    line(l.strongStepAdb),
    const SizedBox(height: 4),
    line(l.adbWindows),
    const CommandBox('https://developer.android.com/tools/releases/platform-tools'),
    line(l.adbMac),
    const CommandBox('brew install android-platform-tools'),
    line(l.adbLinux),
    const CommandBox('sudo apt install adb'),
    const SizedBox(height: 8),
    line(l.strongStep3),
    const CommandBox('adb shell dpm set-device-owner com.amrogad.paladin/.Admin'),
    line(l.adbFromFolder),
    const SizedBox(height: 8),
    line(l.strongStep4),
  ];
}

/// Says what the guard reads before sending anyone to Android's setting, as on the setup page.
Future<void> askToTurnOnGuard(BuildContext context) async {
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
          Text(c.l.turnOnGuard, style: ink(c, 22, FontWeight.w600)),
          ...shieldDisclosure(c),
          const SizedBox(height: 24),
          PButton(c.l.agreeTurnOn, onTap: () => Navigator.pop(c, true)),
          const SizedBox(height: 4),
          PButton(c.l.notNow, look: Look.plain, onTap: () => Navigator.pop(c, false)),
        ],
      ),
    ),
  );
  if (yes == true) await Paladin.ask('openShield');
}

/// Paladin's guard is Android's accessibility service. Google Play wants the app to say plainly what it reads and
/// to get a clear yes before sending anyone to that setting, so this page does both.
class ShieldStep extends StatefulWidget {
  const ShieldStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<ShieldStep> createState() => _ShieldStepState();
}

class _ShieldStepState extends State<ShieldStep> with WidgetsBindingObserver {
  bool on = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    try {
      final s = await Paladin.state();
      if (mounted) setState(() => on = s.standard['shield'] == true);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              stepTitle(context, context.l.guardTitle),
              ...shieldDisclosure(context),
              if (on) doneRow(context, context.l.guardIsOn) else ...[const SizedBox(height: 16), Text(context.l.greyedOut, style: soft(context, 14))],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (on)
          PButton(context.l.continueButton, onTap: widget.onDone)
        else ...[
          PButton(context.l.agreeTurnOn, onTap: () => Paladin.ask('openShield')),
          const SizedBox(height: 4),
          PButton(context.l.notNow, look: Look.plain, onTap: widget.onDone),
        ],
      ],
    );
  }
}

/// What Paladin reads with Android's accessibility setting, and what it never does with it.
List<Widget> shieldDisclosure(BuildContext context) => [stepBody(context, context.l.guardDisclosure), stepBody(context, context.l.disclosurePrivacy)];

Widget stepTitle(BuildContext context, String t) => Text(t, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4, height: 1.15));

Widget stepBody(BuildContext context, String t) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Text(t, style: soft(context, 17)),
);

Widget doneRow(BuildContext context, String yes) => Padding(
  padding: const EdgeInsets.only(top: 16),
  child: Row(
    children: [
      Icon(Icons.check_circle_rounded, color: blue, semanticLabel: context.l.done),
      const SizedBox(width: 8),
      Expanded(child: Text(yes, style: ink(context, 16, FontWeight.w600))),
    ],
  ),
);
