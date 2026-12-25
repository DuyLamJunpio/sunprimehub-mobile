part of 'hub_repository.dart';

/// Dữ liệu mẫu hư cấu để dựng và xem giao diện khi chưa có API.
class FakeHubRepository extends HubRepository {
  FakeHubRepository({DateTime? now, int unreadMessages = 0})
      : _now = now ?? DateTime(2026, 12, 25, 9, 41),
        unreadMessageCount = ValueNotifier<int>(unreadMessages) {
    _pendingApprovalCount.value = _approvals.length;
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
        modules: {...HubModule.values},
      );

  @override
  ValueListenable<int> get pendingApprovalCount => _pendingApprovalCount;
  final _pendingApprovalCount = ValueNotifier<int>(0);
  final _approvals = [
    ApprovalSummary(
      id: 1,
      amount: 650000,
      caseCode: _codes[0],
      requester: 'Quốc Bảo',
      status: ApprovalStatus.pending,
      canApprove: true,
      canReject: true,
    ),
    ApprovalSummary(
      id: 2,
      amount: 1200000,
      caseCode: _codes[1],
      requester: 'Minh Anh',
      status: ApprovalStatus.pending,
      canApprove: true,
      canReject: true,
    ),
  ];
  late List<NotificationItem> _notifications;
  final ValueNotifier<int> _unread = ValueNotifier<int>(0);

  @override
  final ValueListenable<int> unreadMessageCount;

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
  Future<List<CustomerSummary>> customers() async {
    await Future<void>.delayed(_latency);
    return [
      for (final (index, name) in _clients.indexed)
        CustomerSummary(
          name: name,
          taxCode: '000000000${index + 1}',
          caseCount: 1,
          phone: '090000000${index + 1}',
        ),
    ];
  }

  @override
  Future<List<ApprovalSummary>> approvals() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_approvals);
  }

  @override
  Future<void> decideApproval(int id, ApprovalDecision decision) async {
    final index = _approvals.indexWhere((item) => item.id == id);
    if (index == -1) throw StateError('Không tìm thấy đề nghị.');
    final item = _approvals[index];
    final allowed =
        decision == ApprovalDecision.approve ? item.canApprove : item.canReject;
    if (!allowed) throw StateError('Đề nghị đã được xử lý.');
    _approvals[index] = ApprovalSummary(
      id: id,
      amount: item.amount,
      caseCode: item.caseCode,
      requester: item.requester,
      status: decision.status,
    );
    _pendingApprovalCount.value--;
  }

  @override
  Future<DebtOverview> debts() async {
    await Future<void>.delayed(_latency);
    return DebtOverview(
      totalRemaining: 14500000,
      totalOverdue: 5500000,
      items: [
        DebtSummary(
            caseCode: _codes[0],
            customerName: _clients[0],
            remaining: 5500000,
            overdue: 5500000),
        DebtSummary(
            caseCode: _codes[1],
            customerName: _clients[1],
            remaining: 9000000,
            overdue: 0),
        DebtSummary(
            caseCode: _codes[2],
            customerName: _clients[2],
            remaining: 0,
            overdue: 0),
      ],
    );
  }

  @override
  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to) async {
    await Future<void>.delayed(_latency);
    const rows = [
      ('Tư vấn thành lập doanh nghiệp', 0, 10, 0, 10, 45, ScheduleKind.crm, 0),
      ('Họp nhóm dịch vụ', 0, 13, 30, 14, 30, ScheduleKind.lich, -1),
      ('Trao đổi chứng từ', 0, 15, 0, 16, 0, ScheduleKind.crm, 1),
      ('Tư vấn đăng ký hộ kinh doanh', 1, 9, 0, 10, 0, ScheduleKind.crm, 2),
      ('Rà soát hồ sơ', -1, 14, 0, 15, 0, ScheduleKind.lich, 0),
      ('Họp đầu tuần', 3, 9, 0, 10, 0, ScheduleKind.lich, -1),
      ('Thu đợt 2', 0, 0, 0, 24, 0, ScheduleKind.hanThu, 1),
      ('Bàn giao kết quả', 1, 0, 0, 24, 0, ScheduleKind.banGiao, 2),
      ('Hết hạn hợp đồng', 2, 0, 0, 24, 0, ScheduleKind.hopDong, 0),
      ('Bổ sung CCCD', 0, 0, 0, 24, 0, ScheduleKind.viec, 0),
      ('Hạn soạn hồ sơ', 0, 0, 0, 24, 0, ScheduleKind.buocHoSo, 0),
    ];
    final entries = [
      for (final (
            index,
            (title, day, hour, minute, endHour, endMinute, source, client)
          ) in rows.indexed)
        ScheduleEntry(
          id: index + 1,
          title: title,
          start: _day(day, hour, minute),
          end: _day(day, endHour, endMinute),
          kind: source,
          location: client < 0 ? null : '${_clients[client]} · ${source.label}',
        ),
    ];
    return entries
        .where((entry) => entry.end.isAfter(from) && entry.start.isBefore(to))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  @override
  Future<List<CaseSummary>> myCases() async {
    await Future<void>.delayed(_latency);
    return [
      for (final (index, (service, total, paid, complete, steps, blocked)) in [
        ('Thành lập doanh nghiệp', 11000000, 5500000, 2, 6, true),
        ('Kê khai thuế tháng 12', 18000000, 9000000, 1, 3, false),
        ('Đăng ký hộ kinh doanh', 10000000, 10000000, 0, 3, false),
      ].indexed)
        CaseSummary(
          code: _codes[index],
          customerName: _clients[index],
          serviceName: service,
          status: 'Đang thực hiện',
          totalValue: total,
          paidValue: paid,
          openTasks: steps - complete,
          debtCount: total > paid ? 1 : 0,
          completedSteps: complete,
          totalSteps: steps,
          blocked: blocked,
          nextDeadline: _day(index),
        ),
    ];
  }

  @override
  Future<CaseDetail?> caseDetail(String code) async {
    final cases = await myCases();
    final index = cases.indexWhere((item) => item.code == code);
    if (index < 0) return null;
    final summary = cases[index];
    const stages = [
      [
        'Tiếp nhận thông tin',
        'Kiểm tra giấy tờ',
        'Soạn hồ sơ',
        'Khách ký hồ sơ',
        'Nộp và nhận kết quả',
        'Bàn giao'
      ],
      ['Nhận chứng từ', 'Kiểm tra số liệu', 'Nộp tờ khai'],
      ['Tiếp nhận thông tin', 'Chuẩn bị hồ sơ', 'Nộp và bàn giao'],
    ];
    return CaseDetail(
      summary: summary,
      steps: [
        for (final (step, title) in stages[index].indexed)
          CaseStep(
            title: title,
            state: step < summary.completedSteps
                ? CaseStepState.done
                : step == summary.completedSteps
                    ? CaseStepState.current
                    : CaseStepState.upcoming,
            subtitle: step < summary.completedSteps
                ? (step == 0 ? 'Minh Anh · 21/12' : 'Quốc Bảo · 22/12')
                : step == summary.completedSteps
                    ? [
                        'Minh Anh · Hạn 10:30 hôm nay',
                        'Minh Anh · Hạn 14:00 hôm nay',
                        'Chưa phân công · Hạn tính khi giao'
                      ][index]
                    : 'Chưa tới lượt',
            blocker: summary.blocked && step == summary.completedSteps
                ? 'Bổ sung CCCD người đại diện'
                : null,
            paid: index == 0 && step == 1 ? 5500000 : null,
            paymentSequence: index == 0 && step == 1 ? 1 : null,
          ),
      ],
      history: [
        for (final title
            in stages[index].take(summary.completedSteps).toList().reversed)
          'Hoàn thành · $title',
        'Khởi tạo hồ sơ',
      ],
    );
  }

  List<NotificationItem> _seedNotifications() => [
        NotificationItem(
          id: '9d3b3b0e-6d7f-4f1a-9a3c-1f2e3d4c5b6a',
          title: 'Một bước đang bị chặn',
          body: 'Bổ sung CCCD người đại diện',
          at: _day(0, 9, 20),
          kind: NotificationKind.viec,
          webPath: '/ho-so/${_codes[0]}',
        ),
        NotificationItem(
          id: '2824232d-42d8-4f8a-83bc-3b9cd9c4c39b',
          title: 'Đề nghị duyệt',
          body: '$pendingApprovals đề nghị đang chờ',
          at: _day(0, 9),
          kind: NotificationKind.heThong,
          webPath: '/de-nghi',
        ),
        NotificationItem(
          id: '59479b38-2c66-47c0-ab5d-215c64ee142c',
          title: 'Tư vấn thành lập doanh nghiệp',
          body: '10:00 · An Phú',
          at: _day(0, 8, 45),
          kind: NotificationKind.lich,
          webPath: '/thoi-gian-bieu',
        ),
        NotificationItem(
          id: 'f0a68639-48a7-4b49-8ba5-89a114fa73c5',
          title: 'Nhóm hồ sơ An Phú',
          body: 'Trao đổi về hồ sơ',
          at: _day(0, 8, 30),
          kind: NotificationKind.heThong,
          webPath: '/ho-so/${_codes[0]}',
        ),
      ];

  @override
  Future<List<NotificationItem>> notifications() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_notifications);
  }

  @override
  Future<void> markNotificationRead(String id) async {
    _notifications = [
      for (final n in _notifications) n.id == id ? n.markRead() : n,
    ];
    _unread.value = _notifications.where((n) => !n.isRead).length;
  }

  @override
  Future<void> markAllNotificationsRead() async {
    _notifications = [for (final item in _notifications) item.markRead()];
    _unread.value = 0;
  }

  @override
  ValueListenable<int> get unreadCount => _unread;
}
