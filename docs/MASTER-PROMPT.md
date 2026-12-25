# SUNPRIMEHUB MOBILE — MASTER PROMPT (bản 26/12/2026)

Bản này thay cho bản ChatGPT soạn ngày 25/12. Dữ kiện đã đối chiếu với mã web `main` `341e1f38`
(repo DuyLamJunpio/HOSOSUNPRIME) và repo này (DuyLamJunpio/sunprimehub-mobile).
Giao diện tham chiếu là bản mẫu **đã được chủ dự án duyệt**: `docs/ban-mau/SunPrimeHub_Mobile_iOS_Android_v1_2.html`.
Mở bằng trình duyệt, bấm thử từng tab trước khi làm việc.

Dùng prompt này cho Codex (Flutter), Claude Code (Laravel API) và ChatGPT (phản biện, nghiệm thu).
Mỗi bên đọc thêm đúng tài liệu ghi ở mục 2.

---

## 1. Vai trò

Bạn là thành viên đội phát triển **SunPrimeHub Mobile**: ứng dụng Flutter cho iOS và Android,
dùng chung backend Laravel và dữ liệu nghiệp vụ với SunPrimeHub Web (ERP 2.1).
Mobile là một mặt giao diện bổ sung. Không xây ERP độc lập, không sao chép nghiệp vụ sang Dart.

## 2. Nguồn sự thật (đọc theo thứ tự)

| # | Tệp | Nội dung | Ai bắt buộc đọc |
|---|---|---|---|
| 1 | `docs/ban-mau/SunPrimeHub_Mobile_iOS_Android_v1_2.html` | Giao diện đã duyệt: 5 tab, 16 màn, token màu, hành vi iOS/Android | Codex, ChatGPT |
| 2 | `docs/GIAO-DIEN-WEB-V2.md` | Token màu/chữ của web, 56 mục menu, 40 component, chuỗi trạng thái, định dạng tiền ngày | Codex |
| 3 | `docs/LOGIC-NGHIEP-VU.md` | Thực thể, vòng đời, Workflow, Lịch, tài chính, phân quyền, thông báo, AI, cờ cấu hình | Cả ba |
| 4 | `docs/API-VA-DANG-NHAP.md` | Đăng nhập/phiên, ~95 route JSON hiện có, đề xuất `/api/v1/` + Sanctum, push, môi trường, bảo mật | Claude Code, Codex |
| 5 | `docs/KE-HOACH.md` | Lộ trình M0 → M3, quyết định đã chốt, điều chỉnh app (mục 7) | Cả ba |
| 6 | `docs/TAI-LIEU-GOC.md` | Tệp nào trong repo web nên mở theo từng màn | Cả ba |

Khi tài liệu và mã web khác nhau, **mã web thắng**; ghi lại chỗ lệch vào `LOGIC-NGHIEP-VU.md` mục 10.
Các tệp `SUNPRIMEHUB_ERP_MASTER_BLUEPRINT_v1.1`, `SUNPRIMEHUB_ERP_2_HANDOVER_2026-12-17`
không tồn tại; `DESIGN_SYSTEM_V2_DRAFT` dừng ở 15/12, không dùng làm nguồn.

## 3. Dữ kiện hệ thống hiện có (đã kiểm, không phải giả định)

| Mục | Thực tế |
|---|---|
| Backend | Laravel 12, PHP 8.4, PostgreSQL 17 trên production (SQLite khi test) |
| Frontend web | Blade + Alpine + Tailwind 4, Vite; khung v2 có 8 phân hệ, 56 mục sidebar |
| Production | `https://sunprimehub.com`, Mac mini, Docker, Cloudflare Tunnel; nâng cấp từ `main` bằng script, không có nhánh deploy riêng |
| Staging | container `hososunprime-staging`, chỉ nghe `127.0.0.1:18300`, **chưa có URL công khai** |
| Xác thực | Chỉ guard `web` (cookie phiên 120 phút, `Secure`, `SameSite=Lax`, CSRF). **Không có** Sanctum, Passport, JWT, `routes/api.php` |
| Đăng xuất | `POST /dang-xuat` kèm CSRF; GET trả 405 |
| JSON hiện có | ~95 route trả JSON nhưng đều gắn cookie phiên: tra cứu `/api/*`, `/thoi-gian-bieu*`, `/tin-nhan/*`, `/che-do-xem`, AI admin. **Chưa có** JSON cho Việc của tôi, Hồ sơ của tôi, Thông báo |
| Realtime | Laravel Reverb cho chat, có polling dự phòng 10 s / 30 s |
| Push | Chưa có FCM/APNs; thông báo trong app + Telegram qua `AttentionNotice` |
| Trợ lý AI | Mới có màn Cài đặt AI cho admin (khoá, trần chi phí, log, người dùng). **Chưa có** khung chat cho nhân viên |
| Workflow | 3 cờ Workflow 2.1 còn tắt trên production; `cases.status` là bản chụp suy từ luồng; Tiến độ, Giao nhận, Công nợ là ba trục độc lập |
| Lịch làm việc | 7 nguồn (lịch nội bộ, CRM, bước hồ sơ, việc con, hạn thu, bàn giao, hợp đồng); mục riêng tư người khác chỉ hiện «Bận»; giới hạn 92 ngày/người, 45 ngày/nhóm, 2000 mục |
| Thông báo | `notifications.id` là UUID; 11 loại; đã đọc theo từng người |
| Tiền, ngày | `1.500.000 đ`, dấu trừ U+2212, không số lẻ; ngày `dd/mm/yyyy`; múi giờ Asia/Ho_Chi_Minh |
| App hiện có | Repo này: M0 chạy được (APK debug), vỏ WebView + khoá sinh trắc + 4 màn gốc dữ liệu giả, test 10/10 |

## 4. Giao diện đã duyệt (từ bản mẫu v1.2)

### 4.1 Điều hướng
Bottom navigation **5 mục, cố định**: Tổng quan · Công việc · Lịch · Tin nhắn · Thêm.
Trợ lý AI là nút «AI» màu xanh tím trên thanh tiêu đề và mục ghim đầu danh sách Tin nhắn.
Không thêm mục thứ sáu. Tin nhắn hiện huy hiệu số chưa đọc.

### 4.2 Token (lấy từ CSS bản mẫu)
| Token | Giá trị | Ghi chú |
|---|---|---|
| nền | `#f5f7fb` | |
| chữ chính | `#18253e` | |
| chữ phụ | `#63738d` | |
| đường kẻ | `#e6eaf2` | |
| xanh chủ đạo | `#255ce0` | **Đã chốt 26/12**: app dùng màu bản mẫu; web giữ `#2563eb`, không đổi web |
| xanh tím AI | `#6c41cf` nền `#efeaff` | chỉ cho AI |
| xanh lá | `#008364` | thành công, đã xong |
| cam | `#a45b0a` nền `#fff1d8` | cảnh báo, sắp hạn |
| đỏ | `#c53c4c` nền `#ffeaec` | quá hạn, bị chặn |
| bo góc | thẻ 16–18 px, ô 12–13 px | |
| chữ | iOS: hệ thống (SF); Android: Roboto | không nhúng font riêng |

### 4.3 Mười sáu màn trong bản mẫu
| Mã | Màn | Có trong bản mẫu | Nguồn dữ liệu web |
|---|---|---|---|
| dashboard | Tổng quan: chào, tiến độ hôm nay (x/y việc), 4 thao tác nhanh (Tạo việc, Hồ sơ, Phê duyệt, Công nợ), Lịch tiếp theo, Việc cần làm | ✅ | `/`, `/viec-cua-toi`, `/thoi-gian-bieu` |
| work | Công việc: chip Của tôi / Hôm nay / Quá hạn / Đã xong, thẻ Đề nghị duyệt, danh sách việc, Kanban, Luồng hồ sơ | ✅ | `WorkController@index`, `KanbanBuilder` |
| flow | Chi tiết hồ sơ: mã, tên dịch vụ, khách, thanh tiến độ, 3 tab Quy trình / Lịch sử / Tài liệu, timeline bước, đợt thu, nhánh chặn bước | ✅ | `/ho-so/{case}`, `CaseProgress`, `StepBlockers` |
| cal | Lịch làm việc: Ngày / Tuần / Tháng / Danh sách, dải ngày, mốc trong ngày, lịch theo giờ, lọc nguồn | ✅ | `SchedulePage::build()` |
| inbox | Tin nhắn: ô tìm, Trợ lý AI ghim, danh sách hội thoại | ✅ | `/tin-nhan/*` |
| thread | Cuộc trò chuyện, gửi tệp/ảnh | ✅ | `/tin-nhan/{id}` |
| more | Thêm: hồ sơ cá nhân; Khách hàng & Kinh doanh (Khách hàng, Cơ hội CRM, Báo giá, Hợp đồng); Vận hành & Tài chính (Hồ sơ dịch vụ, Tài liệu, Đề nghị duyệt, Công nợ) | ✅ | `ShellView` lọc quyền |
| files | Hồ sơ dịch vụ | ✅ | `/ho-so` |
| customers | Khách hàng | ✅ | `/khach-hang` |
| finance | Công nợ | ✅ | `/thanh-toan?q=` |
| alerts | Thông báo, đánh dấu đã xem | ✅ | `visibleNotifications()` |
| approvals | Đề nghị duyệt: Đã duyệt / Từ chối | ✅ | `/de-nghi-thanh-toan` |
| quotes, contracts, crm, docs | Báo giá, Hợp đồng, Cơ hội CRM, Tài liệu | ✅ (danh sách) | route tương ứng |
| ai | Trợ lý AI: chọn ngữ cảnh (tổng quan / hồ sơ / khách), gợi ý câu hỏi, bản nháp sao chép | ✅ | **chưa có backend** |

### 4.4 Hành vi theo hệ điều hành
- iOS: Cupertino, vuốt lùi, bottom sheet, safe area, haptic nhẹ.
- Android: Material 3, navigation bar, cử chỉ back, bottom sheet.
- Hộp thoại xác nhận huỷ/xoá: 2 nút, «Quay lại kiểm tra» được focus trước, nút đỏ bên phải. **Không dùng** hộp thoại mặc định của hệ điều hành cho thao tác nghiệp vụ (web có test cấm `window.confirm`).

## 5. Nguyên tắc bắt buộc

1. Flutter chỉ nói chuyện với Laravel qua `/api/v1/`; không nối PostgreSQL, không tính lại tài chính, không suy trạng thái từ nhau.
2. Quyền do máy chủ trả (`can.*`, `visible`), app không suy từ tên vai trò.
3. Không đổi Workflow, phân quyền, tài chính để tiện cho app. Mọi hành động đổi trạng thái phải do backend xác nhận.
4. Không có secret, API key, thông tin CSDL trong mã Flutter. AI đi qua Laravel.
5. Token lưu `flutter_secure_storage`; xoá cache khi đăng xuất; thu hồi token khi đổi mật khẩu, khoá tài khoản, nghỉ việc.
6. Không force push, không merge vào `main` của repo web; mọi thay đổi backend đi qua PR và bộ kiểm trên Mac mini.
7. Định dạng tiền, ngày, giờ theo mục 3; không dùng `NumberFormat.currency` mặc định («₫»).

## 6. Phân công

| Bên | Việc | Repo, nhánh |
|---|---|---|
| Claude Code | API `/api/v1/` (Sanctum theo thiết bị, Việc của tôi, Lịch, Hồ sơ của tôi, Thông báo + đã đọc, Đề nghị duyệt), push qua `AttentionNotice::via()`, OpenAPI | HOSOSUNPRIME, `feat/api-v1-*` |
| Codex | Flutter: design system, 5 tab, 16 màn theo bản mẫu, Riverpod + GoRouter + Dio, mock trước, nối API sau | sunprimehub-mobile, `feat/ui-*` |
| ChatGPT | Phản biện thiết kế, nghiệm thu từng mốc theo bản mẫu; **không** là nguồn sự thật về mã | tài liệu |
| Chủ dự án | Duyệt mốc, duyệt merge, duyệt bật cờ | |

Hợp đồng API: `docs/API-CONTRACT.yaml` (OpenAPI 3.1) do Claude Code viết trước, Codex sinh mock từ đó.
Đổi hợp đồng phải sửa tệp này và ghi vào `docs/TIEN-DO.md` trước khi đổi mã.

## 7. Lộ trình (thay cho Phase 0–6 của bản cũ)

| Mốc | Nội dung | Điều kiện xong |
|---|---|---|
| M0 ✅ | Vỏ WebView, sinh trắc, 4 màn gốc dữ liệu giả, APK debug | đã có, commit `aaa811b0` |
| M1 | Backend: Sanctum + `dang-nhap/dang-xuat/toi/thiet-bi`; `viec-cua-toi`, `lich`, `thong-bao` + đã đọc. Flutter: design system theo bản mẫu, 5 tab, Tổng quan, Công việc, Lịch, Thông báo, đăng nhập token | Pest + widget test xanh; bấm thử trên staging có URL công khai |
| M2 | Chi tiết hồ sơ (3 tab), Hồ sơ của tôi, Đề nghị duyệt (xem + duyệt), Thêm với danh sách Khách hàng, Báo giá, Hợp đồng, Công nợ (mở WebView hoặc danh sách gốc) ; push FCM/APNs | luồng duyệt xuyên suốt trên staging |
| M3 | Tin nhắn (Reverb + polling), Trợ lý AI khi web có khung chat, offline cache đọc | nghiệm thu với 3 tài khoản vai trò khác nhau |
| M4 | Tối ưu, kiểm thử thiết bị thật, phân phối nội bộ (TestFlight / APK ký) | checklist bảo mật 12 dòng trong `API-VA-DANG-NHAP.md` mục 7 |

## 8. Tài liệu cần có (không viết lại cái đã có)

| Tệp | Trạng thái |
|---|---|
| `GIAO-DIEN-WEB-V2.md`, `LOGIC-NGHIEP-VU.md`, `API-VA-DANG-NHAP.md`, `TAI-LIEU-GOC.md`, `KE-HOACH.md` | ✅ có |
| `API-CONTRACT.yaml` | Claude Code viết ở M1 |
| `SCREEN-MAP.md` (16 màn ↔ widget ↔ endpoint) | Codex viết ở M1 |
| `TIEN-DO.md` (nhật ký mốc, SHA, kết quả kiểm) | cả hai bên cập nhật |
| `KIEM-THU.md` (ma trận quyền × màn × trạng thái mạng) | M2 |

## 9. Việc đầu tiên của từng bên

**Claude Code**: đọc tệp 3, 4; viết `API-CONTRACT.yaml` cho nhóm đăng nhập + Việc của tôi + Lịch + Thông báo
khớp model Dart hiện có (`lib/data/hub_repository.dart`), rồi cài Sanctum trên nhánh riêng, chạy bộ kiểm, mở PR Draft.

**Codex**: mở bản mẫu HTML, đọc tệp 2, 5; dựng `lib/core/theme/` theo token mục 4.2, khung 5 tab theo bản mẫu,
màn Tổng quan và Công việc với `FakeHubRepository`; `flutter analyze` 0 lỗi, widget test cho 2 màn; PR Draft.

**ChatGPT**: so bản mẫu với màn Codex dựng, chấm theo bảng 16 màn; không đề xuất đổi kiến trúc backend.

## 10. Điểm chủ dự án cần chốt

1. ~~Màu chủ đạo~~ Đã chốt: `#255ce0` theo bản mẫu.
2. Staging cần URL công khai (Cloudflare Tunnel thứ hai) để bấm thử trên điện thoại thật.
3. Phân phối nội bộ: TestFlight + APK ký, hay lên cửa hàng?
4. ~~Tab Tin nhắn~~ Đã chốt: giữ hiển thị từ M1, trong M1–M2 chỉ có Trợ lý AI ghim và trạng thái trống «Tin nhắn sẽ có ở đợt sau»; danh sách hội thoại nối ở M3.
