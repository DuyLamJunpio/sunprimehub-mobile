# Tiến độ SunPrimeHub Mobile

## M1-UI · 26/12/2026

Nhánh `feat/ui-m1` bắt đầu từ `main` cục bộ tại `554685a4`, gồm commit bổ sung `AGENTS.md` sau `2ba56f83`.

| Mục | Phần bàn giao | Commit | Ca test đạt |
|---|---|---|---:|
| U1 | Token và thành phần giao diện | `7fd40e88061a5f5fdcebc38d3b5b6de2613da653` | 10 |
| U2 | Khung năm tab, AI, chuông và WebView phụ | `dd0838b16a0dd6a373f9bbe63daf70d6342a996d` | 10 |
| U3 | Tổng quan | `2696d911413f5a82756ef689057427cc13fa8c10` | 13 |
| U4 | Công việc và Kanban 288 px | `1d8442ac82c4b473e11e86c86b1f3b3533fa9be3` | 16 |
| U5 | Chi tiết hồ sơ và ba tab | `54091ea50b9fa0f4d5c45ee1d44a87dee6b2883c` | 19 |
| U6 | Lịch và bộ lọc bảy nguồn | `9f8628fd80724c145dd449402e7d0bd12f44cd32` | 22 |
| U7 | Tin nhắn và khung Trợ lý AI | `ee12b094b61786b1f02fdff846c82143b00d8f52` | 25 |
| U8 | Tab Thêm và cài đặt | `0a3921eb6b61d1e907c0000b36059cf23b8a74b6` | 28 |
| U9 | Thông báo, UUID và đánh dấu đã xem | `9e7bda1caca162527577a6e11e7a702e2936d60c` | 32 |
| U10 | Kiểm tích hợp, tài liệu, APK debug | Commit chứa tệp này | 33 |

## Kiểm tra U10

- `flutter analyze --no-pub` sạch, 0 lỗi, 0 cảnh báo và 0 info.
- `flutter test --no-pub` đạt 33/33 ca. Ca tích hợp 320 × 700 kiểm tra năm tab, huy hiệu Tin nhắn, ngăn xếp khi đổi tab, thao tác quay lại, AI và chuông. Các ca theo màn kiểm tra dữ liệu mẫu, trạng thái trống và lỗi tải.
- `dart format --set-exit-if-changed lib test` đạt với 43 tệp. `git diff --check` sạch.
- Kiểm tra tích hợp phát hiện thanh tab chiếm hết chiều cao. U10 giới hạn chiều cao thanh tab theo nội dung và kiểm lại thao tác quay lại trên ngăn xếp đang chọn.
- Điều hướng dùng `Navigator` lồng theo tab. iOS dùng `CupertinoPageRoute`, Android dùng `MaterialPageRoute`. Giữ các API UI của Flutter SDK qua một tệp export tương thích. Không thêm gói và không đổi `pubspec`, `android/`, `ios/` hay `kotlin.incremental`.
- U2, U5, U8 và U10 push lên `feat/ui-m1`. PR Draft chờ phiên GitHub đã đăng nhập.

## APK debug

- Build một lượt bằng `flutter build apk --debug --no-pub`. Gradle `assembleDebug` hoàn thành sau 58,4 giây.
- Tệp `build/app/outputs/flutter-apk/app-debug.apk`, kích thước **199,15 MiB** (208.819.685 byte). Tệp nằm trong thư mục build cục bộ.
- SHA-256 `76cbc7cfb69a44d3d2f5c480d33554ecc0dc6eb743856a4f12ebf57bde13532b`. Đã mở gói để kiểm tra manifest, DEX và mã Flutter debug.
- Gradle báo `package_info_plus` còn dùng Kotlin Gradle Plugin. Build debug hiện tại thành công.

## Giới hạn xác minh và phần chờ backend

- Đã đối chiếu cấu trúc, chuỗi và token bằng mã HTML/CSS của bản mẫu. Công cụ trình duyệt bị chặn truy cập Chrome/Edge và trình duyệt tích hợp không khả dụng, nên chưa bấm bản mẫu hoặc đối chiếu ảnh trên thiết bị.
- Tạo việc và Trợ lý AI hiển thị trạng thái chờ backend. Hộp thư nội bộ và hội thoại ở đợt sau. Dữ liệu demo dùng mốc 09:41, 25/12/2026 theo bản mẫu.
- Đề nghị duyệt dùng route `/de-nghi` từ mã web `341e1f38`. Web lưu tài liệu theo hồ sơ, nên mục Tài liệu trong Thêm mở `/ho-so`. Các đích WebView được kiểm từ mã và widget test, chưa mở trên máy chủ trong đợt này.
- Xem [bản đồ màn hình và endpoint dự kiến](SCREEN-MAP.md).

## Tệp thay đổi trong đợt

- `docs/LOGIC-NGHIEP-VU.md`
- `docs/SCREEN-MAP.md`
- `docs/TIEN-DO.md`
- `lib/app.dart`
- `lib/core/app_config.dart`
- `lib/core/connectivity_banner.dart`
- `lib/core/flutter_ui.dart`
- `lib/core/theme/sun_theme.dart`
- `lib/core/widgets/sun_content.dart`
- `lib/core/widgets/sun_icon.dart`
- `lib/core/widgets/sun_profile_portrait.dart`
- `lib/core/widgets/sun_tabs.dart`
- `lib/core/widgets/sun_widgets.dart`
- `lib/data/fake_hub_repository.dart`
- `lib/data/hub_repository.dart`
- `lib/features/cases/case_flow_page.dart`
- `lib/features/cases/case_row.dart`
- `lib/features/cases/case_timeline.dart`
- `lib/features/cases/my_cases_page.dart`
- `lib/features/dashboard/dashboard_art.dart`
- `lib/features/dashboard/dashboard_page.dart`
- `lib/features/home/home_shell.dart` (xoá)
- `lib/features/inbox/ai_page.dart`
- `lib/features/inbox/inbox_page.dart`
- `lib/features/lock/biometric_gate.dart`
- `lib/features/notifications/notifications_page.dart`
- `lib/features/schedule/schedule_content.dart`
- `lib/features/schedule/schedule_page.dart`
- `lib/features/settings/more_page.dart`
- `lib/features/settings/settings_sheet.dart`
- `lib/features/shell/app_shell.dart`
- `lib/features/shell/hub_web_view.dart`
- `lib/features/shell/shell_chrome.dart`
- `lib/features/tasks/my_tasks_page.dart`
- `lib/features/tasks/task_row.dart`
- `lib/main.dart`
- `test/app_config_test.dart`
- `test/app_shell_test.dart`
- `test/case_flow_page_test.dart`
- `test/dashboard_page_test.dart`
- `test/hub_repository_test.dart`
- `test/inbox_ai_test.dart`
- `test/more_page_test.dart`
- `test/my_tasks_page_test.dart`
- `test/notifications_page_test.dart`
- `test/schedule_page_test.dart`
