import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/features/inbox/ai_page.dart';
import 'package:sunprimehub_mobile/features/inbox/inbox_page.dart';

void main() {
  testWidgets('Tin nhắn ghim Trợ lý AI trên trạng thái trống và mở đúng màn',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Builder(
      builder: (context) => Scaffold(
          body: InboxPage(
              onAI: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AiPage()),
                  ))),
    )));
    expect(find.text('Tin nhắn nội bộ sẽ có ở đợt sau'), findsOneWidget);
    await tester.tap(find.text('Trợ lý AI'));
    await tester.pumpAndSettle();
    expect(find.text('Hôm nay tôi cần làm gì?'), findsOneWidget);
    expect(find.text('Tổng hợp công nợ cần thu'), findsOneWidget);
    await tester.tap(find.text('Tổng quan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('Tóm tắt hồ sơ này'), findsOneWidget);
  });

  testWidgets('Tìm không thấy mục phù hợp trong hộp thư', (tester) async {
    await tester
        .pumpWidget(MaterialApp(home: Scaffold(body: InboxPage(onAI: () {}))));
    await tester.enterText(find.byType(TextField), 'Không có nhóm này');
    await tester.pumpAndSettle();
    expect(find.text('Không có kết quả phù hợp.'), findsOneWidget);
  });

  testWidgets('AI bỏ qua câu trống và thông báo chờ backend khi gửi',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AiPage()));
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Trợ lý AI đang chờ backend'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Lịch hôm nay');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Trợ lý AI đang chờ backend'), findsOneWidget);
  });
}
