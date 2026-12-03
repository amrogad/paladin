import 'package:flutter/material.dart';

import '../platform/paladin.dart';
import '../widgets/widgets.dart';

/// Before the tour on a phone where Paladin isn't device owner: pick Standard (set up here, from Google
/// Play or a download) or Strong (device owner, needs a computer once). Standard asks for one permission
/// per screen, each with the reason and how to undo it.
class StandardSetup extends StatefulWidget {
  const StandardSetup({super.key, required this.onReady, this.onBack});

  /// Called when the Standard permissions are done and the normal tour can carry on.
  final VoidCallback onReady;

  /// Back from the first page, to the question before it.
  final VoidCallback? onBack;

  @override
  State<StandardSetup> createState() => _StandardSetupState();
}

class _StandardSetupState extends State<StandardSetup> with WidgetsBindingObserver {
  int page = 0;
  bool strong = false;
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
      1 => (ShieldStep(standard: true, onDone: () => setState(() => page = 2)), null),
      2 => (
        ListView(
          padding: EdgeInsets.zero,
          children: [
            stepTitle(context, 'Uninstall protection'),
            stepBody(context, 'As a device admin, Paladin can\'t be uninstalled until it\'s let go.'),
            const SizedBox(height: 20),
            whyCard(
              context,
              'Otherwise uninstalling would remove every protection at once, with no wait.',
              'Pause Paladin, which waits your time lock. While it\'s paused, you can remove it and uninstall it like any app.',
            ),
            if (protectionOk) doneRow(context, 'Uninstall protection is on.'),
            const SizedBox(height: 12),
            Text(
              'Standard protection can still be switched off by someone determined in Android\'s Settings. Paladin says so on its home screen whenever that happens.',
              style: soft(context, 14),
            ),
          ],
        ),
        protectionOk
            ? ('Continue', widget.onReady)
            : (
                'Turn it on',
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
              StepHeader(step: page + 1, total: strong ? 2 : 3, onBack: page == 0 ? widget.onBack : () => setState(() => page = strong ? 0 : page - 1)),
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
        stepTitle(context, 'How firm should Paladin be?'),
        stepBody(context, 'Both block adult sites. They differ in how hard Paladin is to switch off.'),
        const SizedBox(height: 32),
        option(
          false,
          Icons.shield_outlined,
          'Standard',
          'Set up right here in a few minutes. Someone determined can switch it off in Settings, and Paladin says so when that happens.',
        ),
        option(
          true,
          Icons.lock_outline_rounded,
          'Strong',
          'Paladin runs the phone\'s settings, so it can\'t be switched off or uninstalled on a whim. Needs a computer once, or a phone that was just reset.',
        ),
      ],
    );
  }

  Widget strongSteps() => ListView(
    padding: EdgeInsets.zero,
    children: [
      stepTitle(context, 'Strong mode needs a computer once'),
      stepBody(
        context,
        'Android lets an app run a phone\'s settings only through a one-time setup: from a computer over USB, on a phone with no accounts signed in, or by scanning a code right after a factory reset.',
      ),
      const SizedBox(height: 20),
      PCard(
        children: [
          Text('From a computer', style: ink(context, 16, FontWeight.w700)),
          const SizedBox(height: 6),
          Text('1. Remove every account from this phone (Settings, Accounts). You can add them back after.', style: soft(context, 15)),
          Text('2. Turn on USB debugging (Settings, Developer options) and connect the phone.', style: soft(context, 15)),
          Text('3. On the computer, run:', style: soft(context, 15)),
          const SizedBox(height: 8),
          const SelectableText('adb shell dpm set-device-owner com.amrogad.paladin/.Admin', style: TextStyle(fontFamily: 'monospace', fontSize: 14)),
          const SizedBox(height: 8),
          Text('4. Open Paladin again to carry on.', style: soft(context, 15)),
        ],
      ),
      PCard(
        children: [
          Text('On a phone that was just reset', style: ink(context, 16, FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            'On the first welcome screen, tap six times in the same spot to open the QR setup, then scan the code from paladin\'s website. The phone downloads Paladin and puts it in charge.',
            style: soft(context, 15),
          ),
        ],
      ),
      stepBody(context, 'Changed your mind? Go back and pick Standard.'),
    ],
  );
}

/// The site filter is Android's accessibility service. Google Play wants the app to say plainly what it reads
/// and to get a clear yes before sending anyone to that setting, so this page does both.
class ShieldStep extends StatefulWidget {
  const ShieldStep({super.key, required this.standard, required this.onDone});

  /// On Standard the service also guards Settings, so the page says that too.
  final bool standard;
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
              stepTitle(context, 'The site filter'),
              ...shieldDisclosure(context, standard: widget.standard),
              const SizedBox(height: 20),
              whyCard(
                context,
                widget.standard
                    ? 'Without it, nothing blocks adult sites on this phone.'
                    : 'Without it, browsers stay hidden, since nothing else checks the sites they open.',
                widget.standard
                    ? 'Pause Paladin, which waits your time lock. While it\'s paused, you can remove it and switch the setting off.'
                    : 'Turn off Filter adult sites in Paladin. That waits your time lock.',
              ),
              if (on)
                doneRow(context, 'The site filter is on.')
              else
                Text(
                  'Android opens its accessibility settings: open Paladin there and switch it on. If your phone says the setting is restricted, open Paladin\'s app info, tap the three dots, and choose Allow restricted settings first.',
                  style: soft(context, 14),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (on)
          PButton('Continue', onTap: widget.onDone)
        else ...[
          PButton('Agree and turn on', onTap: () => Paladin.ask('openShield')),
          const SizedBox(height: 4),
          PButton('Not now', look: Look.plain, onTap: widget.onDone),
        ],
      ],
    );
  }
}

/// What Paladin reads with Android's accessibility setting, and what it never does with it.
List<Widget> shieldDisclosure(BuildContext context, {required bool standard}) => [
  stepBody(
    context,
    'Paladin uses Android\'s accessibility service to read the address bar of your browsers. When the site or the search is adult, or matches one of your rules, Paladin goes back from the page.',
  ),
  if (standard) stepBody(context, 'It also reads the words on Settings screens, to step back from one that would switch Paladin off.'),
  stepBody(
    context,
    'Everything is checked on this phone. Nothing is saved or sent anywhere, and Paladin never reads the pages themselves, your messages or other apps.',
  ),
];

Widget stepTitle(BuildContext context, String t) => Text(t, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4, height: 1.15));

Widget stepBody(BuildContext context, String t) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Text(t, style: soft(context, 17)),
);

Widget whyCard(BuildContext context, String why, String undo) => PCard(
  children: [
    Text('Why', style: ink(context, 16, FontWeight.w700)),
    const SizedBox(height: 4),
    Text(why, style: soft(context, 15)),
    const SizedBox(height: 12),
    Text('How to undo it', style: ink(context, 16, FontWeight.w700)),
    const SizedBox(height: 4),
    Text(undo, style: soft(context, 15)),
  ],
);

Widget doneRow(BuildContext context, String yes) => Padding(
  padding: const EdgeInsets.only(top: 16),
  child: Row(
    children: [
      const Icon(Icons.check_circle_rounded, color: blue, semanticLabel: 'Done'),
      const SizedBox(width: 8),
      Expanded(child: Text(yes, style: ink(context, 16, FontWeight.w600))),
    ],
  ),
);
