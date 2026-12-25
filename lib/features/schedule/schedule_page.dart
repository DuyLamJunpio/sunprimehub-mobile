import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_tabs.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import 'schedule_content.dart';

enum _View { day, week, month, list }

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key, required this.repository});
  final HubRepository repository;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime _day = DateUtils.dateOnly(widget.repository.now);
  _View _view = _View.day;
  ScheduleKind? _source;
  late Future<List<ScheduleEntry>> _future = _load();

  DateTime _shift(DateTime day, int offset) =>
      DateTime(day.year, day.month, day.day + offset);
  DateTime get _week => _shift(_day, 1 - _day.weekday);
  DateTime get _gridStart {
    final first = DateTime(_day.year, _day.month);
    return _view == _View.month ? _shift(first, 1 - first.weekday) : _week;
  }

  Future<List<ScheduleEntry>> _load() {
    final (from, to) = switch (_view) {
      _View.list => (_day, _shift(_day, 14)),
      _View.month => (_gridStart, _shift(_gridStart, 42)),
      _ => (_week, _shift(_week, 7)),
    };
    return widget.repository.schedule(from, to);
  }

  void _selectDay(DateTime day) => setState(() {
        final previous = _gridStart;
        _day = day;
        if (_gridStart != previous || _view == _View.list) _future = _load();
      });

  void _selectView(int index) => setState(() {
        _view = _View.values[index];
        _future = _load();
      });

  void _month(int offset) {
    final first = DateTime(_day.year, _day.month + offset);
    final count = DateUtils.getDaysInMonth(first.year, first.month);
    _selectDay(DateTime(first.year, first.month, _day.day.clamp(1, count)));
  }

  void _filter() => SunBottomSheet.show<void>(
        context,
        title: 'Nguồn lịch',
        child: Column(children: [
          for (final source in [null, ...ScheduleKind.values])
            SunListRow(
              title: source?.label ?? 'Tất cả nguồn',
              leading: SunAvatar(
                  icon: Icons.calendar_today_outlined,
                  tone: scheduleTone(source),
                  size: 34,
                  radius: 11),
              trailing: source == _source
                  ? const Icon(Icons.check, color: SunColors.primary)
                  : null,
              onTap: () {
                setState(() => _source = source);
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            Row(children: [
              IconButton(
                  tooltip: 'Tháng trước',
                  onPressed: () => _month(-1),
                  icon: const Icon(Icons.chevron_left)),
              Expanded(
                  child: Text('Tháng ${_day.month}, ${_day.year}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium)),
              IconButton(
                  tooltip: 'Tháng sau',
                  onPressed: () => _month(1),
                  icon: const Icon(Icons.chevron_right)),
              TextButton(
                  onPressed: () =>
                      _selectDay(DateUtils.dateOnly(widget.repository.now)),
                  child: const Text('Hôm nay')),
            ]),
            SunTabs(
                labels: const ['Ngày', 'Tuần', 'Tháng', 'Danh sách'],
                selected: _view.index,
                onSelect: _selectView),
          ]),
        ),
        Expanded(
            child: SunAsyncContent(
          future: _future,
          onRetry: () => setState(() {
            _future = _load();
          }),
          builder: (context, entries) {
            final filtered = entries
                .where((item) => _source == null || item.kind == _source)
                .toList();
            final gridDays = List.generate(_view == _View.month ? 42 : 7,
                (index) => _shift(_gridStart, index));
            final daily = _view == _View.day || _view == _View.month;
            final visible = entriesOnDay(filtered, _day);
            return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  if (_view != _View.list)
                    ScheduleGrid(
                        days: gridDays,
                        selected: _day,
                        entries: filtered,
                        onSelect: _selectDay),
                  SunSectionHeader(
                    title: _view == _View.list
                        ? '${calendarDate(_day)} – ${calendarDate(_shift(_day, 13))}'
                        : calendarHeading(_day),
                    trailing: TextButton(
                      onPressed: _filter,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(_source?.label ?? 'Tất cả nguồn'),
                        const Icon(Icons.arrow_drop_down, size: 18),
                      ]),
                    ),
                  ),
                  if (daily) ...[
                    const SunSectionHeader(title: 'Mốc trong ngày'),
                    SunListCard(children: [
                      if (!visible.any((item) => item.isAllDay))
                        const SunEmptyState(
                            icon: Icons.event_note_outlined,
                            title: 'Chưa có mốc trong ngày.'),
                      for (final item in visible.where((item) => item.isAllDay))
                        ScheduleRow(entry: item),
                    ]),
                    const SunSectionHeader(title: 'Lịch theo giờ'),
                    ScheduleTimeline(
                        day: _day,
                        entries:
                            visible.where((item) => !item.isAllDay).toList()),
                  ] else
                    ScheduleAgenda(
                        days: _view == _View.week
                            ? gridDays
                            : List.generate(
                                14, (offset) => _shift(_day, offset)),
                        entries: filtered),
                ]);
          },
        )),
      ]);
}
