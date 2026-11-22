import 'package:flutter/material.dart';

import '../platform/paladin.dart';
import '../widgets/widgets.dart';

/// Before the tour on a phone where Paladin isn't device owner: pick Standard (set up here, from Google
/// Play or a download) or Strong (device owner, needs a computer once). Standard asks for one permission
/// per screen, each with the reason and how to undo it.
class StandardSetup extends StatefulWidget {
  const StandardSetup({super.key, required this.onReady});

  /// Called when the Standard permissions are done and the normal tour can carry on.
  final VoidCallback onReady;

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

  bool get filterOk => st['filterAllowed'] == true;
  bool get shieldOk => st['shield'] == true;
  bool get protectionOk => st['protection'] == true;

  Widget title(String t) => Text(t, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4, height: 1.15));
  Widget body(String t) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(t, style: soft(context, 17)),
  );

  Widget done(bool ok, String yes) => ok
      ? Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: blue, semanticLabel: 'Done'),
              const SizedBox(width: 8),
              Expanded(child: Text(yes, style: ink(context, 16, FontWeight.w600))),
            ],
          ),
        )
      : const SizedBox.shrink();

  Widget reason(String why, String undo) => PCard(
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

  @override
  Widget build(BuildContext context) {
    final (content, button) = switch (page) {
      0 => (choose(), null),
      _ when strong => (strongSteps(), null),
      1 => (
        ListView(
          padding: EdgeInsets.zero,
          children: [
            title('The site filter'),
            body(
              'Paladin filters the names of sites through a family DNS service that blocks adult sites. Android shows this as a VPN, but only site names go through it: everything else goes out as usual, and nothing is recorded.',
            ),
            const SizedBox(height: 20),
            reason(
              'Without it there is nothing to block adult sites on this phone.',
              'Ask to remove Paladin in Paladin; it waits your time lock, then lets go.',
            ),
            done(filterOk, 'The filter is allowed.'),
            const SizedBox(height: 12),
            Text(
              'For the firmest setup: Settings, Network, VPN, Paladin, then switch on Always-on VPN and Block connections without VPN.',
              style: soft(context, 15),
            ),
          ],
        ),
        filterOk
            ? ('Continue', () => setState(() => page = 2))
            : (
                'Allow the filter',
                () async {
                  await Paladin.ask('allowFilter');
                  await refresh();
                },
              ),
      ),
      2 => (
        ListView(
          padding: EdgeInsets.zero,
          children: [
            title('Keep it from being switched off'),
            body(
              "Android's accessibility setting lets Paladin step back from a Settings screen that would switch it off, and point you here, where switching off waits your time lock.",
            ),
            const SizedBox(height: 20),
            reason(
              'In a weak moment, switching the filter off in Settings takes two taps. This makes it a request that waits.',
              'Ask to remove Paladin in Paladin. Once the wait is over, Paladin stops stepping in, and you can switch the setting off.',
            ),
            const SizedBox(height: 4),
            Text(
              'It reads only the words on Settings and installer screens. If your phone says this setting is restricted, open Paladin\'s app info, tap the three dots, and choose Allow restricted settings first.',
              style: soft(context, 14),
            ),
            done(shieldOk, 'Accessibility is on for Paladin.'),
          ],
        ),
        shieldOk ? ('Continue', () => setState(() => page = 3)) : ('Open the setting', () => Paladin.ask('openShield')),
      ),
      3 => (
        ListView(
          padding: EdgeInsets.zero,
          children: [
            title('Uninstall protection'),
            body('As a device admin, Paladin can\'t be uninstalled until it\'s let go.'),
            const SizedBox(height: 20),
            reason(
              'Otherwise uninstalling would remove every protection at once, with no wait.',
              'Ask to remove Paladin. When the wait is over, it lets go and you can uninstall it like any app.',
            ),
            done(protectionOk, 'Uninstall protection is on.'),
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
      canPop: page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => page = strong ? 0 : page - 1);
      },
      child: Backdrop(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepHeader(step: page + 1, onBack: page == 0 ? null : () => setState(() => page = strong ? 0 : page - 1)),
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
        title('How firm should Paladin be?'),
        body('Both block adult sites. They differ in how hard Paladin is to switch off.'),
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
      title('Strong mode needs a computer once'),
      body(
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
      body('Changed your mind? Go back and pick Standard.'),
    ],
  );
}
