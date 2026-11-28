import 'package:flutter/material.dart';

class OryvexColors {
  const OryvexColors._();

  // OryvexVPN Obsidian Carbon surfaces
  static const Color bgVoid = Color(0xFF06080C);
  static const Color bgBase = Color(0xFF070B12);
  static const Color bgSurface = Color(0xFF0F131A);
  static const Color bgElevated = Color(0xFF151A23);
  static const Color bgCard = Color(0xFF0F131A);
  static const Color bgHover = Color(0xFF182234);

  // Electric Cobalt accents (matching OryvexVPN)
  static const Color bluePrimary = Color(0xFF0A6CFF);
  static const Color blueBright = Color(0xFF3B8FFF);
  static const Color cyanAccent = Color(0xFF4DA3FF);
  static const Color skyLight = Color(0xFF60A5FA);
  static const Color blueDeep = Color(0xFF0D1D3A);

  // Hairline Borders
  static const Color borderSubtle = Color(0x2E3B8FFF);
  static const Color borderStrong = Color(0xFF2B3B58);
  static const Color borderMuted = Color(0xFF1B2538);

  // Crisp High-Contrast Typography
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Semantic status
  static const Color success = Color(0xFF34C759);
  static const Color successSoft = Color(0x1F10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0x1FF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0x21EF4444);
  static const Color favoriteGold = Color(0xFF4DA3FF);
}

class OryvexTheme {
  const OryvexTheme._();

  static const String fontDisplay = 'InterDisplay';
  static const String fontSans = 'Inter';
  static const String fontMono = 'JetBrainsMono';
  static const List<String> fontFallback = ['NotoSansArabic'];

  static TextStyle display({
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w800,
    Color color = OryvexColors.textPrimary,
    double letterSpacing = -0.6,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontDisplay,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      height: height,
    );
  }

  static TextStyle sans({
    double fontSize = 13.5,
    FontWeight fontWeight = FontWeight.w500,
    Color color = OryvexColors.textPrimary,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontSans,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      height: height,
    );
  }

  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color color = OryvexColors.textSecondary,
    double? height,
    bool tabular = true,
  }) {
    return TextStyle(
      fontFamily: fontMono,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontSans,
      fontFamilyFallback: fontFallback,
      scaffoldBackgroundColor: OryvexColors.bgVoid,
      canvasColor: OryvexColors.bgBase,
      cardColor: OryvexColors.bgCard,
      colorScheme: const ColorScheme.dark(
        primary: OryvexColors.bluePrimary,
        onPrimary: Colors.white,
        secondary: OryvexColors.cyanAccent,
        onSecondary: OryvexColors.bgVoid,
        surface: OryvexColors.bgSurface,
        onSurface: OryvexColors.textPrimary,
        error: OryvexColors.danger,
        onError: Colors.white,
      ),
    );

    final appliedText = base.textTheme.apply(
      fontFamily: fontSans,
      fontFamilyFallback: fontFallback,
      bodyColor: OryvexColors.textPrimary,
      displayColor: OryvexColors.textPrimary,
    );

    return base.copyWith(
      textTheme: appliedText,
      primaryTextTheme: appliedText,
      iconTheme: const IconThemeData(
        color: OryvexColors.textSecondary,
        size: 18,
      ),
      dividerTheme: const DividerThemeData(
        color: OryvexColors.borderMuted,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          textStyle: sans(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: sans(fontSize: 13.5, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: sans(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: OryvexColors.bgElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: OryvexColors.borderStrong),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        textStyle: sans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: OryvexColors.textPrimary,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: WidgetStateProperty.all(false),
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(6),
        thumbColor: WidgetStateProperty.all(OryvexColors.borderStrong),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OryvexColors.bgSurface,
        hintStyle: sans(fontSize: 13, color: OryvexColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: OryvexColors.borderMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: OryvexColors.borderMuted),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: OryvexColors.bluePrimary, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: OryvexColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: OryvexColors.borderStrong),
        ),
      ),
    );
  }
}

/// Exact OryvexVPN design tokens & Apple expo-out motion curves.
class Ox {
  const Ox._();

  static const Color canvas = Color(0xFF06080C);
  static const Color tile = Color(0xFF0F131A);
  static const Color tileHi = Color(0xFF1C232E);
  static const Color field = Color(0xFF151A23);
  static const Color hairline = Color(0xFF2A3240);
  static const Color hairlineSoft = Color(0xFF1B212B);

  static const Color blue = Color(0xFF0A6CFF);
  static const Color blueSoft = Color(0xFF4C9BFF);
  static const Color blueIce = Color(0xFF8CC2FF);
  static const Color success = Color(0xFF34C759);
  static const Color warn = Color(0xFFFFB454);
  static const Color danger = Color(0xFFE3342F);

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 380);
  static const Duration slow = Duration(milliseconds: 650);
  static const Duration page = Duration(milliseconds: 460);

  static const Cubic ease = Cubic(0.25, 0.1, 0.25, 1.0);
  static const Cubic easeOut = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Cubic easeInOut = Cubic(0.65, 0.0, 0.35, 1.0);
  static const Cubic easeIn = Cubic(0.4, 0.0, 1.0, 1.0);
}

extension OryvexReduceMotionExt on BuildContext {
  bool get reduceMotion =>
      MediaQuery.maybeOf(this)?.disableAnimations ?? false;
}
