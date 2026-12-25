import 'package:flutter_test/flutter_test.dart';
import 'package:sunprimehub_mobile/core/app_config.dart';

void main() {
  group('AppEnvironment', () {
    test('production luôn sẵn sàng và là mặc định khi khoá lạ', () {
      expect(AppEnvironment.production.isAvailable, isTrue);
      expect(AppEnvironment.byKey(null), AppEnvironment.production);
      expect(AppEnvironment.byKey('khong-ton-tai'), AppEnvironment.production);
    });

    test('nhận đúng host và subdomain của máy chủ', () {
      const env = AppEnvironment.production;
      expect(env.owns(Uri.parse('https://sunprimehub.com/ho-so/1')), isTrue);
      expect(env.owns(Uri.parse('https://cdn.sunprimehub.com/a.png')), isTrue);
      expect(env.owns(Uri.parse('https://zalo.me/abc')), isFalse);
      expect(env.owns(Uri.parse('https://sunprimehub.com.evil.vn/')), isFalse);
    });
  });

  group('HubPaths.isDownload', () {
    test('nhận tệp văn bản và bảng tính', () {
      expect(
        HubPaths.isDownload(Uri.parse('https://x.vn/tai/hop-dong.pdf')),
        isTrue,
      );
      expect(
        HubPaths.isDownload(Uri.parse('https://x.vn/xuat/bao-cao.XLSX')),
        isTrue,
      );
    });

    test('bỏ qua trang thường và đường dẫn gốc', () {
      expect(HubPaths.isDownload(Uri.parse('https://x.vn/')), isFalse);
      expect(
          HubPaths.isDownload(Uri.parse('https://x.vn/ho-so/HS-1')), isFalse);
      expect(
        HubPaths.isDownload(Uri.parse('https://x.vn/bao-gia/1/xem')),
        isFalse,
      );
    });
  });
}
