import 'package:flutter/material.dart';

import 'paladin.dart';

const blue = Color(0xFF2563EB);

/// The design's colours for one theme, read with `Pal.of(context)`.
class Pal extends ThemeExtension<Pal> {
  const Pal({
    required this.page,
    required this.glow,
    required this.card,
    required this.border,
    required this.ink,
    required this.soft,
    required this.chip,
    required this.divider,
    required this.input,
    required this.track,
    required this.shadow,
  });

  final Color page;
  final bool glow;
  final Color card;
  final Color border;
  final Color ink;
  final Color soft;
  final Color chip;
  final Color divider;
  final Color input;
  final Color track;
  final bool shadow;

  static const light = Pal(
    page: Color(0xFFEFF4FC),
    glow: true,
    card: Colors.white,
    border: Color(0xFFDFE7F5),
    ink: Color(0xFF141B2D),
    soft: Color(0xFF4A5470),
    chip: Color(0xFFE7EEFA),
    divider: Color(0x14141B2D),
    input: Color(0x80141B2D),
    track: Color(0x1A141B2D),
    shadow: true,
  );

  static const dark = Pal(
    page: Color(0xFF0D1322),
    glow: false,
    card: Color(0xFF161F35),
    border: Color(0xFF222C47),
    ink: Color(0xFFF6F2E7),
    soft: Color(0xFFAAB2C7),
    chip: Color(0xFF222C47),
    divider: Color(0x14FFFFFF),
    input: Color(0x66FFFFFF),
    track: Color(0x1FFFFFFF),
    shadow: false,
  );

  static Pal of(BuildContext context) => Theme.of(context).extension<Pal>()!;

  @override
  Pal copyWith() => this;

  @override
  Pal lerp(Pal? other, double t) => t < 0.5 || other == null ? this : other;
}

ThemeData paladinTheme(Brightness brightness) {
  final pal = brightness == Brightness.light ? Pal.light : Pal.dark;
  final base = ThemeData(brightness: brightness, useMaterial3: true, fontFamily: 'Nunito');
  return base.copyWith(
    scaffoldBackgroundColor: pal.page,
    colorScheme: base.colorScheme.copyWith(primary: blue, onPrimary: Colors.white, surface: pal.card, onSurface: pal.ink),
    textTheme: base.textTheme.apply(bodyColor: pal.ink, displayColor: pal.ink, fontFamily: 'Nunito'),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: pal.ink,
      contentTextStyle: TextStyle(fontFamily: 'Nunito', fontSize: 15, color: pal.page),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    extensions: [pal],
  );
}

TextStyle ink(BuildContext c, double size, [FontWeight weight = FontWeight.w400]) =>
    TextStyle(fontSize: size, fontWeight: weight, color: Pal.of(c).ink, height: 1.3);

TextStyle soft(BuildContext c, double size) => TextStyle(fontSize: size, color: Pal.of(c).soft, height: 1.35);

/// The page: its colour, plus the soft gold light at the top in the light theme.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child, this.bottom});

  final Widget child;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Scaffold(
      bottomNavigationBar: bottom,
      body: Stack(children: [
        if (pal.glow)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 0.9,
                  colors: [const Color(0x4DFFD978), const Color(0x00FFD978)],
                  transform: const _Squash(0.55),
                ),
              ),
            ),
          ),
        SafeArea(child: child),
      ]),
    );
  }
}

/// Flattens the gradient into an ellipse, like the design's 560x300 glow.
class _Squash extends GradientTransform {
  const _Squash(this.y);
  final double y;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final top = Offset(bounds.center.dx, bounds.top);
    return Matrix4.identity()
      ..translateByDouble(top.dx, top.dy, 0, 1)
      ..scaleByDouble(1.0, y * bounds.width / bounds.height * 1.6, 1, 1)
      ..translateByDouble(-top.dx, -top.dy, 0, 1);
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.height = 44});

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset('assets/logo.png', height: height, filterQuality: FilterQuality.medium);
}

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 48,
        child: Row(children: [
          const SizedBox(width: 4),
          const Logo(height: 26),
          const SizedBox(width: 10),
          Text('Paladin', style: ink(context, 22, FontWeight.w800).copyWith(letterSpacing: -0.2)),
        ]),
      );
}

/// A white (or navy) card with the design's rounded corners, border and soft shadow.
class PCard extends StatelessWidget {
  const PCard({super.key, this.title, this.note, required this.children, this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 20)});

  final String? title;
  final String? note;
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: padding,
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: pal.border),
        boxShadow: pal.shadow
            ? const [
                BoxShadow(color: Color(0x0D14285A), blurRadius: 2, offset: Offset(0, 1)),
                BoxShadow(color: Color(0x0C14285A), blurRadius: 24, spreadRadius: -4, offset: Offset(0, 8)),
              ]
            : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (title != null) Text(title!, style: ink(context, 20, FontWeight.w800)),
        if (note != null) ...[const SizedBox(height: 4), Text(note!, style: soft(context, 14))],
        if (title != null || note != null) const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}

class Line extends StatelessWidget {
  const Line({super.key, this.space = 0});

  final double space;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.symmetric(vertical: space), child: Container(height: 1, color: Pal.of(context).divider));
}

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
            child: Center(child: Text(label, style: TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: color))),
          ),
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
  Widget build(BuildContext context) => Row(children: [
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
      ]);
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
          decoration: BoxDecoration(color: value ? blue : pal.track.withValues(alpha: pal.track.a * 2), borderRadius: BorderRadius.circular(16)),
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
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: ink(context, 17, FontWeight.w600)),
            if (note != null) ...[const SizedBox(height: 2), Text(note!, style: soft(context, 14))],
          ]),
        ),
        const SizedBox(width: 12),
        trailing,
      ]);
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
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        _round(context, Icons.remove_rounded, value > min ? () => onChanged(value - 1) : null),
        SizedBox(width: 40, child: Text('$value', textAlign: TextAlign.center, style: ink(context, 20, FontWeight.w600))),
        _round(context, Icons.add_rounded, value < max ? () => onChanged(value + 1) : null),
      ]);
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

/// A small rounded tile holding a line icon, used in lists.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: Pal.of(context).chip, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 20, color: Pal.of(context).ink),
      );
}

/// A list of tappable rows with a chevron, like Pause and Remove under "More".
class MoreList extends StatelessWidget {
  const MoreList({super.key, required this.rows});

  final List<(String, String, VoidCallback)> rows;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Container(
      decoration: BoxDecoration(color: pal.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: pal.border)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (final (i, (title, sub, onTap)) in rows.indexed) ...[
          if (i > 0) const Line(),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: ink(context, 16, FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(sub, style: soft(context, 13.5)),
                    ]),
                  ),
                  Icon(Icons.chevron_right_rounded, color: pal.soft),
                ]),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.lock_outline_rounded, size: 15, color: Pal.of(context).soft),
        const SizedBox(width: 6),
        Text('Works offline. Nothing leaves this phone.', style: soft(context, 13)),
      ]);
}

/// Back, "Step n of 4" and the progress segments at the top of each tour page.
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.step, this.onBack});

  final int step;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Column(children: [
      SizedBox(
        height: 44,
        child: Row(children: [
          if (onBack != null)
            InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: Row(children: [
                  Icon(Icons.chevron_left_rounded, color: pal.ink, size: 26),
                  Text('Back', style: ink(context, 17, FontWeight.w600)),
                ]),
              ),
            ),
          const Spacer(),
          Text('Step $step of 4', style: soft(context, 15)),
        ]),
      ),
      const SizedBox(height: 12),
      Row(children: [
        for (var i = 1; i <= 4; i++) ...[
          if (i > 1) const SizedBox(width: 6),
          Expanded(child: Container(height: 4, decoration: BoxDecoration(color: i <= step ? blue : pal.track, borderRadius: BorderRadius.circular(2)))),
        ],
      ]),
    ]);
  }
}

/// A full-screen keypad for the parent PIN. Returns the 4 digits, or null if cancelled.
Future<String?> askPin(BuildContext context, {String title = 'Parent PIN', String note = 'Enter the parent PIN to continue.'}) {
  return Navigator.push<String>(
    context,
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => Backdrop(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: PinPad(
            title: title,
            note: note,
            top: Align(
              alignment: Alignment.centerLeft,
              child: IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: Pal.of(context).ink)),
            ),
            onDone: (pin) => Navigator.pop(context, pin),
          ),
        ),
      ),
    ),
  );
}

/// Four boxes and a number pad. Calls [onDone] with the digits once four are in.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.title, required this.note, required this.onDone, this.top, this.hint, this.error});

  final String title;
  final String note;
  final Widget? top;
  final String? hint;
  final String? error;
  final ValueChanged<String> onDone;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String digits = '';

  void tap(String d) {
    if (digits.length >= 4) return;
    setState(() => digits += d);
    if (digits.length == 4) {
      final pin = digits;
      // A short beat so the fourth dot shows, then the pad clears for the next entry.
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) setState(() => digits = '');
        widget.onDone(pin);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    Widget key(String label, {Widget? child, VoidCallback? onTap}) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Material(
              color: child == null && label.isEmpty ? Colors.transparent : pal.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: child == null && label.isEmpty ? BorderSide.none : BorderSide(color: pal.border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: SizedBox(height: 54, child: Center(child: child ?? Text(label, style: ink(context, 24, FontWeight.w400)))),
              ),
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ?widget.top,
      Text(widget.title, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4)),
      const SizedBox(height: 8),
      Text(widget.note, style: soft(context, 17)),
      const SizedBox(height: 28),
      Center(child: Text(widget.hint ?? 'Enter a 4-digit PIN', style: ink(context, 16, FontWeight.w600))),
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 4; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            width: 54,
            height: 62,
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: i == digits.length ? blue : pal.border, width: i == digits.length ? 2 : 1),
            ),
            child: i < digits.length ? Center(child: Container(width: 14, height: 14, decoration: BoxDecoration(color: pal.ink, shape: BoxShape.circle))) : null,
          ),
      ]),
      const SizedBox(height: 12),
      Center(
        child: Text(widget.error ?? 'Write it down somewhere safe. Paladin can\'t reset it.',
            textAlign: TextAlign.center, style: widget.error != null ? const TextStyle(color: Color(0xFFDC2626), fontSize: 14) : soft(context, 14)),
      ),
      const Spacer(),
      for (final row in const [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
      ])
        Row(children: [for (final d in row) key(d, onTap: () => tap(d))]),
      Row(children: [
        key(''),
        key('0', onTap: () => tap('0')),
        key('', child: Icon(Icons.backspace_outlined, color: pal.ink), onTap: digits.isEmpty ? null : () => setState(() => digits = digits.substring(0, digits.length - 1))),
      ]),
    ]);
  }
}

Future<App?> pickApp(BuildContext context, {Set<String> exclude = const {}, String title = 'Pick an app to protect'}) async {
  final apps = (await Paladin.apps()).where((a) => !exclude.contains(a.pkg)).toList();
  if (!context.mounted) return null;
  final pal = Pal.of(context);
  return showModalBottomSheet<App>(
    context: context,
    backgroundColor: pal.card,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => ListView(
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), child: Text(title, style: ink(context, 20, FontWeight.w800))),
        for (final a in apps)
          ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 20), title: Text(a.label, style: ink(context, 16)), onTap: () => Navigator.pop(context, a)),
      ],
    ),
  );
}

/// Asks for a new rule: app or site, its name, and the wait. Returns ("app:snapchat", "7d") or null.
Future<(String, String)?> addRule(BuildContext context) {
  final pal = Pal.of(context);
  return showModalBottomSheet<(String, String)>(
    context: context,
    backgroundColor: pal.card,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => const RuleSheet(),
  );
}

class RuleSheet extends StatefulWidget {
  const RuleSheet({super.key});

  @override
  State<RuleSheet> createState() => _RuleSheetState();
}

class _RuleSheetState extends State<RuleSheet> {
  static const waits = [('1 day', '24'), ('3 days', '72'), ('1 week', '7d'), ('30 days', '30d'), ('Never', 'never')];
  String kind = 'app';
  int wait = 2;
  final name = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  /// Rule names are plain: no spaces, no web address parts.
  String get clean {
    var n = name.text.trim().toLowerCase().replaceAll(' ', '');
    for (final p in ['https://', 'http://', 'www.']) {
      if (n.startsWith(p)) n = n.substring(p.length);
    }
    return n.split('/').first;
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Add a rule', style: ink(context, 20, FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Unblocking it will wait this long, even when your time lock is shorter.', style: soft(context, 14)),
        const SizedBox(height: 16),
        Choices<String>(values: const ['app', 'site'], selected: kind, label: (v) => v == 'app' ? 'An app' : 'A site', onPick: (v) => setState(() => kind = v)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: TextField(
              controller: name,
              autocorrect: false,
              keyboardType: kind == 'site' ? TextInputType.url : TextInputType.text,
              style: ink(context, 16),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: kind == 'app' ? 'A word in its name, like snapchat' : 'example.com',
                hintStyle: soft(context, 15),
                filled: true,
                fillColor: pal.chip,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          if (kind == 'app') ...[
            const SizedBox(width: 8),
            PButton('Pick', look: Look.secondary, height: 52, wide: false, radius: 12, size: 15, onTap: () async {
              final app = await pickApp(context, title: 'Pick an app for the rule');
              if (app != null) setState(() => name.text = app.pkg);
            }),
          ],
        ]),
        const SizedBox(height: 8),
        Text(
          kind == 'app' ? 'It covers every app you install with this word (4 letters or more) in its name. Picking an app covers just that one.' : 'It covers the site and everything under it.',
          style: soft(context, 13.5),
        ),
        const SizedBox(height: 16),
        Text('Unblocking waits', style: ink(context, 15, FontWeight.w700)),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) => Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (i, (label, _)) in waits.indexed)
              SizedBox(
                width: (box.maxWidth - 16) / 3,
                child: PButton(label, look: i == wait ? Look.primary : Look.secondary, height: 44, radius: 12, size: 15, onTap: () => setState(() => wait = i)),
              ),
          ]),
        ),
        const SizedBox(height: 20),
        PButton('Add rule', onTap: clean.length < 2 ? null : () => Navigator.pop(context, ('$kind:$clean', waits[wait].$2))),
      ]),
    );
  }
}

/// Pass length or time lock as any amount: a number box, two units and a Set button.
class LengthPicker extends StatefulWidget {
  const LengthPicker({super.key, required this.title, required this.note, required this.value, required this.units, required this.onSet});

  final String title;
  final String note;

  /// The current value, in the smaller unit's size (minutes for passes, hours for the lock).
  final int value;

  /// Two units with their size in the smaller unit, like ('minutes', 1), ('hours', 60).
  final List<(String, int)> units;
  final ValueChanged<int> onSet;

  @override
  State<LengthPicker> createState() => _LengthPickerState();
}

class _LengthPickerState extends State<LengthPicker> {
  final box = TextEditingController();
  int unit = 0;

  @override
  void initState() {
    super.initState();
    fill();
  }

  @override
  void didUpdateWidget(LengthPicker old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) fill();
  }

  void fill() {
    unit = widget.value % widget.units[1].$2 == 0 ? 1 : 0;
    box.text = '${widget.value ~/ widget.units[unit].$2}';
  }

  String shown() {
    final (name, size) = widget.value % widget.units[1].$2 == 0 ? widget.units[1] : widget.units[0];
    final n = widget.value ~/ size;
    return '$n ${n == 1 ? name.substring(0, name.length - 1) : name}';
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SettingRow(title: widget.title, note: widget.note, trailing: Text(shown(), style: ink(context, 16, FontWeight.w600))),
      const SizedBox(height: 12),
      Row(children: [
        SizedBox(
          width: 72,
          height: 44,
          child: TextField(
            controller: box,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: ink(context, 16),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: pal.input, width: 1.5)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: blue, width: 2)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        for (final (i, (name, _)) in widget.units.indexed) ...[
          Expanded(
            child: PButton(name, look: unit == i ? Look.primary : Look.secondary, height: 44, radius: 12, size: 15, onTap: () => setState(() => unit = i)),
          ),
          const SizedBox(width: 8),
        ],
        PButton('Set', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () {
          final n = int.tryParse(box.text.trim());
          if (n == null || n <= 0) return;
          FocusScope.of(context).unfocus();
          widget.onSet(n * widget.units[unit].$2);
        }),
      ]),
    ]);
  }
}

/// A short title for a waiting change, like "Passes" or "Time lock".
String requestTitle(String what) {
  final w = what.toLowerCase();
  if (w.contains('pass-minutes') || w.startsWith('passes of') || w.contains('pass length')) return 'Passes';
  if (w.contains('passes-per-week') || w.endsWith('passes a week')) return 'Passes per week';
  if (w.contains('delay-hours') || w.endsWith('time lock')) return 'Time lock';
  return what;
}
