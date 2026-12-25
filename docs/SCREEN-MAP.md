# Bản đồ màn hình M1-UI

Bản mẫu `ban-mau/SunPrimeHub_Mobile_iOS_Android_v1_2.html` có 17 mã màn khi đếm riêng Tài liệu và Trợ lý AI. Dữ liệu gốc đến từ `FakeHubRepository`. Liên kết người dùng chọn trong `HubWebView` mở trang web của máy chủ đã chọn. Cột API ghi các đề xuất ở [API-VA-DANG-NHAP.md](API-VA-DANG-NHAP.md#4-đề-xuất-m1-cho-backend-đội-web-thực-hiện).

| Mã bản mẫu | Màn | Widget hoặc đường dẫn M1-UI | API dự kiến |
|---|---|---|---|
| `dashboard` | Tổng quan | `DashboardPage` trong `AppShell` | `GET /api/v1/toi`, `GET /api/v1/viec-cua-toi`, `GET /api/v1/lich`, `GET /api/v1/ho-so-cua-toi` |
| `work` | Công việc | `MyTasksPage`, danh sách và Kanban chỉ đọc | `GET /api/v1/viec-cua-toi`, `GET /api/v1/viec-cua-toi/{step}`, `GET /api/v1/ho-so-cua-toi` |
| `flow` | Chi tiết hồ sơ | `CaseFlowPage`, `CaseTimeline` | `GET /api/v1/ho-so/{code}`. Xác nhận thêm lịch sử và tài liệu trong hợp đồng API |
| `cal` | Lịch làm việc | `SchedulePage`, `ScheduleGrid`, `ScheduleTimeline` | `GET /api/v1/lich`, `GET /api/v1/lich/{item}` |
| `inbox` | Tin nhắn | `InboxPage`, Trợ lý AI ghim và trạng thái trống | M3. Mục 4 chưa đề xuất API tin nhắn |
| `thread` | Cuộc trò chuyện | M3 | Mục 4 chưa đề xuất API tin nhắn |
| `more` | Thêm | `MorePage`, `SettingsSheet` | `GET /api/v1/toi` cho hồ sơ, quyền và phân hệ. `POST /api/v1/dang-xuat` khi nối token |
| `files` | Hồ sơ dịch vụ | `MyCasesPage` từ Tổng quan và Công việc. Từ Thêm, `HubWebView` mở `/ho-so` | `GET /api/v1/ho-so-cua-toi` |
| `customers` | Khách hàng | `HubWebView` mở `/khach-hang` | Mục 4 chưa đề xuất |
| `finance` | Công nợ | `HubWebView` mở `/thanh-toan` | Mục 4 chưa đề xuất |
| `alerts` | Thông báo | `NotificationsPage` từ chuông | `GET /api/v1/thong-bao`, `GET /api/v1/thong-bao/chua-doc`, `POST /api/v1/thong-bao/{id}/da-doc`, `POST /api/v1/thong-bao/da-doc-het` |
| `approvals` | Đề nghị duyệt | `HubWebView` mở `/de-nghi` | Mục 4 chưa đề xuất |
| `quotes` | Báo giá | `HubWebView` mở `/bao-gia` | Mục 4 chưa đề xuất |
| `contracts` | Hợp đồng | `HubWebView` mở `/hop-dong` | Mục 4 chưa đề xuất |
| `crm` | Cơ hội CRM | `HubWebView` mở `/co-hoi` | Mục 4 chưa đề xuất |
| `docs` | Tài liệu | Tab Tài liệu trong `CaseFlowPage`. Mục Thêm mở `/ho-so` để chọn hồ sơ web, rồi mở tab Tài liệu của hồ sơ | `GET /api/v1/ho-so/{code}` cho chi tiết. Mục 4 chưa đề xuất API thư viện tài liệu |
| `ai` | Trợ lý AI | `AiPage` từ thanh tiêu đề và mục ghim | Chờ backend trợ lý theo ngữ cảnh |

## Hợp đồng cần chốt khi nối backend

- Giữ đủ bảy giá trị nguồn lịch để lọc và tô màu. Một số nguồn được gộp trong ví dụ ánh xạ Dart ở mục 4.4.
- Cờ hiển thị menu đến từ hồ sơ người dùng. Số tin nhắn chưa đọc và số thông báo chưa đọc là hai giá trị độc lập.
- Xác nhận trường tiến độ, nhánh chặn, lịch sử, tài liệu, đợt thu và ID hồ sơ tương ứng giữa dữ liệu Flutter và đường dẫn web.
- Mục Tạo việc hiện mở bảng thông báo chờ backend. Các tương tác lịch và quy trình trong M1-UI dùng để xem dữ liệu mẫu.
