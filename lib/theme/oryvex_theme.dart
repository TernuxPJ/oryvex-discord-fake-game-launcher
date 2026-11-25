import 'package:flutter/material.dart';

class OryvexColors {
  const OryvexColors._();

  // Deep obsidian & midnight black surfaces
  static const Color bgVoid = Color(0xFF04060A);
  static const Color bgBase = Color(0xFF070A10);
  static const Color bgSurface = Color(0xFF0B101B);
  static const Color bgElevated = Color(0xFF101828);
  static const Color bgCard = Color(0xFF0E1525);
  static const Color bgHover = Color(0xFF152036);

  // Electric blue & cyan brand accents
  static const Color bluePrimary = Color(0xFF007BFF);
  static const Color blueBright = Color(0xFF2563EB);
  static const Color cyanAccent = Color(0xFF00D4FF);
  static const Color skyLight = Color(0xFF38BDF8);
  static const Color blueDeep = Color(0xFF0A244D);

  // Borders
  static const Color borderSubtle = Color(0x1F38BDF8);
  static const Color borderStrong = Color(0x470091FF);
  static const Color borderMuted = Color(0xFF1A2438);

  // Typography
  static const Color textPrimary = Color(0xFFF0F6FF);
  static const Color textSecondary = Color(0xFF94A9C9);
  static const Color textMuted = Color(0xFF5D7294);

  // Semantic status
  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0x1F10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0x1FF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0x24EF4444);
  static const Color favoriteGold = Color(0xFF38BDF8);
}

class OryvexTheme {
  const OryvexTheme._();

  static const String fontSans = 'Inter';
  static const String fontMono = 'DejaVuSansMono';
  static const List<String> fontFallback = ['NotoSansArabic'];

  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w400,
    Color color = OryvexColors.textSecondary,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontMono,
      fontFamilyFallback: fontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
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
        decoration: BoxDecoration(
          color: OryvexColors.bgElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: OryvexColors.borderStrong),
        ),
        textStyle: const TextStyle(
          fontFamily: fontSans,
          fontSize: 12,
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
        fillColor: OryvexColors.bgBase,
        hintStyle: const TextStyle(
          fontFamily: fontSans,
          fontSize: 13,
          color: OryvexColors.textMuted,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: OryvexColors.borderMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: OryvexColors.borderMuted),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: OryvexColors.bluePrimary, width: 1.4),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: OryvexColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: OryvexColors.borderStrong),
        ),
      ),
    );
  }
}
