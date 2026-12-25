import 'package:flutter/material.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage(
      {super.key, required this.repository, required this.onOpenPath});
  final HubRepository repository;
  final ValueChanged<String> onOpenPath;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late Future<List<NotificationItem>> _future =
      widget.repository.notifications();
  bool _saving = false;

  void _reload() => setState(() {
        _future = widget.repository.notifications();
      });

  Future<void> _markSeen({NotificationItem? item}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (item == null) {
        await widget.repository.markAllNotificationsRead();
      } else if (!item.isRead) {
        await widget.repository.markNotificationRead(item.id);
      }
      if (!mounted) return;
      _reload();
      if (item != null) widget.onOpenPath(item.webPath);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Không đánh dấu được thông báo. Vui lòng thử lại.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SunAsyncContent(
        future: _future,
        onRetry: _reload,
        builder: (context, entries) {
          final today = entries.where(
              (item) => DateUtils.isSameDay(widget.repository.now, item.at));
          final older = entries.where(
              (item) => !DateUtils.isSameDay(widget.repository.now, item.at));
          return ListView(
              padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
              children: [
                SunSectionHeader(
                  title: 'Hôm nay',
                  trailing: TextButton.icon(
                    icon: const Icon(Icons.done_all, size: 18),
                    label: const Text('Đánh dấu đã xem'),
                    onPressed: !_saving && entries.any((item) => !item.isRead)
                        ? () => _markSeen()
                        : null,
                  ),
                ),
                SunListCard(children: [
                  if (today.isEmpty)
                    SunEmptyState(
                      icon: Icons.notifications_none,
                      title: entries.isEmpty
                          ? 'Chưa có thông báo.'
                          : 'Hôm nay chưa có thông báo.',
                    ),
                  for (final item in today)
                    _NoticeRow(item: item, onTap: () => _markSeen(item: item)),
                ]),
                if (older.isNotEmpty) ...[
                  const SunSectionHeader(title: 'Trước đó'),
                  SunListCard(children: [
                    for (final item in older)
                      _NoticeRow(
                          item: item, onTap: () => _markSeen(item: item)),
                  ]),
                ],
              ]);
        },
      );
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.item, required this.onTap});
  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = switch (item.kind) {
      NotificationKind.viec => (Icons.flag_outlined, SunTone.danger),
      NotificationKind.lich => (Icons.calendar_today_outlined, SunTone.primary),
      NotificationKind.congNo => (
          Icons.account_balance_wallet_outlined,
          SunTone.warning
        ),
      NotificationKind.heThong => (Icons.check_circle_outline, SunTone.success),
    };
    return SunListRow(
      title: item.title,
      subtitle: item.body,
      onTap: onTap,
      leading: SunAvatar(icon: icon, tone: tone, radius: 12),
      trailing:
          item.isRead ? null : const Badge(backgroundColor: SunColors.primary),
    );
  }
}
