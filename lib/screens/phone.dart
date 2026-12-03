import 'dart:async';

import 'package:flutter/material.dart';

import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';

/// One paired phone: its name and model, and for a child's phone managed from here, that phone's own rules.
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key, required this.id, this.group});

  /// The phone's id.
  final String id;

  /// The child's group, for a child's phone managed from here. Null for a phone that shares this one's rules, or
  /// a parent's phone seen from a child's.
  final String? group;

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

  ChildPhone? get kid => s?.children.where((c) => c.group == widget.group).firstOrNull;

  Device? get phone => widget.group != null ? kid?.phone : s?.devices.where((d) => d.id == widget.id).firstOrNull;

  Future<void> act(String method, Map<String, Object?> args) async {
    String reply;
    try {
      reply = await Paladin.call(method, args);
    } catch (_) {
      reply = "That didn't work. Nothing was changed; try again.";
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reply)));
    await refresh();
  }

  Future<void> change(String action, String value) => act('kid', {'group': widget.group, 'action': action, 'value': value});

  Future<bool> sure(String title, String text, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(yes)),
          ],
        ),
      ) ==
      true;

  Future<void> rename(Device p) async {
    final controller = TextEditingController(text: p.label ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Pal.of(c).card,
        title: const Text('Rename'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: p.name, border: const OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, controller.text), child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (name != null) await act('rename', {'id': p.id, 'name': name});
  }

  @override
  Widget build(BuildContext context) {
    final p = phone;
    final k = kid;
    return Backdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const BackLink(),
          const SizedBox(height: 16),
          if (s != null && p == null)
            Text("This phone isn't paired with this one any more.", style: ink(context, 17))
          else if (p != null) ...[
            Row(
              children: [
                Expanded(child: Text(p.title, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4))),
                IconButton(
                  tooltip: 'Rename',
                  onPressed: () => rename(p),
                  icon: Icon(Icons.edit_rounded, color: Pal.of(context).soft),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text([if (p.title != p.name) p.name, p.when].join(' · '), style: soft(context, 15)),
            const SizedBox(height: 20),
            if (k != null) ...childCards(k) else ownCard(),
          ],
        ],
      ),
    );
  }

  Widget ownCard() => s!.child
      ? const PCard(title: 'Manages this phone', note: "It can change this phone's rules over your home Wi-Fi.", children: [])
      : const PCard(
          title: 'Shares your rules',
          note: 'This phone and that one follow the same rules. A change on either reaches the other over your home Wi-Fi.',
          children: [],
        );

  List<Widget> childCards(ChildPhone k) {
    final who = k.phone.title;
    return [
      PCard(
        children: [
          Text(k.paused ? 'Paused' : 'Protection is on', style: ink(context, 24, FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            k.paused ? 'Everything is off on this phone until you turn it back on.' : 'Loosening needs you: from here, or with the parent PIN on that phone.',
            style: soft(context, 15),
          ),
          const SizedBox(height: 16),
          if (k.paused)
            PButton('Turn everything back on', onTap: () => change('resume', ''))
          else
            PButton(
              'Pause this phone',
              look: Look.secondary,
              onTap: () async {
                if (await sure('Pause $who?', 'Everything is off on that phone until you turn it back on.', 'Pause')) await change('pause', '');
              },
            ),
        ],
      ),
      PCard(
        title: 'Blocking',
        children: [
          SettingRow(
            title: 'Filter adult sites',
            trailing: PSwitch(value: k.siteFilter, onChanged: (v) => change('siteFilter', '$v')),
          ),
        ],
      ),
      PCard(
        title: 'Blocked for $who',
        note: 'Apps, sites and words. They stay blocked until you take them off.',
        children: [
          if (k.rules.isEmpty) Text('Nothing yet.', style: soft(context, 15)),
          for (final (i, r) in k.rules.indexed) ...[
            if (i > 0) const Line(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  IconTile(switch (r.kind) {
                    'site' => Icons.language_rounded,
                    'word' => Icons.text_fields_rounded,
                    _ => Icons.apps_rounded,
                  }),
                  const SizedBox(width: 14),
                  Expanded(child: Text(r.kind == 'app' ? capitalized(r.name) : r.name, style: ink(context, 17))),
                  IconButton(
                    tooltip: 'Unblock',
                    onPressed: () => change('rule', '${r.key} off'),
                    icon: Icon(Icons.close_rounded, color: Pal.of(context).soft, size: 22),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          PButton(
            '+  Block something',
            look: Look.secondary,
            height: 48,
            onTap: () async {
              final rule = await addRule(context, child: who);
              if (rule != null) await change('rule', '${rule.$1} ${rule.$2}');
            },
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
        child: Text("Changes apply at once. They reach $who's phone over your home Wi-Fi, when both phones are on it.", style: soft(context, 14)),
      ),
      PButton(
        'Stop managing this phone',
        look: Look.plain,
        onTap: () async {
          if (!await sure('Stop managing $who?', 'That phone keeps its rules. To manage it again, pair the two phones again.', 'Stop')) return;
          await act('unmanage', {'group': k.group});
          if (mounted) Navigator.pop(context);
        },
      ),
    ];
  }
}
