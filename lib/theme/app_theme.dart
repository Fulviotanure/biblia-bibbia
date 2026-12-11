import 'package:flutter/material.dart';

enum ReadingThemeMode {
  paper,
  sepia,
  night;

  String get label => switch (this) {
        ReadingThemeMode.paper => 'Papel',
        ReadingThemeMode.sepia => 'Sépia',
        ReadingThemeMode.night => 'Noturno',
      };

  String get subtitleIt => switch (this) {
        ReadingThemeMode.paper => 'Avorio',
        ReadingThemeMode.sepia => 'Seppia',
        ReadingThemeMode.night => 'Notte',
      };
}

@immutable
class ParolaColors extends ThemeExtension<ParolaColors> {
  final Color background;
  final Color surface;
  final Color card;
  final Color ink;
  final Color secondaryInk;
  final Color mutedInk;
  final Color accent;
  final Color gold;
  final Color divider;
  final Color highlightAmber;
  final Color highlightSage;
  final Color highlightSky;
  final Color highlightRose;

  const ParolaColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.ink,
    required this.secondaryInk,
    required this.mutedInk,
    required this.accent,
    required this.gold,
    required this.divider,
    required this.highlightAmber,
    required this.highlightSage,
    required this.highlightSky,
    required this.highlightRose,
  });

  static const paper = ParolaColors(
    background: Color(0xFFFAF7F2),
    surface: Color(0xFFF2ECE2),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF1E1D1A),
    secondaryInk: Color(0xFF5C574E),
    mutedInk: Color(0xFF8E877B),
    accent: Color(0xFF2C5A4C),
    gold: Color(0xFFA67C3E),
    divider: Color(0xFFE6DFD3),
    highlightAmber: Color(0xFFF7E7B4),
    highlightSage: Color(0xFFD8EAD9),
    highlightSky: Color(0xFFD7E6F2),
    highlightRose: Color(0xFFF2D9DC),
  );

  static const sepia = ParolaColors(
    background: Color(0xFFF3EAD6),
    surface: Color(0xFFE8DCC4),
    card: Color(0xFFF8F1E1),
    ink: Color(0xFF2B231A),
    secondaryInk: Color(0xFF635544),
    mutedInk: Color(0xFF8D7D69),
    accent: Color(0xFF7A512E),
    gold: Color(0xFF9B6F2F),
    divider: Color(0xFFDDD0B6),
    highlightAmber: Color(0xFFEAD79B),
    highlightSage: Color(0xFFCDE0C9),
    highlightSky: Color(0xFFCADBE4),
    highlightRose: Color(0xFFE8C9CB),
  );

  static const night = ParolaColors(
    background: Color(0xFF121211),
    surface: Color(0xFF1B1A18),
    card: Color(0xFF22211E),
    ink: Color(0xFFECE7DD),
    secondaryInk: Color(0xFFA8A093),
    mutedInk: Color(0xFF746E64),
    accent: Color(0xFF6FA896),
    gold: Color(0xFFC9A465),
    divider: Color(0xFF2D2B27),
    highlightAmber: Color(0xFF4A3F1F),
    highlightSage: Color(0xFF243D2C),
    highlightSky: Color(0xFF223647),
    highlightRose: Color(0xFF45262C),
  );

  static ParolaColors forMode(ReadingThemeMode mode) => switch (mode) {
        ReadingThemeMode.paper => paper,
        ReadingThemeMode.sepia => sepia,
        ReadingThemeMode.night => night,
      };

  @override
  ParolaColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? ink,
    Color? secondaryInk,
    Color? mutedInk,
    Color? accent,
    Color? gold,
    Color? divider,
    Color? highlightAmber,
    Color? highlightSage,
    Color? highlightSky,
    Color? highlightRose,
  }) {
    return ParolaColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      secondaryInk: secondaryInk ?? this.secondaryInk,
      mutedInk: mutedInk ?? this.mutedInk,
      accent: accent ?? this.accent,
      gold: gold ?? this.gold,
      divider: divider ?? this.divider,
      highlightAmber: highlightAmber ?? this.highlightAmber,
      highlightSage: highlightSage ?? this.highlightSage,
      highlightSky: highlightSky ?? this.highlightSky,
      highlightRose: highlightRose ?? this.highlightRose,
    );
  }

  @override
  ParolaColors lerp(ThemeExtension<ParolaColors>? other, double t) {
    if (other is! ParolaColors) return this;
    return ParolaColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      secondaryInk: Color.lerp(secondaryInk, other.secondaryInk, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      highlightAmber: Color.lerp(highlightAmber, other.highlightAmber, t)!,
      highlightSage: Color.lerp(highlightSage, other.highlightSage, t)!,
      highlightSky: Color.lerp(highlightSky, other.highlightSky, t)!,
      highlightRose: Color.lerp(highlightRose, other.highlightRose, t)!,
    );
  }
}

class AppTheme {
  static ThemeData build(ReadingThemeMode mode) {
    final c = ParolaColors.forMode(mode);
    final isDark = mode == ReadingThemeMode.night;

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: c.accent,
      onPrimary: isDark ? const Color(0xFF0E1814) : Colors.white,
      secondary: c.gold,
      onSecondary: isDark ? const Color(0xFF1A140B) : Colors.white,
      error: isDark ? const Color(0xFFE07A7A) : const Color(0xFFB33A3A),
      onError: Colors.white,
      surface: c.card,
      onSurface: c.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      fontFamily: 'PlusJakartaSans',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      dividerColor: c.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.divider, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          color: c.background,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      extensions: [c],
    );
  }

  static TextStyle scripturePrimary(
    ParolaColors c, {
    double fontSize = 18.0,
    double height = 1.62,
  }) {
    return TextStyle(
      fontFamily: 'Lora',
      fontSize: fontSize,
      height: height,
      fontWeight: FontWeight.w400,
      color: c.ink,
      letterSpacing: -0.1,
    );
  }

  static TextStyle scriptureSecondary(
    ParolaColors c, {
    double fontSize = 18.0,
    double height = 1.62,
  }) {
    return TextStyle(
      fontFamily: 'Lora',
      fontSize: (fontSize - 1.5).clamp(13.0, 22.0),
      height: (height - 0.04).clamp(1.35, 1.85),
      fontWeight: FontWeight.w400,
      color: c.secondaryInk,
      letterSpacing: -0.05,
    );
  }

  static TextStyle editorialTitle(ParolaColors c, {double fontSize = 28}) {
    return TextStyle(
      fontFamily: 'Lora',
      fontSize: fontSize,
      height: 1.18,
      fontWeight: FontWeight.w600,
      color: c.ink,
      letterSpacing: -0.4,
    );
  }
}

extension ParolaThemeContext on BuildContext {
  ParolaColors get parolaColors =>
      Theme.of(this).extension<ParolaColors>() ?? ParolaColors.paper;
}
