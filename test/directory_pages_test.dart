import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:sunprimehub_mobile/core/theme/sun_theme.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/approvals/approvals_page.dart';
import 'package:sunprimehub_mobile/features/cases/my_cases_page.dart';
import 'package:sunprimehub_mobile/features/customers/customers_page.dart';
import 'package:sunprimehub_mobile/features/finance/finance_page.dart';

class _DirectoryRepository extends FakeHubRepository {
  _DirectoryRepository({this.offline = false});
  bool offline;

  Future<T> _sample<T>(T value) async {
    if (offline) throw StateError('Lỗi tải mẫu');
    return value;
  }

  @override
  Future<List<CaseSummary>> myCases() => _sample([]);

  @override
  Future<List<CustomerSummary>> customers() => _sample([]);

  @override
  Future<List<ApprovalSummary>> approvals() => _sample([]);

  @override
  Future<DebtOverview> debts() => _sample(
      const DebtOverview(totalRemaining: 0, totalOverdue: 0, items: []));
}

typedef _PageBuilder = Widget Function(
    HubRepository repository, ValueChanged<String> onWeb);

void main() {
  Future<void> render(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildSunTheme(),
      home: Scaffold(body: page),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> verifyWeb(
      WidgetTester tester, List<String> opened, String path) async {
    await tester.tap(find.text('Mở trên web'));
    expect(opened, [path]);
  }

  testWidgets('Hồ sơ lọc theo chip, tìm không dấu và mở chi tiết',
      (tester) async {
    final opened = <String>[];
    final selected = <String>[];
    await render(
        tester,
        MyCasesPage(
          repository: FakeHubRepository(),
          onCase: (item) => selected.add(item.code),
          onWeb: opened.add,
        ));
    expect(find.textContaining('HS-261221-08 · 2/6 bước'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bị chặn'));
    await tester.pumpAndSettle();
    expect(find.text('Kê khai thuế tháng 12'), findsNothing);
    await tester.enterText(find.byType(TextField), 'an phu');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thành lập doanh nghiệp'));
    expect(selected, ['HS-261221-08']);
    await tester.enterText(find.byType(TextField), 'không khớp');
    await tester.pumpAndSettle();
    expect(find.text('Không có hồ sơ phù hợp.'), findsOneWidget);
    await verifyWeb(tester, opened, '/ho-so');
  });

  testWidgets('Khách hàng có MST, số hồ sơ, nút gọi và tìm theo MST',
      (tester) async {
    final opened = <String>[];
    await render(tester,
        CustomersPage(repository: FakeHubRepository(), onWeb: opened.add));
    expect(find.byTooltip('Gọi Công ty An Phú'), findsOneWidget);
    expect(find.text('MST 0000000001 · 1 hồ sơ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0000000002');
    await tester.pumpAndSettle();
    expect(find.text('Công ty An Phú'), findsNothing);
    expect(find.text('Công ty Sao Việt'), findsOneWidget);
    await verifyWeb(tester, opened, '/khach-hang');
  });

  testWidgets('Đề nghị xác nhận, hủy, duyệt và từ chối trên dữ liệu giả',
      (tester) async {
    final repository = FakeHubRepository();
    final opened = <String>[];
    await render(
        tester, ApprovalsPage(repository: repository, onWeb: opened.add));
    final approve = find.widgetWithText(FilledButton, 'Duyệt');
    expect(find.text('HS-261221-08 · Quốc Bảo'), findsOneWidget);
    await tester.tap(approve.first);
    await tester.pumpAndSettle();
    final back = find.widgetWithText(TextButton, 'Quay lại kiểm tra');
    expect(tester.widget<TextButton>(back).autofocus, isTrue);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(repository.pendingApprovals, 2);
    await tester.tap(approve.first);
    await tester.pumpAndSettle();
    await tester
        .tap(find.descendant(of: find.byType(AlertDialog), matching: approve));
    await tester.pumpAndSettle();
    expect(find.text('Chờ backend'), findsOneWidget);
    expect(find.text('650.000 đ'), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Từ chối'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Từ chối'));
    await tester.pumpAndSettle();
    expect(repository.pendingApprovals, 0);
    expect(find.text('Không có đề nghị trong nhóm này.'), findsOneWidget);
    await tester.tap(find.text('Đã duyệt'));
    await tester.pumpAndSettle();
    expect(find.text('650.000 đ'), findsOneWidget);
    expect(approve, findsNothing);
    await tester.tap(find.text('Từ chối'));
    await tester.pumpAndSettle();
    expect(find.text('1.200.000 đ'), findsOneWidget);
    await verifyWeb(tester, opened, '/de-nghi');
  });

  testWidgets('Công nợ hiển thị tổng và đánh dấu hàng quá hạn màu đỏ',
      (tester) async {
    final opened = <String>[];
    await render(tester,
        FinancePage(repository: FakeHubRepository(), onWeb: opened.add));
    expect(find.text('14.500.000 đ'), findsOneWidget);
    expect(find.text('HS-261221-08'), findsOneWidget);
    expect(find.text('Công ty An Phú'), findsOneWidget);
    expect(find.text('Quá hạn'), findsNWidgets(2));
    for (final amount in tester.widgetList<Text>(find.text('5.500.000 đ'))) {
      expect(amount.style?.color, SunColors.danger);
    }
    await verifyWeb(tester, opened, '/thanh-toan');
  });

  final pages = <(String, String, _PageBuilder)>[
    (
      'Hồ sơ',
      'Chưa có hồ sơ.',
      (repo, web) => MyCasesPage(repository: repo, onCase: (_) {}, onWeb: web)
    ),
    (
      'Khách hàng',
      'Chưa có khách hàng.',
      (repo, web) => CustomersPage(repository: repo, onWeb: web)
    ),
    (
      'Đề nghị duyệt',
      'Không có đề nghị trong nhóm này.',
      (repo, web) => ApprovalsPage(repository: repo, onWeb: web)
    ),
    (
      'Công nợ',
      'Chưa có dữ liệu công nợ.',
      (repo, web) => FinancePage(repository: repo, onWeb: web)
    ),
  ];
  for (final (name, emptyMessage, buildPage) in pages) {
    testWidgets('$name có trạng thái trống', (tester) async {
      await render(tester, buildPage(_DirectoryRepository(), (_) {}));
      expect(find.text(emptyMessage), findsOneWidget);
    });
    testWidgets('$name có trạng thái lỗi và tải lại được', (tester) async {
      final repository = _DirectoryRepository(offline: true);
      await render(tester, buildPage(repository, (_) {}));
      expect(find.text('Không tải được dữ liệu'), findsOneWidget);
      repository.offline = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text(emptyMessage), findsOneWidget);
    });
  }
}
