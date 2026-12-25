import 'package:flutter/material.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import '../tasks/my_tasks_page.dart' show OpenWebPath;

/// «Lịch làm việc» bản gốc: dải 14 ngày + danh sách mục của ngày đã chọn.
/// Chi tiết và tạo mới mở trên web (tab Hub) để giữ một nguồn sự thật.
class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key, required this.onOpenPath});

  final OpenWebPath onOpenPath;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  static const int _days = 14;

  late DateTime _anchor;
  late DateTime _selected;
  late Future<List<ScheduleEntry>> _future;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _anchor = DateTime(now.year, now.month, now.day);
    _selected = _anchor;
    _future = Future.value(const <ScheduleEntry>[]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    _future = HubScope.of(context).schedule(
      _anchor,
      _anchor.add(const Duration(days: _days)),
    );
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch làm việc'),
        actions: [
          IconButton(
            tooltip: 'Xem tuần trên web',
            icon: const Icon(Icons.calendar_view_week_outlined),
            onPressed: () => widget.onOpenPath('/thoi-gian-bieu'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => widget.onOpenPath(
          '/thoi-gian-bieu?tao=1&ngay=${_ymd(_selected)}',
        ),
        icon: const Icon(Icons.add),
        label: const Text('Thêm mục'),
      ),
      body: FutureBuilder<List<ScheduleEntry>>(
        future: _future,
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <ScheduleEntry>[];
          final loading = snapshot.connectionState != ConnectionState.done;
          final dayEntries =
              all.where((e) => _sameDay(e.start, _selected)).toList();

          return Column(
            children: [
              _DayStrip(
                anchor: _anchor,
                days: _days,
                selected: _selected,
                busyDays: {for (final e in all) _ymd(e.start)},
                onSelect: (d) => setState(() => _selected = d),
              ),
              const Divider(),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : snapshot.hasError
                        ? SunEmptyState(
                            icon: Icons.error_outline,
                            title: 'Không tải được lịch',
                            message: snapshot.error.toString(),
                            action: FilledButton(
                              onPressed: _refresh,
                              child: const Text('Thử lại'),
                            ),
                          )
                        : dayEntries.isEmpty
                            ? SunEmptyState(
                                icon: Icons.event_available_outlined,
                                title: 'Ngày này trống',
                                message: _sameDay(_selected, DateTime.now())
                                    ? 'Hôm nay chưa có lịch hay hạn nào.'
                                    : 'Chưa có mục nào trong ngày ${_dm(_selected)}.',
                              )
                            : RefreshIndicator(
                                onRefresh: _refresh,
                                child: ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    SunSpacing.lg,
                                    SunSpacing.md,
                                    SunSpacing.lg,
                                    96,
                                  ),
                                  itemCount: dayEntries.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: SunSpacing.sm),
                                  itemBuilder: (context, i) => _EntryTile(
                                    entry: dayEntries[i],
                                    onOpen: widget.onOpenPath,
                                  ),
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.anchor,
    required this.days,
    required this.selected,
    required this.busyDays,
    required this.onSelect,
  });

  final DateTime anchor;
  final int days;
  final DateTime selected;
  final Set<String> busyDays;
  final ValueChanged<DateTime> onSelect;

  static const List<String> _weekdays = [
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN'
  ];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: SunSpacing.lg,
          vertical: SunSpacing.md,
        ),
        itemCount: days,
        separatorBuilder: (_, __) => const SizedBox(width: SunSpacing.sm),
        itemBuilder: (context, i) {
          final day = anchor.add(Duration(days: i));
          final isSelected = _sameDay(day, selected);
          final isToday = _sameDay(day, today);
          final isWeekend = day.weekday >= DateTime.saturday;
          final hasItems = busyDays.contains(_ymd(day));

          return InkWell(
            borderRadius: BorderRadius.circular(SunRadius.md),
            onTap: () => onSelect(day),
            child: Container(
              width: 52,
              decoration: BoxDecoration(
                color: isSelected ? SunColors.primary : SunColors.surface,
                borderRadius: BorderRadius.circular(SunRadius.md),
                border: Border.all(
                  color: isToday && !isSelected
                      ? SunColors.primary
                      : SunColors.line,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _weekdays[day.weekday - 1],
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected
                          ? Colors.white70
                          : isWeekend
                              ? SunColors.danger
                              : SunColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : SunColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasItems
                          ? (isSelected ? Colors.white : SunColors.primary)
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.onOpen});

  final ScheduleEntry entry;
  final OpenWebPath onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = switch (entry.kind) {
      ScheduleKind.lich => SunTone.primary,
      ScheduleKind.viec => SunTone.info,
      ScheduleKind.hanPhapLy => SunTone.danger,
    };
    final time = entry.isAllDay
        ? 'Cả ngày'
        : '${formatTime(entry.start)} – ${formatTime(entry.end)}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(SunRadius.md),
        onTap: entry.masked ? null : () => onOpen(entry.webPath),
        child: Padding(
          padding: const EdgeInsets.all(SunSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 44,
                decoration: BoxDecoration(
                  color: entry.masked ? SunColors.line : tone.fg,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: SunSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      time,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: entry.masked ? SunColors.inkMuted : tone.fg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.masked ? 'Bận' : entry.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: entry.masked ? SunColors.inkMuted : null,
                        fontStyle: entry.masked ? FontStyle.italic : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (entry.location != null && !entry.masked) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 14,
                            color: SunColors.inkMuted,
                          ),
                          const SizedBox(width: SunSpacing.xs),
                          Expanded(
                            child: Text(
                              entry.location!,
                              style: theme.textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: SunSpacing.sm),
              if (entry.isPrivate)
                const Tooltip(
                  message: 'Riêng tư: người khác chỉ thấy «Bận»',
                  child: Icon(Icons.lock_outline,
                      size: 16, color: SunColors.inkMuted),
                )
              else if (!entry.masked)
                SunStatusChip(label: entry.kind.label, tone: tone),
            ],
          ),
        ),
      ),
    );
  }
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _dm(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
