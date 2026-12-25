import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';

void main() {
  final now = DateTime(2026, 12, 25, 9, 30);

  TaskItem task(int id, TaskStatus status, DateTime? due) => TaskItem(
        id: id,
        title: 'Việc $id',
        caseCode: 'HS-1',
        customerName: 'Khách',
        status: status,
        dueAt: due,
      );

  group('groupTasks', () {
    test('chia đúng nhóm theo hạn và loại việc hoàn thành', () {
      final groups = groupTasks([
        task(1, TaskStatus.dangLam, DateTime(2026, 12, 24, 17)),
        task(2, TaskStatus.dangLam, DateTime(2026, 12, 25, 23, 59)),
        task(3, TaskStatus.choPhanCong, DateTime(2026, 12, 26)),
        task(4, TaskStatus.choKhach, DateTime(2026, 12, 20)),
        task(5, TaskStatus.dangLam, null),
        task(6, TaskStatus.hoanThanh, DateTime(2026, 12, 20)),
      ], now);

      expect(groups[TaskBucket.quaHan]!.map((t) => t.id), [1]);
      expect(groups[TaskBucket.homNay]!.map((t) => t.id), [2]);
      expect(groups[TaskBucket.sapToi]!.map((t) => t.id), [3]);
      expect(groups[TaskBucket.choKhach]!.map((t) => t.id), [4]);
      expect(groups[TaskBucket.chuaCoHan]!.map((t) => t.id), [5]);
      expect(groups.values.expand((l) => l).any((t) => t.id == 6), isFalse);
    });

    test('sắp xếp theo hạn tăng dần', () {
      final groups = groupTasks([
        task(1, TaskStatus.dangLam, DateTime(2026, 12, 23)),
        task(2, TaskStatus.dangLam, DateTime(2026, 12, 21)),
        task(3, TaskStatus.dangLam, DateTime(2026, 12, 22)),
      ], now);
      expect(groups[TaskBucket.quaHan]!.map((t) => t.id), [2, 3, 1]);
    });
  });

  group('FakeHubRepository', () {
    test('đánh dấu đã đọc làm giảm số chưa đọc', () async {
      final repo = FakeHubRepository(now: now);
      final before = repo.unreadCount.value;
      final items = await repo.notifications();
      final firstUnread = items.firstWhere((n) => !n.isRead);

      await repo.markNotificationRead(firstUnread.id);

      expect(repo.unreadCount.value, before - 1);
      final after = await repo.notifications();
      expect(after.firstWhere((n) => n.id == firstUnread.id).isRead, isTrue);
    });

    test('lịch chỉ trả mục trong khoảng hỏi và đã sắp xếp', () async {
      final repo = FakeHubRepository(now: now);
      final from = DateTime(2026, 12, 25);
      final to = from.add(const Duration(days: 1));
      final entries = await repo.schedule(from, to);

      expect(entries, isNotEmpty);
      expect(entries.every((e) => e.start.isBefore(to)), isTrue);
      for (var i = 1; i < entries.length; i++) {
        expect(entries[i - 1].start.isAfter(entries[i].start), isFalse);
      }
    });
  });

  group('định dạng', () {
    test('formatVnd chèn dấu chấm hàng nghìn', () {
      expect(formatVnd(0), '0 đ');
      expect(formatVnd(4500000), '4.500.000 đ');
      expect(formatVnd(-1200), '−1.200 đ');
    });

    test('formatShort và formatTime kiểu Việt Nam', () {
      expect(formatShort(DateTime(2026, 1, 5, 14, 7)), '05/01 14:07');
      expect(formatTime(DateTime(2026, 1, 5, 9, 0)), '09:00');
    });
  });
}
