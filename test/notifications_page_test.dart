import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/notifications/notifications_page.dart';

class _Empty extends FakeHubRepository {
  @override
  Future<List<NotificationItem>> notifications() async => [];
}

class _Error extends FakeHubRepository {
  @override
  Future<List<NotificationItem>> notifications() async =>
      throw StateError('Lỗi mẫu');
}

void main() {
  Future<void> render(WidgetTester tester, HubRepository repository,
      {ValueChanged<String>? onOpen}) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: NotificationsPage(
      repository: repository,
      onOpenPath: onOpen ?? (_) {},
    ))));
    await tester.pumpAndSettle();
  }

  testWidgets('Thông báo đánh dấu đã xem cả danh sách', (tester) async {
    final repository = FakeHubRepository();
    await render(tester, repository);
    expect(find.text('Một bước đang bị chặn'), findsOneWidget);
    expect(repository.unreadCount.value, greaterThan(0));
    await tester.tap(find.text('Đánh dấu đã xem'));
    await tester.pumpAndSettle();
    expect(repository.unreadCount.value, 0);
    expect(
        tester
            .widget<TextButton>(
                find.widgetWithText(TextButton, 'Đánh dấu đã xem'))
            .onPressed,
        isNull);
  });

  testWidgets('Thông báo đánh dấu một UUID và mở liên kết', (tester) async {
    final repository = FakeHubRepository();
    final opened = <String>[];
    await render(tester, repository, onOpen: opened.add);
    final unread = repository.unreadCount.value;
    await tester.tap(find.text('Một bước đang bị chặn'));
    await tester.pumpAndSettle();
    expect(repository.unreadCount.value, unread - 1);
    expect(opened, ['/ho-so/HS-261221-08']);
  });

  testWidgets('Thông báo hiển thị danh sách trống', (tester) async {
    await render(tester, _Empty());
    expect(find.text('Chưa có thông báo.'), findsOneWidget);
  });

  testWidgets('Thông báo có trạng thái lỗi', (tester) async {
    await render(tester, _Error());
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
