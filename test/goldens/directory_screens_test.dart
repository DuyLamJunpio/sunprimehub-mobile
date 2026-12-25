import 'package:flutter_test/flutter_test.dart';

import 'golden_support.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadGoldenFonts();
  });

  for (final (label, screen) in [
    ('Hồ sơ dịch vụ', '13-ho-so-dich-vu'),
    ('Khách hàng', '14-khach-hang'),
    ('Đề nghị duyệt', '15-de-nghi-duyet'),
    ('Công nợ', '16-cong-no'),
  ]) {
    testWidgets(screen, variant: goldenPlatforms, (tester) async {
      await pumpGoldenApp(tester);
      await goldenTap(tester, goldenTab('Thêm'));
      await goldenTap(tester, find.text(label));
      expect(find.text('Mở trên web'), findsOneWidget);
      await captureGolden(screen);
    });
  }
}
