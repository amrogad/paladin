import 'dart:async';

import 'package:flutter/material.dart';

import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';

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
    // A six-digit code, or a message (pairing waits the time lock).
    setState(() {
      if (RegExp(r'^\d{6}$').hasMatch(c.trim())) {
        code = c.trim();
      } else {
        message = c;
      }
    });
  }

  Future<void> join(Offer o) async {
    final controller = TextEditingController();
    final typed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Pal.of(context).card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Pair with ${o.name}', style: ink(context, 20, FontWeight.w800)),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: ink(context, 22, FontWeight.w600).copyWith(letterSpacing: 6),
          decoration: InputDecoration(
            hintText: 'The 6-digit code it shows',
            hintStyle: soft(context, 15).copyWith(letterSpacing: 0),
            border: const OutlineInputBorder(),
          ),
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
    return Backdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chevron_left_rounded, color: Pal.of(context).ink, size: 26),
                    Text('Back', style: ink(context, 17, FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Pair a phone', style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4)),
          const SizedBox(height: 8),
          Text(
            'Paired phones share passes, the time lock and the site filter over your home Wi-Fi. '
            'Nothing goes through the internet. Both phones need to be on the same Wi-Fi now.',
            style: soft(context, 16),
          ),
          const SizedBox(height: 24),
          PCard(
            title: 'Phones showing a code',
            note: 'On the other phone, open Paladin, tap Pair a phone, then Show a code. It shows up here.',
            children: [
              if (offers.isEmpty) Text('Looking…', style: soft(context, 15)),
              for (final (i, o) in offers.indexed) ...[
                if (i > 0) const Line(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const IconTile(Icons.smartphone_rounded),
                      const SizedBox(width: 14),
                      Expanded(child: Text(o.name, style: ink(context, 17))),
                      PButton('Pair', height: 44, wide: false, radius: 12, size: 15, onTap: () => join(o)),
                    ],
                  ),
                ),
              ],
            ],
          ),
          PCard(
            title: 'Or show a code here',
            note: 'Then pick this phone on the other one and type the code there.',
            children: [
              if (code != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(code!, style: ink(context, 32, FontWeight.w800).copyWith(letterSpacing: 6)),
                ),
              PButton(code == null ? 'Show a code' : 'New code', look: Look.secondary, height: 48, onTap: showCode),
            ],
          ),
          if (message != null) Text(message!, style: soft(context, 15)),
        ],
      ),
    );
  }
}
