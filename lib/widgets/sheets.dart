import 'package:flutter/material.dart';

import '../platform/models.dart';
import '../platform/paladin.dart';
import 'controls.dart';
import 'layout.dart';
import 'theme.dart';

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
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: Pal.of(context).ink),
              ),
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
            child: SizedBox(
              height: 54,
              child: Center(child: child ?? Text(label, style: ink(context, 24, FontWeight.w400))),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?widget.top,
        Text(widget.title, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4)),
        const SizedBox(height: 8),
        Text(widget.note, style: soft(context, 17)),
        const SizedBox(height: 28),
        Center(child: Text(widget.hint ?? 'Enter a 4-digit PIN', style: ink(context, 16, FontWeight.w600))),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
                child: i < digits.length
                    ? Center(
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(color: pal.ink, shape: BoxShape.circle),
                        ),
                      )
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            widget.error ?? 'Write it down somewhere safe. Paladin can\'t reset it.',
            textAlign: TextAlign.center,
            style: widget.error != null ? const TextStyle(color: Color(0xFFDC2626), fontSize: 14) : soft(context, 14),
          ),
        ),
        const Spacer(),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(children: [for (final d in row) key(d, onTap: () => tap(d))]),
        Row(
          children: [
            key(''),
            key('0', onTap: () => tap('0')),
            key(
              '',
              child: Icon(Icons.backspace_outlined, color: pal.ink),
              onTap: digits.isEmpty ? null : () => setState(() => digits = digits.substring(0, digits.length - 1)),
            ),
          ],
        ),
      ],
    );
  }
}

Future<App?> pickApp(BuildContext context, {Set<String> exclude = const {}, String title = 'Pick an app to protect'}) async {
  final apps = (await Paladin.apps()).where((a) => !exclude.contains(a.pkg)).toList();
  if (!context.mounted) return null;
  final pal = Pal.of(context);
  // Opens almost to the top, so a long app list isn't stuck in the bottom half of the screen.
  return showModalBottomSheet<App>(
    context: context,
    backgroundColor: pal.card,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) => AppList(apps: apps, title: title, scroll: scroll),
    ),
  );
}

/// The app picker's list, with a search box once there are enough apps to need one.
class AppList extends StatefulWidget {
  const AppList({super.key, required this.apps, required this.title, required this.scroll});

  final List<App> apps;
  final String title;
  final ScrollController scroll;

  @override
  State<AppList> createState() => _AppListState();
}

class _AppListState extends State<AppList> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final q = query.trim().toLowerCase();
    final shown = [
      for (final a in widget.apps)
        if (q.isEmpty || a.label.toLowerCase().contains(q) || a.pkg.contains(q)) a,
    ];
    return ListView(
      controller: widget.scroll,
      padding: EdgeInsets.only(bottom: 16 + MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).viewPadding.bottom),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(widget.title, style: ink(context, 20, FontWeight.w800)),
        ),
        if (widget.apps.length > 8)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: TextField(
              autocorrect: false,
              style: ink(context, 16),
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Search apps',
                hintStyle: soft(context, 15),
                prefixIcon: Icon(Icons.search_rounded, color: pal.soft),
                filled: true,
                fillColor: pal.chip,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Text(widget.apps.isEmpty ? 'No apps to pick.' : 'No app matches that.', style: soft(context, 15)),
          ),
        for (final a in shown)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: Text(a.label, style: ink(context, 16)),
            onTap: () => Navigator.pop(context, a),
          ),
      ],
    );
  }
}

/// Room at the bottom of a sheet: the keyboard when it's up, otherwise the phone's navigation bar.
double bottomInset(BuildContext context) {
  final m = MediaQuery.of(context);
  return m.viewInsets.bottom > 0 ? m.viewInsets.bottom : m.viewPadding.bottom;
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
    useSafeArea: true,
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
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add a rule', style: ink(context, 22, FontWeight.w800)),
          const SizedBox(height: 20),
          Choices<String>(
            values: const ['app', 'site'],
            selected: kind,
            label: (v) => v == 'app' ? 'An app' : 'A site',
            onPick: (v) => setState(() => kind = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: name,
                  autocorrect: false,
                  keyboardType: kind == 'site' ? TextInputType.url : TextInputType.text,
                  style: ink(context, 16),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: kind == 'app' ? 'snapchat' : 'example.com',
                    hintStyle: soft(context, 15),
                    filled: true,
                    fillColor: pal.chip,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              if (kind == 'app') ...[
                const SizedBox(width: 8),
                PButton(
                  'Pick',
                  look: Look.secondary,
                  height: 52,
                  wide: false,
                  radius: 12,
                  size: 15,
                  onTap: () async {
                    final app = await pickApp(context, title: 'Pick an app for the rule');
                    if (app != null) setState(() => name.text = app.pkg);
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(kind == 'app' ? 'Any app with this word in its name.' : 'The site and its subdomains.', style: soft(context, 14)),
          const SizedBox(height: 24),
          Text('Unblocking waits', style: ink(context, 16, FontWeight.w700)),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, (label, _)) in waits.indexed)
                  SizedBox(
                    width: (box.maxWidth - 16) / 3,
                    child: PButton(
                      label,
                      look: i == wait ? Look.primary : Look.secondary,
                      height: 44,
                      radius: 12,
                      size: 15,
                      onTap: () => setState(() => wait = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          PButton('Add rule', onTap: clean.length < 2 ? null : () => Navigator.pop(context, ('$kind:$clean', waits[wait].$2))),
        ],
      ),
    );
  }
}

/// Asks for a new locked note: its name, its text and its wait in hours. Returns null when closed.
Future<(String, String, int)?> sealNote(BuildContext context) {
  final pal = Pal.of(context);
  return showModalBottomSheet<(String, String, int)>(
    context: context,
    backgroundColor: pal.card,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    useSafeArea: true,
    builder: (context) => const NoteSheet(),
  );
}

class NoteSheet extends StatefulWidget {
  const NoteSheet({super.key});

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  static const waits = [('1 day', 24), ('3 days', 72), ('1 week', 168), ('2 weeks', 336), ('30 days', 720)];
  int wait = 2;
  bool hidden = true;
  final title = TextEditingController();
  final text = TextEditingController();

  @override
  void dispose() {
    title.dispose();
    text.dispose();
    super.dispose();
  }

  InputDecoration box(String hint, Pal pal, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: soft(context, 15),
    filled: true,
    fillColor: pal.chip,
    counterText: '',
    suffixIcon: suffix,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
  );

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final ready = title.text.trim().isNotEmpty && text.text.trim().isNotEmpty;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Lock a note', style: ink(context, 22, FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Locking is instant. Reading it later waits the time you pick.', style: soft(context, 15)),
          const SizedBox(height: 20),
          TextField(
            controller: title,
            maxLength: 60,
            style: ink(context, 16),
            onChanged: (_) => setState(() {}),
            decoration: box('Name, like Signing key', pal),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: text,
            maxLength: 4000,
            obscureText: hidden,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            keyboardType: TextInputType.visiblePassword,
            style: ink(context, 16),
            onChanged: (_) => setState(() {}),
            decoration: box(
              'The text to lock',
              pal,
              suffix: IconButton(
                tooltip: hidden ? 'Show what you type' : 'Hide what you type',
                onPressed: () => setState(() => hidden = !hidden),
                icon: Icon(hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: pal.soft),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Reading it waits', style: ink(context, 16, FontWeight.w700)),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, b) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, (label, _)) in waits.indexed)
                  SizedBox(
                    width: (b.maxWidth - 16) / 3,
                    child: PButton(
                      label,
                      look: i == wait ? Look.primary : Look.secondary,
                      height: 44,
                      radius: 12,
                      size: 15,
                      onTap: () => setState(() => wait = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Notes stay on this phone and never sync. Removing Paladin deletes them, so keep a paper copy of anything you can\'t lose.',
            style: soft(context, 14),
          ),
          const SizedBox(height: 22),
          PButton('Lock note', onTap: ready ? () => Navigator.pop(context, (title.text.trim(), text.text, waits[wait].$2)) : null),
        ],
      ),
    );
  }
}

/// Pass length or time lock as any amount: a number box, a unit drop-down and a Set button. A unit of size 0
/// is "instant": no number box, and Set gives 0.
class LengthPicker extends StatefulWidget {
  const LengthPicker({super.key, required this.title, this.note, required this.value, required this.units, required this.onSet, this.header = true});

  final String title;
  final String? note;
  final bool header;

  /// The current value, in minutes.
  final int value;

  /// The units with their size in minutes, like ('minutes', 1), ('hours', 60).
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
    unit = bestUnit(widget.value, widget.units);
    final size = widget.units[unit].$2;
    box.text = size == 0 ? '1' : '${widget.value ~/ size}';
  }

  String shown() => lengthText(widget.value, widget.units);

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.header) ...[
          SettingRow(
            title: widget.title,
            note: widget.note,
            trailing: Text(shown(), style: ink(context, 16, FontWeight.w600)),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            if (widget.units[unit].$2 > 0) ...[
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
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: pal.input, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: blue, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pal.input, width: 1.5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: unit,
                    isExpanded: true,
                    style: ink(context, 16).copyWith(fontFamily: 'Nunito'),
                    items: [for (final (i, (name, _)) in widget.units.indexed) DropdownMenuItem(value: i, child: Text(name))],
                    onChanged: (v) {
                      if (v != null) setState(() => unit = v);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            PButton(
              'Set',
              look: Look.secondary,
              height: 44,
              wide: false,
              radius: 12,
              size: 15,
              onTap: () {
                final size = widget.units[unit].$2;
                final n = size == 0 ? 0 : int.tryParse(box.text.trim());
                if (n == null || (size > 0 && n <= 0)) return;
                FocusScope.of(context).unfocus();
                widget.onSet(n * size);
              },
            ),
          ],
        ),
      ],
    );
  }
}

const weekDays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

/// "Saturday 08:00" from hours into the week (0 is Sunday 00:00).
String weekStartText(int v) => '${weekDays[(v ~/ 24).clamp(0, 6)]} ${(v % 24).toString().padLeft(2, '0')}:00';

/// When the week's passes come back: a day and an hour.
class WeekStartPicker extends StatefulWidget {
  const WeekStartPicker({super.key, this.note, required this.value, required this.onSet, this.header = true});

  final String? note;
  final bool header;

  /// Hours into the week, weekday * 24 + hour.
  final int value;
  final ValueChanged<int> onSet;

  @override
  State<WeekStartPicker> createState() => _WeekStartPickerState();
}

class _WeekStartPickerState extends State<WeekStartPicker> {
  late int day = widget.value ~/ 24;
  late int hour = widget.value % 24;

  @override
  void didUpdateWidget(WeekStartPicker old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      day = widget.value ~/ 24;
      hour = widget.value % 24;
    }
  }

  Widget box(int value, List<(int, String)> items, ValueChanged<int> onChanged) {
    final pal = Pal.of(context);
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pal.input, width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          // A drop-down replaces the inherited text style, so the app's font is named here.
          style: ink(context, 16).copyWith(fontFamily: 'Nunito'),
          items: [for (final (v, label) in items) DropdownMenuItem(value: v, child: Text(label))],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.header) ...[
          SettingRow(
            title: 'Passes reset',
            note: widget.note,
            trailing: Text(weekStartText(widget.value), style: ink(context, 16, FontWeight.w600)),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(flex: 3, child: box(day, [for (final (i, d) in weekDays.indexed) (i, d)], (v) => setState(() => day = v))),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: box(hour, [for (var h = 0; h < 24; h++) (h, '${h.toString().padLeft(2, '0')}:00')], (v) => setState(() => hour = v))),
            const SizedBox(width: 8),
            PButton('Set', look: Look.secondary, height: 44, wide: false, radius: 12, size: 15, onTap: () => widget.onSet(day * 24 + hour)),
          ],
        ),
      ],
    );
  }
}

/// The largest unit the value divides into evenly; "instant" for 0 when the units have it.
int bestUnit(int value, List<(String, int)> units) {
  if (value <= 0) {
    final i = units.indexWhere((u) => u.$2 == 0);
    if (i >= 0) return i;
  }
  for (var i = units.length - 1; i >= 0; i--) {
    if (units[i].$2 > 0 && value % units[i].$2 == 0) return i;
  }
  return units.indexWhere((u) => u.$2 > 0);
}

/// "2 hours", "90 minutes", "7 days", "Instant": a length in the largest unit it divides into evenly.
String lengthText(int value, List<(String, int)> units) {
  final (name, size) = units[bestUnit(value, units)];
  if (size == 0) return capitalized(name);
  final n = value ~/ size;
  return '$n ${n == 1 ? name.substring(0, name.length - 1) : name}';
}

const minutesUnits = [('minutes', 1), ('hours', 60), ('days', 1440)];
const lockUnits = [('instant', 0), ('minutes', 1), ('hours', 60), ('days', 1440)];

/// A bottom sheet with a title and one editor; returns what the editor hands back.
Future<T?> editSheet<T>(BuildContext context, String title, Widget Function(void Function(T) done) body, {String? note}) {
  final pal = Pal.of(context);
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: pal.card,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    useSafeArea: true,
    builder: (c) => Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 28 + bottomInset(c)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ink(c, 22, FontWeight.w800)),
          if (note != null) ...[const SizedBox(height: 6), Text(note, style: soft(c, 15))],
          const SizedBox(height: 24),
          body((v) => Navigator.pop(c, v)),
        ],
      ),
    ),
  );
}

Future<int?> editLength(BuildContext context, String title, int value, List<(String, int)> units, {String? note}) => editSheet<int>(
  context,
  title,
  (done) => LengthPicker(title: title, value: value, units: units, onSet: done, header: false),
  note: note,
);

Future<int?> editWeekStart(BuildContext context, int value, {String? note}) => editSheet<int>(
  context,
  'Passes reset',
  (done) => WeekStartPicker(value: value, onSet: done, header: false),
  note: note,
);
