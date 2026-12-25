import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

part 'fake_hub_repository.dart';
part 'hub_directory_models.dart';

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
  lich('Lịch nội bộ'),
  crm('Hoạt động CRM'),
  buocHoSo('Bước hồ sơ'),
  viec('Việc con'),
  hanThu('Hạn thu'),
  banGiao('Bàn giao'),
  hopDong('Hợp đồng');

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
    this.completedSteps = 0,
    this.totalSteps = 0,
    this.blocked = false,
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
  final int completedSteps, totalSteps;
  final bool blocked;

  int get remaining => totalValue - paidValue;

  double get paidRatio => totalValue == 0 ? 0 : paidValue / totalValue;

  String get webPath => '/ho-so/$code';

  String get tasksPath => '/ho-so/$code#luong';

  String get debtPath => '/thanh-toan?q=$code';
}

enum CaseStepState { done, current, upcoming }

class CaseStep {
  const CaseStep(
      {required this.title,
      required this.state,
      required this.subtitle,
      this.blocker,
      this.paid,
      this.paymentSequence});
  final String title, subtitle;
  final CaseStepState state;
  final String? blocker;
  final int? paid, paymentSequence;
}

class CaseDetail {
  const CaseDetail(
      {required this.summary,
      required this.steps,
      this.history = const [],
      this.documents = const []});
  final CaseSummary summary;
  final List<CaseStep> steps;
  final List<String> history, documents;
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

  final String id;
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
enum HubModule {
  customers,
  crm,
  quotes,
  contracts,
  cases,
  documents,
  approvals,
  debt
}

class HubProfile {
  const HubProfile(
      {required this.name,
      required this.shortName,
      required this.role,
      this.modules = const {}});
  final String name, shortName, role;
  final Set<HubModule> modules;
}

abstract class HubRepository {
  DateTime get now;
  HubProfile? get profile;
  Future<HubProfile?> loadProfile() async => profile;
  ValueListenable<int> get pendingApprovalCount;
  int get pendingApprovals => pendingApprovalCount.value;

  Future<List<TaskItem>> myTasks();

  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to);

  Future<List<CaseSummary>> myCases();

  Future<List<CustomerSummary>> customers();

  Future<List<ApprovalSummary>> approvals();

  Future<void> decideApproval(int id, ApprovalDecision decision);

  Future<DebtOverview> debts();

  Future<CaseDetail?> caseDetail(String code);

  Future<List<NotificationItem>> notifications();

  Future<void> markNotificationRead(String id);

  Future<void> markAllNotificationsRead();

  /// Số thông báo chưa đọc, để vẽ huy hiệu trên tab.
  ValueListenable<int> get unreadCount;

  ValueListenable<int> get unreadMessageCount;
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
