import 'dart:async';

import 'package:flutter/material.dart';

import 'paladin.dart';
import 'widgets.dart';

/// Pairing over the home Wi-Fi: one device shows a 6-digit code, the other types it in.
class PairScreen extends StatefulWidget {
  const PairScreen({super.key});

  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  List<Offer> offers = [];
  String? code;
  String? message;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    look();
    timer = Timer.periodic(const Duration(seconds: 2), (_) => look());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> look() async {
    final found = await Paladin.offers();
    if (mounted) setState(() => offers = found);
  }

  Future<void> showCode() async {
    final c = await Paladin.call('pairShow');
    setState(() => code = c);
  }

  Future<void> join(Offer o) async {
    final controller = TextEditingController();
    final typed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cream,
        title: Text('Pair with ${o.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(hintText: 'The 6-digit code it shows'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Pair')),
        ],
      ),
    );
    if (typed == null || typed.isEmpty) return;
    setState(() => message = 'Pairing…');
    final reply = await Paladin.call('pairJoin', {'ip': o.ip, 'port': o.port, 'code': typed});
    if (mounted) setState(() => message = reply);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: gold, title: const Text('Pair a device')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Section(
            note: 'Paired devices share passes, the time lock and the site filter over your home Wi-Fi. '
                'Nothing goes through the internet. Both devices need to be on the same Wi-Fi now.',
            children: [],
          ),
          Section(
            title: 'Devices showing a code',
            note: 'On your computer, open Paladin and choose Pair a phone. It shows up here.',
            children: [
              if (offers.isEmpty) const Text('Looking…', style: TextStyle(color: soft)),
              for (final o in offers)
                Row(children: [
                  Expanded(child: Text(o.name)),
                  FilledButton(onPressed: () => join(o), child: const Text('Pair')),
                ]),
            ],
          ),
          Section(
            title: 'Or show a code here',
            note: 'For pairing another phone, or a computer that asks for a code.',
            children: [
              if (code != null) Text(code!, style: const TextStyle(fontSize: 18)),
              TextButton(onPressed: showCode, child: Text(code == null ? 'Show a code' : 'New code')),
            ],
          ),
          if (message != null) Padding(padding: const EdgeInsets.all(8), child: Text(message!, style: const TextStyle(color: soft))),
        ],
      ),
    );
  }
}
