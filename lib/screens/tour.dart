import 'package:flutter/material.dart';

import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'home.dart' show appIcon;
import 'standard.dart';

/// First run: who the phone is for, how loosening is guarded, and what to block.
class Tour extends StatefulWidget {
  const Tour({super.key, required this.owner, required this.onDone});

  final bool owner;
  final VoidCallback onDone;

  @override
  State<Tour> createState() => _TourState();
}

class _TourState extends State<Tour> {
  int page = 0;
  String mode = 'self';
  int delayHours = 24;
  int passesPerWeek = 4;
  int passMinutes = 120;
  int weekStart = 24;
  bool blockInstalls = true;
  bool dnsFilter = true;
  final protectedApps = <App>[];
  String? firstPin;
  String? pin;
  String? pinError;
  String? error;
  bool standardReady = false;

  void go(int to) => setState(() {
    error = null;
    page = to;
  });

  Future<void> finish() async {
    final reply = await Paladin.call('finishSetup', {
      'mode': mode,
      'pin': mode == 'child' ? pin : null,
      'delayHours': delayHours,
      'passesPerWeek': mode == 'child' ? 0 : passesPerWeek,
      'passMinutes': passMinutes,
      'weekStart': weekStart,
      'blockInstalls': blockInstalls,
      'dnsFilter': dnsFilter,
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
    // Without device owner: the Standard permissions first (or the Strong steps), then the same tour.
    if (!widget.owner && !standardReady) return StandardSetup(onReady: () => setState(() => standardReady = true));
    final (body, button) = switch (page) {
      0 => (welcome(), null),
      1 when mode == 'child' => (pinPage(), null),
      1 => (guard(), ('Continue', () => go(2))),
      // Blocking new apps and protecting apps need device owner, so Standard skips that page.
      2 when !widget.owner => (ready(), ('Turn Paladin on', finish)),
      2 => (blocks(), ('Continue', () => go(3))),
      _ => (ready(), ('Turn Paladin on', finish)),
    };
    return PopScope(
      canPop: page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Backdrop(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepHeader(step: page + 1, onBack: page == 0 ? null : back),
              const SizedBox(height: 24),
              Expanded(child: body),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
                ),
              if (button != null) ...[const SizedBox(height: 12), PButton(button.$1, onTap: button.$2)],
            ],
          ),
        ),
      ),
    );
  }

  void back() {
    if (page == 1 && mode == 'child' && firstPin != null) {
      setState(() {
        firstPin = null;
        pinError = null;
      });
      return;
    }
    go(page - 1);
  }

  Widget title(String t) => Text(t, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4, height: 1.15));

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
            go(1);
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
        const SizedBox(height: 16),
        const Align(alignment: Alignment.centerLeft, child: Logo(height: 50)),
        const SizedBox(height: 36),
        title('Welcome to Paladin'),
        body('Paladin blocks adult content on this phone. It works offline, with no account and no ads.'),
        const SizedBox(height: 48),
        Text('Who is this phone for?', style: ink(context, 19, FontWeight.w800)),
        const SizedBox(height: 14),
        who('self', Icons.person_outline_rounded, 'Me', 'Set a time lock and weekly passes.'),
        who('child', Icons.family_restroom_rounded, 'My child', 'Lock settings with a parent PIN.'),
      ],
    );
  }

  Widget pinPage() {
    final confirming = firstPin != null;
    return PinPad(
      title: 'Set a parent PIN',
      note: 'Only someone with this PIN can loosen rules or remove Paladin.',
      hint: confirming ? 'Enter the same PIN again' : null,
      error: pinError,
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
          pinError = 'The two PINs didn\'t match. Start again.';
        }
      }),
    );
  }

  Widget guard() => ListView(
    padding: EdgeInsets.zero,
    children: [
      title('Time lock and passes'),
      body('Choose how firm Paladin should be. Stricter changes always apply right away.'),
      const SizedBox(height: 24),
      PCard(
        children: [
          LengthPicker(
            title: 'Time lock',
            note: 'Looser changes wait this long first.',
            value: delayHours,
            units: const [('hours', 1), ('days', 24)],
            onSet: (h) => setState(() => delayHours = h),
          ),
        ],
      ),
      PCard(
        children: [
          SettingRow(
            title: 'Passes per week',
            note: 'A pass lifts blocks for a short time.',
            trailing: Counter(value: passesPerWeek, onChanged: (v) => setState(() => passesPerWeek = v)),
          ),
          const Line(space: 14),
          LengthPicker(
            title: 'Pass length',
            note: 'How long a pass lasts.',
            value: passMinutes,
            units: const [('minutes', 1), ('hours', 60)],
            onSet: (m) => setState(() => passMinutes = m),
          ),
          const Line(space: 14),
          WeekStartPicker(note: "When the week's passes come back.", value: weekStart, onSet: (v) => setState(() => weekStart = v)),
        ],
      ),
    ],
  );

  Widget blocks() {
    final pal = Pal.of(context);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        title('What to block'),
        body('Pick what Paladin covers on this phone.'),
        const SizedBox(height: 24),
        PCard(
          children: [
            SettingRow(
              title: 'Block new apps',
              note: 'Blocked until you allow them.',
              trailing: PSwitch(value: blockInstalls, onChanged: (v) => setState(() => blockInstalls = v)),
            ),
            const Line(space: 14),
            SettingRow(
              title: 'Filter adult sites',
              note: 'Checked on this phone, offline.',
              trailing: PSwitch(value: dnsFilter, onChanged: (v) => setState(() => dnsFilter = v)),
            ),
          ],
        ),
        PCard(
          title: 'Protect apps',
          note:
              'Protected apps can\'t have their data cleared, be force stopped or be uninstalled. Protect the browser and any app with its own safe-content setting.',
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
                    Text(protectedApps.isEmpty ? 'Pick apps' : 'Pick other apps', style: ink(context, 17)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget ready() {
    final rows = [
      if (mode == 'child') ('Looser changes', 'Need the parent PIN') else ('Time lock', delayText(delayHours)),
      if (mode == 'self') ('Passes', '$passesPerWeek a week, $passMinutes min each'),
      if (mode == 'self') ('Passes reset', weekStartText(weekStart)),
      ('Block new apps', blockInstalls ? 'On' : 'Off'),
      ('Filter adult sites', dnsFilter ? 'On' : 'Off'),
      if (protectedApps.isNotEmpty) ('Protected apps', protectedApps.map((a) => a.label).join(', ')),
    ];
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 16),
        const Align(alignment: Alignment.centerLeft, child: Logo(height: 50)),
        const SizedBox(height: 36),
        title('Ready when you are'),
        body('Here\'s what Paladin will do. You can make it stricter any time.'),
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
                      child: Text(v, textAlign: TextAlign.right, style: ink(context, 16, FontWeight.w600)),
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
