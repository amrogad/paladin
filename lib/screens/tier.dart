import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'dns.dart';
import 'standard.dart';

/// Standard or Strong, from More: which one this phone uses, what each means, the Standard permissions with a
/// way to turn each back on, and the steps to switch to Strong. The setup asks once; this is where it stays.
class TierScreen extends StatefulWidget {
  const TierScreen({super.key});

  @override
  State<TierScreen> createState() => _TierScreenState();
}

class _TierScreenState extends State<TierScreen> with WidgetsBindingObserver {
  PaladinState? s;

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

  // Back from Android's Settings: show what changed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    try {
      final next = await Paladin.state();
      if (mounted) setState(() => s = next);
    } catch (_) {}
  }

  Widget status(String title, bool on, VoidCallback turnOn) => SettingRow(
    title: title,
    trailing: on
        ? Text(capitalized(context.l.on), style: ink(context, 16, FontWeight.w600))
        : PButton(context.l.turnItOn, look: Look.secondary, height: 40, wide: false, radius: 12, size: 15, onTap: turnOn),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final st = s;
    return Backdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const BackLink(),
          const SizedBox(height: 16),
          Text(l.tierRow, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4)),
          if (st != null) ...[
            const SizedBox(height: 8),
            Text(l.thisPhoneUses(st.owner ? l.strong : l.standard), style: soft(context, 17)),
            const SizedBox(height: 20),
            PCard(
              title: l.standard,
              note: l.tierStandardNote,
              badge: st.owner ? null : l.inUse,
              children: [
                // Strong to Standard is looser, so it isn't a tap: it goes through removing Paladin.
                if (st.owner) Text(l.toStandard, style: soft(context, 15)),
                if (!st.owner && !st.parent) ...[
                  if (st.dnsFilter) ...[status(l.privateDns, st.standard['dnsSet'] == true, () => showDnsHelp(context, st.dnsHost)), const Line(space: 12)],
                  status(l.guardTitle, st.standard['shield'] == true, () async {
                    await askToTurnOnGuard(context);
                    await refresh();
                  }),
                  const Line(space: 12),
                  status(l.uninstallProtection, st.standard['protection'] == true, () async {
                    await Paladin.ask('allowProtection');
                    await refresh();
                  }),
                ],
              ],
            ),
            PCard(
              title: l.strong,
              note: l.strongNote,
              badge: st.owner ? l.inUse : null,
              children: [
                if (!st.owner) ...[Text(l.switchToStrong, style: ink(context, 17, FontWeight.w600)), const SizedBox(height: 10), ...strongStepList(context)],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
