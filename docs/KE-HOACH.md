# SunPrimeHub Mobile: đánh giá Flutter và kế hoạch

Ngày lập: 25/12/2026. Mã nguồn: repo riêng `sunprimehub-mobile` (tách khỏi
repo web HOSOSUNPRIME cùng ngày; backend API cho app vẫn làm ở repo web).

## 1. Flutter có hợp lý và mượt không

**Có, với điều kiện đi đúng thứ tự.** Flutter vẽ giao diện bằng engine riêng
(Impeller), chạy 60–120 fps trên cả Android và iOS từ một mã nguồn Dart; đủ
mượt cho một ERP nội bộ với danh sách, biểu mẫu và lịch. Điểm mạnh với SunPrime:
một đội nhỏ nuôi được cả hai nền tảng, Mac mini sẵn có để build iOS.

Nhưng độ mượt của ứng dụng **không phải nút thắt hiện tại**. Nút thắt là
backend: SunPrimeHub là ứng dụng Blade + Alpine, đăng nhập bằng cookie phiên,
**không có `routes/api.php`, không có Sanctum hay token**, chỉ có khoảng 14
endpoint JSON phục vụ tra cứu nhanh cho chính giao diện web. Một ứng dụng
Flutter «thuần gốc» cho 8 phân hệ cần một lớp API đầy đủ mà hôm nay chưa tồn
tại; làm thẳng lên đó là nhiều tháng và đụng toàn bộ `app/`, `routes/`.

Vì vậy kế hoạch chia ba giai đoạn, giai đoạn đầu dùng được ngay.

## 2. Giai đoạn M0: vỏ WebView + tiện ích gốc (đã viết trên nhánh này)

Dùng lại giao diện v2, vốn đã được kiểm ở 390×844 và 320×700 trong các đợt
ERP 2.1. Ứng dụng là một WebView toàn màn hình kèm:

| Tính năng | Tệp |
|---|---|
| WebView, giữ cookie phiên, thanh tiến trình, nút Trang chủ / Tải lại | `lib/features/shell/hub_web_view.dart` |
| Link ngoài máy chủ, `tel:`/`mailto:`, tệp pdf/docx/xlsx → mở bằng hệ thống | `lib/core/app_config.dart` (`owns`, `HubPaths.isDownload`) |
| Màn lỗi khi không tới được máy chủ, dải «Mất kết nối» | `hub_web_view.dart`, `lib/core/connectivity_banner.dart` |
| Khoá vân tay / Face ID khi quay lại sau 2 phút | `lib/features/lock/biometric_gate.dart` |
| Đổi máy chủ production ↔ staging, đăng xuất xoá cookie, số phiên bản | `lib/features/settings/settings_sheet.dart` |
| User-Agent có hậu tố `SunPrimeHubMobile/0.1` để backend nhận diện | `hub_web_view.dart` |

Mượt đến đâu: bằng Chrome/Safari trên cùng điện thoại, vì nội dung vẫn là
web. Lợi ích thật của M0 là **có mặt trên máy nhân viên** (biểu tượng, mở một
chạm, khoá sinh trắc, sau này đẩy thông báo), không phải tốc độ.

Việc còn lại để chạy được M0 (chưa làm được trên máy này vì chưa có Flutter
SDK): cài Flutter, `flutter create .` sinh `android/`, `ios/`, khai báo quyền,
`flutter analyze`, `flutter test`, chạy thử trên máy thật. Xem `README.md`.

## 3. Giai đoạn M1: API cho 4 luồng dùng nhiều trên điện thoại

Chỉ bắt đầu sau khi M0 đã phát cho nhân viên và thu phản hồi. Phía backend
(phiên Mac / backend, không thuộc phạm vi giao diện):

1. Cài Laravel Sanctum, phát token theo thiết bị tại `POST /api/v1/dang-nhap`,
   giữ nguyên phân quyền hiện có qua Policy.
2. Bốn nhóm endpoint JSON chỉ đọc trước, ghi sau:
   - Việc của tôi (danh sách, chi tiết bước, ghi chú, đánh dấu xong).
   - Lịch làm việc (payload đã có ở `GET /thoi-gian-bieu`, chỉ cần bật trả JSON theo `Accept`).
   - Hồ sơ của tôi (danh sách, chi tiết, Smart Buttons).
   - Thông báo / Cần chú ý.
3. Đẩy thông báo (FCM/APNs) gắn với sự kiện nhắc việc đã có ở `routes/console.php`.

Phía Flutter: màn hình gốc thay dần từng trang WebView tương ứng; phần còn
lại vẫn qua WebView nên không bao giờ «thiếu chức năng».

## 4. Giai đoạn M2: mở rộng theo nhu cầu

Báo giá, Công nợ, CRM Kanban... làm gốc chỉ khi dữ liệu dùng trên điện thoại
cho thấy cần (offline, camera chụp chứng từ, ký tay). Không đặt mục tiêu
«100% gốc»; WebView là lưới an toàn vĩnh viễn cho màn ít dùng.

## 5. Ràng buộc

- Không đổi nghiệp vụ, tài chính, phân quyền. Ứng dụng chỉ là kênh truy cập.
- Không lưu mật khẩu hay token trong SharedPreferences; khi có token (M1) dùng
  `flutter_secure_storage`.
- Không in khoá API, không đọc `.env`.
- Merge, nâng staging/production theo quy trình hiện hành qua phiên Mac.

## 6. Quyết định cần chủ dự án

- Tên gói: đề xuất `vn.sunprime.hub` (Android `applicationId`, iOS bundle id).
- Có phát M0 qua Google Play / TestFlight hay chỉ cài APK nội bộ.
- Thời điểm giao backend làm Sanctum + 4 nhóm API (M1).
