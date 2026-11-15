import 'package:flutter/material.dart';

import 'paladin.dart';

const gold = Color(0xFFF5D78E);
const cream = Color(0xFFF9E6B8);
const navy = Color(0xFF141B2D);
const soft = Color(0xFF4A5470);
const blue = Color(0xFF3B82F6);

class Section extends StatelessWidget {
  const Section({super.key, this.title, this.note, required this.children});

  final String? title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) Text(title!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          if (note != null) ...[const SizedBox(height: 2), Text(note!, style: const TextStyle(color: soft, fontSize: 13))],
          if (title != null || note != null) const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class Shield extends StatelessWidget {
  const Shield({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size * 1.15), painter: _ShieldPainter());
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h * 0.18)
      ..lineTo(w, h * 0.5)
      ..quadraticBezierTo(w, h * 0.85, w / 2, h)
      ..quadraticBezierTo(0, h * 0.85, 0, h * 0.5)
      ..lineTo(0, h * 0.18)
      ..close();
    canvas.drawPath(path, Paint()..color = blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) => const Row(children: [
        Shield(),
        SizedBox(width: 10),
        Text('Paladin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
      ]);
}

/// A row of choices where one is picked, like 1 hour / 24 hours / 3 days.
class Choices<T> extends StatelessWidget {
  const Choices({super.key, required this.values, required this.selected, required this.label, required this.onPick});

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in values)
            ChoiceChip(
              label: Text(label(v)),
              selected: v == selected,
              onSelected: (_) => onPick(v),
              selectedColor: blue,
              labelStyle: TextStyle(color: v == selected ? Colors.white : navy),
              backgroundColor: gold,
              side: BorderSide.none,
              showCheckmark: false,
            ),
        ],
      );
}

class Counter extends StatelessWidget {
  const Counter({super.key, required this.value, required this.onChanged, this.min = 0, this.max = 14});

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(onPressed: value > min ? () => onChanged(value - 1) : null, icon: const Icon(Icons.remove)),
        SizedBox(width: 28, child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))),
        IconButton(onPressed: value < max ? () => onChanged(value + 1) : null, icon: const Icon(Icons.add)),
      ]);
}

Future<String?> askPin(BuildContext context, {String title = 'Parent PIN'}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: cream,
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(hintText: 'PIN'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('OK')),
      ],
    ),
  );
}

Future<App?> pickApp(BuildContext context, {Set<String> exclude = const {}}) async {
  final apps = (await Paladin.apps()).where((a) => !exclude.contains(a.pkg)).toList();
  if (!context.mounted) return null;
  return showModalBottomSheet<App>(
    context: context,
    backgroundColor: cream,
    builder: (context) => ListView(
      children: [
        const Padding(padding: EdgeInsets.all(16), child: Text('Pick an app to protect', style: TextStyle(fontWeight: FontWeight.w600))),
        for (final a in apps) ListTile(title: Text(a.label), onTap: () => Navigator.pop(context, a)),
      ],
    ),
  );
}
