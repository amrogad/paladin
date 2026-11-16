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
    return MaterialApp(
      title: 'Paladin',
      debugShowCheckedModeBanner: false,
      theme: paladinTheme(Brightness.light),
      darkTheme: paladinTheme(Brightness.dark),
      themeMode: ThemeMode.system,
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
      return Backdrop(child: Center(child: Text(error ?? 'Starting…', style: soft(context, 15))));
    }
    if (!s.setupDone) return Tour(owner: s.owner, onDone: load);
    return const Home();
  }
}
