# AGENTS.md — SunPrimeHub Mobile (Flutter)

Đọc trước khi làm bất cứ việc gì: `docs/MASTER-PROMPT.md` (nguồn sự thật), bản mẫu giao diện đã duyệt
`docs/ban-mau/SunPrimeHub_Mobile_iOS_Android_v1_2.html`, rồi `docs/KE-HOACH.md`, `docs/GIAO-DIEN-WEB-V2.md`,
`docs/LOGIC-NGHIEP-VU.md`, `docs/API-VA-DANG-NHAP.md`.

## Môi trường trên máy này
- Flutter SDK: `D:\src\flutter` (không có trên PATH). Trong PowerShell: `$env:Path = "D:\src\flutter\bin;" + $env:Path`.
  Trong bash: `export PATH="/d/src/flutter/bin:$PATH"`.
- Android SDK và JDK (Android Studio JBR) đã cấu hình; `flutter doctor` chỉ cảnh báo Visual Studio (bỏ qua).
- `android/gradle.properties` đã đặt `kotlin.incremental=false` (bắt buộc trên Windows). Không đổi.
- Build APK debug mất 5–10 phút; chỉ build khi được yêu cầu, không build release.

## Lệnh kiểm (chạy trước mỗi commit)
```
flutter analyze            # 0 error; info được phép nhưng không thêm mới
flutter test               # tất cả xanh
dart format --set-exit-if-changed lib test
```

## Quy ước
- Ngôn ngữ UI, comment, tài liệu, commit: tiếng Việt. Tên lớp/hàm/tệp: tiếng Anh.
- Commit: `type(scope): mo ta khong dau` (feat, fix, refactor, docs, test, chore). Nhánh: `feat/<viec>`.
- Không force push. Không push lên `main`; mỗi đợt một nhánh, mở PR Draft lên `main`.
- Không có secret, API key, URL nội bộ ngoài `sunprimehub.com` trong mã. Không đọc `.env` nào.
- Tiền: `1.500.000 đ` (chấm nghìn, dấu trừ U+2212, cách một dấu cách trước «đ»). Ngày `dd/mm/yyyy`, giờ `HH:mm`, múi giờ Asia/Ho_Chi_Minh.
- Không dùng hộp thoại xác nhận mặc định của hệ điều hành cho thao tác nghiệp vụ; dùng hộp thoại 2 nút của app (nút «Quay lại kiểm tra» focus trước).
- Quyền và trạng thái nghiệp vụ do backend quyết định; app chỉ hiển thị cờ `can.*` máy chủ trả. Khi chưa có API, dùng `FakeHubRepository`.
- Kiến trúc: feature-first trong `lib/features/<ten>/`, dữ liệu trong `lib/data/`, token trong `lib/core/theme/`. Tệp ≤ 400 dòng, widget ≤ 150 dòng; tách khi vượt.
- Mọi màn mới phải có ít nhất một widget test (render với dữ liệu giả, trạng thái trống, trạng thái lỗi).

## Báo cáo khi xong một đợt
Bảng PASS/FAIL theo từng mục chỉ thị; SHA commit; HEAD 40 ký tự; tệp đã sửa; kết quả `flutter analyze`/`flutter test`
(số ca); điểm vượt phạm vi hoặc cần backend. Không tự merge.
