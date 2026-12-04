import 'package:flutter/material.dart';

import 'l10n/words.dart';
import 'platform/models.dart';
import 'platform/paladin.dart';
import 'screens/home.dart';
import 'screens/intro.dart';
import 'screens/tour.dart';
import 'widgets/widgets.dart';

void main() => runApp(const PaladinApp());

class PaladinApp extends StatelessWidget {
  const PaladinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paladin',
      debugShowCheckedModeBanner: false,
      theme: paladinTheme(Brightness.light),
      darkTheme: paladinTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Start(),
    );
  }
}

/// Shows the tour until the phone is set up, then the home screen.
class Start extends StatefulWidget {
  const Start({super.key});

  @override
  State<Start> createState() => _StartState();
}

class _StartState extends State<Start> {
  PaladinState? state;
  String? error;

  /// The tour's pages ran at this start, for someone who asked for them every time.
  bool toured = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final s = await Paladin.state();
      setState(() => state = s);
    } catch (e) {
      setState(() => error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    if (s == null) {
      final failed = error != null;
      return Backdrop(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(failed ? context.l.cantReadSettings : context.l.starting, textAlign: TextAlign.center, style: ink(context, 17, FontWeight.w600)),
                if (failed) ...[
                  const SizedBox(height: 8),
                  Text(context.l.protectionStaysOn, textAlign: TextAlign.center, style: soft(context, 15)),
                  const SizedBox(height: 20),
                  PButton(
                    context.l.tryAgain,
                    onTap: () {
                      setState(() => error = null);
                      load();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    // A parent's phone that starts protecting itself goes straight to "For me".
    if (!s.setupDone) return Tour(owner: s.owner, forMe: s.parent, onDone: load);
    if (s.tourAtStart && !toured) return Intro(onDone: () => setState(() => toured = true));
    return Home(onReload: load);
  }
}
