import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/tasks/my_tasks_page.dart';

class _Empty extends FakeHubRepository {
  @override
  Future<List<TaskItem>> myTasks() async => [];

  @override
  Future<List<CaseSummary>> myCases() async => [];
}

class _Error extends FakeHubRepository {
  @override
  Future<List<TaskItem>> myTasks() async => throw StateError('Lỗi mẫu');
}

void main() {
  Future<void> render(WidgetTester tester, HubRepository repository) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: MyTasksPage(
      repository: repository,
      onTask: (_) {},
      onCase: (_) {},
      onCases: () {},
      onApprovals: () {},
    ))));
    await tester.pumpAndSettle();
  }

  testWidgets('Công việc lọc quá hạn và đổi sang Kanban', (tester) async {
    await render(tester, FakeHubRepository());
    expect(find.text('Soạn hồ sơ thành lập'), findsOneWidget);
    await tester.tap(find.text('Quá hạn 1'));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra giấy phép'), findsOneWidget);
    expect(find.text('Soạn hồ sơ thành lập'), findsNothing);
    await tester.tap(find.text('Kanban'));
    await tester.pumpAndSettle();
    expect(find.text('Quá hạn · 1'), findsOneWidget);
    expect(find.text('Bị chặn'), findsOneWidget);
  });

  testWidgets('Công việc có trạng thái trống', (tester) async {
    await render(tester, _Empty());
    expect(find.text('Không có việc trong bộ lọc này.'), findsOneWidget);
    expect(find.text('Chưa có hồ sơ.'), findsOneWidget);
  });

  testWidgets('Công việc có trạng thái lỗi', (tester) async {
    await render(tester, _Error());
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
