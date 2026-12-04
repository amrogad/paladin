import 'package:flutter/material.dart';

import '../l10n/words.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';

/// The tour's pages: what Paladin does, how waiting works, changing your mind, and children's phones. The first
/// run shows them before the setup; More shows them again any time, and so does every start while "Show this
/// tour when Paladin opens" is on. Help in More is the reference that stays.
class Intro extends StatefulWidget {
  const Intro({super.key, required this.onDone, this.firstRun = false});

  final VoidCallback onDone;

  /// Before the setup: the last button says Get started instead of Done.
  final bool firstRun;

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> {
  final pages = PageController();
  int page = 0;
  bool atStart = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final s = await Paladin.state();
      if (mounted) setState(() => atStart = s.tourAtStart);
    } catch (_) {
      // The switch stays off; turning it on still saves.
    }
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  Future<void> setAtStart(bool on) async {
    setState(() => atStart = on);
    try {
      await Paladin.call('tourAtStart', {'on': on});
    } catch (_) {
      if (mounted) setState(() => atStart = !on);
    }
  }

  void go(int to) => pages.animateToPage(to, duration: const Duration(milliseconds: 260), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = [
      (null, l.welcome, l.intro1Body, l.intro1Limit),
      (Icons.hourglass_bottom_rounded, l.intro2Title, l.intro2Body, l.intro2Limit),
      (Icons.undo_rounded, l.intro3Title, l.intro3Body, l.intro3Limit),
      (Icons.family_restroom_rounded, l.intro4Title, l.intro4Body, l.intro4Limit),
    ];
    final last = page == all.length - 1;
    return PopScope(
      canPop: page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(page - 1);
      },
      child: Backdrop(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PageView(
                  controller: pages,
                  onPageChanged: (i) => setState(() => page = i),
                  children: [
                    for (final (i, (icon, title, body, limit)) in all.indexed)
                      _Page(
                        icon: icon,
                        title: title,
                        body: body,
                        limit: limit,
                        extra: i == all.length - 1
                            ? PCard(
                                children: [
                                  SettingRow(
                                    title: l.tourAtStart,
                                    trailing: PSwitch(value: atStart, onChanged: setAtStart),
                                  ),
                                ],
                              )
                            : null,
                      ),
                  ],
                ),
              ),
              _Dots(count: all.length, at: page),
              const SizedBox(height: 16),
              PButton(last ? (widget.firstRun ? l.getStarted : l.done) : l.next, onTap: last ? widget.onDone : () => go(page + 1)),
              const SizedBox(height: 4),
              Visibility(
                visible: !last,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: PButton(l.skip, look: Look.plain, onTap: widget.onDone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One page: a picture, a heading, what it does, and its limit, centred when it fits.
class _Page extends StatelessWidget {
  const _Page({required this.icon, required this.title, required this.body, required this.limit, this.extra});

  /// Null for the first page, which shows the logo.
  final IconData? icon;
  final String title;
  final String body;
  final String limit;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon == null)
                const Logo(height: 64)
              else
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: pal.chip, borderRadius: BorderRadius.circular(20)),
                  child: Icon(icon, size: 36, color: blue),
                ),
              const SizedBox(height: 28),
              Text(title, style: ink(context, 30, FontWeight.w800).copyWith(letterSpacing: -0.4, height: 1.15)),
              const SizedBox(height: 12),
              Text(body, style: soft(context, 17)),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(Icons.info_outline_rounded, size: 18, color: pal.soft),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(limit, style: soft(context, 15))),
                ],
              ),
              if (extra != null) ...[const SizedBox(height: 24), extra!],
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.at});

  final int count;
  final int at;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == at ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(color: i == at ? blue : Pal.of(context).track, borderRadius: BorderRadius.circular(4)),
        ),
    ],
  );
}
