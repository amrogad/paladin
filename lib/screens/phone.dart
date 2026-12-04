import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';

/// Another of the owner's phones that shares this one's rules, or, on a child's phone, a parent's phone that
/// manages it: its name, its model and when it last synced. A child's phone managed from here opens Home instead.
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key, required this.id});

  /// The phone's id.
  final String id;

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  PaladinState? s;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    refresh();
    // Shows a sync as it happens.
    timer = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    try {
      final next = await Paladin.state();
      if (mounted) setState(() => s = next);
    } catch (_) {}
  }

  Device? get phone => s?.devices.where((d) => d.id == widget.id).firstOrNull;

  Future<void> rename(Device p) async {
    final name = await askPhoneName(context, p);
    if (name == null) return;
    final reply = await Paladin.call('rename', {'id': p.id, 'name': name});
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said(context.l, reply))));
    await refresh();
  }

  /// Another of the owner's phones: this phone stops sharing rules with it. Each keeps the rules it has, so it's
  /// at once.
  Future<void> unpair(Device p) async {
    final l = context.l;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.unpairTitle(p.title)),
        content: Text(l.unpairBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.notNow)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.unpair)),
        ],
      ),
    );
    if (yes != true) return;
    final reply = await Paladin.call('unpair');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said(l, reply))));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = phone;
    return Backdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const BackLink(),
          const SizedBox(height: 16),
          if (s != null && p == null)
            Text(context.l.notPairedAnyMore, style: ink(context, 17))
          else if (p != null) ...[
            PhoneTitle(title: p.title, sub: [if (p.title != p.name) p.name, syncedText(context.l, p.ago)].join(' · '), onRename: () => rename(p)),
            const SizedBox(height: 20),
            if (s!.child)
              PCard(title: context.l.managesThisPhone, children: const [])
            else ...[
              PCard(title: context.l.sharesYourRules, note: context.l.changeReaches, children: const []),
              MoreList(rows: [MoreRow(context.l.unpair, onTap: () => unpair(p))]),
            ],
          ],
        ],
      ),
    );
  }
}
