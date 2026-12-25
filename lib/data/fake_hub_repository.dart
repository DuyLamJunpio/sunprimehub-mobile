part of 'hub_repository.dart';

/// Dữ liệu mẫu hư cấu để dựng và xem giao diện khi chưa có API.
class FakeHubRepository implements HubRepository {
  FakeHubRepository({DateTime? now})
      : _now = now ?? DateTime(2026, 12, 25, 9, 41) {
    _notifications = _seedNotifications();
    _unread.value = _notifications.where((n) => !n.isRead).length;
  }

  final DateTime _now;

  @override
  DateTime get now => _now;

  @override
  HubProfile get profile => const HubProfile(
        name: 'Nguyễn Minh Anh',
        shortName: 'Minh Anh',
        role: 'Quản lý dịch vụ · SunPrime',
      );

  @override
  int get pendingApprovals => 2;
  late List<NotificationItem> _notifications;
  final ValueNotifier<int> _unread = ValueNotifier<int>(0);

  @override
  final ValueListenable<int> unreadMessageCount = ValueNotifier<int>(0);

  static const Duration _latency = Duration(milliseconds: 250);

  DateTime _day(int offset, [int hour = 9, int minute = 0]) {
    final d = _now.add(Duration(days: offset));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  @override
  Future<List<TaskItem>> myTasks() async {
    await Future<void>.delayed(_latency);
    final rows = [
      ('Soạn hồ sơ thành lập', 0, 10, 30, 0, false),
      ('Kiểm tra số liệu thuế', 0, 14, 0, 1, false),
      ('Gửi báo giá dịch vụ', 0, 16, 30, 2, false),
      ('Gọi xác nhận thông tin', 0, 8, 30, 0, true),
      ('Kiểm tra email', 0, 8, 45, -1, true),
      ('Nhận chứng từ', 0, 9, 0, 1, true),
      ('Cập nhật khách hàng', 0, 9, 15, 2, true),
      ('Đối chiếu tài liệu', 0, 9, 30, 0, true),
      ('Kiểm tra giấy phép', -1, 16, 0, 2, false),
      ('Hẹn ký hợp đồng', 1, 10, 0, 1, false),
    ];
    return [
      for (final (index, (title, day, hour, minute, client, done))
          in rows.indexed)
        TaskItem(
          id: index + 1,
          title: title,
          caseCode: client < 0 ? '' : _codes[client],
          customerName: client < 0 ? 'Nội bộ' : _clients[client],
          status: done ? TaskStatus.hoanThanh : TaskStatus.dangLam,
          dueAt: _day(day, hour, minute),
        ),
    ];
  }

  static const _clients = [
    'Công ty An Phú',
    'Công ty Sao Việt',
    'Hộ kinh doanh Minh Tâm'
  ];
  static const _codes = ['HS-261221-08', 'HS-261222-04', 'HS-261224-02'];

  @override
  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to) async {
    await Future<void>.delayed(_latency);
    final all = [
      ScheduleEntry(
        id: 1,
        title: 'Tư vấn thành lập doanh nghiệp',
        start: _day(0, 10),
        end: _day(0, 10, 45),
        kind: ScheduleKind.lich,
        location: 'Công ty An Phú · Hoạt động CRM',
      ),
      ScheduleEntry(
        id: 2,
        title: 'Gặp khách Ánh Dương ký hồ sơ',
        start: _day(0, 14),
        end: _day(0, 15),
        kind: ScheduleKind.lich,
        location: '12 Nguyễn Huệ',
      ),
      ScheduleEntry(
        id: 3,
        title: 'Bận',
        start: _day(0, 10),
        end: _day(0, 11),
        kind: ScheduleKind.lich,
        masked: true,
      ),
      ScheduleEntry(
        id: 4,
        title: 'Hạn nộp hồ sơ HS-261126-10',
        start: _day(1, 0),
        end: _day(1, 23, 59),
        kind: ScheduleKind.hanPhapLy,
      ),
      ScheduleEntry(
        id: 5,
        title: 'Khắc dấu Hoa Mai',
        start: _day(2, 9),
        end: _day(2, 10),
        kind: ScheduleKind.viec,
      ),
      ScheduleEntry(
        id: 6,
        title: 'Khám sức khoẻ định kỳ',
        start: _day(4, 7, 30),
        end: _day(4, 11),
        kind: ScheduleKind.lich,
        isPrivate: true,
      ),
    ];
    return all
        .where((e) => !e.end.isBefore(from) && e.start.isBefore(to))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  @override
  Future<List<CaseSummary>> myCases() async {
    await Future<void>.delayed(_latency);
    return [
      CaseSummary(
        code: 'HS-261126-10',
        customerName: 'Công ty TNHH Ánh Dương',
        serviceName: 'Thành lập doanh nghiệp',
        status: 'Đang thực hiện',
        totalValue: 11000000,
        paidValue: 0,
        openTasks: 2,
        debtCount: 2,
        nextDeadline: _day(1),
      ),
      CaseSummary(
        code: 'HS-261201-03',
        customerName: 'Nguyễn Văn Bình',
        serviceName: 'Hộ kinh doanh cá thể',
        status: 'Chờ khách',
        totalValue: 4500000,
        paidValue: 2000000,
        openTasks: 2,
        debtCount: 1,
      ),
      CaseSummary(
        code: 'HS-261210-07',
        customerName: 'Cửa hàng Hoa Mai',
        serviceName: 'Khắc dấu, chữ ký số',
        status: 'Mới',
        totalValue: 3500000,
        paidValue: 3500000,
        openTasks: 2,
        debtCount: 0,
        nextDeadline: _day(2),
      ),
      CaseSummary(
        code: 'HS-261115-01',
        customerName: 'Công ty CP Minh Long',
        serviceName: 'Kế toán trọn gói',
        status: 'Hoàn thành',
        totalValue: 20000000,
        paidValue: 20000000,
        openTasks: 0,
        debtCount: 0,
      ),
    ];
  }

  List<NotificationItem> _seedNotifications() => [
        NotificationItem(
          id: 1,
          title: 'Việc quá hạn',
          body: '«Soạn hồ sơ đăng ký kinh doanh» đã quá hạn 2 ngày.',
          at: _now.subtract(const Duration(minutes: 20)),
          kind: NotificationKind.viec,
          webPath: '/ho-so/HS-261126-10#buoc-101',
        ),
        NotificationItem(
          id: 2,
          title: 'Khách đã chuyển khoản',
          body: 'Nguyễn Văn Bình thanh toán 2.000.000 đ (SePay).',
          at: _now.subtract(const Duration(hours: 3)),
          kind: NotificationKind.congNo,
          webPath: '/thanh-toan?q=HS-261201-03',
        ),
        NotificationItem(
          id: 3,
          title: 'Nhắc lịch 14:00',
          body: 'Gặp khách Ánh Dương ký hồ sơ tại 12 Nguyễn Huệ.',
          at: _now.subtract(const Duration(hours: 5)),
          kind: NotificationKind.lich,
          webPath: '/thoi-gian-bieu',
          isRead: true,
        ),
        NotificationItem(
          id: 4,
          title: 'Bảo trì hệ thống',
          body: 'SunPrimeHub nâng cấp lúc 22:00 tối nay, gián đoạn 5 phút.',
          at: _now.subtract(const Duration(days: 1)),
          kind: NotificationKind.heThong,
          webPath: '/',
          isRead: true,
        ),
      ];

  @override
  Future<List<NotificationItem>> notifications() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_notifications);
  }

  @override
  Future<void> markNotificationRead(int id) async {
    _notifications = [
      for (final n in _notifications) n.id == id ? n.markRead() : n,
    ];
    _unread.value = _notifications.where((n) => !n.isRead).length;
  }

  @override
  ValueListenable<int> get unreadCount => _unread;
}
