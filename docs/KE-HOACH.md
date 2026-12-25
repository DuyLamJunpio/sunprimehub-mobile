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

## 7. Điều chỉnh app rút ra từ bộ tài liệu 26/12/2026

Sau khi đối chiếu mã web main `341e1f38` (xem `TAI-LIEU-GOC.md`,
`GIAO-DIEN-WEB-V2.md`, `LOGIC-NGHIEP-VU.md`, `API-VA-DANG-NHAP.md`):

| # | Phát hiện | Việc trong app | Trạng thái |
|---|---|---|---|
| 1 | Màn Thanh toán chỉ nhận `q`, `trang_thai`; không có tham số `ho_so` | `CaseSummary.debtPath` đổi sang `/thanh-toan?q=<mã hồ sơ>` | Đã sửa |
| 2 | Đăng xuất web là `POST /dang-xuat` + CSRF; GET trả 405 | Không điều hướng tới `HubPaths.logout`; nút «Đăng xuất» của app xoá cookie/cache rồi về `/dang-nhap` (đang làm vậy). Khi có API M1 dùng `POST /api/v1/dang-xuat` | Giữ nguyên hành vi, không dùng hằng cho GET |
| 3 | `notifications.id` là UUID | `NotificationItem.id` đổi `int` → `String` khi nối API thật | Chờ M1 |
| 4 | Trạng thái bước web có 7 giá trị, app có 5 | Thêm ánh xạ theo bảng ở `LOGIC-NGHIEP-VU.md` mục 1 khi nối API | Chờ M1 |
| 5 | `ScheduleItem` web không có trường địa điểm | Bỏ `location` khỏi `ScheduleEntry` hoặc để null | Chờ M1 |
| 6 | Web cấm hộp thoại `window.confirm`; mọi thao tác huỷ/xoá qua dialog 2 nút, nút «Quay lại kiểm tra» được focus trước | Dialog trong app theo đúng mẫu (`settings_sheet` đăng xuất đã làm vậy) | Giữ |
| 7 | Tiền: `1.500.000 đ`, dấu trừ U+2212, không số lẻ; ngày `dd/mm/yyyy`; múi giờ Asia/Ho_Chi_Minh | `formatVnd` cần đổi dấu trừ sang U+2212; không dùng `NumberFormat.currency` mặc định («₫») | Việc nhỏ, làm cùng M1 |
| 8 | Staging chỉ nghe 127.0.0.1:18300, chưa có URL công khai | `AppEnvironment.staging` chỉ hiện khi có `--dart-define=SUNPRIME_STAGING_URL` (đang đúng) | Giữ |

## 8. Quyết định 26/12/2026 (chủ dự án)

| # | Quyết định | Ảnh hưởng |
|---|---|---|
| 1 | Màu chủ đạo app `#255ce0` theo bản mẫu v1.2 | `lib/core/theme/sun_theme.dart` đổi seed; web giữ `#2563eb` |
| 2 | Tab Tin nhắn hiển thị ngay từ M1 | M1–M2 chỉ có mục Trợ lý AI ghim + trạng thái trống; hội thoại nối ở M3 |
| 3 | Bottom navigation 5 mục theo bản mẫu: Tổng quan · Công việc · Lịch · Tin nhắn · Thêm | thay 5 tab của M0 (Việc, Lịch, Hub, Hồ sơ, Thông báo); Thông báo chuyển lên chuông ở thanh tiêu đề |
