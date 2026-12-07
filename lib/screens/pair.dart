import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';

/// Pairing over the home Wi-Fi, one screen per purpose, so each says only what that takes:
/// - child: this phone adds a child's phone, which shows a code; this phone types it.
/// - own: another of the owner's phones, sharing the rules. That waits the time lock on both phones first; then
///   one shows a code and the other types it.
/// - parent: this child's phone pairs with a parent's phone. After the parent PIN it shows a code for the
///   parent to type.
class PairScreen extends StatefulWidget {
  const PairScreen({super.key, this.purpose = 'child', this.pairOpen = false, this.delayMinutes = 0});

  final String purpose;

  /// Two of the owner's own phones may share their rules now (the request waited the time lock).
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

  bool get own => widget.purpose == 'own';
  bool get forParent => widget.purpose == 'parent';

  @override
  void initState() {
    super.initState();
    look();
    timer = Timer.periodic(const Duration(seconds: 2), (_) => look());
    // A child's phone has nothing to do here but show its code, so it asks for the PIN straight away.
    if (forParent) WidgetsBinding.instance.addPostFrameCallback((_) => showCode(leaveIfCancelled: true));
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
        // A parent adds children's phones; two of the owner's phones pair with each other.
        offers = [
          for (final o in found)
            if (own ? (o.role == 'self' || o.role.isEmpty) : o.role == 'child') o,
        ];
        // What came of a pairing while this phone showed its code.
        if (news != null && code != null) {
          message = news;
          code = null;
        }
      });
    } catch (_) {}
  }

  /// A child's phone pairs only with the parent PIN: asks for it once, then tries again. Null when cancelled.
  Future<String?> withPin(String method, [Map<String, Object?> args = const {}]) async {
    var reply = await Paladin.call(method, {...args, 'pin': pin});
    if (reply.contains('parent PIN') && mounted) {
      final typed = await askPin(context);
      if (typed == null) return null;
      pin = typed;
      reply = await Paladin.call(method, {...args, 'pin': pin});
      if (reply.contains('parent PIN') && mounted) {
        pin = null;
        return context.l.wrongPin;
      }
    }
    return reply;
  }

  Future<void> showCode({bool leaveIfCancelled = false}) async {
    final c = (await withPin('pairShow'))?.trim();
    if (!mounted) return;
    if (c == null) {
      if (leaveIfCancelled) Navigator.pop(context);
      return;
    }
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
        title: Text(context.l.pairWithName(o.name), style: ink(context, 20, FontWeight.w600)),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: ink(context, 22, FontWeight.w600).copyWith(letterSpacing: 6),
          decoration: InputDecoration(
            hintText: context.l.codeHint,
            hintStyle: soft(context, 15).copyWith(letterSpacing: 0),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(context.l.pair)),
        ],
      ),
    );
    if (typed == null || typed.isEmpty || !mounted) return;
    setState(() => message = context.l.pairing);
    final reply = await Paladin.call('pairJoin', {'ip': o.ip, 'port': o.port, 'code': typed});
    if (mounted) setState(() => message = reply.isEmpty ? null : reply);
  }

  /// The phones nearby showing a code, each with Pair.
  Widget showing() => PCard(
    title: context.l.phonesShowing,
    note: context.l.pairIntro,
    children: [
      if (offers.isEmpty) Text(context.l.looking, style: soft(context, 15)),
      for (final (i, o) in offers.indexed) ...[
        if (i > 0) const Line(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              const IconTile(Icons.smartphone_rounded),
              const SizedBox(width: 14),
              Expanded(child: Text(o.name, style: ink(context, 17))),
              PButton(context.l.pair, height: 44, wide: false, radius: 12, size: 15, onTap: () => join(o)),
            ],
          ),
        ),
      ],
    ],
  );

  /// This phone's code, big, with a button for a new one.
  List<Widget> codeHere() => [
    if (code != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(code!, textDirection: TextDirection.ltr, style: ink(context, 32, FontWeight.w600).copyWith(letterSpacing: 6)),
      ),
    PButton(code == null ? context.l.showCode : context.l.newCode, look: Look.secondary, height: 48, onTap: showCode),
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final (title, body) = switch (widget.purpose) {
      'parent' => (l.pairWithParent, l.pairIntro),
      'own' => (l.addOwnTitle, l.addOwnBody),
      _ => (l.addChildTitle, null),
    };
    final children = switch (widget.purpose) {
      'parent' => [PCard(note: l.parentPairBody, children: codeHere())],
      'own' when !widget.pairOpen => [
        PCard(
          note: widget.delayMinutes > 0 ? l.addOwnWaits(delayText(l, widget.delayMinutes)) : l.addOwnAsk,
          children: [
            PButton(
              l.askPairOwn,
              look: Look.secondary,
              height: 48,
              onTap: () async {
                final reply = await Paladin.call('pairAsk');
                if (mounted) setState(() => message = reply);
              },
            ),
          ],
        ),
      ],
      'own' => [PCard(note: l.addOwnOpen, children: codeHere()), showing()],
      _ => [
        PCard(
          children: [
            for (final step in [l.addChildStep1, l.addChildStep2, l.addChildStep3])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(step, style: ink(context, 16)),
              ),
          ],
        ),
        showing(),
      ],
    };
    return Backdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const BackLink(),
          const SizedBox(height: 16),
          Text(title, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4)),
          if (body != null) ...[const SizedBox(height: 8), Text(body, style: soft(context, 16))],
          const SizedBox(height: 24),
          ...children,
          if (message != null) Text(said(l, message!), style: ink(context, 15)),
        ],
      ),
    );
  }
}
