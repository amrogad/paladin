import 'package:flutter/material.dart';

import '../l10n/words.dart';
import 'theme.dart';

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
      body: Stack(
        children: [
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
        ],
      ),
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
    child: Row(
      children: [
        const SizedBox(width: 4),
        const Logo(height: 26),
        const SizedBox(width: 10),
        Text('Paladin', style: ink(context, 22, FontWeight.w600).copyWith(letterSpacing: -0.2)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: Pal.of(context).chip, borderRadius: BorderRadius.circular(8)),
          child: Text(context.l.beta, style: soft(context, 12).copyWith(fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
}

/// A white (or navy) card with the design's rounded corners, border and soft shadow.
class PCard extends StatelessWidget {
  const PCard({super.key, this.title, this.note, this.badge, required this.children, this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 20)});

  final String? title;
  final String? note;

  /// A small label beside the title, like "In use".
  final String? badge;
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Row(
              children: [
                Expanded(child: Text(title!, style: ink(context, 20, FontWeight.w600))),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: pal.chip, borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_rounded, size: 16, color: blue),
                        const SizedBox(width: 4),
                        Text(badge!, style: ink(context, 13, FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
          if (note != null) ...[const SizedBox(height: 4), Text(note!, style: soft(context, 14))],
          if ((title != null || note != null) && children.isNotEmpty) const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class Line extends StatelessWidget {
  const Line({super.key, this.space = 0});

  final double space;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: space),
    child: Container(height: 1, color: Pal.of(context).divider),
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

/// One row of a [MoreList]: a title, a line under it, and a chevron, or [trailing] (like a switch) instead.
class MoreRow {
  const MoreRow(this.title, {this.sub, required this.onTap, this.trailing});

  final String title;
  final String? sub;
  final VoidCallback onTap;
  final Widget? trailing;
}

/// A list of tappable rows, like Pause and Help under "More".
class MoreList extends StatelessWidget {
  const MoreList({super.key, required this.rows});

  final List<MoreRow> rows;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pal.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Line(),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: r.onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: ink(context, 16, FontWeight.w600)),
                            if (r.sub != null) ...[const SizedBox(height: 2), Text(r.sub!, style: soft(context, 13.5))],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      r.trailing ?? Icon(Icons.chevron_right_rounded, color: pal.soft),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.lock_outline_rounded, size: 15, color: Pal.of(context).soft),
      const SizedBox(width: 6),
      Text(context.l.footer, style: soft(context, 13)),
    ],
  );
}

/// Back, "Step n of m" and the progress segments at the top of each tour page.
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.step, required this.total, this.onBack});

  final int step;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              if (onBack != null)
                InkWell(
                  onTap: onBack,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                    child: Row(
                      children: [
                        Icon(Icons.chevron_left_rounded, color: pal.ink, size: 26),
                        Text(context.l.back, style: ink(context, 17, FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              const Spacer(),
              Text(context.l.stepOf(step, total), style: soft(context, 15)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 1; i <= total; i++) ...[
              if (i > 1) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(color: i <= step ? blue : pal.track, borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// "< Back" at the top of a pushed page.
class BackLink extends StatelessWidget {
  const BackLink({super.key, this.onTap});

  /// What going back means here; the page before, unless set.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: InkWell(
      onTap: onTap ?? () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chevron_left_rounded, color: Pal.of(context).ink, size: 26),
            Text(context.l.back, style: ink(context, 17, FontWeight.w600)),
          ],
        ),
      ),
    ),
  );
}

/// A phone's name at the top of its page, the model and last sync under it, and a pencil to rename it.
class PhoneTitle extends StatelessWidget {
  const PhoneTitle({super.key, required this.title, required this.sub, required this.onRename});

  final String title;
  final String sub;
  final VoidCallback onRename;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text(title, style: ink(context, 30, FontWeight.w600).copyWith(letterSpacing: -0.4))),
          IconButton(
            tooltip: context.l.rename,
            onPressed: onRename,
            icon: Icon(Icons.edit_rounded, color: Pal.of(context).soft),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(sub, style: soft(context, 15)),
    ],
  );
}

/// This device or Children's phones, at the top of a phone set up for its owner. It only changes what's on screen.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({super.key, required this.others, required this.onChanged});

  final bool others;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    Widget side(String label, bool value) {
      final on = others == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: InkWell(
            onTap: on ? null : () => onChanged(value),
            borderRadius: BorderRadius.circular(11),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: on ? pal.card : Colors.transparent, borderRadius: BorderRadius.circular(11)),
              child: Text(label, style: on ? ink(context, 15.5, FontWeight.w600) : soft(context, 15.5).copyWith(fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: pal.chip, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [side(context.l.thisDevice, false), side(context.l.childrensPhones, true)]),
    );
  }
}

/// A phone in a list: an icon, its name, a line under it, and a chevron when it opens.
class PhoneRow extends StatelessWidget {
  const PhoneRow({super.key, required this.title, required this.sub, this.icon = Icons.smartphone_rounded, this.onTap});

  final String title;
  final String sub;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          IconTile(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ink(context, 17)),
                Text(sub, style: soft(context, 13.5)),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right_rounded, color: Pal.of(context).soft),
        ],
      ),
    ),
  );
}
