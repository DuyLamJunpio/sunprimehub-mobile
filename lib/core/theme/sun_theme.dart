import 'package:flutter/foundation.dart';

import '../flutter_ui.dart';

/// Token của bản mẫu SunPrimeHub Mobile v1.2.
abstract final class SunColors {
  static const Color primary = Color(0xFF255CE0);
  static const Color ai = Color(0xFF6C41CF);
  static const Color aiSoft = Color(0xFFEFEAFF);
  static const Color primarySoft = Color(0xFFEAF1FF);
  static const Color ink = Color(0xFF18253E);
  static const Color inkMuted = Color(0xFF63738D);
  static const Color line = Color(0xFFE6EAF2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF5F7FB);

  static const Color success = Color(0xFF008364);
  static const Color successSoft = Color(0xFFDEF7F0);
  static const Color warning = Color(0xFFA45B0A);
  static const Color warningSoft = Color(0xFFFFF1D8);
  static const Color danger = Color(0xFFC53C4C);
  static const Color dangerSoft = Color(0xFFFFEAEC);
  static const Color info = Color(0xFF08778F);
  static const Color infoSoft = Color(0xFFDEF5FB);
  static const Color neutral = Color(0xFF63738D);
  static const Color neutralSoft = Color(0xFFEAF0F6);
}

abstract final class SunSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

abstract final class SunRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

abstract final class SunButtonHeight {
  static const double large = 40;
  static const double medium = 36;
  static const double small = 32;
}

CupertinoThemeData buildSunCupertinoTheme() => const CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: SunColors.primary,
      scaffoldBackgroundColor: SunColors.canvas,
      barBackgroundColor: SunColors.surface,
    );

ThemeData buildSunTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: SunColors.primary,
    primary: SunColors.primary,
    surface: SunColors.surface,
    onSurface: SunColors.ink,
    outline: SunColors.line,
  );

  return ThemeData(
    useMaterial3: true,
    cupertinoOverrideTheme: defaultTargetPlatform == TargetPlatform.iOS
        ? buildSunCupertinoTheme()
        : null,
    colorScheme: scheme,
    scaffoldBackgroundColor: SunColors.canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: SunColors.surface,
      foregroundColor: SunColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: SunColors.surface,
      indicatorColor: SunColors.primarySoft,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    ),
    cardTheme: CardThemeData(
      color: SunColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SunRadius.lg),
        side: const BorderSide(color: SunColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
          minimumSize: const Size(0, SunButtonHeight.large)),
    ),
    dividerTheme: const DividerThemeData(color: SunColors.line, space: 1),
    chipTheme: ChipThemeData(
      side: const BorderSide(color: SunColors.line),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SunRadius.sm),
      ),
      labelStyle: const TextStyle(fontSize: 13),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 14, height: 1.4),
      bodySmall: TextStyle(fontSize: 12, color: SunColors.inkMuted),
      labelSmall: TextStyle(fontSize: 11, letterSpacing: 0.2),
    ),
  );
}

/// Sắc thái trạng thái nghiệp vụ, dùng chung cho chip, viền thẻ, chấm màu.
enum SunTone {
  success(SunColors.success, SunColors.successSoft),
  warning(SunColors.warning, SunColors.warningSoft),
  danger(SunColors.danger, SunColors.dangerSoft),
  info(SunColors.info, SunColors.infoSoft),
  neutral(SunColors.neutral, SunColors.neutralSoft),
  primary(SunColors.primary, SunColors.primarySoft),
  ai(SunColors.ai, SunColors.aiSoft);

  const SunTone(this.fg, this.bg);

  final Color fg;
  final Color bg;
}
