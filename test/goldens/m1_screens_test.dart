import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/core/flutter_ui.dart' show Scrollable;
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/settings/more_page.dart';

import 'golden_support.dart';

class _EmptyWork extends FakeHubRepository {
  @override
  Future<List<TaskItem>> myTasks() async => [];
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadGoldenFonts();
  });

  final screens = <String, Future<void> Function(WidgetTester)>{
    '01-tong-quan': (_) async {},
    '02-cong-viec': (tester) => goldenTap(tester, goldenTab('Công việc')),
    '03-kanban': (tester) async {
      await goldenTap(tester, goldenTab('Công việc'));
      await goldenTap(tester, find.text('Kanban'));
    },
    '04-chi-tiet-ho-so': (tester) =>
        goldenTap(tester, find.text('Soạn hồ sơ thành lập')),
    '05-lich-ngay': (tester) => goldenTap(tester, goldenTab('Lịch')),
    '06-tin-nhan': (tester) => goldenTap(tester, goldenTab('Tin nhắn')),
    '07-tro-ly-ai': (tester) => goldenTap(tester, find.text('AI')),
    '08-them': (tester) => goldenTap(tester, goldenTab('Thêm')),
    '09-thong-bao': (tester) => goldenTap(tester, find.byTooltip('Thông báo')),
    '10-xac-nhan': (tester) async {
      await goldenTap(tester, goldenTab('Thêm'));
      await tester.scrollUntilVisible(find.text('Đăng xuất'), 180,
          scrollable: find.descendant(
              of: find.byType(MorePage), matching: find.byType(Scrollable)));
      await goldenTap(tester, find.text('Đăng xuất'));
      expect(find.text('Quay lại kiểm tra'), findsOneWidget);
    },
  };

  for (final MapEntry(key: screen, value: open) in screens.entries) {
    testWidgets(screen, variant: goldenPlatforms, (tester) async {
      await pumpGoldenApp(tester);
      await open(tester);
      await captureGolden(screen);
    });
  }

  testWidgets('Công việc trống', variant: goldenPlatforms, (tester) async {
    await pumpGoldenApp(tester, repository: _EmptyWork());
    await goldenTap(tester, goldenTab('Công việc'));
    expect(find.text('Không có việc trong bộ lọc này.'), findsOneWidget);
    await captureGolden('11-trong');
  });

  testWidgets('Mất mạng', variant: goldenPlatforms, (tester) async {
    await pumpGoldenApp(tester, offline: true);
    expect(find.textContaining('Mất kết nối mạng'), findsOneWidget);
    await captureGolden('12-mat-mang');
  });
}
