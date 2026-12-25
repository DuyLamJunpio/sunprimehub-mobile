import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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
  static const Color successSoft = Color(0xFFE2F6EF);
  static const Color warning = Color(0xFFA45B0A);
  static const Color warningSoft = Color(0xFFFFF1D8);
  static const Color danger = Color(0xFFC53C4C);
  static const Color dangerSoft = Color(0xFFFFEAEC);
  static const Color info = Color(0xFF0369A1);
  static const Color infoSoft = Color(0xFFE0F2FE);
  static const Color neutral = Color(0xFF63738D);
  static const Color neutralSoft = Color(0xFFEEF2F7);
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
    cupertinoOverrideTheme: Platform.isIOS ? buildSunCupertinoTheme() : null,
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

/// Nhãn trạng thái nhỏ (tương đương `<x-ui.badge>` của bản web).
class SunStatusChip extends StatelessWidget {
  const SunStatusChip({super.key, required this.label, required this.tone});

  final String label;
  final SunTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: tone.fg,
        ),
      ),
    );
  }
}

/// Tiêu đề nhóm trong danh sách («Quá hạn · 3»).
class SunLegacySectionHeader extends StatelessWidget {
  const SunLegacySectionHeader({
    super.key,
    required this.title,
    this.count,
    this.tone = SunTone.neutral,
  });

  final String title;
  final int? count;
  final SunTone tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SunSpacing.lg,
        SunSpacing.lg,
        SunSpacing.lg,
        SunSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: tone.fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: SunSpacing.sm),
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          if (count != null) ...[
            const SizedBox(width: SunSpacing.xs),
            Text('· $count', style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
