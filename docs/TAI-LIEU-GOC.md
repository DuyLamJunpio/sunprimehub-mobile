# Tài liệu gốc cho SunPrimeHub Mobile: nguồn nào còn đúng, nguồn nào đã cũ

Lập 26/12/2026 theo repo web `DuyLamJunpio/HOSOSUNPRIME`, nhánh `main` tại
commit `341e1f38b144a9a3b396d463e3cda6f035129f2c` (production lúc lập đang ở
`3df7678a`, staging `3df7678a`). Khi main đổi, cập nhật bảng này trước.

## 1. Ba tài liệu viết riêng cho mobile (trong repo này)

| Tệp | Nội dung | Lấy từ |
|---|---|---|
| `docs/GIAO-DIEN-WEB-V2.md` | Token màu/chữ/khoảng cách thật, khung v2 (8 phân hệ, mục sidebar, icon), thư viện component `resources/views/components/ui`, mẫu màn hình, responsive 390/320, chuỗi trạng thái và màu | mã trên main 341e1f38 |
| `docs/LOGIC-NGHIEP-VU.md` | Thực thể và trạng thái, vòng đời báo giá → hồ sơ → thu tiền, Workflow, Lịch làm việc, tài chính, phân quyền, thông báo, Trợ lý AI, cờ cấu hình | mã + `docs/WORKFLOW.md` + các `DAC-TA.md` |
| `docs/API-VA-DANG-NHAP.md` | Đăng nhập, phiên, cookie; mọi điểm cuối JSON hiện có; hiện trạng xác thực API; đề xuất Sanctum và 4 nhóm endpoint M1 khớp model Dart | `routes/web.php`, controller, `config/session.php` |

Ba tệp trên là bản tổng hợp tại một thời điểm. Khi cần chi tiết hơn, mở đúng
tệp nguồn trong repo web được dẫn trong từng mục.

## 2. Đối chiếu danh sách ChatGPT gợi ý

| Tài liệu ChatGPT nêu | Trạng thái trên main 341e1f38 | Dùng thế nào |
|---|---|---|
| `SunPrimeHub_Mobile_iOS_Android_v1.html` | Không có trong repo (tệp sandbox của ChatGPT, chưa được chuyển cho đội) | Nếu còn, lưu vào `docs/ban-mau/` của repo này; nếu không, bỏ qua, dùng `GIAO-DIEN-WEB-V2.md` |
| `SUNPRIMEHUB_ERP_MASTER_BLUEPRINT_v1.1_DRAFT.md` | Không tồn tại trên main (không có tệp nào tên BLUEPRINT ngoài `docs/erp-2.0/blueprint/BAN-GIAO-D17.md`, `BAN-GIAO-D31.md`) | Bỏ. Kiến trúc phân hệ đọc ở `app/Services/Shell/AppRegistry.php` |
| `SUNPRIMEHUB_ERP_DESIGN_SYSTEM_V2_DRAFT.md` | Có, `docs/erp-2.0/giao-dien/`, sửa lần cuối 15/12/2026, 703 từ; cũ hơn 10 đợt sửa giao diện (16–25/12) | Chỉ để hiểu ý đồ; giá trị thật lấy ở `GIAO-DIEN-WEB-V2.md` |
| `SUNPRIMEHUB_ERP_2_HANDOVER_2026-12-17.md` | Không tồn tại. Bàn giao gần nhất: `docs/erp-2.0/BAN-GIAO-GIAO-DIEN.md`, `docs/erp-2.0/giao-dien/BAN-GIAO-BACKEND-G-H-I.md`, `BAN-GIAO-BACKEND-E1-J-K.md`, `docs/erp-2.0/VIEC-DE-SAU.md` (18/12) | Đọc `VIEC-DE-SAU.md` để biết việc còn mở |
| `WORKFLOW.md` | Có, `docs/WORKFLOW.md`, 18/12/2026, ~9.800 từ, là hợp đồng Workflow còn hiệu lực | Nguồn chính cho công việc, bước, hạn, rà soát tuần |
| Tài liệu API và trợ lý AI | API: KHÔNG có tài liệu riêng và không có `routes/api.php`; chỉ ~14 route `/api/*` tra cứu trong `routes/web.php`. Trợ lý AI: `docs/tro-ly-ai/KE-HOACH.md` + mã `app/Services/Ai/*` (PR #250–#252, #256) | Đọc `API-VA-DANG-NHAP.md` |
| `SUNPRIMEHUB_ERP_INTEGRATION_TEST_PLAN.md` | Có, 15/12/2026, 1.037 từ, kế hoạch kiểm tích hợp giao diện web | Tham khảo cách web tự kiểm; không áp cho app |
| `SUNPRIMEHUB_ERP_FRONTEND_COMPONENT_CATALOG.md`, `..._IMPLEMENTATION_PLAYBOOK.md` | Có, 15/12/2026 | Cũ, đã thay bằng mã component thật |

## 3. Tệp nguồn trong repo web nên mở khi làm từng màn mobile

| Màn mobile | Mã web tương ứng |
|---|---|
| Việc của tôi | `app/Http/Controllers/Work*`, `resources/views/work/*`, `resources/js/flow-board.js`, `docs/WORKFLOW.md` mục «Việc của tôi», Kanban |
| Lịch làm việc | `app/Services/Schedule/SchedulePage.php`, `ScheduleController`, `resources/views/schedule/*`, `docs/erp-2.0/thoi-gian-bieu/DAC-TA.md` |
| Hồ sơ của tôi | `app/Http/Controllers/CaseController`, `app/Services/Crm/CrmRelations.php` (smart buttons), `resources/views/case/show.blade.php`, `docs/ho-so-dich-vu/BAN-GIAO.md` |
| Công nợ theo hồ sơ | `resources/views/payment/*` (`/thanh-toan?ho_so=`), `docs/erp-2.0/finance-core/DAC-TA.md` |
| Thông báo | lớp thông báo trong `app/Notifications` hoặc `app/Services/Notification*`, test `tests/Feature/Erp2/Quyen/ThongBaoTest.php` (cổng RR4) |
| Đăng nhập, phiên | `routes/web.php` (`/dang-nhap`, `/dang-nhap/chung`), `config/session.php`, `docs/dang-nhap-chung/*` |
| Khung, menu, icon | `app/Services/Shell/*`, `resources/views/layouts/partials/shell-v2/*`, `resources/views/components/ui/icon.blade.php` |
| Hộp thoại xác nhận | `resources/views/components/ui/critical-dialog.blade.php`, `resources/js/critical-confirmation*.js`, `tests/Feature/Erp21/HopThoaiXacNhanTest.php` |

## 4. Quy ước khi đọc repo web

- UI, route, bình luận tiếng Việt; tên lớp tiếng Anh. Route là slug tiếng Việt (`/ho-so/{case}`, `/thoi-gian-bieu`, `/cai-dat/he-thong/tro-ly-ai`).
- Nghiệp vụ nằm ở `app/Services/<Domain>/*Action::execute()`; controller mỏng.
- Giao diện web v2 đã kiểm ở 390×844 và 320×700, nên WebView trong app dùng được ngay.
- Không có API token; app giai đoạn M0 dùng cookie phiên trong WebView. API cho M1 phải làm thêm ở repo web (xem `API-VA-DANG-NHAP.md`).
