import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import 'controls.dart';
import 'layout.dart';
import 'theme.dart';

/// A full-screen keypad for the parent PIN. Returns the 4 digits, or null if cancelled. [setting] is for choosing
/// a new PIN, which says to write it down.
Future<String?> askPin(BuildContext context, {String? title, String? note, bool setting = false}) {
  return Navigator.push<String>(
    context,
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => Backdrop(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: PinPad(
            title: title ?? context.l.parentPin,
            note: note ?? context.l.enterParentPin,
            setting: setting,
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
  const PinPad({super.key, required this.title, required this.note, required this.onDone, this.top, this.hint, this.error, this.setting = false});

  final String title;

  /// Choosing a new PIN: the pad says to write it down, since nothing can reset it.
  final bool setting;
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
        Text(widget.title, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4)),
        const SizedBox(height: 8),
        Text(widget.note, style: soft(context, 17)),
        const SizedBox(height: 28),
        Center(child: Text(widget.hint ?? context.l.enterPin, style: ink(context, 16, FontWeight.w600))),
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
            widget.error ?? (widget.setting ? context.l.pinWriteDown : ''),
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

/// Picks one of this phone's apps, or one of [from] (a child's phone's apps). With [typed], also an app that isn't
/// on the phone yet, by its package name or Google Play link.
Future<App?> pickApp(BuildContext context, {Set<String> exclude = const {}, String? title, List<App>? from, bool typed = false, bool word = false}) async {
  final apps = (from ?? await Paladin.apps()).where((a) => !exclude.contains(a.pkg)).toList();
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
      builder: (context, scroll) => AppList(apps: apps, title: title ?? context.l.pickAppToProtect, scroll: scroll, typed: typed, word: word),
    ),
  );
}

/// A package name typed or pasted, alone or in a Google Play link, like com.example.app; null when it isn't one.
String? packageFrom(String text) {
  final t = text.trim();
  final id = t.contains('?') ? (Uri.tryParse(t)?.queryParameters['id'] ?? '') : t;
  return RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$').hasMatch(id) ? id : null;
}

/// The app picker's list, with a search box once there are enough apps to need one, or always with [typed].
class AppList extends StatefulWidget {
  const AppList({super.key, required this.apps, required this.title, required this.scroll, this.typed = false, this.word = false});

  final List<App> apps;
  final String title;
  final ScrollController scroll;

  /// The search box also takes a package name or a Play link, for an app that isn't installed yet.
  final bool typed;

  /// The search box also takes a word, for a rule on every app with it in its name or package (returned with
  /// installed false).
  final bool word;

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
    final pkg = widget.typed ? packageFrom(query) : null;
    final typedWord = q.replaceAll(' ', '');
    return ListView(
      controller: widget.scroll,
      padding: EdgeInsets.only(bottom: 16 + MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).viewPadding.bottom),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(widget.title, style: ink(context, 20, FontWeight.w600)),
        ),
        if (widget.typed || widget.word || widget.apps.length > 8)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: TextField(
              autocorrect: false,
              style: ink(context, 16),
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: widget.word
                    ? context.l.searchOrWord
                    : widget.typed
                    ? context.l.searchOrType
                    : context.l.searchApps,
                hintStyle: soft(context, 15),
                prefixIcon: Icon(Icons.search_rounded, color: pal.soft),
                filled: true,
                fillColor: pal.chip,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
        if (pkg != null && !shown.any((a) => a.pkg == pkg))
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(Icons.add_rounded, color: pal.ink),
            title: Text(context.l.typedApp(pkg), style: ink(context, 16)),
            onTap: () => Navigator.pop(context, App(pkg, pkg, installed: false)),
          ),
        if (widget.word && typedWord.length >= 2)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(Icons.add_rounded, color: pal.ink),
            title: Text(context.l.anyAppWith(query.trim()), style: ink(context, 16)),
            onTap: () => Navigator.pop(context, App(typedWord, query.trim(), installed: false)),
          ),
        if (shown.isEmpty && pkg == null && !(widget.word && typedWord.length >= 2))
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Text(widget.apps.isEmpty ? context.l.noApps : context.l.noAppMatch, style: soft(context, 15)),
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

/// Asks for a paired phone's name on this phone, like a child's name. Empty goes back to its model.
Future<String?> askPhoneName(BuildContext context, Device p) async {
  final controller = TextEditingController(text: p.label ?? '');
  final name = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: Pal.of(c).card,
      title: Text(c.l.rename),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: p.name, border: const OutlineInputBorder()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(c.l.cancel)),
        TextButton(onPressed: () => Navigator.pop(c, controller.text), child: Text(c.l.save)),
      ],
    ),
  );
  controller.dispose();
  return name;
}

/// Room at the bottom of a sheet: the keyboard when it's up, otherwise the phone's navigation bar.
double bottomInset(BuildContext context) {
  final m = MediaQuery.of(context);
  return m.viewInsets.bottom > 0 ? m.viewInsets.bottom : m.viewPadding.bottom;
}

/// Asks for a new rule of [kind] (app or site) and its wait. Returns ("app:snapchat", "7d") or null.
/// With [child] set, it blocks something on that child's phone, and with [noWait] on a child's own phone: no
/// wait, since there unblocking needs the parent PIN.
/// Returns the rule's name, its wait, whether it stays on during a pause, and the name as typed when the rule is a
/// word rather than an app (rule names have no spaces, so "Ana Vodafone" is kept to show it that way).
Future<(String, String, bool, String?)?> addRule(
  BuildContext context, {
  required String kind,
  String? child,
  List<App>? apps,
  List<App> hidden = const [],
  App? app,
  bool noWait = false,
  int lockMinutes = 24 * 60,
}) {
  final pal = Pal.of(context);
  return showModalBottomSheet<(String, String, bool, String?)>(
    context: context,
    backgroundColor: pal.card,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    useSafeArea: true,
    builder: (context) => RuleSheet(kind: kind, child: child, apps: apps, hidden: hidden, app: app, noWait: noWait || child != null, lockMinutes: lockMinutes),
  );
}

class RuleSheet extends StatefulWidget {
  const RuleSheet({super.key, required this.kind, this.child, this.apps, this.hidden = const [], this.app, this.noWait = false, this.lockMinutes = 24 * 60});

  /// Already chosen from the app list: an installed app, or a word (installed false).
  final App? app;

  /// The time lock, for the wait that follows it.
  final int lockMinutes;

  /// app or site.
  final String kind;

  /// No wait to pick: on a child's phone, unblocking needs the parent PIN instead.
  final bool noWait;

  /// The child's name, when blocking something on a child's phone.
  final String? child;

  /// The child's phone's apps to pick from, when blocking something on it.
  final List<App>? apps;

  /// Apps already hidden here, which the app list leaves out: a typed name can still be one of them.
  final List<App> hidden;

  @override
  State<RuleSheet> createState() => _RuleSheetState();
}

class _RuleSheetState extends State<RuleSheet> {
  /// The first follows the time lock and a pause lifts it; the others stay on during a pause.
  List<(String, String)> get waits => [
    (context.l.timeLock, '${max(1, (widget.lockMinutes + 59) ~/ 60)}'),
    (context.l.days(1), '24'),
    (context.l.days(3), '72'),
    (context.l.weeks(1), '7d'),
    (context.l.days(30), '30d'),
  ];
  String get kind => widget.kind;
  int wait = 3;
  final name = TextEditingController();

  /// An app picked from the list: the box shows its name, the rule holds its package.
  App? picked;

  @override
  void initState() {
    super.initState();
    final app = widget.app;
    if (app != null) {
      name.text = app.label;
      if (app.installed) picked = app;
    }
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  /// Rule names are plain: no spaces, no web address parts.
  String get clean {
    if (picked != null) return picked!.pkg;
    var n = name.text.trim().toLowerCase().replaceAll(' ', '');
    for (final p in ['https://', 'http://', 'www.']) {
      if (n.startsWith(p)) n = n.substring(p.length);
    }
    return n.split('/').first;
  }

  bool get valid => clean.length >= 2 && !clean.contains(RegExp(r'\s'));

  /// A typed name that is exactly an app's name ("Ana Vodafone") becomes that app, hidden or not, so the rule shows
  /// its name. Any other typed name is a word, kept as typed to show the rule that way.
  Future<void> submit() async {
    var target = clean;
    String? typed;
    if (kind == 'app' && picked == null) {
      final apps = [...(widget.apps ?? await Paladin.apps()), ...widget.hidden];
      final same = {
        for (final a in apps)
          if (a.label.toLowerCase().replaceAll(' ', '') == target) a.pkg,
      };
      if (same.length == 1) {
        target = same.first;
      } else if (!target.contains('.')) {
        typed = name.text.trim();
      }
    }
    if (!mounted) return;
    Navigator.pop(context, ('$kind:$target', widget.noWait ? 'never' : waits[wait].$2, !widget.noWait && wait > 0, typed));
  }

  String get title {
    final l = context.l;
    final app = kind == 'app';
    final child = widget.child;
    if (child == null) return app ? l.blockAnAppTitle : l.blockSiteTitle;
    return app ? l.blockAnAppFor(child) : l.blockSiteFor(child);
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
          Text(title, style: ink(context, 22, FontWeight.w600)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: name,
                  autocorrect: false,
                  keyboardType: kind == 'site' ? TextInputType.url : TextInputType.text,
                  style: ink(context, 16),
                  onChanged: (_) => setState(() => picked = null),
                  decoration: InputDecoration(
                    hintText: kind == 'app' ? context.l.appHint : 'example.com',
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
                  context.l.pick,
                  look: Look.secondary,
                  height: 52,
                  wide: false,
                  radius: 12,
                  size: 15,
                  onTap: () async {
                    final app = await pickApp(context, title: context.l.pickAnApp, from: widget.apps);
                    if (app == null) return;
                    name.text = app.label;
                    setState(() => picked = app);
                  },
                ),
              ],
            ],
          ),
          if (!widget.noWait) ...[
            const SizedBox(height: 24),
            Text(context.l.unblockingWaits, style: ink(context, 16, FontWeight.w600)),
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
            const SizedBox(height: 10),
            Text(wait == 0 ? context.l.ruleNoteLock : context.l.ruleNoteKept, style: soft(context, 14)),
          ],
          const SizedBox(height: 28),
          PButton(context.l.block, onTap: valid ? submit : null),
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
  List<(String, int)> get waits => [
    (context.l.days(1), 24),
    (context.l.days(3), 72),
    (context.l.weeks(1), 168),
    (context.l.weeks(2), 336),
    (context.l.days(30), 720),
  ];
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
          Text(context.l.lockNoteTitle, style: ink(context, 22, FontWeight.w600)),
          const SizedBox(height: 20),
          TextField(controller: title, maxLength: 60, style: ink(context, 16), onChanged: (_) => setState(() {}), decoration: box(context.l.noteNameHint, pal)),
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
              context.l.noteTextHint,
              pal,
              suffix: IconButton(
                tooltip: hidden ? context.l.showTyping : context.l.hideTyping,
                onPressed: () => setState(() => hidden = !hidden),
                icon: Icon(hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: pal.soft),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(context.l.readingWaits, style: ink(context, 16, FontWeight.w600)),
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
          Text(context.l.noteStays, style: soft(context, 14)),
          const SizedBox(height: 22),
          PButton(context.l.lockNoteButton, onTap: ready ? () => Navigator.pop(context, (title.text.trim(), text.text, waits[wait].$2)) : null),
        ],
      ),
    );
  }
}

/// The time lock as any amount: a number box, a unit drop-down and a Set button. A unit of size 0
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

  String shown() => lengthText(context.l, widget.value);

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
                    style: ink(context, 16).copyWith(fontFamily: 'Inter'),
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
              context.l.set,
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
String lengthText(AppLocalizations l, int minutes) => minutes <= 0 ? l.instant : delayText(l, minutes);

List<(String, int)> lockUnits(AppLocalizations l) => [(l.unitInstant, 0), (l.unitMinutes, 1), (l.unitHours, 60), (l.unitDays, 1440)];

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
    builder: (c) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 28 + bottomInset(c)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ink(c, 22, FontWeight.w600)),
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
