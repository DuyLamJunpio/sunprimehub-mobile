import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/schedule/schedule_page.dart';

class _Empty extends FakeHubRepository {
  @override
  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to) async => [];
}

class _Error extends FakeHubRepository {
  @override
  Future<List<ScheduleEntry>> schedule(DateTime from, DateTime to) async =>
      throw StateError('Lỗi mẫu');
}

void main() {
  Future<void> render(WidgetTester tester, HubRepository repository) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SchedulePage(repository: repository))));
    await tester.pumpAndSettle();
  }

  testWidgets('Lịch chọn nguồn và chuyển chế độ tháng', (tester) async {
    await render(tester, FakeHubRepository());
    expect(find.text('Tháng 12, 2026'), findsOneWidget);
    expect(find.text('Thu đợt 2'), findsOneWidget);
    await tester.tap(find.text('Tất cả nguồn ▾'));
    await tester.pumpAndSettle();
    expect(find.text('Hợp đồng'), findsOneWidget);
    await tester.tap(find.text('Hạn thu'));
    await tester.pumpAndSettle();
    expect(find.text('Hạn thu ▾'), findsOneWidget);
    expect(find.text('Bổ sung CCCD'), findsNothing);
    await tester.tap(find.text('Tháng'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 12, 2026'), findsOneWidget);
  });

  testWidgets('Lịch hiển thị mốc và cuộc hẹn trống', (tester) async {
    await render(tester, _Empty());
    expect(find.text('Chưa có mốc trong ngày.'), findsOneWidget);
    expect(find.text('Chưa có cuộc hẹn.'), findsOneWidget);
  });

  testWidgets('Lịch có trạng thái lỗi', (tester) async {
    await render(tester, _Error());
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
