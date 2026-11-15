import 'package:flutter/material.dart';

import 'home.dart';
import 'paladin.dart';
import 'tour.dart';
import 'widgets.dart';

void main() => runApp(const PaladinApp());

class PaladinApp extends StatelessWidget {
  const PaladinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.light(useMaterial3: true);
    return MaterialApp(
      title: 'Paladin',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: gold,
        colorScheme: base.colorScheme.copyWith(primary: blue, surface: cream, onSurface: navy),
        textTheme: base.textTheme.apply(bodyColor: navy, displayColor: navy),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : navy),
          trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? blue : gold),
        ),
      ),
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
      return Scaffold(body: Center(child: Text(error ?? 'Starting…', style: const TextStyle(color: soft))));
    }
    if (!s.setupDone) return Tour(owner: s.owner, onDone: load);
    return const Home();
  }
}
