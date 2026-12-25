# Bản đồ màn hình M1-UI-b

Bản mẫu `ban-mau/SunPrimeHub_Mobile_iOS_Android_v1_2.html` có 17 mã màn khi đếm riêng Tài liệu và Trợ lý AI. Dữ liệu gốc đến từ `FakeHubRepository`. Nút «Mở trên web» dùng `HubWebView` của máy chủ đã chọn. Cột API tham chiếu [API-VA-DANG-NHAP.md](API-VA-DANG-NHAP.md#4-đề-xuất-m1-cho-backend-đội-web-thực-hiện) và ghi rõ những endpoint mới cần đội web xác nhận.

| Mã bản mẫu | Màn | Widget hoặc đường dẫn M1-UI | API dự kiến |
|---|---|---|---|
| `dashboard` | Tổng quan | `DashboardPage` trong `AppShell` | `GET /api/v1/toi`, `GET /api/v1/viec-cua-toi`, `GET /api/v1/lich`, `GET /api/v1/ho-so-cua-toi` |
| `work` | Công việc | `MyTasksPage`, danh sách và Kanban chỉ đọc | `GET /api/v1/viec-cua-toi`, `GET /api/v1/viec-cua-toi/{step}`, `GET /api/v1/ho-so-cua-toi` |
| `flow` | Chi tiết hồ sơ | `CaseFlowPage`, `CaseTimeline` | `GET /api/v1/ho-so/{code}`. Xác nhận thêm lịch sử và tài liệu trong hợp đồng API |
| `cal` | Lịch làm việc | `SchedulePage`, `ScheduleGrid`, `ScheduleTimeline` | `GET /api/v1/lich`, `GET /api/v1/lich/{item}` |
| `inbox` | Tin nhắn | `InboxPage`, Trợ lý AI ghim và trạng thái trống | M3. Mục 4 chưa đề xuất API tin nhắn |
| `thread` | Cuộc trò chuyện | M3 | Mục 4 chưa đề xuất API tin nhắn |
| `more` | Thêm | `MorePage`, `SettingsSheet` | `GET /api/v1/toi` cho hồ sơ, quyền và phân hệ. `POST /api/v1/dang-xuat` khi nối token |
| `files` | Hồ sơ dịch vụ | `MyCasesPage` từ Thêm, Tổng quan và Công việc. Web `/ho-so` | `GET /api/v1/ho-so-cua-toi` với `pham_vi=xem_duoc`, `q`, `trang_thai` |
| `customers` | Khách hàng | `CustomersPage` từ Thêm. Web `/khach-hang` | Đề xuất `GET /api/v1/khach-hang?q=` cho tên, MST, số hồ sơ và số điện thoại được phép xem |
| `finance` | Công nợ | `FinancePage` từ Thêm và Tổng quan. Web `/thanh-toan` | Đề xuất `GET /api/v1/cong-no` cho hai số tổng và các khoản theo hồ sơ |
| `alerts` | Thông báo | `NotificationsPage` từ chuông | `GET /api/v1/thong-bao`, `GET /api/v1/thong-bao/chua-doc`, `POST /api/v1/thong-bao/{id}/da-doc`, `POST /api/v1/thong-bao/da-doc-het` |
| `approvals` | Đề nghị duyệt | `ApprovalsPage` từ Thêm, Tổng quan và Công việc. Web `/de-nghi` | Đề xuất `GET /api/v1/de-nghi`, `POST /api/v1/de-nghi/{id}/duyet`, `POST /api/v1/de-nghi/{id}/tu-choi` |
| `quotes` | Báo giá | `HubWebView` mở `/bao-gia` | Mục 4 chưa đề xuất |
| `contracts` | Hợp đồng | `HubWebView` mở `/hop-dong` | Mục 4 chưa đề xuất |
| `crm` | Cơ hội CRM | `HubWebView` mở `/co-hoi` | Mục 4 chưa đề xuất |
| `docs` | Tài liệu | Tab Tài liệu trong `CaseFlowPage`. Mục Thêm mở `/ho-so` để chọn hồ sơ web, rồi mở tab Tài liệu của hồ sơ | `GET /api/v1/ho-so/{code}` cho chi tiết. Mục 4 chưa đề xuất API thư viện tài liệu |
| `ai` | Trợ lý AI | `AiPage` từ thanh tiêu đề và mục ghim | Chờ backend trợ lý theo ngữ cảnh |

## Hợp đồng cần chốt khi nối backend

- Giữ đủ bảy giá trị nguồn lịch để lọc và tô màu. Một số nguồn được gộp trong ví dụ ánh xạ Dart ở mục 4.4.
- Cờ hiển thị menu đến từ hồ sơ người dùng. Số tin nhắn chưa đọc và số thông báo chưa đọc là hai giá trị độc lập.
- Xác nhận trường tiến độ, nhánh chặn, lịch sử, tài liệu, đợt thu và ID hồ sơ tương ứng giữa dữ liệu Flutter và đường dẫn web.
- Xác nhận phạm vi khách hàng, trạng thái đề nghị và các cờ `can.approve` / `can.reject`. Tổng còn nợ, tổng quá hạn và khoản quá hạn từng hồ sơ lấy từ máy chủ.
- Mục Tạo việc hiện mở bảng thông báo chờ backend. Các tương tác lịch và quy trình trong M1-UI dùng để xem dữ liệu mẫu.
