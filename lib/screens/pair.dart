import 'dart:async';

import 'package:flutter/material.dart';

import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';

/// Pairing over the home Wi-Fi: one phone shows a 6-digit code, the other types it in. What each phone is for
/// decides the rest: a child's phone gets managed from the other one; two of the owner's own phones share rules.
class PairScreen extends StatefulWidget {
  const PairScreen({super.key, this.mode = 'self', this.pairOpen = false, this.delayMinutes = 0});

  /// What this phone is for: self, child or parent.
  final String mode;

  /// Two of the owner's own phones may share their rules now.
  final bool pairOpen;
  final int delayMinutes;

  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  List<Offer> offers = [];
  String? code;
  String? message;
  String? pin;
  Timer? timer;

  bool get child => widget.mode == 'child';
  bool get parent => widget.mode == 'parent';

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
    try {
      final (found, news) = await Paladin.offers();
      if (!mounted) return;
      setState(() {
        offers = found;
        // What came of a pairing while this phone showed its code.
        if (news != null && code != null) {
          message = news;
          code = null;
        }
      });
    } catch (_) {}
  }

  /// A child's phone pairs only with the parent PIN: asks for it once, then tries again.
  Future<String> withPin(String method, [Map<String, Object?> args = const {}]) async {
    var reply = await Paladin.call(method, {...args, 'pin': pin});
    if (reply.contains('parent PIN') && mounted) {
      final typed = await askPin(context);
      if (typed == null) return '';
      pin = typed;
      reply = await Paladin.call(method, {...args, 'pin': pin});
    }
    return reply;
  }

  Future<void> showCode() async {
    final c = (await withPin('pairShow')).trim();
    if (!mounted || c.isEmpty) return;
    setState(() {
      if (RegExp(r'^\d{6}$').hasMatch(c)) {
        code = c;
        message = null;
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
    final reply = await withPin('pairJoin', {'ip': o.ip, 'port': o.port, 'code': typed});
    if (mounted) setState(() => message = reply.isEmpty ? null : reply);
  }

  String get title => child ? "Pair with a parent's phone" : (parent ? "Add a child's phone" : 'Pair a phone');

  String get intro => child
      ? "The parent's phone then manages this phone's rules over your home Wi-Fi. Pairing needs the parent PIN."
      : parent
      ? "On your child's phone, open Paladin, go to More and tap Pair with a parent's phone. Both phones need to be on the same Wi-Fi."
      : "A child's phone pairs at once and keeps its own rules, which you manage from here. Another phone of yours shares your rules. "
            'Both phones need to be on the same Wi-Fi.';

  static String roleText(String role) => switch (role) {
    'child' => "A child's phone",
    'parent' => "A parent's phone",
    'self' => 'Set up for its owner',
    _ => 'Showing a code',
  };

  @override
  Widget build(BuildContext context) {
    return Backdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const BackLink(),
          const SizedBox(height: 16),
          Text(title, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4)),
          const SizedBox(height: 8),
          Text(intro, style: soft(context, 16)),
          const SizedBox(height: 24),
          PCard(
            title: 'Phones showing a code',
            note: "On the other phone, open Paladin's pairing page and tap Show a code. It shows up here.",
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.name, style: ink(context, 17)),
                            Text(roleText(o.role), style: soft(context, 13.5)),
                          ],
                        ),
                      ),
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
          if (!child && !parent)
            PCard(
              title: 'Another phone of yours',
              note: widget.pairOpen
                  ? 'Pairing your own phones is open now. Pair them the same way.'
                  : 'It shares your rules, so pairing it waits your time lock (${delayText(widget.delayMinutes)}). Ask on both phones.',
              children: [
                if (!widget.pairOpen)
                  PButton(
                    'Ask to pair my own phone',
                    look: Look.secondary,
                    height: 48,
                    onTap: () async {
                      final reply = await Paladin.call('pairAsk');
                      if (mounted) setState(() => message = reply);
                    },
                  ),
              ],
            ),
          if (message != null) Text(message!, style: ink(context, 15)),
        ],
      ),
    );
  }
}
