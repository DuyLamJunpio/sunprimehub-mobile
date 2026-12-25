import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import '../cases/case_row.dart';
import 'task_row.dart';

enum _Filter { mine, today, overdue, done }

typedef _WorkData = ({List<TaskItem> tasks, List<CaseSummary> cases});

class MyTasksPage extends StatefulWidget {
  const MyTasksPage({
    super.key,
    required this.repository,
    required this.onTask,
    required this.onCase,
    required this.onCases,
    required this.onApprovals,
  });

  final HubRepository repository;
  final ValueChanged<TaskItem> onTask;
  final ValueChanged<CaseSummary> onCase;
  final VoidCallback onCases, onApprovals;

  @override
  State<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends State<MyTasksPage> {
  _Filter _filter = _Filter.mine;
  bool _kanban = false;
  late Future<_WorkData> _future = _load();

  Future<_WorkData> _load() async {
    final (tasks, cases) =
        await (widget.repository.myTasks(), widget.repository.myCases()).wait;
    return (tasks: [...tasks]..sort(_compareDue), cases: cases);
  }

  int _compareDue(TaskItem a, TaskItem b) {
    if (a.dueAt case final date?) {
      return b.dueAt == null ? -1 : date.compareTo(b.dueAt!);
    }
    return b.dueAt == null ? a.id.compareTo(b.id) : 1;
  }

  bool _done(TaskItem task) => task.status == TaskStatus.hoanThanh;

  bool _overdue(TaskItem task) =>
      !_done(task) &&
      (task.dueAt?.isBefore(DateUtils.dateOnly(widget.repository.now)) ??
          false);

  bool _matches(TaskItem task) => switch (_filter) {
        _Filter.mine => !_done(task),
        _Filter.today => DateUtils.isSameDay(task.dueAt, widget.repository.now),
        _Filter.overdue => _overdue(task),
        _Filter.done => _done(task),
      };

  TaskRow _row(TaskItem task) => TaskRow(
      task: task, now: widget.repository.now, onTap: () => widget.onTask(task));

  @override
  Widget build(BuildContext context) => SunAsyncContent(
        future: _future,
        onRetry: () => setState(() {
          _future = _load();
        }),
        builder: (context, data) {
          final tasks = data.tasks.where(_matches).toList();
          final overdue = data.tasks.where(_overdue).length;
          final approvals = widget.repository.pendingApprovals;
          return ListView(
              padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final (filter, label) in [
                      (_Filter.mine, 'Của tôi'),
                      (_Filter.today, 'Hôm nay'),
                      (
                        _Filter.overdue,
                        overdue == 0 ? 'Quá hạn' : 'Quá hạn $overdue'
                      ),
                      (_Filter.done, 'Đã xong'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _filter == filter,
                          showCheckmark: false,
                          selectedColor: SunColors.primary,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                              color: _filter == filter
                                  ? Colors.white
                                  : SunColors.ink),
                          shape: const StadiumBorder(),
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      ),
                  ]),
                ),
                const SizedBox(height: 8),
                SunListCard(children: [
                  SunListRow(
                    title: 'Đề nghị duyệt',
                    subtitle: 'Chờ bạn xử lý',
                    onTap: widget.onApprovals,
                    leading: const SunAvatar(
                        icon: Icons.check_circle_outline,
                        tone: SunTone.success,
                        radius: 12),
                    trailing: SunStatusBadge(
                        label: '$approvals đang chờ', tone: SunTone.warning),
                  ),
                ]),
                SunSectionHeader(
                    title: 'Danh sách việc',
                    actionLabel: _kanban ? 'Dạng danh sách' : 'Kanban',
                    onAction: () => setState(() => _kanban = !_kanban)),
                if (_kanban)
                  _Kanban(lanes: [
                    ('Quá hạn', tasks.where(_overdue).map(_row).toList()),
                    (
                      'Đang làm',
                      tasks
                          .where((task) => !_done(task) && !_overdue(task))
                          .map(_row)
                          .toList()
                    ),
                    ('Hoàn thành', tasks.where(_done).map(_row).toList()),
                  ])
                else
                  SunListCard(children: [
                    if (tasks.isEmpty)
                      const SunEmptyState(
                          icon: Icons.task_alt,
                          title: 'Không có việc trong bộ lọc này.'),
                    for (final task in tasks) _row(task),
                  ]),
                SunSectionHeader(
                    title: 'Luồng hồ sơ', onAction: widget.onCases),
                SunListCard(children: [
                  if (data.cases.isEmpty)
                    const SunEmptyState(
                        icon: Icons.folder_open_outlined,
                        title: 'Chưa có hồ sơ.'),
                  for (final item in data.cases)
                    CaseRow(item: item, onTap: () => widget.onCase(item)),
                ]),
              ]);
        },
      );
}

class _Kanban extends StatelessWidget {
  const _Kanban({required this.lanes});
  final List<(String, List<TaskRow>)> lanes;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (name, rows) in lanes)
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(12),
                width: 288,
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF0F8),
                    borderRadius: BorderRadius.circular(16)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('$name · ${rows.length}',
                          style: Theme.of(context).textTheme.titleMedium),
                      if (rows.isEmpty)
                        const SunEmptyState(
                            icon: Icons.task_alt, title: 'Chưa có việc'),
                      for (final row in rows) ...[
                        const SizedBox(height: 9),
                        SunCard(padding: EdgeInsets.zero, child: row)
                      ],
                    ]),
              ),
          ],
        ),
      );
}
