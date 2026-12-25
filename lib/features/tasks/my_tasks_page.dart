import 'package:flutter/material.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

typedef OpenWebPath = void Function(String path);

/// «Việc của tôi»: gom theo hạn, bấm vào mở đúng bước trong tab Hub.
class MyTasksPage extends StatefulWidget {
  const MyTasksPage({super.key, required this.onOpenPath});

  final OpenWebPath onOpenPath;

  @override
  State<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends State<MyTasksPage> {
  late Future<List<TaskItem>> _future;
  TaskBucket? _filter;

  @override
  void initState() {
    super.initState();
    _future = Future.value(const <TaskItem>[]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future = HubScope.of(context).myTasks();
  }

  Future<void> _refresh() async {
    final next = HubScope.of(context).myTasks();
    setState(() => _future = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Việc của tôi'),
        actions: [
          IconButton(
            tooltip: 'Mở bảng Kanban',
            icon: const Icon(Icons.view_kanban_outlined),
            onPressed: () => widget.onOpenPath('/cong-viec/kanban'),
          ),
        ],
      ),
      body: FutureBuilder<List<TaskItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return SunEmptyState(
              icon: Icons.error_outline,
              title: 'Không tải được danh sách việc',
              message: snapshot.error.toString(),
              action: FilledButton(
                onPressed: _refresh,
                child: const Text('Thử lại'),
              ),
            );
          }
          final groups = groupTasks(snapshot.data ?? const [], DateTime.now());
          final total = groups.values.fold<int>(0, (s, l) => s + l.length);
          if (total == 0) {
            return SunEmptyState(
              icon: Icons.task_alt,
              title: 'Không còn việc đang mở',
              message: 'Việc mới được giao sẽ hiện ở đây.',
              action: OutlinedButton(
                onPressed: () => widget.onOpenPath('/cong-viec'),
                child: const Text('Xem toàn bộ trên web'),
              ),
            );
          }
          final visible = groups.entries
              .where((e) => e.value.isNotEmpty)
              .where((e) => _filter == null || e.key == _filter)
              .toList();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: SunSpacing.xl),
              children: [
                _FilterRow(
                  groups: groups,
                  selected: _filter,
                  onChanged: (b) => setState(() => _filter = b),
                ),
                for (final entry in visible) ...[
                  SunLegacySectionHeader(
                    title: entry.key.label,
                    count: entry.value.length,
                    tone: _toneOf(entry.key),
                  ),
                  for (final task in entry.value)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        SunSpacing.lg,
                        0,
                        SunSpacing.lg,
                        SunSpacing.sm,
                      ),
                      child: _TaskCard(
                        task: task,
                        bucket: entry.key,
                        onTap: () => widget.onOpenPath(task.webPath),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static SunTone _toneOf(TaskBucket bucket) => switch (bucket) {
        TaskBucket.quaHan => SunTone.danger,
        TaskBucket.homNay => SunTone.warning,
        TaskBucket.sapToi => SunTone.info,
        TaskBucket.choKhach => SunTone.neutral,
        TaskBucket.chuaCoHan => SunTone.neutral,
      };
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.groups,
    required this.selected,
    required this.onChanged,
  });

  final Map<TaskBucket, List<TaskItem>> groups;
  final TaskBucket? selected;
  final ValueChanged<TaskBucket?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        SunSpacing.lg,
        SunSpacing.md,
        SunSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Tất cả'),
            selected: selected == null,
            onSelected: (_) => onChanged(null),
          ),
          for (final entry
              in groups.entries.where((e) => e.value.isNotEmpty)) ...[
            const SizedBox(width: SunSpacing.sm),
            ChoiceChip(
              label: Text('${entry.key.label} ${entry.value.length}'),
              selected: selected == entry.key,
              onSelected: (_) => onChanged(entry.key),
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.bucket,
    required this.onTap,
  });

  final TaskItem task;
  final TaskBucket bucket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = task.dueAt;
    final overdue = bucket == TaskBucket.quaHan;
    final dueLabel = due == null
        ? 'Chưa đặt hạn'
        : bucket == TaskBucket.homNay
            ? 'Hạn ${formatTime(due)} hôm nay'
            : 'Hạn ${formatShort(due)}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(SunRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(SunSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: theme.textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: SunSpacing.sm),
                  SunStatusChip(
                    label: task.status.label,
                    tone: _statusTone(task.status),
                  ),
                ],
              ),
              const SizedBox(height: SunSpacing.xs),
              Text(
                '${task.caseCode} · ${task.customerName}',
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: SunSpacing.sm),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 14,
                    color: overdue ? SunColors.danger : SunColors.inkMuted,
                  ),
                  const SizedBox(width: SunSpacing.xs),
                  Text(
                    dueLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: overdue ? SunColors.danger : null,
                      fontWeight: overdue ? FontWeight.w600 : null,
                    ),
                  ),
                  if (task.blockedBy != null) ...[
                    const SizedBox(width: SunSpacing.md),
                    const Icon(Icons.block, size: 14, color: SunColors.warning),
                    const SizedBox(width: SunSpacing.xs),
                    Expanded(
                      child: Text(
                        task.blockedBy!,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: SunColors.warning),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static SunTone _statusTone(TaskStatus status) => switch (status) {
        TaskStatus.choPhanCong => SunTone.neutral,
        TaskStatus.dangLam => SunTone.primary,
        TaskStatus.choKhach => SunTone.info,
        TaskStatus.biChan => SunTone.warning,
        TaskStatus.hoanThanh => SunTone.success,
      };
}
