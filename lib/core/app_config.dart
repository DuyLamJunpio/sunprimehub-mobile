/// Môi trường máy chủ SunPrimeHub mà ứng dụng kết nối.
///
/// Production chạy trên Mac mini sau Cloudflare Tunnel (xem
/// `docs/trien-khai-macmini/HUONG-DAN.md`). Địa chỉ staging truyền qua
/// `--dart-define=SUNPRIME_STAGING_URL=https://...` khi build; để trống thì
/// mục «Staging» bị ẩn trong màn Cài đặt.
enum AppEnvironment {
  production('production', 'Production', 'https://sunprimehub.com'),
  staging('staging', 'Staging', _stagingUrl);

  const AppEnvironment(this.key, this.label, this.baseUrl);

  final String key;
  final String label;
  final String baseUrl;

  static const String _stagingUrl =
      String.fromEnvironment('SUNPRIME_STAGING_URL', defaultValue: '');

  /// Hậu tố User-Agent để backend nhận ra lượt truy cập từ ứng dụng
  /// (ví dụ ẩn gợi ý «mở trên điện thoại», hoặc bật đẩy thông báo sau này).
  static const String userAgentSuffix = 'SunPrimeHubMobile/0.1';

  bool get isAvailable => baseUrl.isNotEmpty;

  Uri get startUri => Uri.parse(baseUrl);

  String get host => startUri.host;

  /// Một URL có thuộc đúng máy chủ của môi trường này không. Link ra ngoài
  /// (Zalo, SePay, tài liệu Google...) sẽ được mở bằng trình duyệt hệ thống.
  bool owns(Uri uri) {
    final target = uri.host.toLowerCase();
    final mine = host.toLowerCase();
    return target == mine || target.endsWith('.$mine');
  }

  static AppEnvironment byKey(String? key) {
    for (final env in AppEnvironment.values) {
      if (env.key == key && env.isAvailable) {
        return env;
      }
    }
    return AppEnvironment.production;
  }

  static List<AppEnvironment> get available =>
      AppEnvironment.values.where((env) => env.isAvailable).toList();
}

/// Các đường dẫn web mà ứng dụng cần biết.
abstract final class HubPaths {
  static const String login = '/dang-nhap';
  static const String logout = '/dang-xuat';
  static const String home = '/';
  static const String cases = '/ho-so';
  static const String customers = '/khach-hang';
  static const String approvals = '/de-nghi';
  static const String debt = '/thanh-toan';

  /// Đuôi tệp coi là «tải về»: mở bằng trình duyệt/hệ thống thay vì WebView.
  static const Set<String> downloadExtensions = {
    'pdf',
    'docx',
    'doc',
    'xlsx',
    'xls',
    'csv',
    'zip',
  };

  static bool isDownload(Uri uri) {
    final segments = uri.pathSegments;
    if (segments.isEmpty) {
      return false;
    }
    final last = segments.last.toLowerCase();
    final dot = last.lastIndexOf('.');
    if (dot < 0) {
      return false;
    }
    return downloadExtensions.contains(last.substring(dot + 1));
  }
}
