import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Mô hình dữ liệu rút gọn cho các màn gốc. Tên trường bám theo payload
/// web hiện có để giai đoạn M1 nối API (Sanctum) không phải đổi màn hình.

enum TaskStatus {
  choPhanCong('Chờ phân công'),
  dangLam('Đang làm'),
  choKhach('Chờ khách'),
  biChan('Bị chặn'),
  hoanThanh('Hoàn thành');

  const TaskStatus(this.label);

  final String label;
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.caseCode,
    required this.customerName,
    required this.status,
    this.dueAt,
    this.blockedBy,
  });

  final int id;
  final String title;
  final String caseCode;
  final String customerName;
  final TaskStatus status;
  final DateTime? dueAt;
  final String? blockedBy;

  /// Đường dẫn web tương ứng, mở trong tab Hub khi cần thao tác đầy đủ.
  String get webPath => '/ho-so/$caseCode#buoc-$id';
}

enum TaskBucket {
  quaHan('Quá hạn'),
  homNay('Hôm nay'),
  sapToi('Sắp tới'),
  choKhach('Chờ khách'),
  chuaCoHan('Chưa đặt hạn');

  const TaskBucket(this.label);

  final String label;
}

/// Gom việc theo hạn, so với mốc [now]. Việc hoàn thành bị loại.
Map<TaskBucket, List<TaskItem>> groupTasks(
  Iterable<TaskItem> tasks,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final result = <TaskBucket, List<TaskItem>>{
    for (final bucket in TaskBucket.values) bucket: <TaskItem>[],
  };

  for (final task in tasks) {
    if (task.status == TaskStatus.hoanThanh) {
      continue;
    }
    if (task.status == TaskStatus.choKhach) {
      result[TaskBucket.choKhach]!.add(task);
      continue;
    }
    final due = task.dueAt;
    if (due == null) {
      result[TaskBucket.chuaCoHan]!.add(task);
    } else if (due.isBefore(today)) {
      result[TaskBucket.quaHan]!.add(task);
    } else if (due.isBefore(tomorrow)) {
      result[TaskBucket.homNay]!.add(task);
    } else {
      result[TaskBucket.sapToi]!.add(task);
    }
  }

  for (final list in result.values) {
    list.sort((a, b) {
      final da = a.dueAt, db = b.dueAt;
      if (da == null && db == null) return a.id.compareTo(b.id);
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
  }
  return result;
}

enum ScheduleKind {
  lich('Lịch'),
  viec('Việc theo hạn'),
  hanPhapLy('Hạn pháp lý');

  const ScheduleKind(this.label);

  final String label;
}

class ScheduleEntry {
  const ScheduleEntry({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.kind,
    this.isPrivate = false,
    this.masked = false,
    this.location,
  });

  final int id;
  final String title;
  final DateTime start;
  final DateTime end;
  final ScheduleKind kind;

  /// Mục riêng tư của chính mình.
  final bool isPrivate;

  /// Mục của người khác bị che: chỉ hiện «Bận», không mở chi tiết.
  final bool masked;
  final String? location;

  bool get isAllDay => start.hour == 0 && end.difference(start).inHours >= 23;

  String get webPath => '/thoi-gian-bieu?ngay=${_ymd(start)}';
}

class CaseSummary {
  const CaseSummary({
    required this.code,
    required this.customerName,
    required this.serviceName,
    required this.status,
    required this.totalValue,
    required this.paidValue,
    required this.openTasks,
    required this.debtCount,
    this.nextDeadline,
  });

  final String code;
  final String customerName;
  final String serviceName;
  final String status;
  final int totalValue;
  final int paidValue;
  final int openTasks;
  final int debtCount;
  final DateTime? nextDeadline;

  int get remaining => totalValue - paidValue;

  double get paidRatio => totalValue == 0 ? 0 : paidValue / totalValue;

  String get webPath => '/ho-so/$code';

  String get tasksPath => '/ho-so/$code#luong';

  String get debtPath => '/thanh-toan?q=$code';
}

enum NotificationKind { viec, lich, congNo, heThong }

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    required this.kind,
    required this.webPath,
    this.isRead = false,
  });

  final int id;
  final String title;
  final String body;
  final DateTime at;
  final NotificationKind kind;
  final String webPath;
  final bool isRead;

  NotificationItem markRead() => NotificationItem(
        id: id,
        title: title,
        body: body,
        at: at,
        kind: kind,
        webPath: webPath,
        isRead: true,
      );
}

/// Cổng dữ liệu của các màn gốc. M0 chỉ có bản giả lập; M1 thêm bản API.
abstract class HubRepository {
  Future<List<TaskItem>> myTasks();

  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to);

  Future<List<CaseSummary>> myCases();

  Future<List<NotificationItem>> notifications();

  Future<void> markNotificationRead(int id);

  /// Số thông báo chưa đọc, để vẽ huy hiệu trên tab.
  ValueListenable<int> get unreadCount;

  ValueListenable<int> get unreadMessageCount;
}

/// Dữ liệu mẫu hư cấu để dựng và xem giao diện khi chưa có API.
class FakeHubRepository implements HubRepository {
  FakeHubRepository({DateTime? now}) : _now = now ?? DateTime.now() {
    _notifications = _seedNotifications();
    _unread.value = _notifications.where((n) => !n.isRead).length;
  }

  final DateTime _now;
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
    return [
      TaskItem(
        id: 101,
        title: 'Soạn hồ sơ đăng ký kinh doanh',
        caseCode: 'HS-261126-10',
        customerName: 'Công ty TNHH Ánh Dương',
        status: TaskStatus.dangLam,
        dueAt: _day(-2, 17),
      ),
      TaskItem(
        id: 102,
        title: 'Nộp hồ sơ tại Sở KH&ĐT',
        caseCode: 'HS-261126-10',
        customerName: 'Công ty TNHH Ánh Dương',
        status: TaskStatus.biChan,
        dueAt: _day(0, 15),
        blockedBy: 'Chờ khách ký uỷ quyền',
      ),
      TaskItem(
        id: 103,
        title: 'Gọi xác nhận thông tin kế toán',
        caseCode: 'HS-261201-03',
        customerName: 'Nguyễn Văn Bình',
        status: TaskStatus.dangLam,
        dueAt: _day(0, 10, 30),
      ),
      TaskItem(
        id: 104,
        title: 'Khách bổ sung CCCD người đại diện',
        caseCode: 'HS-261201-03',
        customerName: 'Nguyễn Văn Bình',
        status: TaskStatus.choKhach,
        dueAt: _day(3),
      ),
      TaskItem(
        id: 105,
        title: 'Khắc dấu và đăng ký mẫu dấu',
        caseCode: 'HS-261210-07',
        customerName: 'Cửa hàng Hoa Mai',
        status: TaskStatus.choPhanCong,
        dueAt: _day(2, 9),
      ),
      TaskItem(
        id: 106,
        title: 'Bàn giao kết quả và thu phí còn lại',
        caseCode: 'HS-261210-07',
        customerName: 'Cửa hàng Hoa Mai',
        status: TaskStatus.choPhanCong,
      ),
      TaskItem(
        id: 107,
        title: 'Lập báo giá gia hạn',
        caseCode: 'HS-261115-01',
        customerName: 'Công ty CP Minh Long',
        status: TaskStatus.hoanThanh,
        dueAt: _day(-5),
      ),
    ];
  }

  @override
  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to) async {
    await Future<void>.delayed(_latency);
    final all = [
      ScheduleEntry(
        id: 1,
        title: 'Họp giao ban tuần',
        start: _day(0, 8, 30),
        end: _day(0, 9, 15),
        kind: ScheduleKind.lich,
        location: 'Phòng họp 2',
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

/// Cung cấp [HubRepository] cho cây widget.
class HubScope extends InheritedWidget {
  const HubScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final HubRepository repository;

  static HubRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HubScope>();
    assert(scope != null, 'HubScope chưa được đặt phía trên cây widget');
    return scope!.repository;
  }

  @override
  bool updateShouldNotify(HubScope oldWidget) =>
      repository != oldWidget.repository;
}

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Định dạng tiền Việt: 11.000.000 đ.
String formatVnd(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return '${amount < 0 ? '−' : ''}$buffer đ';
}

/// Định dạng ngày giờ ngắn kiểu Việt Nam: «25/12 14:00».
String formatShort(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  final hh = d.hour.toString().padLeft(2, '0');
  final mi = d.minute.toString().padLeft(2, '0');
  return '$dd/$mm $hh:$mi';
}

String formatTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
