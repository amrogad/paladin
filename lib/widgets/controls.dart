import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/words.dart';
import 'theme.dart';

enum Look { primary, secondary, plain }

/// A button in one of the design's three styles.
class PButton extends StatelessWidget {
  const PButton(this.label, {super.key, required this.onTap, this.look = Look.primary, this.height = 52, this.wide = true, this.radius = 14, this.size = 16});

  final String label;
  final VoidCallback? onTap;
  final Look look;
  final double height;
  final bool wide;
  final double radius;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final (fill, color) = switch (look) {
      Look.primary => (blue, Colors.white),
      Look.secondary => (pal.chip, pal.ink),
      Look.plain => (Colors.transparent, pal.ink),
    };
    return SizedBox(
      width: wide ? double.infinity : null,
      height: height,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: wide ? 0 : 16),
            child: Center(
              child: Text(
                label,
                style: TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Something to type on a computer, in a box with a copy button. Left to right in every language.
class CommandBox extends StatefulWidget {
  const CommandBox(this.text, {super.key});

  final String text;

  @override
  State<CommandBox> createState() => _CommandBoxState();
}

class _CommandBoxState extends State<CommandBox> {
  bool copied = false;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final label = copied ? context.l.copied : context.l.copy;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
        decoration: BoxDecoration(color: pal.chip, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Expanded(
              child: SelectableText(
                widget.text,
                style: TextStyle(fontFamily: 'monospace', fontSize: 14, height: 1.4, color: pal.ink),
              ),
            ),
            IconButton(
              tooltip: label,
              icon: Icon(copied ? Icons.check_rounded : Icons.copy_rounded, size: 20, color: pal.ink, semanticLabel: label),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: widget.text));
                if (mounted) setState(() => copied = true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Equal-width picks in one row, like 1 hour / 24 hours / 3 days / 7 days.
class Choices<T> extends StatelessWidget {
  const Choices({super.key, required this.values, required this.selected, required this.label, required this.onPick});

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, v) in values.indexed) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: PButton(
            label(v),
            look: v == selected ? Look.primary : Look.secondary,
            height: 44,
            radius: 12,
            size: 15,
            onTap: v == selected ? null : () => onPick(v),
          ),
        ),
      ],
    ],
  );
}

/// The design's switch: a blue pill with a white knob that carries a check when on.
class PSwitch extends StatelessWidget {
  const PSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 52,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? blue : pal.track.withValues(alpha: pal.track.a * 2),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: value ? const Icon(Icons.check_rounded, size: 17, color: blue) : null,
          ),
        ),
      ),
    );
  }
}

/// A row with a title and a note on the left and a control on the right.
class SettingRow extends StatelessWidget {
  const SettingRow({super.key, required this.title, this.note, required this.trailing});

  final String title;
  final String? note;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: ink(context, 17, FontWeight.w600)),
            if (note != null) ...[const SizedBox(height: 2), Text(note!, style: soft(context, 14))],
          ],
        ),
      ),
      const SizedBox(width: 12),
      trailing,
    ],
  );
}

class Counter extends StatelessWidget {
  const Counter({super.key, required this.value, required this.onChanged, this.min = 0, this.max = 14});

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  Widget _round(BuildContext context, IconData icon, VoidCallback? onTap) {
    final pal = Pal.of(context);
    return Material(
      color: pal.chip,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 20, color: onTap == null ? pal.soft : pal.ink)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _round(context, Icons.remove_rounded, value > min ? () => onChanged(value - 1) : null),
      SizedBox(
        width: 40,
        child: Text('$value', textAlign: TextAlign.center, style: ink(context, 20, FontWeight.w600)),
      ),
      _round(context, Icons.add_rounded, value < max ? () => onChanged(value + 1) : null),
    ],
  );
}

class Progress extends StatelessWidget {
  const Progress({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: LinearProgressIndicator(value: value, minHeight: 4, color: blue, backgroundColor: Pal.of(context).track),
  );
}

/// A setting shown as its value, with a chevron; tapping it opens an editor.
class ValueRow extends StatelessWidget {
  const ValueRow({super.key, required this.title, required this.value, required this.onTap});

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(title, style: ink(context, 17, FontWeight.w600))),
          Text(value, style: soft(context, 16)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: Pal.of(context).soft),
        ],
      ),
    ),
  );
}

/// The time lock, shown big with a lock: how long unblocking waits. Tap to change it.
class LockTile extends StatelessWidget {
  const LockTile({super.key, required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: blue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.lock_clock_rounded, color: blue, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l.timeLock, style: soft(context, 14)),
                Text(value, style: ink(context, 26, FontWeight.w600).copyWith(letterSpacing: -0.3)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: Pal.of(context).soft),
        ],
      ),
    ),
  );
}

/// A small blue pill with an icon, like the time lock under "Protection is on".
class Pill extends StatelessWidget {
  const Pill(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: blue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: blue),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: ink(context, 14, FontWeight.w600).copyWith(color: blue))),
      ],
    ),
  );
}
