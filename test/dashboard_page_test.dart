import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/dashboard/dashboard_page.dart';

class _EmptyRepository extends FakeHubRepository {
  @override
  Future<List<TaskItem>> myTasks() async => [];

  @override
  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to) async => [];
}

class _ErrorRepository extends FakeHubRepository {
  @override
  Future<List<TaskItem>> myTasks() async => throw StateError('Lỗi mẫu');
}

void main() {
  void noop() {}

  Future<void> render(WidgetTester tester, HubRepository repository) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: DashboardPage(
      repository: repository,
      onWork: noop,
      onCalendar: noop,
      onCases: noop,
      onTask: (_) {},
      onCase: (_) {},
      onApprovals: noop,
      onDebt: noop,
    ))));
    await tester.pumpAndSettle();
  }

  testWidgets('Tổng quan hiện tiến độ, lịch và ba việc trong ngày',
      (tester) async {
    await render(tester, FakeHubRepository());
    expect(find.textContaining('5/8'), findsOneWidget);
    expect(find.text('Còn 3 việc cần xử lý'), findsOneWidget);
    expect(find.text('Tư vấn thành lập doanh nghiệp'), findsOneWidget);
    expect(find.text('Soạn hồ sơ thành lập'), findsOneWidget);
  });

  testWidgets('Tổng quan có trạng thái trống', (tester) async {
    await render(tester, _EmptyRepository());
    expect(find.text('Hôm nay đã hết lịch hẹn.'), findsOneWidget);
    expect(find.text('Bạn đã xong việc hôm nay.'), findsOneWidget);
  });

  testWidgets('Tổng quan có trạng thái lỗi', (tester) async {
    await render(tester, _ErrorRepository());
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
