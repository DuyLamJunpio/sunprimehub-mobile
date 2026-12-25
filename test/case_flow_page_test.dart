import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/cases/case_flow_page.dart';

class _Error extends FakeHubRepository {
  @override
  Future<CaseDetail?> caseDetail(String code) async =>
      throw StateError('Lỗi mẫu');
}

void main() {
  Future<void> render(
      WidgetTester tester, HubRepository repository, String code) async {
    await tester.pumpWidget(MaterialApp(
        home:
            Scaffold(body: CaseFlowPage(repository: repository, code: code))));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Chi tiết hồ sơ hiển thị tiến độ, đợt thu, bước chặn và tài liệu trống',
      (tester) async {
    await render(tester, FakeHubRepository(), 'HS-261221-08');
    expect(find.text('2/6 bước'), findsOneWidget);
    expect(find.text('Đợt 1 · Đã thu 5.500.000 đ'), findsOneWidget);
    expect(find.text('Phát sinh chặn bước'), findsOneWidget);
    await tester.tap(find.text('Xem chi tiết'));
    await tester.pumpAndSettle();
    expect(find.text('Soạn hồ sơ'), findsNWidgets(2));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tài liệu'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có tài liệu.'), findsOneWidget);
  });

  testWidgets('Chi tiết hồ sơ có trạng thái trống', (tester) async {
    await render(tester, FakeHubRepository(), 'HS-0');
    expect(find.text('Chưa có chi tiết hồ sơ.'), findsOneWidget);
  });

  testWidgets('Chi tiết hồ sơ có trạng thái lỗi', (tester) async {
    await render(tester, _Error(), 'HS-0');
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
