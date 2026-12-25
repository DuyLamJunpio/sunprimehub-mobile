import 'package:flutter/material.dart';

/// Token thiết kế lấy theo Design System V2 của bản web
/// (`docs/erp-2.0/giao-dien/SUNPRIMEHUB_ERP_DESIGN_SYSTEM_V2_DRAFT.md`):
/// nền sáng, xanh nhận diện, màu trạng thái nghiệp vụ cố định.
abstract final class SunColors {
  static const Color primary = Color(0xFF1D4ED8);
  static const Color primarySoft = Color(0xFFDBEAFE);
  static const Color ink = Color(0xFF0F172A);
  static const Color inkMuted = Color(0xFF64748B);
  static const Color line = Color(0xFFE2E8F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF8FAFC);

  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0369A1);
  static const Color infoSoft = Color(0xFFE0F2FE);
  static const Color neutral = Color(0xFF475569);
  static const Color neutralSoft = Color(0xFFF1F5F9);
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
        borderRadius: BorderRadius.circular(SunRadius.md),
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
  primary(SunColors.primary, SunColors.primarySoft);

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
class SunSectionHeader extends StatelessWidget {
  const SunSectionHeader({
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

/// Trạng thái rỗng thống nhất (tương đương `<x-ui.empty-state>`).
class SunEmptyState extends StatelessWidget {
  const SunEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SunSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: SunColors.inkMuted),
            const SizedBox(height: SunSpacing.md),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (message != null) ...[
              const SizedBox(height: SunSpacing.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: SunSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
