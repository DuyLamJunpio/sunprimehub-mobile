import 'package:flutter/material.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import '../tasks/my_tasks_page.dart' show OpenWebPath;

/// «Thông báo»: chưa đọc nổi bật, bấm vào đánh dấu đã đọc và mở trang liên quan.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.onOpenPath});

  final OpenWebPath onOpenPath;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late Future<List<NotificationItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = Future.value(const <NotificationItem>[]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future = HubScope.of(context).notifications();
  }

  Future<void> _refresh() async {
    final next = HubScope.of(context).notifications();
    setState(() => _future = next);
    await next;
  }

  Future<void> _open(NotificationItem item) async {
    if (!item.isRead) {
      await HubScope.of(context).markNotificationRead(item.id);
      if (mounted) {
        await _refresh();
      }
    }
    widget.onOpenPath(item.webPath);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông báo')),
      body: FutureBuilder<List<NotificationItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const <NotificationItem>[];
          if (items.isEmpty) {
            return const SunEmptyState(
              icon: Icons.notifications_none,
              title: 'Chưa có thông báo',
              message:
                  'Nhắc việc, nhắc lịch và biến động công nợ sẽ hiện ở đây.',
            );
          }
          final unread = items.where((n) => !n.isRead).toList();
          final read = items.where((n) => n.isRead).toList();
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: SunSpacing.xl),
              children: [
                if (unread.isNotEmpty) ...[
                  SunLegacySectionHeader(
                    title: 'Chưa đọc',
                    count: unread.length,
                    tone: SunTone.primary,
                  ),
                  for (final n in unread)
                    _NotificationTile(item: n, onTap: () => _open(n)),
                ],
                if (read.isNotEmpty) ...[
                  const SunLegacySectionHeader(title: 'Đã đọc'),
                  for (final n in read)
                    _NotificationTile(item: n, onTap: () => _open(n)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, tone) = switch (item.kind) {
      NotificationKind.viec => (Icons.checklist_outlined, SunTone.warning),
      NotificationKind.lich => (Icons.event_outlined, SunTone.primary),
      NotificationKind.congNo => (Icons.payments_outlined, SunTone.success),
      NotificationKind.heThong => (Icons.info_outline, SunTone.neutral),
    };

    return ListTile(
      onTap: onTap,
      tileColor: item.isRead ? null : SunColors.surface,
      leading: CircleAvatar(
        backgroundColor: tone.bg,
        foregroundColor: tone.fg,
        child: Icon(icon, size: 20),
      ),
      title: Text(
        item.title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w700,
        ),
      ),
      subtitle: Text(
        item.body,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: item.isRead ? SunColors.inkMuted : SunColors.ink,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_relative(item.at), style: theme.textTheme.labelSmall),
          if (!item.isRead) ...[
            const SizedBox(height: 6),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: SunColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _relative(DateTime at) {
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút';
    if (diff.inHours < 24) return '${diff.inHours} giờ';
    if (diff.inDays < 7) return '${diff.inDays} ngày';
    return formatShort(at).split(' ').first;
  }
}
