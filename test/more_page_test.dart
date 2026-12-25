import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sunprimehub_mobile/core/preferences.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/settings/more_page.dart';

class _Empty extends FakeHubRepository {
  @override
  Future<HubProfile?> loadProfile() async => null;
}

class _Error extends FakeHubRepository {
  @override
  Future<HubProfile?> loadProfile() async => throw StateError('Lỗi mẫu');
}

void main() {
  late AppPreferences preferences;
  late List<HubModule> opened;
  late int cleared;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await AppPreferences.load();
    opened = [];
    cleared = 0;
  });

  Future<void> render(WidgetTester tester, HubRepository repository) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: MorePage(
      repository: repository,
      preferences: preferences,
      onModule: opened.add,
      onClearSession: () async => cleared++,
    ))));
    await tester.pumpAndSettle();
  }

  testWidgets('Thêm chọn phân hệ nghiệp vụ và tài liệu', (tester) async {
    await render(tester, FakeHubRepository());
    expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
    await tester.tap(find.text('Khách hàng'));
    await tester.scrollUntilVisible(find.text('Đề nghị duyệt'), 150);
    await tester.tap(find.text('Đề nghị duyệt'));
    await tester.ensureVisible(find.text('Tài liệu'));
    await tester.tap(find.text('Tài liệu'));
    expect(opened,
        [HubModule.customers, HubModule.approvals, HubModule.documents]);
  });

  testWidgets('Thêm có trạng thái trống và xác nhận đăng xuất', (tester) async {
    await render(tester, _Empty());
    expect(find.text('Chưa có thông tin người dùng.'), findsOneWidget);
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Quay lại kiểm tra'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng xuất'));
    await tester.pumpAndSettle();
    expect(cleared, 1);
  });

  testWidgets('Thêm có trạng thái lỗi', (tester) async {
    await render(tester, _Error());
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
