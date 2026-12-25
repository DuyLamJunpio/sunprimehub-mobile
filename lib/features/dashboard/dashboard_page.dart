import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/app_config.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import '../tasks/task_row.dart';
import '../cases/case_row.dart';
import 'dashboard_art.dart';

typedef _DashboardData = ({
  List<TaskItem> tasks,
  List<ScheduleEntry> schedule,
  List<CaseSummary> cases
});

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.repository,
    required this.onWork,
    required this.onCalendar,
    required this.onCases,
    required this.onTask,
    required this.onCase,
    required this.onWeb,
  });

  final HubRepository repository;
  final VoidCallback onWork, onCalendar, onCases;
  final ValueChanged<TaskItem> onTask;
  final ValueChanged<CaseSummary> onCase;
  final ValueChanged<String> onWeb;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<_DashboardData> _future = _load();

  Future<_DashboardData> _load() async {
    final now = widget.repository.now;
    final day = DateUtils.dateOnly(now);
    final (tasks, schedule, cases) = await (
      widget.repository.myTasks(),
      widget.repository
          .schedule(day, DateTime(day.year, day.month, day.day + 1)),
      widget.repository.myCases(),
    ).wait;
    return (tasks: tasks, schedule: schedule, cases: cases);
  }

  @override
  Widget build(BuildContext context) => SunAsyncContent(
        future: _future,
        onRetry: () => setState(() {
          _future = _load();
        }),
        builder: (context, data) {
          final now = widget.repository.now;
          final today =
              data.tasks.where((task) => DateUtils.isSameDay(task.dueAt, now));
          final open = today
              .where((task) => task.status != TaskStatus.hoanThanh)
              .toList()
            ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
          final next = data.schedule
              .where((entry) => !entry.isAllDay && entry.end.isAfter(now))
              .firstOrNull;
          return ListView(
              padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
              children: [
                _TodayProgress(
                    done: today.length - open.length,
                    total: today.length,
                    onTap: widget.onWork),
                const SizedBox(height: 17),
                Row(children: [
                  _QuickAction(
                      icon: Icons.add_circle_outline,
                      label: 'Tạo việc',
                      tone: SunTone.primary,
                      onTap: () => SunBottomSheet.show<void>(
                            context,
                            title: 'Tạo việc',
                            child: const Text('Tạo việc đang chờ backend.'),
                          )),
                  _QuickAction(
                      icon: Icons.folder_outlined,
                      label: 'Hồ sơ',
                      tone: SunTone.ai,
                      onTap: widget.onCases),
                  _QuickAction(
                      icon: Icons.check_circle_outline,
                      label: 'Phê duyệt',
                      tone: SunTone.success,
                      count: widget.repository.pendingApprovals,
                      onTap: () => widget.onWeb(HubPaths.approvals)),
                  _QuickAction(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Công nợ',
                      tone: SunTone.warning,
                      onTap: () => widget.onWeb('/thanh-toan')),
                ]),
                SunSectionHeader(
                    title: 'Lịch tiếp theo',
                    actionLabel: 'Xem lịch',
                    onAction: widget.onCalendar),
                SunListCard(children: [
                  if (next == null)
                    const SunEmptyState(
                        icon: Icons.event_available_outlined,
                        title: 'Hôm nay đã hết lịch hẹn.')
                  else
                    SunListRow(
                      title: next.title,
                      subtitle: next.location ?? next.kind.label,
                      onTap: widget.onCalendar,
                      leading: Row(children: [
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatTime(next.start),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(formatTime(next.end),
                                  style: Theme.of(context).textTheme.bodySmall),
                            ]),
                        const SizedBox(width: 10),
                        Container(
                            width: 4,
                            height: 35,
                            decoration: BoxDecoration(
                                color: SunColors.success,
                                borderRadius: BorderRadius.circular(4))),
                      ]),
                    ),
                ]),
                SunSectionHeader(
                    title: 'Việc cần làm', onAction: widget.onWork),
                SunListCard(children: [
                  if (open.isEmpty)
                    const SunEmptyState(
                        icon: Icons.check_circle_outline,
                        title: 'Bạn đã xong việc hôm nay.'),
                  for (final task in open.take(3))
                    TaskRow(
                        task: task, now: now, onTap: () => widget.onTask(task)),
                ]),
                if (data.cases.isNotEmpty) ...[
                  SunSectionHeader(
                      title: 'Hồ sơ đang xử lý', onAction: widget.onCases),
                  SunListCard(children: [
                    for (final item in data.cases.take(2))
                      CaseRow(item: item, onTap: () => widget.onCase(item)),
                  ]),
                ],
              ]);
        },
      );
}

class _TodayProgress extends StatelessWidget {
  const _TodayProgress(
      {required this.done, required this.total, required this.onTap});
  final int done, total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: SunColors.primary,
        borderRadius: BorderRadius.circular(21),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: const DashboardArt(),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 117),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Tiến độ hôm nay',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        Text.rich(TextSpan(children: [
                          TextSpan(
                              text: '$done/$total',
                              style: const TextStyle(
                                  fontSize: 35,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.1)),
                          const TextSpan(text: ' việc đã xong'),
                        ])),
                        FractionallySizedBox(
                            widthFactor: .49,
                            child: LinearProgressIndicator(
                              value: total == 0 ? 0 : done / total,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              backgroundColor: Colors.white24,
                            )),
                        const SizedBox(height: 8),
                        Text(
                            total == done
                                ? 'Đã hoàn thành tất cả'
                                : 'Còn ${total - done} việc cần xử lý',
                            style: const TextStyle(fontSize: 12)),
                      ]),
                ),
              ),
            ),
          ),
        ),
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.tone,
      required this.onTap,
      this.count = 0});
  final IconData icon;
  final String label;
  final SunTone tone;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(children: [
            Badge.count(
              count: count,
              isLabelVisible: count > 0,
              backgroundColor: SunColors.danger,
              child: SunAvatar(icon: icon, tone: tone, size: 45, radius: 15),
            ),
            const SizedBox(height: 7),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}
