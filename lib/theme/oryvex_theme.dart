import 'package:flutter/material.dart';

class OryvexColors {
  const OryvexColors._();

  // Deep obsidian & midnight black surfaces
  static const Color bgVoid = Color(0xFF04060B);
  static const Color bgBase = Color(0xFF070B13);
  static const Color bgSurface = Color(0xFF0C1220);
  static const Color bgElevated = Color(0xFF121C30);
  static const Color bgCard = Color(0xFF0F1729);
  static const Color bgHover = Color(0xFF172540);

  // Electric blue & cyan brand accents
  static const Color bluePrimary = Color(0xFF1D7CFF);
  static const Color blueBright = Color(0xFF2563EB);
  static const Color cyanAccent = Color(0xFF00D4FF);
  static const Color skyLight = Color(0xFF38BDF8);
  static const Color blueDeep = Color(0xFF0A244D);

  // Borders
  static const Color borderSubtle = Color(0x2438BDF8);
  static const Color borderStrong = Color(0x521D7CFF);
  static const Color borderMuted = Color(0xFF1A253B);

  // Typography
  static const Color textPrimary = Color(0xFFF2F7FF);
  static const Color textSecondary = Color(0xFF9BB0CF);
  static const Color textMuted = Color(0xFF63789A);

  // Semantic status
  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0x2110B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0x21F59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0x24EF4444);
  static const Color favoriteGold = Color(0xFF38BDF8);
}

class OryvexTheme {
  const OryvexTheme._();

  static const String fontDisplay = 'InterDisplay';
  static const String fontSans = 'Inter';
  static const String fontMono = 'LiberationMono';
  static const List<String> fontFallback = ['NotoSansArabic'];

  static TextStyle display({
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w800,
    Color color = OryvexColors.textPrimary,
    double letterSpacing = -0.5,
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

  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w400,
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
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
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
      textTheme: base.textTheme.apply(
        fontFamily: fontSans,
        fontFamilyFallback: fontFallback,
        bodyColor: OryvexColors.textPrimary,
        displayColor: OryvexColors.textPrimary,
      ),
      iconTheme: const IconThemeData(
        color: OryvexColors.textSecondary,
        size: 18,
      ),
      dividerTheme: const DividerThemeData(
        color: OryvexColors.borderMuted,
        thickness: 1,
        space: 1,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 350),
        decoration: BoxDecoration(
          color: OryvexColors.bgElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: OryvexColors.borderStrong),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        textStyle: const TextStyle(
          fontFamily: fontSans,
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
        hintStyle: const TextStyle(
          fontFamily: fontSans,
          fontSize: 13,
          color: OryvexColors.textMuted,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: OryvexColors.borderMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: OryvexColors.borderMuted),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: OryvexColors.bluePrimary, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: OryvexColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: OryvexColors.borderStrong),
        ),
      ),
    );
  }
}
