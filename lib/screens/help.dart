import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../widgets/widgets.dart';

/// Help, from More: every part of Paladin in a heading and a few plain sentences. The tour explains the basics
/// once; this is the reference that stays. A feature someone can reach gets its entry here.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final entries = [
      (l.helpBlocksTitle, l.helpBlocksBody),
      (l.timeLock, l.helpLockBody),
      (l.navPending, l.helpPendingBody),
      (l.helpPauseTitle, l.helpPauseBody),
      (l.navApps, l.helpAppsBody),
      (l.lockedNotes, l.helpNotesBody),
      (l.childrensPhones, l.helpFamilyBody),
      (l.tierRow, l.helpTierBody),
      (l.helpPrivacyTitle, l.helpPrivacyBody),
    ];
    return Backdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const BackLink(),
          const SizedBox(height: 16),
          Text(l.help, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4)),
          const SizedBox(height: 20),
          PCard(
            children: [
              for (final (i, (title, body)) in entries.indexed) ...[
                if (i > 0) const Line(space: 14),
                Text(title, style: ink(context, 17, FontWeight.w600)),
                const SizedBox(height: 4),
                Text(body, style: soft(context, 15)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
