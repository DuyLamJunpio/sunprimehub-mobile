import '../flutter_ui.dart';

import '../theme/sun_theme.dart';

class SunCard extends StatelessWidget {
  const SunCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14),
      this.onTap,
      this.color = SunColors.surface,
      this.borderColor = SunColors.line});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color, borderColor;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SunRadius.lg),
            side: BorderSide(color: borderColor)),
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class SunPill extends StatelessWidget {
  const SunPill(
      {super.key,
      required this.label,
      this.tone = SunTone.primary,
      this.icon,
      this.onTap});
  final String label;
  final SunTone tone;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        borderRadius: BorderRadius.circular(8),
        color: tone.bg,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: 8, vertical: onTap == null ? 4 : 7),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: tone.fg),
                const SizedBox(width: 4)
              ],
              Text(label,
                  style: TextStyle(
                      color: tone.fg,
                      fontWeight: FontWeight.w700,
                      fontSize: 12)),
            ]),
          ),
        ),
      );
}

class SunStatusBadge extends StatelessWidget {
  const SunStatusBadge(
      {super.key, required this.label, required this.tone, this.icon});
  final String label;
  final SunTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) =>
      SunPill(label: label, tone: tone, icon: icon);
}

class SunSectionHeader extends StatelessWidget {
  const SunSectionHeader(
      {super.key,
      required this.title,
      this.onAction,
      this.actionLabel = 'Xem tất cả',
      this.trailing});
  final String title, actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 9),
        child: Row(children: [
          Expanded(
              child:
                  Text(title, style: Theme.of(context).textTheme.titleMedium)),
          if (trailing != null) trailing!,
          if (onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                  minimumSize: const Size(0, SunButtonHeight.small),
                  textStyle: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              child: Text(actionLabel),
            ),
        ]),
      );
}

class SunEmptyState extends StatelessWidget {
  const SunEmptyState(
      {super.key,
      required this.icon,
      required this.title,
      this.message,
      this.action});
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SunAvatar(icon: icon, tone: SunTone.neutral, size: 43, radius: 13),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 4),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall)
            ],
            if (action != null) ...[const SizedBox(height: 12), action!],
          ]),
        ),
      );
}

class SunAvatar extends StatelessWidget {
  const SunAvatar(
      {super.key,
      this.icon,
      this.label,
      this.tone = SunTone.primary,
      this.size = 40,
      this.radius});
  final IconData? icon;
  final String? label;
  final SunTone tone;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: tone.bg,
            borderRadius: BorderRadius.circular(radius ?? size / 2)),
        child: icon == null
            ? Text(label ?? '',
                style: TextStyle(color: tone.fg, fontWeight: FontWeight.w700))
            : Icon(icon, color: tone.fg, size: size * .52),
      );
}

class SunConfirmDialog extends StatelessWidget {
  const SunConfirmDialog(
      {super.key,
      required this.title,
      required this.message,
      required this.confirmLabel});
  final String title, message, confirmLabel;

  static Future<bool> show(BuildContext context,
          {required String title,
          required String message,
          required String confirmLabel}) async =>
      await showDialog<bool>(
          context: context,
          builder: (_) => SunConfirmDialog(
              title: title, message: message, confirmLabel: confirmLabel)) ??
      false;

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: SunColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: Theme.of(context).textTheme.titleLarge,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Quay lại kiểm tra')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: SunColors.danger),
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel)),
        ],
      );
}

class SunBottomSheet extends StatelessWidget {
  const SunBottomSheet({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  static Future<T?> show<T>(BuildContext context,
          {required String title, required Widget child}) =>
      showModalBottomSheet<T>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: SunColors.surface,
        builder: (_) => SunBottomSheet(title: title, child: child),
      );

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                child,
              ]),
        ),
      );
}
