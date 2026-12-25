import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sunprimehub_mobile/app.dart';
import 'package:sunprimehub_mobile/core/flutter_ui.dart'
    show Offset, Scrollable, Size;
import 'package:sunprimehub_mobile/core/preferences.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/approvals/approvals_page.dart';
import 'package:sunprimehub_mobile/features/cases/my_cases_page.dart';
import 'package:sunprimehub_mobile/features/finance/finance_page.dart';
import 'package:sunprimehub_mobile/features/shell/shell_chrome.dart';
import 'package:sunprimehub_mobile/features/dashboard/dashboard_page.dart';

import 'support/connectivity_mock.dart';

void main() {
  testWidgets('Thao tác nhanh mở danh sách gốc từ Tổng quan và Công việc',
      (tester) async {
    mockConnectivity();
    SharedPreferences.setMockInitialValues({});
    final preferences = await AppPreferences.load();
    await tester.pumpWidget(SunPrimeHubApp(preferences: preferences));
    await tester.pumpAndSettle();

    for (final (label, pageType) in [
      ('Hồ sơ', MyCasesPage),
      ('Phê duyệt', ApprovalsPage),
      ('Công nợ', FinancePage),
    ]) {
      await tester.tap(find.text(label).hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(pageType), findsOneWidget);
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.descendant(
        of: find.byType(HubBottomBar), matching: find.text('Công việc')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đề nghị duyệt').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(ApprovalsPage), findsOneWidget);
  });

  testWidgets('Khung 320 px giữ ngăn xếp riêng, xử lý quay lại và mở AI',
      (tester) async {
    mockConnectivity();
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await AppPreferences.load();
    await tester.pumpWidget(SunPrimeHubApp(
      preferences: preferences,
      repository: FakeHubRepository(unreadMessages: 2),
    ));
    await tester.pumpAndSettle();

    final navigation = find.byType(HubBottomBar);
    Finder tab(String name) =>
        find.descendant(of: navigation, matching: find.text(name));

    for (final name in ['Tổng quan', 'Công việc', 'Lịch', 'Tin nhắn', 'Thêm']) {
      expect(tab(name), findsOneWidget);
    }
    expect(find.descendant(of: navigation, matching: find.text('2')),
        findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('5/8', findRichText: true), findsOneWidget);
    final dashboardScroll = find.descendant(
      of: find.byType(DashboardPage),
      matching: find.byType(Scrollable),
    );
    final task = find.text('Soạn hồ sơ thành lập');
    if (task.hitTestable().evaluate().isEmpty) {
      await tester.drag(dashboardScroll, const Offset(0, -220));
      await tester.pumpAndSettle();
    }
    await tester.tap(task.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết hồ sơ'), findsOneWidget);
    await tester.tap(tab('Công việc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kiểm tra giấy phép'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết hồ sơ'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Danh sách việc'), findsOneWidget);
    await tester.tap(tab('Tổng quan'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết hồ sơ'), findsOneWidget);

    await tester.tap(tab('Lịch'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 12, 2026'), findsOneWidget);
    await tester.tap(tab('Thêm'));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
    await tester.tap(tab('Tin nhắn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trợ lý AI'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn cần tôi giúp gì?'), findsOneWidget);
    expect(navigation, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Tin nhắn nội bộ sẽ có ở đợt sau'), findsOneWidget);
    await tester.tap(find.byTooltip('Thông báo'));
    await tester.pumpAndSettle();
    expect(find.text('Một bước đang bị chặn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
