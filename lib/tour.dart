import 'package:flutter/material.dart';

import 'paladin.dart';
import 'widgets.dart';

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
  int passMinutes = 60;
  bool blockInstalls = true;
  bool dnsFilter = true;
  final protectedApps = <App>[];
  final pin = TextEditingController();
  final pin2 = TextEditingController();
  String? error;

  void next() => setState(() {
        error = null;
        page++;
      });

  Future<void> finish() async {
    final reply = await Paladin.call('finishSetup', {
      'mode': mode,
      'pin': mode == 'child' ? pin.text : null,
      'delayHours': delayHours,
      'passesPerWeek': mode == 'child' ? 0 : passesPerWeek,
      'passMinutes': passMinutes,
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
    final pages = [welcome, guard, blocks, ready];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Header(),
            const SizedBox(height: 24),
            pages[page](),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: Colors.red))),
          ],
        ),
      ),
    );
  }

  Widget title(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)));

  Widget body(String t) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(t, style: const TextStyle(fontSize: 15, color: soft, height: 1.4)));

  Widget welcome() {
    if (!widget.owner) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        title('One step on a computer first'),
        body('Paladin can only enforce its rules once it\'s in charge of the phone. Android allows that only through a one-time setup from a computer, over USB, on a phone with no accounts signed in.'),
        const Section(children: [
          SelectableText('adb shell dpm set-device-owner com.amrogad.paladin/.Admin', style: TextStyle(fontFamily: 'monospace')),
        ]),
        body('After that, open Paladin again to continue.'),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      title('Welcome to Paladin'),
      body('Paladin blocks adult content on this phone. Nothing leaves the phone, and nothing you browse is recorded.'),
      const Text('Who is this phone for?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      choice('Me', 'I want help staying away from it. Loosening a rule makes me wait.', 'self'),
      choice('My child', 'A parent PIN guards every looser setting.', 'child'),
      const SizedBox(height: 8),
      FilledButton(onPressed: next, child: const Text('Next')),
    ]);
  }

  Widget choice(String label, String note, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: () => setState(() => mode = value),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mode == value ? blue : Colors.transparent, width: 2),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(note, style: const TextStyle(color: soft)),
            ]),
          ),
        ),
      );

  Widget guard() {
    if (mode == 'child') {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        title('Parent PIN'),
        body('Only someone with this PIN can loosen a rule, start a pass or remove Paladin. Making things stricter never needs it.'),
        TextField(controller: pin, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN (4 or more digits)')),
        const SizedBox(height: 8),
        TextField(controller: pin2, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Same PIN again')),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (pin.text.length < 4 || int.tryParse(pin.text) == null) {
              setState(() => error = 'Use at least 4 digits.');
            } else if (pin.text != pin2.text) {
              setState(() => error = 'The two PINs don\'t match.');
            } else {
              next();
            }
          },
          child: const Text('Next'),
        ),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      title('Your time lock'),
      body('Making Paladin stricter always happens right away. Loosening it, like turning a block off or allowing an app, waits. The wait gives an urge time to pass.'),
      const Text('How long should loosening wait?'),
      const SizedBox(height: 8),
      Choices<int>(values: const [1, 24, 72, 168], selected: delayHours, label: delayText, onPick: (h) => setState(() => delayHours = h)),
      const SizedBox(height: 24),
      title('Passes'),
      body('A pass turns everything off for a short time, a few times a week. It comes back on by itself.'),
      Row(children: [
        const Expanded(child: Text('Passes per week')),
        Counter(value: passesPerWeek, onChanged: (v) => setState(() => passesPerWeek = v)),
      ]),
      const Text('Pass length'),
      const SizedBox(height: 8),
      Choices<int>(values: const [30, 60, 90, 120], selected: passMinutes, label: (m) => '$m min', onPick: (m) => setState(() => passMinutes = m)),
      const SizedBox(height: 20),
      FilledButton(onPressed: next, child: const Text('Next')),
    ]);
  }

  Widget blocks() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      title('What to block'),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Filter adult sites'),
        subtitle: const Text('Every app goes through a family DNS filter. Game, movie and download sites stay open.', style: TextStyle(color: soft)),
        value: dnsFilter,
        onChanged: (v) => setState(() => dnsFilter = v),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Block new apps'),
        subtitle: const Text('Apps installed from now on stay hidden until they\'re allowed.', style: TextStyle(color: soft)),
        value: blockInstalls,
        onChanged: (v) => setState(() => blockInstalls = v),
      ),
      const SizedBox(height: 12),
      const Text('Protect apps', style: TextStyle(fontWeight: FontWeight.w600)),
      body('Protected apps can\'t have their data cleared, be force stopped or be uninstalled. Protect the browser and any app with its own safe-mode setting, so that setting can\'t be reset.'),
      for (final a in protectedApps)
        Row(children: [
          Expanded(child: Text(a.label)),
          IconButton(onPressed: () => setState(() => protectedApps.remove(a)), icon: const Icon(Icons.close, size: 18)),
        ]),
      TextButton.icon(
        onPressed: () async {
          final app = await pickApp(context, exclude: {for (final a in protectedApps) a.pkg});
          if (app != null) setState(() => protectedApps.add(app));
        },
        icon: const Icon(Icons.add),
        label: const Text('Protect an app'),
      ),
      const SizedBox(height: 20),
      FilledButton(onPressed: next, child: const Text('Next')),
    ]);
  }

  Widget ready() {
    final lines = [
      mode == 'child' ? 'Looser changes need the parent PIN.' : 'Looser changes wait ${delayText(delayHours)}.',
      if (mode == 'self') '$passesPerWeek passes a week, $passMinutes minutes each.',
      dnsFilter ? 'Adult sites are filtered.' : 'Sites are not filtered.',
      blockInstalls ? 'New apps stay hidden until allowed.' : 'New apps are not blocked.',
      if (protectedApps.isNotEmpty) 'Protected: ${protectedApps.map((a) => a.label).join(', ')}.',
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      title('Ready'),
      body('Paladin turns on as soon as you finish. You can make it stricter any time.'),
      Section(children: [for (final l in lines) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(l))]),
      const SizedBox(height: 12),
      FilledButton(onPressed: finish, child: const Text('Turn Paladin on')),
    ]);
  }
}
