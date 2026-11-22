import 'package:flutter/material.dart';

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
