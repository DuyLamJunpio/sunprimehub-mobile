# SunPrimeHub Mobile (Flutter)

Ứng dụng di động cho SunPrimeHub. Giai đoạn M0 là **vỏ WebView** bọc giao diện
web v2 (đã đáp ứng 390×844 và 320×700) cộng các tiện ích gốc: khoá vân tay /
Face ID, báo mất mạng, mở link ngoài và tệp tải về bằng ứng dụng hệ thống, nút
Trang chủ / Tải lại, đổi máy chủ production ↔ staging.

Kế hoạch đầy đủ và lý do chọn cách này: `docs/mobile/KE-HOACH.md`.

## Cấu trúc

```
mobile/
  pubspec.yaml
  lib/
    main.dart                      # điểm vào
    app.dart                       # MaterialApp, theme SunPrime, locale vi
    core/app_config.dart           # môi trường, host, luật mở link ngoài
    core/preferences.dart          # tuỳ chọn người dùng (SharedPreferences)
    core/connectivity_banner.dart  # dải «Mất kết nối»
    features/shell/hub_web_view.dart       # WebView chính
    features/lock/biometric_gate.dart      # khoá sinh trắc khi quay lại
    features/settings/settings_sheet.dart  # bảng cài đặt ứng dụng
  test/app_config_test.dart
```

Ngoài WebView còn bốn tab gốc đọc qua `lib/data/hub_repository.dart`
(hiện là dữ liệu giả lập `FakeHubRepository`; M1 thay bằng bản gọi API):
`features/tasks` Việc của tôi, `features/schedule` Lịch làm việc,
`features/cases` Hồ sơ của tôi, `features/notifications` Thông báo. Khung tab
ở `features/home/home_shell.dart`; token thiết kế ở `core/theme/sun_theme.dart`.

Thư mục `android/` và `ios/` đã được sinh bằng `flutter create` (gói
`vn.sunprime.sunprimehub_mobile`) và nằm trong git, kèm quyền INTERNET,
USE_BIOMETRIC, `FlutterFragmentActivity` và `NSFaceIDUsageDescription`.

## Dựng (máy Windows đang có Android Studio + SDK)

1. Flutter SDK 3.50.4 stable đã cài tại `D:\src\flutter` (25/12/2026). Thêm
   `D:\src\flutter\bin` vào PATH người dùng, hoặc gọi đầy đủ
   `D:\src\flutter\bin\flutter.bat`. JDK đã trỏ vào JBR của Android Studio.
   `flutter doctor` chỉ còn cảnh báo Visual Studio (chỉ cần cho app Windows,
   bỏ qua).
2. Chạy:

   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   flutter run --dart-define=SUNPRIME_STAGING_URL=https://<staging-host>
   ```

   Không truyền `SUNPRIME_STAGING_URL` thì ứng dụng chỉ có production và ẩn
   mục đổi máy chủ.

## Build phát hành

```powershell
flutter build apk --release
flutter build appbundle --release
flutter build ipa --release   # cần macOS + Xcode (có thể dùng Mac mini)
```

Ký Android bằng `android/key.properties` (đã bị `.gitignore` bỏ qua).

## Backend cần biết

- WebView gửi User-Agent có hậu tố `SunPrimeHubMobile/0.1`; backend có thể dựa
  vào đó để tinh chỉnh (ẩn banner, bật đẩy thông báo) mà không đổi nghiệp vụ.
- Cookie phiên dùng `same_site=lax` và `secure` trên production: WebView tải
  cùng host nên đăng nhập hoạt động như trình duyệt, không cần đổi cấu hình.
- Chưa có API JSON hay token (Sanctum). Giai đoạn M1 cần thêm mới làm được
  màn hình gốc; xem `docs/mobile/KE-HOACH.md`.
