import 'dart:math' as math;

import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

const _weekdays = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật'
];
const _dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

String calendarDate(DateTime day) =>
    '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}/${day.year}';

String calendarHeading(DateTime day) =>
    '${_weekdays[day.weekday - 1]}, ${calendarDate(day)}';

SunTone scheduleTone(ScheduleKind? kind) => switch (kind) {
      ScheduleKind.crm => SunTone.success,
      ScheduleKind.buocHoSo => SunTone.ai,
      ScheduleKind.viec => SunTone.danger,
      ScheduleKind.hanThu => SunTone.warning,
      ScheduleKind.banGiao => SunTone.info,
      ScheduleKind.hopDong => SunTone.neutral,
      _ => SunTone.primary,
    };

List<ScheduleEntry> entriesOnDay(List<ScheduleEntry> entries, DateTime day) {
  final end = DateTime(day.year, day.month, day.day + 1);
  return entries
      .where((item) => item.start.isBefore(end) && item.end.isAfter(day))
      .toList();
}

void _showEntry(BuildContext context, ScheduleEntry entry) =>
    SunBottomSheet.show<void>(
      context,
      title: entry.title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(entry.kind.label),
        if (!entry.isAllDay)
          Text('${formatTime(entry.start)} – ${formatTime(entry.end)}'),
        if (entry.location case final location?) Text(location),
      ]),
    );

class ScheduleGrid extends StatelessWidget {
  const ScheduleGrid(
      {super.key,
      required this.days,
      required this.selected,
      required this.entries,
      required this.onSelect});
  final List<DateTime> days;
  final DateTime selected;
  final List<ScheduleEntry> entries;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) => SunCard(
        padding: const EdgeInsets.all(5),
        child: Column(children: [
          Row(children: [
            for (final title in _dayLabels)
              Expanded(
                  child: Center(
                      child: Text(title,
                          style: Theme.of(context).textTheme.bodySmall)))
          ]),
          for (var first = 0; first < days.length; first += 7)
            Row(children: [
              for (final day in days.skip(first).take(7))
                Expanded(
                    child: _DayCell(
                  day: day,
                  selected: day == selected,
                  hasEntries: entriesOnDay(entries, day).isNotEmpty,
                  onTap: () => onSelect(day),
                )),
            ]),
        ]),
      );
}

class _DayCell extends StatelessWidget {
  const _DayCell(
      {required this.day,
      required this.selected,
      required this.hasEntries,
      required this.onTap});
  final DateTime day;
  final bool selected, hasEntries;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        label: calendarDate(day),
        child: Material(
          color: selected ? SunColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                Text('${day.day}',
                    style: TextStyle(
                        color: selected ? Colors.white : SunColors.ink,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasEntries
                          ? (selected ? Colors.white : SunColors.primary)
                          : Colors.transparent,
                    )),
              ]),
            ),
          ),
        ),
      );
}

class ScheduleRow extends StatelessWidget {
  const ScheduleRow({super.key, required this.entry});
  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) => SunListRow(
        title: entry.masked ? 'Bận' : entry.title,
        subtitle: entry.masked ? null : entry.location ?? entry.kind.label,
        onTap: entry.masked ? null : () => _showEntry(context, entry),
        leading: Row(mainAxisSize: MainAxisSize.min, children: [
          if (!entry.isAllDay) ...[
            Text(formatTime(entry.start),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 10),
          ],
          Container(
              width: 4,
              height: 35,
              decoration: BoxDecoration(
                color: scheduleTone(entry.kind).fg,
                borderRadius: BorderRadius.circular(4),
              )),
        ]),
      );
}

class ScheduleAgenda extends StatelessWidget {
  const ScheduleAgenda({super.key, required this.days, required this.entries});
  final List<DateTime> days;
  final List<ScheduleEntry> entries;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final day in days) ...[
          SunSectionHeader(title: calendarHeading(day)),
          SunListCard(children: [
            if (entriesOnDay(entries, day).isEmpty)
              const SunListRow(title: 'Không có lịch'),
            for (final item in entriesOnDay(entries, day))
              ScheduleRow(entry: item),
          ]),
        ],
      ]);
}

typedef _Timed = ({ScheduleEntry entry, int start, int end, int lane});

class ScheduleTimeline extends StatelessWidget {
  const ScheduleTimeline({super.key, required this.day, required this.entries});
  final DateTime day;
  final List<ScheduleEntry> entries;
  static const double hourHeight = 56;
  static const int _minutesInDay = 24 * 60;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SunEmptyState(
          icon: Icons.event_available_outlined, title: 'Chưa có cuộc hẹn.');
    }
    final sorted = [...entries]
      ..sort((left, right) => left.start.compareTo(right.start));
    final laneEnds = <int>[];
    final slots = <_Timed>[];
    for (final entry in sorted) {
      final start =
          entry.start.difference(day).inMinutes.clamp(0, _minutesInDay);
      final end =
          entry.end.difference(day).inMinutes.clamp(start + 1, _minutesInDay);
      var lane = laneEnds.indexWhere((last) => last <= start);
      if (lane < 0) {
        lane = laneEnds.length;
        laneEnds.add(end);
      } else {
        laneEnds[lane] = end;
      }
      slots.add((entry: entry, start: start, end: end, lane: lane));
    }
    final firstHour = math.min(8, slots.first.start ~/ 60);
    final lastHour = math.max(
        17, slots.map((slot) => (slot.end / 60).ceil()).reduce(math.max));
    return SunCard(
      padding: const EdgeInsets.fromLTRB(7, 4, 7, 0),
      child: LayoutBuilder(builder: (context, constraints) {
        const timeWidth = 43.0;
        final laneWidth = (constraints.maxWidth - timeWidth) / laneEnds.length;
        return SizedBox(
          height: (lastHour - firstHour) * hourHeight + 12,
          child: Stack(children: [
            for (var hour = firstHour; hour < lastHour; hour++)
              Positioned(
                  top: (hour - firstHour) * hourHeight,
                  left: 0,
                  right: 0,
                  child: Row(children: [
                    SizedBox(
                        width: timeWidth,
                        child: Text('${hour.toString().padLeft(2, '0')}:00',
                            style: const TextStyle(
                                fontSize: 11, color: SunColors.inkMuted))),
                    const Expanded(child: Divider(height: 1)),
                  ])),
            for (final slot in slots)
              Positioned(
                top: (slot.start / 60 - firstHour) * hourHeight + 8,
                height: math.max(16, (slot.end - slot.start) / 60 * hourHeight),
                left: timeWidth + laneWidth * slot.lane,
                width: laneWidth,
                child: _TimedTile(entry: slot.entry),
              ),
          ]),
        );
      }),
    );
  }
}

class _TimedTile extends StatelessWidget {
  const _TimedTile({required this.entry});
  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final tone = entry.masked ? SunTone.neutral : scheduleTone(entry.kind);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 3, 2),
      child: Material(
        color: tone.bg,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: entry.masked ? null : () => _showEntry(context, entry),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
                border: Border(left: BorderSide(color: tone.fg, width: 3))),
            alignment: Alignment.centerLeft,
            child: Text(
              entry.masked ? 'Bận' : entry.title,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                  color: tone.fg, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }
}
