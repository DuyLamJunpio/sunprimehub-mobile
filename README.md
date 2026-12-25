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

Thư mục `android/` và `ios/` **chưa có trong git**: chúng do Flutter sinh ra ở
bước 2 dưới đây (sau khi sinh thì commit vào).

## Dựng lần đầu (máy Windows đang có Android Studio + SDK)

1. Cài Flutter SDK (bản stable 3.27 trở lên), thêm `flutter\bin` vào PATH,
   rồi `flutter doctor` cho tới khi phần Android xanh. Java dùng JBR của
   Android Studio: `flutter config --jdk-dir "C:\Program Files\Android\Android Studio\jbr"`.
2. Sinh thư mục nền tảng (chỉ lần đầu):

   ```powershell
   cd mobile
   flutter create . --org vn.sunprime --project-name sunprimehub_mobile --platforms android,ios
   ```

   Lệnh này không ghi đè các tệp đã có trong `lib/` và `pubspec.yaml`.
3. Khai báo quyền:
   - Android `android/app/src/main/AndroidManifest.xml`: thêm
     `<uses-permission android:name="android.permission.INTERNET"/>` và
     `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`;
     `MainActivity` kế thừa `FlutterFragmentActivity` (yêu cầu của `local_auth`).
   - iOS `ios/Runner/Info.plist`: thêm `NSFaceIDUsageDescription`
     («Mở khoá SunPrimeHub bằng Face ID»).
4. Chạy:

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
