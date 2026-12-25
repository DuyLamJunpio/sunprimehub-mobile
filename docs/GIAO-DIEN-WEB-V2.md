# Giao diện web SunPrimeHub ERP (khung v2) — tham chiếu cho app Flutter

- Nguồn: mã web SunPrimeHub ERP tại `main` `341e1f38` (25/12/2026), đọc ngày 26/12/2026. Stack: Laravel + Blade + Alpine.js 3.16 + Tailwind CSS 4. Mọi số liệu lấy từ mã, kèm đường dẫn tệp (tương đối gốc repo web). Tài liệu cũ trong `docs/erp-2.0/giao-dien/` (15/12) chỉ dùng để hiểu ý đồ; khác nhau thì mã thắng. Chỗ mã không nói rõ ghi **«chưa xác định trong mã»**.
- Đơn vị Tailwind 4: thang 4 px (`1` = 4 px); `text-xs` 12, `text-sm` 14, `text-base` 16, `text-lg` 18, `text-xl` 20, `text-2xl` 24 px; `rounded` 4, `rounded-lg` 8, `rounded-xl` 12 px.

## 1. Design tokens thực tế

Nguồn: `resources/css/app.css` (khối `@theme`), `resources/css/schedule.css`, `resources/views/components/ui/*.blade.php`. Không có `tailwind.config.*`.

### 1.1 Màu khai báo trong `@theme` (hex đúng mã)

| Token | Hex | Dùng cho |
|---|---|---|
| `primary-50 / 100 / 200 / 300 / 400 / 500` | `#eff6ff #dbeafe #bfdbfe #93c5fd #60a5fa #3b82f6` | nền mục đang chọn (50), avatar (100), viền sự kiện cả ngày (200), viền bước hiện tại statusbar (300), bóng thanh tiến trình (400), vòng focus & ring ô nhập (500) |
| `primary-600` | `#2563eb` | **nút chính, liên kết, logo «SP», icon mục đang chọn** |
| `primary-700` | `#1d4ed8` | hover nút chính, chữ mục đang chọn, link trong nội dung |
| `primary-800 / 900` | `#1e40af / #1e3a8a` | chữ bước hiện tại statusbar, chữ sự kiện lịch |
| `ink` | `#1f2937` | chữ `<body>` |
| `ivory` / `wash` | `#ffffff` / `#f9fafb` | nền trang, thẻ / nền phụ |
| `dark-backdrop` | `#111827` | nền mờ drawer/modal Flowbite (`/70`) |
| `brand-50…700` | `#f9fafb #f3f4f6 #e5e7eb #d1d5db #9ca3af #6b7280 #4b5563 #374151` | lớp tương thích = thang xám (màn cũ còn ghi `brand-*`: Kanban, chi tiết hồ sơ, dải tab công việc) |
| `brand-800 / 900` | `#2563eb / #1d4ed8` | = `primary-600 / 700` |

Font: `--font-sans: Inter, ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif` (Inter không tự host → fallback hệ thống). Số tiền `tabular-nums`; mã hồ sơ `font-mono text-xs`.

### 1.2 Thang xám và 5 tông trạng thái

Component chỉ dùng `gray-*` và `primary-*`; tông trạng thái dùng `emerald/amber/red/blue/purple` mặc định của Tailwind (v4 khai báo `oklch`; hex dưới đây là giá trị tương đương quen dùng, trùng thang `brand-*` đã ghi hex trong `app.css`).

| Vai trò | Badge `badge.blade.php` (nền/chữ) | Enum `badgeClass()` (nền/chữ) | Alert `alert.blade.php` (viền/nền/chữ, icon) | Khác |
|---|---|---|---|---|
| xám | `gray-100 #f3f4f6` / `gray-700 #374151` (mặc định) | «Đã huỷ», «Chưa tới lượt»: `brand-100 #f3f4f6` / `brand-600 #4b5563` | — | viền thẻ `gray-200 #e5e7eb`; viền ô nhập `gray-300 #d1d5db`; icon nghỉ `gray-400 #9ca3af`; chữ phụ `gray-500 #6b7280`; tiêu đề `gray-900 #111827` |
| **success** | `emerald-50 #ecfdf5` / `emerald-700 #047857` | `emerald-100 #d1fae5` / `emerald-800 #065f46` | `#a7f3d0` / `#ecfdf5` / `#064e3b`, icon `emerald-500 #10b981` `check-circle` | stat tone green `text-emerald-700` |
| **warning** | `amber-50 #fffbeb` / `amber-800 #92400e` | `amber-100 #fef3c7` / `amber-800` | `#fde68a` / `#fffbeb` / `#78350f`, icon `amber-500 #f59e0b` `exclamation-triangle` | stat tone amber `text-amber-700 #b45309` |
| **danger** | `red-50 #fef2f2` / `red-700 #b91c1c` | `red-100 #fee2e2` / `red-800 #991b1b` | `#fecaca` / `#fef2f2` / `#7f1d1d`, icon `red-500 #ef4444` `x-circle` | nút danger `red-600 #dc2626`; lỗi ô nhập viền `red-400 #f87171`, chữ `red-600`; huy hiệu đếm `bg-red-600` |
| **info** | `blue-50 #eff6ff` / `blue-700 #1d4ed8` | `blue-100 #dbeafe` / `blue-800 #1e40af` | `#bfdbfe` / `#eff6ff` / `#1e3a8a`, icon `blue-500` `information-circle` | badge `primary`: `primary-50 / primary-700` |
| **neutral** | = xám ở trên | = xám ở trên | — | — |
| (phụ) purple | `purple-50 #faf5ff` / `purple-700 #7e22ce` | `purple-100 #f3e8ff` / `purple-800 #6b21a8` | — | «Chờ luồng khác», «Chờ khách/Chờ cơ quan», «đang nhờ» |

### 1.3 Bo góc, khoảng cách, bóng

| Thứ | Giá trị | Nguồn |
|---|---|---|
| Thẻ, bảng viền, stat, modal, dialog, menu xổ | `rounded-xl` 12 px, viền 1 px `gray-200` | `card`, `table`, `stat`, `modal`, `dropdown`, `critical-dialog` |
| Nút, ô nhập, alert, mục sidebar, thẻ kanban | `rounded-lg` 8 px | `button`, `input`, `alert`, `sidebar-nav` |
| Badge, statusbar, avatar, huy hiệu đếm | `rounded-full` | |
| Đệm thẻ / đầu thẻ / chân thẻ | `p-5` / `px-5 py-3.5` / `px-5 py-3` | `card.blade.php` |
| Nội dung trang | `max-w-7xl` (1280 px) căn giữa; `px-4 py-6` → `sm:px-6` → `lg:px-8 lg:py-8`; khối cách `mb-6` | `layouts/app.blade.php` |
| Bảng `.ui-table` | th `px-4 py-2.5 text-xs font-medium text-gray-500 bg-gray-50`; td `px-4 py-3` (dense `py-2`); hover `bg-gray-50/70` | `app.css` |
| Nút | sm `h-8 px-3 text-xs`; md `h-9 px-4 text-sm`; lg `h-10 px-5`; icon `size-4` / `size-4.5` | `button.blade.php` |
| Ô nhập | `px-3 py-2 text-sm shadow-xs`, viền `gray-300`, focus `primary-500` | `input.blade.php` |
| Bóng | `shadow-xs` nút/ô nhập · `shadow-sm` thẻ kanban, hover stat · `shadow-lg shadow-gray-900/5` menu xổ · `shadow-xl` modal, dialog | |
| Nền mờ | dialog/modal `gray-900/60`; sidebar di động `gray-900/20`; drawer lọc lịch `gray-900/50` | |
| Chuyển động | sidebar 200 ms; dropdown vào 100 / ra 75 ms; thanh tiến trình đầu trang 3 px chờ 120 ms; tôn trọng `prefers-reduced-motion` | `app.css`, `dropdown` |
| Focus | `focus-visible:outline-2 outline-primary-500` (offset 2 ở nút) | mọi component |

## 2. Khung ứng dụng v2 (app shell)

Nguồn: `app/Services/Shell/{AppRegistry,AppDefinition,SidebarItem,SidebarGroup,ShellView,ShellPreference,SetUiShellAction}.php`; `resources/views/layouts/app.blade.php`, `layouts/partials/{navbar,sidebar,account-menu}.blade.php`, `layouts/partials/shell-v2/{launcher,sidebar-nav}.blade.php`; `resources/js/app-shell.js`.

### 2.1 Thanh trên (`navbar.blade.php`)

`fixed inset-x-0 top-0 z-50`, **`h-14` = 56 px**, nền trắng, viền dưới `gray-200`, `px-3 sm:px-4 gap-2`. Trái → phải: nút ☰ (`bars-3`, ô `size-9`) · logo ô `size-7 bg-primary-600 rounded-lg` chữ «SP» `text-[11px] font-bold` trắng + «SunPrime» `text-[15px] font-semibold gray-900` · **App Launcher** (chỉ v2) · `ms-auto` · Tin nhắn (`chat-bubble-left-right`, Ctrl+/) · chuông «Cần chú ý» (`bell`) · menu tài khoản. Huy hiệu đếm: `absolute end-1 top-1 min-w-4 rounded-full bg-red-600 px-1 text-[10px] leading-4 font-semibold text-white`, quá 99 → `99+`. Nội dung: `div.app-shell pt-14 lg:ps-60 lg:sidebar-collapsed:ps-16`.

### 2.2 App Launcher (`shell-v2/launcher.blade.php`)

`<x-ui.dropdown align="left">`: nút = icon `squares-2x2` + nhãn app đang mở (`current_app_label`, mặc định «Ứng dụng», ẩn dưới `sm`) + `chevron-down`. Bảng xổ `sm:w-96` (384 px); điện thoại `max-sm:fixed max-sm:inset-x-3 max-sm:top-12`. Lưới **2 cột** `gap-1 p-2`, ô `<a data-app title="mô tả">` icon `size-5` + nhãn `rounded-lg px-2.5 py-2 text-sm`; ô đang mở `bg-primary-50 text-primary-700 font-medium aria-current="true"`, icon `primary-600`; ô khác chữ `gray-700`, icon `gray-400`. Chỉ hiện app người xem thấy ≥ 1 mục và vai được vào module (`AppDefinition::visibleTo`); bấm ô mở `homeRoute`, không thấy thì mở mục đầu tiên thấy được.

### 2.3 Tám phân hệ và toàn bộ mục sidebar (`AppRegistry.php`)

«Hiện khi» trống = mọi tài khoản đã vào module. `can(P)` = `hasPermission(Permission::P)`. Có mục khớp đúng tên route thì chỉ mục đó sáng (`ShellView::sidebar`).

| App (`key`, icon, sort) — mô tả | Nhóm | Mục | Route | Icon | Active | Hiện khi |
|---|---|---|---|---|---|---|
| **Tổng quan** (`tong_quan`, `home`, 10) — «Trang chủ và những việc cần xem trong ngày.» | — | Trang chủ | `dashboard` | `home` | `dashboard` | |
| **Khách hàng & CRM** (`khach_hang`, `user-group`, 20; module `KhachHangCrm`) | — | Khách & tổ chức | `customer.index` | `user-group` | `customer.*` | |
| | — | Người liên hệ | `contact.index` | `user` | `contact.*` | |
| | — | Gộp trùng | `customer.merge.index` | `arrows-right-left` | `customer.merge.*` | `can('merge', Customer)` |
| | CRM | Cơ hội | `crm.opportunity.index` | `funnel` | `crm.opportunity.*`, `che_do ≠ phan_tich` | |
| | CRM | Hoạt động | `crm.activity.index` | `clipboard-document-list` | `crm.activity.*` | |
| | CRM | Phân tích CRM | `crm.opportunity.index?che_do=phan_tich` | `chart-bar` | …, `che_do = phan_tich` | |
| | CRM | Cấu hình CRM | `crm.lost-reason.index` | `squares-2x2` | `crm.lost-reason.*` | `can(CrmConfigure)` |
| **Kinh doanh** (`kinh_doanh`, `document-text`, 30; `KinhDoanh`) | — | Báo giá | `quote.index` | `document-text` | `quote.*` | |
| | — | Tạo báo giá | `quote.create` | `document-plus` | `quote.create` | |
| | — | Hợp đồng | `contract.index` | `clipboard-document-list` | `contract.*` | |
| | — | Dịch vụ đã chốt | `accepted-service.index` | `check-circle` | `accepted-service.*` | |
| | Danh mục dịch vụ | Dịch vụ | `product.index` | `cube` | `product.*` | |
| | Danh mục dịch vụ | Nhóm dịch vụ | `service-group.index` | `squares-2x2` | `service-group.*` | |
| | Danh mục dịch vụ | Bảng giá | `catalog.index` | `banknotes` | `catalog.*` | |
| | Danh mục dịch vụ | Gói combo | `combo.index` | `rectangle-stack` | `combo.*` | |
| **Hồ sơ** (`ho_so`, `folder`, 40; `HoSo`) | — | Danh sách hồ sơ | `case.index` | `folder` | `case.*` | |
| | — | Bàn giao | `case.delivery.index` | `arrows-right-left` | `case.delivery.index` | |
| **Công việc** (`cong_viec`, `check-circle`, 50; `CongViec`) | — | Việc cần làm (**badge** số việc chưa xem, `99+`) | `work.index` | `check-circle` | `work.*`, `notification.*`, `approval.*` | |
| | — | Lịch làm việc | `schedule.index` | `clipboard-document-list` | `schedule.*` | |
| | — | Chuyển việc hàng loạt | `reassignment.index` | `arrows-right-left` | `reassignment.*` | `can(WorkloadReassign)` và (`seeAll()` hoặc trưởng phòng) |
| | — | Báo cáo công việc | `report.workflow` | `chart-bar` | `report.*` | `can('viewReports', Flow)` |
| **Tài chính** (`tai_chinh`, `banknotes`, 60; `TaiChinh`) | — | Thanh toán & công nợ | `payment.index` | `credit-card` | `payment.*` | |
| | — | Đối soát tiền về | `reconcile.index` | `currency-dollar` | `reconcile.*` | `can(ReconcileManage)` |
| | — | Sổ hoa hồng | `commission.index` | `banknotes` | `commission.*` | |
| | — | Tỷ lệ hoa hồng | `commission-rate.index` | `receipt-percent` | `commission-rate.*` | `can(CommissionRates)` |
| | Thu, chi | Tiền ra | `cashout.index` | `arrow-up-tray` | `cashout.*` | policy `viewAny` CashOutAllocation |
| | Thu, chi | Chi phí | `expense.index` | `document-text` | `expense.*` | policy `viewAny` Expense |
| | Báo cáo | Tổng quan tài chính | `finance.overview` | `chart-bar` | `finance.overview` | `FinanceMetrics::allows` |
| | Báo cáo | Dòng tiền | `finance.cashflow.channel` | `arrows-right-left` | `finance.cashflow.*` | `FinanceMetrics::allows` |
| | Báo cáo | Biên và lợi nhuận quản trị | `finance.margin` | `presentation-chart-line` | `finance.margin` | `FinanceMetrics::allows` |
| | Báo cáo | Khóa kỳ | `finance.period.index` | `key` | `finance.period.*` | policy `viewAny` FinancePeriod |
| | Thiết lập tài chính | Kênh thanh toán | `finance.channel.index` | `wallet` | `finance.channel.*` | policy `manage` PaymentChannel |
| **Nhân sự** (`nhan_su`, `user`, 70; `NhanSu`) | — | Phòng ban | `department.index` | `squares-2x2` | `department.*` | `can(DepartmentManage)` |
| | — | Nhân viên | `staff.index?type=nhan-vien` | `user` | `staff.*` + slug | `can(StaffManage)` |
| | — | Cộng tác viên | `staff.index?type=cong-tac-vien` | `user-group` | `staff.*` + slug | `can(StaffManage)` |
| **Thiết lập** (`thiet_lap`, `squares-2x2`, 80; `ThietLap`) | Mẫu biểu | Mẫu văn bản | `doc-template.index` | `folder` | `doc-template.*` | |
| | Mẫu biểu | Mẫu phiếu báo giá | `quote-template.index` | `document-text` | `quote-template.*` | |
| | Mẫu biểu | Mẫu đề nghị thanh toán | `payment-request-template.index` | `banknotes` | `payment-request-template.*` | |
| | Mẫu biểu | Người soạn & chữ ký | `preparer.index` | `pencil-square` | `preparer.*` | `can(TemplateManage)` |
| | Mẫu biểu | Đơn vị phát hành | `issuer.index` | `user-group` | `issuer.*` | `can(TemplateManage)` |
| | Mẫu biểu | Quản lý ngân hàng | `bank-account.index` | `credit-card` | `bank-account.*` | `can(TemplateManage)` |
| | Quy trình | Quy trình mẫu | `workflow-template.index` | `rectangle-stack` | `workflow-template.*` | |
| | Quy trình | Thẻ việc mẫu | `card-template.index` | `clipboard-document-list` | `card-template.*` | |
| | Quy trình | Ngưỡng nhắc việc | `reminder.edit` | `bell` | `reminder.*` | `can(SettingsCalendar)` |
| | Quy trình | Ngày nghỉ và thứ Bảy | `calendar.index` | `check-circle` | `calendar.*` | `can(SettingsCalendar)` |
| | Tài khoản & quyền | Tài khoản | `account.index` | `user` | `account.*` | policy `viewAny` User |
| | Tài khoản & quyền | Vai trò & phân quyền | `role.index` | `key` | `role.*` | policy `viewAny` AccessRole |
| | — | Nhật ký thay đổi | `audit.index` | `exclamation-circle` | `audit.*` | `can(AuditView)` |
| | — | Cài đặt hệ thống | `system-setting.edit` | `squares-2x2` | `system-setting.*`, `ai.settings.*`, `ai.cost` | `isAdmin()` |

Route không thuộc app nào → sidebar của **Tổng quan**. View nhận `$shell = {version, can_switch_back, can_switch_to_new, apps[], current_app, current_app_label, sidebar[]}` (`ShellView`).

### 2.4 Sidebar (`sidebar.blade.php`, `shell-v2/sidebar-nav.blade.php`, `app-shell.js`)

| Trạng thái | Thực tế |
|---|---|
| ≥ `lg` (1024 px), mở | `fixed start-0 top-14 bottom-0`, **`w-60` = 240 px**, viền phải, `px-3 py-4`, thanh cuộn mảnh `.scroll-subtle` |
| ≥ `lg`, thu gọn | **`w-16` = 64 px**; chỉ icon căn giữa, nhãn `sr-only`, tiêu đề nhóm → đường kẻ; badge → **chấm đỏ `size-2 bg-red-500 ring-2 ring-white`** góc icon |
| Nhớ trạng thái | `localStorage['sp.sidebar']='collapsed'` → `<html data-sidebar="collapsed">` đặt ngay trong `<head>`; biến thể `@custom-variant sidebar-collapsed` |
| < 1024 | ngăn kéo **`w-64` = 256 px** trượt từ trái, nền mờ `gray-900/20` từ `top-14`; đóng bằng bấm nền/Esc; đổi sang màn rộng tự đóng; không nhớ |
| Mục | `flex gap-3 rounded-lg px-2.5 py-2 text-sm`; đang mở `bg-primary-50 font-medium text-primary-700 aria-current="page"`, icon `primary-600`; khác chữ `gray-600`, icon `gray-400`, hover `bg-gray-100` |
| Tiêu đề nhóm | `text-[11px] font-medium tracking-wider uppercase text-gray-500`, nhóm sau `pt-5` |
| Badge | `rounded-full bg-red-50 px-1.5 text-xs leading-5 font-medium text-red-600` |

### 2.5 Menu tài khoản và chuyển khung v1/v2

`account-menu.blade.php`: nút = avatar chữ tắt (`bg-primary-100 text-primary-700`) + tên/vai trò (từ `md`) + `chevron-down`. Menu `w-72`: đầu = avatar `lg` + tên + email + badge `primary` vai trò; nhóm «TÀI KHOẢN CỦA TÔI»: Đổi mật khẩu (`key`), Thông báo Telegram (`paper-airplane`), Lưu trữ cá nhân (tin nhắn) (`folder`), rồi **một trong hai**: «Về giao diện cũ» (`arrow-uturn-left`, POST `shell.session` `giao_dien=v1`) khi `can_switch_back` hoặc «Dùng giao diện mới» (`squares-2x2`, `giao_dien=v2`) khi `can_switch_to_new`; cuối: Đăng xuất (`arrow-right-on-rectangle`).

Luật (`ShellPreference`): cột `users.ui_shell` (`UiShell::V1|V2`, nhãn «Giao diện cũ/mới») do quản trị đặt bằng `SetUiShellAction` (policy `UserPolicy::setShell`, ghi nhật ký `account.updated`). Cột `v1` → luôn v1. Cột `v2` → v2 trừ khi đã chọn về v1 trong phiên (khoá phiên `shell.session_choice`); đăng xuất là hết. Chọn v2 khi chưa được bật → «Tài khoản của bạn chưa được bật giao diện mới.». Khung v1 dùng menu cũ `sidebar-nav.blade.php`, không có launcher.

### 2.6 Khung nhắn tin nổi (`chat/partials/app.blade.php`)

Nút tròn `size-12 bg-primary-600` góc phải-dưới (`sm:end-6 sm:bottom-6`, điện thoại `end-4 bottom-4`); ngăn chat `sm:w-[380px]` dính phải từ `top-14`, điện thoại toàn màn (`fixed inset-0 z-[60]`). Mở ngăn ở ≥ 640 px → `.app-shell { padding-inline-end: 380px }`. Trang có widget: `<main>` thêm `max-sm:pb-20`.

## 3. Thư viện component `resources/views/components/ui/`

### 3.1 Bảng tổng hợp (40 component)

| Component | Props chính | Ghi chú |
|---|---|---|
| `page-header` | `title`, `description`; slot `breadcrumbs`, `actions` | đầu mọi trang (3.8) |
| `card` | `title`, `description`, `padding`; slot `actions`, `footer` | `section rounded-xl border-gray-200` |
| `section-heading` | `title`, `description` | h2 `text-base font-semibold` trong thẻ |
| `button` | `variant` primary/secondary/ghost/danger/danger-outline/link; `size`; `icon`; `href`; `type` | `href` → `<a>` |
| `badge` | `color` gray/primary/green/amber/red/blue/purple/null; `wrap` | 3.2 |
| `statusbar` | `steps`, `current`, `terminal`, `label` | 3.2 |
| `alert` | `type` info/success/warning/danger; `title` | warning/danger `role=alert`; flash `session('status'/'warning')` ở layout |
| `avatar` | `name`, `size` sm 28 / md 32 / lg 40 px | «Nguyễn Văn An» → NA |
| `icon` | `name` | mục 4 |
| `input` / `select` / `textarea` | `name`, `label`, `type`, `value`, `hint`, `options`, `placeholder`, `showError`, `restore`, `dateHint` | tên mảng tự đọc lỗi; `*` đỏ khi `required`; textarea mặc định 3 dòng |
| `checkbox` | `name`, `label`, `value`, `checked`, `hint`, `restore` | `size-4 text-primary-600` |
| `field` / `field-error` | `label`, `for`, `name`, `hint`, `required` / `field`, `id`, `dynamicField` | khung nhãn + lỗi cho ô tự viết; lỗi `text-xs text-red-700` |
| `money` / `money-input` | `value`, `unit`, `signed`, `tone` / `name`, `value`, `min`, `max`, `negative` | mục 7.2; ô tiền `inputmode=numeric data-money`, canh phải |
| `date` | `value`, `time` | `d/m/Y` hoặc `d/m/Y H:i`; rỗng «—» |
| `table` / `pager` | `dense`, `bordered` / `paginator` | `.ui-table`, cuộn ngang; pager «Hiện 11–20 trong 57», «‹ Trước … Sau ›», trang hiện tại `bg-primary-600` |
| `tabs` | `tabs`, `label` | `border-b-2`, chọn `border-primary-600 text-primary-700`; Alpine `fileTabs` ghi `?tab=` |
| `dropdown` / `dropdown-item` | `align`, `width` / `href`, `icon`, `active`, `danger`, `type` | menu `rounded-xl shadow-lg`, item `px-4 py-2 text-sm` |
| `modal` | `title`, `description`, `show`, `close`, `size` md 512 / lg 672 / xl 896 px | Alpine, nền `gray-900/60`, nút ✕ |
| `critical-dialog` | `id`, `title`, `confirmLabel`, `trapFocus` | 3.3 |
| `smart-buttons` | `relations`, `compact` | 3.4 |
| `list-controls` / `simple-list-controls` / `saved-views` | 3.5 | Control Panel |
| `kanban` | slot | chỉ là khung `flex gap-3 overflow-x-auto pb-3` |
| `calendar` | `range`, `events`, `index`, `query` | lịch tháng CRM (3.6) |
| `stat` / `report-value` | 3.7 | KPI |
| `pivot` / `report-graph` | `data` / `data`, `dimensions` | bảng tổng hợp; biểu đồ thanh (`primary-600`, âm `red-700`) hoặc đường theo tháng (SVG 330×110) |
| `empty-state` | `title`, `icon`; slot `actions` | 3.8 |
| `spinner` / `loading` | — | `.sp-spinner` 1em; `loading` `role=status` «Đang tải…» |
| `detail-grid` | slot `<dt><dd>` | `grid sm:grid-cols-2 gap-4 text-sm`, dt `gray-600`, dd `font-medium` |
| `attachment-panel` | `files`, `rules`, `canUpload`, `canDownload`, `uploadUrl` | thẻ «Tệp đính kèm» + form tải trong `<details>` |
| `staff-picker` | `name`, `label`, `purpose`, `selected`, `lookup`, `multiple`, `allowSelf` | combobox tìm nhân sự + chip |

### 3.2 Badge và statusbar

`badge`: `inline-flex gap-1 px-2 py-0.5 text-xs font-medium`; mặc định `rounded-full whitespace-nowrap`; `wrap` → `rounded-lg text-left` (nhãn dài xuống dòng được). `color=null` → truyền lớp từ `Enum::badgeClass()`.

| Nghiệp vụ (enum) | Trạng thái → nhãn → màu (lớp enum 100/800, xem 1.2) |
|---|---|
| Hồ sơ `FlowStatus` | `cho_thanh_toan` Chờ thanh toán → amber · `cho_luong_khac` Chờ luồng khác → purple · `dang_thuc_hien` Đang thực hiện → blue · `hoan_thanh` Hoàn thành → emerald · `huy` Đã huỷ → xám |
| Bước việc `StepStatus` | `cho_toi_luot` Chưa tới lượt → xám · `cho_phan_cong` Chờ phân công → amber · `dang_lam` Đang làm → blue · `cho_khach` Chờ khách, `cho_co_quan` Chờ cơ quan → purple · `xong` Xong → emerald · `bo_qua` Bỏ qua → xám, gạch ngang |
| Báo giá `QuoteStatus` | `da_gui` Đã lập → blue · `da_chot_mot_phan` Chốt một phần → amber · `da_chot` Đã chốt → emerald · `huy` Đã huỷ → xám |
| Công nợ `ReceivableStatus` | `mo` Chưa thu → amber · `da_thu` Đã thu → emerald · `huy` Đã huỷ → xám |
| Mốc `MilestoneStatus` | `cho` Chưa qua → amber · `da_qua` Đã qua → emerald · `huy` → xám |
| Nhánh chặn `BranchStatus` | `mo` Đang mở → **red** · `dong` Đã đóng → emerald · `huy` → xám |
| Duyệt `ApprovalStatus` | Chờ duyệt → amber · Đã duyệt → emerald · Từ chối → red · Đã rút → xám |
| Gửi tài liệu `DocumentSendStatus` | Đã gửi → emerald · Lỗi → red |
| Bàn giao `DeliveryState` (badge trên smart button) | `mot_phan` Đã bàn giao một phần → `amber` · `da_ban_giao` Đã bàn giao, chờ nghiệm thu → `blue` · `da_nghiem_thu` Đã nghiệm thu → `green` · `can_xu_ly` Khách từ chối, cần xử lý → `red` · `chua_ban_giao` Chưa bàn giao → gray |
| Hợp đồng `ContractStatus` | `nhap` Nháp (tone `neutral`) · `cho_ky` Chờ ký (`attention`) · `hieu_luc` Hiệu lực (`success`) · `huy` Đã huỷ (`muted`) — **ánh xạ tone → màu chưa xác định trong mã** (không view nào dịch `tone()`) |
| Chi phí `ExpenseStatus`, Tiền ra `CashOutState` | cũng chỉ có `tone()` → màu chưa xác định trong mã |
| Cơ hội `OpportunityStage::color()` | Mới `blue` · Đủ điều kiện `purple` · Đề xuất `yellow` · Thắng `green` · Mất `red` |
| Lịch làm việc (`schedule/_detail`) | `mo` → `primary` · `xong` → `green` · `huy` → `gray`; thêm `red` «Quá hạn», xám «Riêng tư» |

`statusbar` (`data-ui-statusbar`): `<ol aria-label="Vòng đời">` viên `rounded-full border px-3 py-1.5 text-sm`; bước hiện tại `aria-current="step"` `border-primary-300 bg-primary-50 font-semibold text-primary-800`; khác `border-gray-200 text-gray-600`. Có `terminal` → một viên `bg-gray-100 text-gray-800 font-semibold` thay cả dãy.

### 3.3 Hộp thoại xác nhận quan trọng (`critical-dialog.blade.php`, `resources/js/critical-confirmation.js`)

| Khía cạnh | Thực tế |
|---|---|
| Markup | `<dialog id="{id}-dialog" x-ref="criticalDialog" aria-labelledby="{id}-title" aria-describedby="{id}-description">`; `h2` `text-base font-semibold`; thân `mt-3 space-y-3`; chân `border-t pt-4`: **«Quay lại kiểm tra»** (`secondary`, `x-ref=cancelCritical`, focus khi mở) + nút **`danger`** mang `confirmLabel` |
| Kích thước | `w-[calc(100%-2rem)] max-w-lg max-h-[calc(100dvh-2rem)]` cuộn, `rounded-xl shadow-xl p-4 sm:p-6 whitespace-normal text-start text-sm`; `backdrop:bg-gray-900/60` |
| Vị trí | **bên trong `<form>`** của thao tác; form không `onsubmit`, `method=POST` + `_method` (test `HopThoaiXacNhanTest`) |
| API Alpine `criticalConfirmation(fields)` | `review(e)`: chặn submit, gom input `checked` → `summary[name]=dataset.confirmLabel`, nhớ `e.submitter`, `showModal()`; `confirm()`: đóng, `confirmed=true`, `form.requestSubmit(submitter)`; `restoreFocus()` trả focus về nút gửi khi `@close` |
| `data-*` | `data-confirm-label` trên radio/checkbox; `trap-focus` → `@keydown.tab="$trapDialogTab"`; `@keydown.escape.stop` |
| Biến thể máy chủ | `partials/critical-confirmation.blade.php`: cấp quyền quan trọng → gửi lần 1, máy chủ trả `session('critical_confirmation')`, trang tự mở «Xác nhận cấp quyền quan trọng» liệt kê quyền + số tài khoản ảnh hưởng, «Xác nhận và lưu» bật `fieldset hidden` rồi gửi lần 2 |
| **Luật thay `window.confirm`** | `tests/Feature/Erp21/KhongConConfirmCuGuardTest.php` cấm `return confirm(` trong Blade và `window.confirm(` trong JS (trừ `critical-confirmation.js`). 49 view dùng component; người không có quyền **không thấy cả form lẫn dialog**. Trong `<td>` vẫn `whitespace-normal text-start` (`HopThoaiTrongBangTest`) |

Nhãn thật: «Xác nhận xóa bộ lọc đã lưu»/«Xóa»; «Xóa khóa API»/«Xóa khóa».

### 3.4 Smart buttons (`smart-buttons.blade.php`, `app/Services/Reporting/SmartRelation.php`, `app/Services/CaseFile/CaseRelations.php`, `app/Services/Crm/CrmRelations.php`)

Mỗi nút: `{key, label, visible_count, hidden_count|null, url|null, can_open, status?, status_label?}`; ngoài phạm vi chỉ hiện **số**, không mã/tiền.

| Phần | Thực tế |
|---|---|
| Khung | `flex flex-wrap items-start gap-3` (`compact` → `gap-2`) |
| Có `url` | `button secondary sm` + icon: «{label}: **{count}**» (`tabular-nums`), `aria-label="{label}: {count}, mở danh sách"` |
| Không `url` | viên `min-h-8 rounded-full px-3 text-xs` + icon `size-4`; `0` → `bg-gray-50 text-gray-500` title «Chưa có bản ghi»; >0 → `bg-gray-100 text-gray-700` title «Bạn không có quyền mở danh sách này» |
| Badge / ngoài phạm vi | `badge wrap` theo `status` (3.2); chữ `text-xs gray-600` «và {n} ngoài phạm vi của bạn» |
| Icon theo `key` | `bao_gia` document-text · `hop_dong` clipboard-document-list · `cong_no` credit-card · `tai_lieu` paper-clip · `cong_viec` check-circle · `ban_giao` arrows-right-left · `co_hoi` funnel · `hoat_dong` clipboard-document-list · `ho_so` folder · khác rectangle-stack |
| Đích ở hồ sơ | Báo giá → `quote.show`; Hợp đồng (0/1) → `contract.show`; Công nợ → `payment.index?q={mã}` (+`visible_amount`); Tài liệu → `?tab=tai-lieu`; Công việc (bước chưa xong) → `#luong`; Bàn giao → danh sách bàn giao lọc theo hồ sơ + trạng thái |
| Dùng ở | `case/show` (`compact`, `data-case-relations`), `customer/show` (`data-crm-relations`), `crm/opportunity/show` |

### 3.5 Control Panel danh sách

**`list-controls`** (`data-list-controls`; tài nguyên báo cáo có `$list`), thứ tự: (1) `nav aria-label="Góc nhìn"` nút chế độ xem `?che_do=` (hiện tại `primary`); (2) form GET: ô **Tìm kiếm** `q` + «Áp dụng» + «Xóa bộ lọc» (ghost); (3) `<details>` **«Bộ lọc và sắp xếp»** (mở sẵn khi có `loc[]`): lưới `sm:2 lg:3` cột — bộ lọc có `options` → `fieldset` checkbox cuộn `max-h-40` gửi `loc[key]=a,b`; loại `customer` → ô tìm khách + chip; loại `staff` → `staff-picker`; còn lại ô text «Nhập mã, cách nhau bằng dấu phẩy…»; thêm select **Trường ngày** (`ngay`), **Từ ngày/Đến ngày** (`tu`, `den`), **Sắp xếp** (`sap_xep`, mỗi trường tăng/«(giảm dần)» với tiền tố `-`); «Áp dụng bộ lọc»; (4) alert «Đã bỏ qua bộ lọc không hợp lệ.»; (5) «{scope_label} · {total} bản ghi · ngày xét dd/mm/yyyy» + «Xuất Excel»/«Xuất CSV» (`?dinh_dang=`) khi `can.export`.

**`simple-list-controls`** (danh mục; `form[data-list-search]`, lớp `.module-filters`): Tìm kiếm + select **Số dòng mỗi trang** `25/50/100` (`so_dong`) + «Áp dụng» + «Xóa bộ lọc». `DanhMucControlPanelTest` chốt: «51 mẫu văn bản khớp»; danh mục trống «Chưa có mẫu nào.» khác lọc trống «Không có mẫu nào khớp «khong-co».»; link trang kế giữ `q`, `so_dong`, thêm `trang=2`.

**`saved-views`** (`data-saved-views`; Alpine `savedViews()` trong `resources/js/crm-list.js`, API `saved-view.index`): `<details>` **«Bộ lọc đã lưu»** tải khi mở; mỗi dòng: tên (link), «Mặc định», tên người chia sẻ, nút ghost sm «Đổi tên» / «Đặt mặc định» / «Chia sẻ»↔«Thôi chia sẻ» (`visibility=rieng`) / «Xóa» (`danger-outline`, qua critical-dialog). Form: «Tên bộ lọc» (≤100) + «Lưu bộ lọc hiện tại» / «Lưu tên» / «Hủy sửa». Mở view đã lưu bằng `?xem={id}`. «Nhóm» (group-by) kiểu Odoo chỉ có ở `pivot` (chọn chiều hàng/cột), **không có trong list-controls**.

### 3.6 Kanban và calendar

`kanban` chỉ là khung cuộn ngang; trang Kanban thật xem 5.3. `calendar` (lịch CRM, `data-ui-calendar`): header «dd/mm/yyyy – dd/mm/yyyy» + «Tháng trước»/«Tháng sau» (`?che_do=lich&tu&den`); dòng «…Tối đa 500 sự kiện mỗi nguồn.»; ≥ `md` lưới 7 cột (Thứ hai → Chủ nhật, kẻ ô bằng nền `gray-200` 1 px, ô `min-h-28`, ngoài kỳ `bg-gray-50`), < `md` danh sách ngày có sự kiện. Sự kiện `rounded border px-2 py-1.5 text-xs`: quá hạn `red-200/50/800`; đã xong `gray-200/50/700`; cả ngày `primary-200/50/900`; có giờ `border-gray-200 text-gray-900`; dòng đầu «Dự kiến chốt» | «Cả ngày» | «HH:mm–HH:mm» · «Quá hạn» · «Đã xong». Thiếu giờ kết thúc → +30 phút.

### 3.7 KPI: `stat`, `report-value`

`stat`: `rounded-xl border border-gray-200 p-5`; nhãn `text-sm gray-500`; giá trị `mt-2 text-2xl font-semibold tracking-tight tabular-nums`, `tone` amber/green/red (1.2); dòng «{scopeLabel} · Ngày xét dd/mm/yyyy» `text-xs gray-600`; slot chú thích `text-xs gray-500`; có `href`/`drillUrl` và `canOpen≠false` → cả ô là `<a>` (hover viền đậm, `shadow-sm`). `report-value`: null → «—»; `vnd` → `<x-ui.money>`; `ty_le` → `Number::format(maxPrecision 2, vi_VN)` + «%»; khác → số nguyên vi_VN; có `href` → link gạch chân.

### 3.8 Empty state và page header

`empty-state`: cột giữa `px-6 py-10`; vòng `size-11 bg-gray-100` + icon `size-5.5 gray-400` (mặc định `inbox`); tiêu đề `text-sm font-medium gray-900`; mô tả `max-w-sm text-sm gray-500`; slot `actions`; dùng được trong `<td colspan>`. `page-header`: `mb-6 flex-col gap-4 sm:flex-row sm:items-end sm:justify-between`; breadcrumbs `text-sm gray-500` cách «/»; `h1 text-xl font-semibold tracking-tight gray-900`; mô tả `text-sm gray-500`; actions `flex-wrap gap-2` (xuống dưới trên điện thoại).

## 4. Bộ icon (`resources/views/components/ui/icon.blade.php`)

SVG `viewBox 0 0 24 24`, `fill=none stroke=currentColor stroke-width=1.5`, mặc định `size-5`. Tên lạ → **ném `InvalidArgumentException`**, nên mọi tên trong view đều nằm trong bảng. Nguồn: chú thích ghi «Heroicons outline, chép path từ heroicons.com»; không có gói npm → **phiên bản chưa xác định trong mã** (kiểu 24 px nét 1.5 = Heroicons **v2 Outline**). 44 tên: `arrow-left`, `arrow-right-on-rectangle`, `arrow-up-tray`, `arrow-uturn-left`, `arrows-right-left`, `banknotes`, `bars-3`, `bell`, `bell-slash`, `chart-bar`, `chat-bubble-left-right`, `check-circle`, `chevron-down`, `chevron-right`, `clipboard-document-list`, `credit-card`, `cube`, `currency-dollar`, `document-plus`, `document-text`, `exclamation-circle`, `exclamation-triangle`, `folder`, `funnel`, `home`, `inbox`, `information-circle`, `key`, `magnifying-glass`, `paper-airplane`, `paper-clip`, `pencil-square`, `plus`, `presentation-chart-line`, `receipt-percent`, `rectangle-stack`, `sparkles`, `squares-2x2`, `trash`, `user`, `user-group`, `wallet`, `x-circle`, `x-mark`. Kanban còn dùng emoji «🚩 chặn».

## 5. Mẫu màn hình theo loại

### 5.1 Danh sách (`case/index.blade.php`, `work/index.blade.php`)

`div.module-page` → `page-header` (tiêu đề, mô tả, actions) → **thẻ lọc** `card mb-6` (`section-heading` «Tìm hồ sơ»; form `.module-filters` lưới `minmax(220px,2fr) minmax(180px,1fr) auto`, < 640 px một cột; ô Tìm kiếm, select «Mọi trạng thái», select phụ, `<details>` lọc mở rộng `.module-filter-extra` chiếm cả hàng; «Lọc» + «Xoá lọc» ghost khi đang lọc) → **thẻ kết quả** `card :padding=false` (`.module-list-header` `18px 20px` + «Tiêu đề (N)») → `table :bordered=false` (th `#64748b`, td `py-14px`; dòng quá hạn `bg-red-50/60`) → `pager` → trống: `empty-state` trong `td colspan`. Tài nguyên báo cáo thay thẻ lọc bằng `list-controls` + `saved-views`.

### 5.2 Chi tiết hồ sơ `/ho-so/{case}` (`case/show.blade.php`, `case/_*.blade.php`)

| # | Khu | Nội dung |
|---|---|---|
| 1 | `page-header` | breadcrumbs «Hồ sơ / Chi tiết hồ sơ»; **tiêu đề = mã hồ sơ**; mô tả: link tên khách · «Chốt từ báo giá {mã}» (không có quyền: «Chốt từ một báo giá») · «chốt dd/mm/yyyy» · badge `blue` «định kỳ {chu kỳ}»; actions «Trao đổi» (chat), «Báo giá {mã}», «Báo giá mới» (`plus`) |
| 2 | Smart buttons | `compact mb-6`: Báo giá, Hợp đồng, Công nợ, Tài liệu, Công việc (→`#luong`), Bàn giao (+badge) |
| 3 | Bàn giao | `_delivery-contract`, `_delivery-panel` |
| 4 | Cảnh báo | hộp amber «Cảnh báo khi kiểm tra hồ sơ:»; hộp đỏ lỗi form |
| 5 | **Luồng `#luong`** (`_flow`) | `section.scroll-mt-20 rounded-xl border-brand-200 p-6`; lớp `.workflow-detail` (CSS riêng trong `app.css`: chữ 15 px, nhấn teal `#087c83`, kẻ `#dce3e8`): `.workflow-tabs` gạch dưới 2 px → lưới 3 cột `210px | 1fr | 300–340px` = thư viện thẻ (sticky `top:72px`, thu còn 56 px) · dòng thời gian bước (chấm 14 px: đang làm `#2563eb`, xong `#16885e`, chờ khách `#dc7d17`, chờ cơ quan `#7c3aed`; thẻ bước `#f9fbfc`, chọn viền `#32a3a6`; nhánh chặn kẻ cam `#d88a35`) · inspector (sticky, cuộn riêng); kéo-thả `flow-board.js` |
| 6 | Kỳ/đợt | `_periods` |
| 7 | Dòng dịch vụ | bảng Dịch vụ · ĐVT · SL · Đơn giá (đ) · Thuế, `thead bg-brand-100 uppercase text-xs` |
| 8 | **Công nợ `#khoan-phai-thu`** (`_receivables`) | `h3 uppercase text-sm brand-700` «Khoản phải thu»; «{đã thu} / {tổng}» (đã thu `emerald-700`), còn nợ, «Ghi thu» mở tab Đã thu; mỗi dòng một đợt kèm mã chuyển khoản/QR, đặt hạn |
| 9 | Cột phải | `xl:sticky xl:top-20 xl:max-h-[calc(100vh-6rem)] xl:overflow-y-auto`: «Tổng hợp theo từng loại thuế suất», người giới thiệu, thẻ «Tệp và giao dịch» (số mở thẳng tab) |
| 10 | Tab (`_files`) | «Bộ hồ sơ (n) · Tài liệu (n) · Phiếu đề nghị (n) · Đã thu (n) · Hóa đơn (n)» (`?tab=bo-ho-so|tai-lieu|phieu|da-thu|hoa-don`), mỗi tab một bảng phân trang; tab chứa form lỗi tự mở |

### 5.3 Kanban công việc (`work/kanban.blade.php`, `work/partials/tabs.blade.php`)

Dải tab 4 màn công việc («Việc của tôi», «Cần chú ý» + đếm đỏ, «Đề nghị duyệt», «Kanban»): `border-b-2`, chọn `border-brand-800 text-brand-800`. Trang: `page-header` «Kanban theo phòng ban»; form **Phòng ban** + «Xem»; vùng `role=region` cuộn ngang `gap-4`; **cột `w-72` = 288 px** `rounded-xl border-brand-200 bg-brand-50 p-3`, tiêu đề bước `text-xs uppercase` + chip đếm; thân `max-h-[max(20rem,calc(100vh-18rem))] overflow-y-auto`; **thẻ = `<a>`** (không kéo thả) `rounded-lg border p-3 text-sm shadow-sm`: mã hồ sơ `font-mono text-xs` + «🚩 chặn» + badge trạng thái bước / tên khách `line-clamp-2 font-medium` / tên luồng / «{người} · {hạn} · quá hạn (đỏ) · đang nhờ (tím) · chặn bởi: …»; viền đỏ khi chặn/quá hạn. Trống: «Phòng này chưa có bước nào đang tới lượt.»

### 5.4 Lịch làm việc (`schedule/*.blade.php`, `resources/js/schedule-page.js`, `schedule-calendar.js`, `resources/css/schedule.css`)

| Khối | Nội dung |
|---|---|
| Header | breadcrumbs «Công việc»; «Lịch làm việc» — «Giờ Việt Nam (GMT+7)» |
| Thanh điều khiển (card) | «Hôm nay» · ‹ › · nhãn kỳ («dd/mm/yyyy – dd/mm/yyyy» / «Tháng M/YYYY») · select **Của tôi / Cả nhóm / từng người** · nút **Ngày / Tuần / Tháng / Danh sách** (`aria-pressed` → `bg-primary-50 text-primary-700`) · «Khoảng ngày tùy chọn» (`funnel`) · «Nguồn lịch» (< 1030 px) |
| Cột trái 13 rem (≥ 1030 px) | «**Tạo lịch / Giao việc**» (primary full width) · lịch nhỏ (T2…CN; kỳ `bg-primary-50`, hôm nay `ring-primary-500`) · **Nguồn lịch** checkbox + «Chọn tất cả / Bỏ chọn» |
| Ngày/Tuần | khung `max-h-[min(68vh,46rem)]` cuộn; `.schedule-board` cột giờ `3.25rem` + N cột ngày `minmax(7rem,1fr)`; **56 px/giờ** (`--schedule-hour`, `hourHeight`); hàng đầu dính («GMT+7», thứ, ngày, hàng «Mốc ngày» cho mục cả ngày); cột giờ dính trái; hôm nay `bg-primary-50`, cuối tuần `bg-gray-50`; bấm ô trống → editor đúng ngày-giờ; sự kiện `absolute` xếp làn; **vạch hiện tại `border-red-500`** |
| Tháng | 7 cột `min-w-[36rem]` cuộn ngang; ô `min-h-24`; số ngày `size-7` tròn; tối đa 3 mục + «+N mục» |
| Danh sách | thẻ theo ngày «Thứ 2 · dd/mm/yyyy»; mục = chấm màu + tiêu đề + «nguồn · người» + «Quá hạn»; trống → «Không có mục nào trong khoảng này» |
| Mục (`_calendar-entry`) | `.schedule-event rounded text-xs font-medium`, viền trái 3 px màu nguồn; bị che quyền → «Bận» |
| **Tông theo nguồn** (`data-schedule-tone`) | `lich` Lịch làm việc → primary-600/50/800 · `hoat_dong` Hoạt động CRM → teal `#0d9488 / #f0fdfa / #115e59` · `buoc` Công việc hồ sơ → violet `#7c3aed / #f5f3ff / #5b21b6` · `viec_con` Việc con thẻ phát sinh → fuchsia `#c026d3 / #fdf4ff / #86198f` · `han_thu` Hạn thanh toán → amber `#d97706 / #fffbeb / #78350f` · `ban_giao` Bàn giao hồ sơ → sky `#0284c7 / #f0f9ff / #075985` · `hop_dong` Hợp đồng hết hạn → slate `#64748b / #f1f5f9 / #1e293b` · `busy` → gray-400/100/700 |
| Chi tiết / editor | `page-header` tiêu đề mục, «{Việc/Họp/Công tác/Khác} · Giờ Việt Nam», badge trạng thái/Quá hạn/Riêng tư, lưới `lg:2`; editor chọn loại, chế độ `time` (có giờ) / `due` (chỉ hạn); giao «Việc» cho người khác → chỉ còn hạn |
| Di động | < 640 px không có `kieu` → tự về **Ngày**; < 1030 px cột lọc thành drawer `w-72` + nền `gray-900/50`, bẫy Tab |

### 5.5 Trang chủ (`dashboard.blade.php`, `dashboard/_*.blade.php`)

1. `page-header` «Xin chào, {tên}»; mô tả link đỏ «{n} việc cần chú ý chưa xem» / «Không có việc nào chưa xem.»; action «Tạo báo giá» nếu vào được Kinh doanh.
2. Hộp «Việc được giao cho tôi»: «{mã hồ sơ} · {bước}».
3. Có `$dashboard`: `_period` (kỳ `ky`, `tu`, `den`, `so_sanh`) → **khối D1…D7** (`_blocks`): `section` với `h2 text-lg font-semibold`, dòng phạm vi, nút link `secondary sm`, alert warning nếu lỗi, lưới KPI `sm:2 lg:3 2xl:4` các `stat` (`_kpi`: giá trị + đơn vị, dòng phụ, «Trong kỳ …»/«Tại thời điểm dd/mm/yyyy», thuế, «Kỳ trước … · giá trị», «Thay đổi ± … (±x%)», tỷ lệ tính «điểm phần trăm»). D1 thêm stat «Đang làm» và thẻ **«Lịch hôm nay»** («Đang và sắp diễn ra» / «Mốc ngày», chấm màu nguồn, chân «Mở lịch đầy đủ»); D5 → khối sếp / giám sát / cảnh báo đội; D7 → stat «Số dư chưa cấn trừ» (`green`). Rồi `_recent-cases`.
4. Không có `$dashboard`: lưới `sm:2 lg:4` stat «Còn phải thu» (`amber`, «{n} hồ sơ còn nợ»), «Khách trả trước» (`green`), «Việc của tôi» («đang làm · n chịu trách nhiệm · n quá hạn · n lời nhờ»), khối sếp → `_work-supervision` → lưới `2xl:2` `_team-alerts` + `_recent-cases`.
5. Khối tiến độ `.progress-board` (`_progress`): 3 ô giai đoạn (chấm: chuẩn bị `#8093a6`, sắp mở `#bb831e`, nhấn `#087d83`), chip lọc, form lọc, dòng 4 cột; mốc 850/560 px trong `app.css`.

### 5.6 Cài đặt AI (`settings/ai.blade.php`, `settings/ai/*`, `resources/js/ai-settings.js`; route `ai.settings.show` = `/cai-dat/he-thong/tro-ly-ai`, admin)

`page-header` «Cài đặt AI» → 4 thẻ: **Kết nối** (h3 «Khóa API» + badge `green` «Đã đặt» / xám «Chưa đặt»; ô password «Khóa API mới» + lưu; `danger-outline` xóa qua critical-dialog «Xóa khóa API»/«Xóa khóa»; «Thử kết nối») → **Chi phí** («Trần tháng công ty (USD)», «Lượt mỗi người mỗi ngày», «Lưu giới hạn»/«Đang lưu…»; mức dùng: `binh_thuong` «Trong giới hạn», `canh_bao` «Gần chạm trần», `chi_viec_thiet_yeu` «Chỉ còn tính năng thiết yếu», `het_tran` «Đã chạm trần») → **Tính năng** (mỗi tính năng: bật/tắt, badge `amber` «Khóa ở máy chủ», select «Mô hình», «Độ kỹ» low/medium/high = Thấp/Vừa/Cao, lưu) → **Gợi ý**. Có thêm phần người dùng (`loadUsers`) trong `settings/ai/` — bố cục chi tiết chưa đọc trong lần này.

## 6. Responsive

Breakpoint mặc định Tailwind 4: `sm` 640, `md` 768, `lg` 1024, `xl` 1280, `2xl` 1536 px (không khai báo riêng). Mốc tuỳ biến: `min-[1030px]`/`max-[1029px]` (lịch), `max-[360px]` (một select ở `cashout/_allocate-form`), CSS thường 767/1100 (chi tiết luồng), 850/560 (trang chủ), 639/640 (bộ lọc).

| Màn | Hành vi theo mã |
|---|---|
| **390 × 844** (< `sm`) | topbar 56 px, launcher chỉ icon, tên tài khoản ẩn (< `md`), bảng launcher phủ ngang; sidebar = ngăn kéo 256 px + nền mờ; nội dung `px-4 py-6` (+`pb-20` khi có nút chat); `page-header` xếp dọc; lưới stat 1 cột; `.module-filters` 1 cột, nút giãn hết hàng; bảng cuộn ngang trong thẻ (`relative overflow-x-auto` để không kéo rộng trang); badge `wrap` xuống dòng; Kanban cuộn ngang cột 288 px; chi tiết luồng (≤ 767): `#luong` đệm 16 px, một cột, **ẩn thư viện thẻ**, inspector thành **bottom sheet** (`fixed`, `max-height min(80dvh, viewport)`, bo trên 16 px, `z-61`, bù bàn phím qua `visualViewport`); lịch tự về Ngày, cột lọc thành drawer; chat toàn màn; dialog `w-[calc(100%-2rem)]`; progress board 1 cột (≤ 560); bộ lọc khách gập có nút mở (≤ 639) |
| **320 × 700** | không có luật riêng cho 320 ngoài `max-[360px]:max-w-48` của một select tiền ra; theo luật < 640 ở trên. Ngăn kéo 256 px còn 64 px nền mờ. Cao 700: cột phải chỉ sticky từ `xl` nên không ảnh hưởng; Kanban `max-h` = 320 px; lịch `max-h` = 476 px |
| 640–1023 | vẫn ngăn kéo; launcher `w-96`; lịch CRM lưới 7 cột từ `md`; ngăn chat 380 px đẩy nội dung |
| ≥ 1024 | sidebar 240/64 px; cột phải hồ sơ dính từ `xl`; chi tiết luồng ≤ 1100 còn 2 cột (170 px + 1fr), inspector xuống dưới |

**Mốc dính** (`tests/Feature/PageHeightBoundsTest.php`): topbar `fixed` 56 px → mọi `sticky` phải `top-20` (80 px) trở lên, cấm `top-4`; ngoại lệ `thead sticky top-0` trong khung cuộn riêng. Thực tế: `xl:sticky xl:top-20 xl:max-h-[calc(100vh-6rem)]` (cột phải hồ sơ, báo giá, 4 chỗ), `lg:sticky lg:top-20` (thẻ Thông tin người liên hệ, 2), `sticky top-20` (1), `sticky top-0` trong khung cuộn (2); `.workflow-library/.workflow-inspector { sticky; top: 72px }` (≥ 72); neo `scroll-mt-20` ở `#luong`, `#khoan-phai-thu`; lưới lịch dính hàng đầu/cột giờ bên trong khung của nó; `.sp-progress` `fixed top 0` cao 3 px `z-9999`. Thứ tự z: topbar 50, sidebar 40 (lg 20), nền mờ 30, dropdown/modal 50, chat 55–60, sheet inspector 61, picker chat 70.

Trong `tests/` **không có** kiểm thử Chromium cho Erp21; các test Erp21 là Pest đọc HTML/CSS (`PageHeightBoundsTest`, `HopThoaiXacNhanTest`, `KhongConConfirmCuGuardTest`, `DanhMucControlPanelTest`, `TrangLoiTest`, `WorkflowUxTest`, `ReportDateHintsTest`); Chromium chỉ dùng cho PDF báo giá (`QuoteA4PdfTest`).

## 7. Chuỗi UI chuẩn

### 7.1 Trạng thái nghiệp vụ

Nhãn + màu: bảng 3.2. Thêm nhãn không màu: `DeliveryStatus` Đã bàn giao / Đã nghiệm thu / Khách từ chối / Đã huỷ; `ActivityStatus` Đang mở / Đã xong / Đã hủy; `CashOutState` Chưa phân loại / Phân loại một phần / Đã phân loại; `ExpenseStatus` Bản nháp / Chờ duyệt / Đã duyệt / Bị từ chối / Đã hủy; `ScheduleKind` Việc / Họp / Công tác / Khác. Chính tả lẫn «huỷ» (Flow, Quote, Receivable…) và «hủy» (Activity, Expense, Schedule) — app giữ đúng từng enum.

Chuỗi khác: chuông «Cần chú ý ({n} chưa xem)»; «Tin nhắn (Ctrl+/)»; pager «Hiện a–b trong n», «‹ Trước», «Sau ›», `aria-label="Chuyển trang"`; «Xóa bộ lọc», «Áp dụng», «Áp dụng bộ lọc», «Bộ lọc và sắp xếp», «Bộ lọc đã lưu», «Lưu bộ lọc hiện tại»; trống «Chưa có …» vs lọc trống «Không có … nào khớp «…»»; lỗi form «Chưa lưu được — vui lòng kiểm tra lại:» (`layouts/partials/form-errors.blade.php`); trang lỗi «Lỗi {mã}», «Về Trang chủ», «Quay lại», «Không tìm thấy trang», «Hệ thống gặp sự cố» (`TrangLoiTest`); «Đang xử lý…», «Đang tải…».

### 7.2 Tiền (`app/Support/Money.php` ↔ `resources/js/money.js`, bộ ca chung `tests/fixtures/money-cases.json`)

| Hàm | Kết quả |
|---|---|
| `Money::format` / `formatVnd` | `1500000` → `1.500.000`: chấm ngăn nghìn, **không số lẻ**, làm tròn nửa-ra-xa-0; âm dùng **«−» U+2212** (`−1.500.000`); không có `-0`; null → `0` |
| `Money::withUnit` / `{unit:true}` / `@vnd` / `<x-ui.money>` | `1.500.000 đ` (đơn vị `đ`, **một dấu cách**, không ngắt dòng) |
| `Money::signed` / `{signed:true}` | `+1.500.000`, `−1.500.000`, `0` |
| `Money::input` / `inputText` | điền vào ô: `1.500.000`; âm gạch nối `-1.500.000`; rỗng khi null |
| `Money::parse` / `parseVnd` | nhận `1500000`, `1.500.000`, `1,500,000`, `1 500 000`, `1.500.000 đ`, `1.500.000,00`; **từ chối** `1.5`, `1.500,5`, `1.500,000`, > 15 chữ số → null |
| Mặt nạ gõ `maskMoney` | bỏ ký tự không số, chèn chấm, bỏ 0 đầu; lỗi «Số tiền tối thiểu/tối đa là … đ.» |
| Cột đã ghi «(đ)» | chỉ in số (`:unit="false"`) |
| USD (AI) `formatUsd` | `Intl.NumberFormat('vi-VN', {style:'currency', currency:'USD', maximumFractionDigits:4})` |
| Tỷ lệ | `Number::format(maxPrecision 2, vi_VN)` + «%» |

PDF/Word/Excel không dùng bộ này.

### 7.3 Ngày giờ

| Nơi | Định dạng |
|---|---|
| `<x-ui.date>` | `d/m/Y`; `time` → `d/m/Y H:i` theo `Asia/Ho_Chi_Minh`; rỗng «—» |
| Múi giờ | DB/app UTC; hiển thị theo `config('sunprime.display_timezone')` = `Asia/Ho_Chi_Minh` (`app/Support/BusinessDate.php`); «hôm nay» theo giờ Việt Nam |
| `reportDateLabel` (`report-date-label.js`) | `YYYY-MM-DD` → `dd/mm/yyyy` («Ngày đã chọn: …» dưới ô date) |
| Mặt nạ ô ngày (`field-format.js`) | `20032003` → `20/03/2003` |
| Lịch (`schedule-calendar.js`) | ngày `dd/mm/yyyy`; thứ «Thứ 2 … Thứ 7, Chủ nhật» (lịch CRM «Thứ hai…», lịch nhỏ «T2…CN»); giờ `HH:00` 24 h; «Tháng M/YYYY»; hiện tại = UTC+7 |
| Giờ làm việc (`app/Support/WorkHours.php`) | mặc định 09:00–18:00, trưa 12:00–13:00, nhắc quá hạn 09:00 |
| Cài đặt AI | `Intl.DateTimeFormat('vi-VN', {dateStyle:'short', timeStyle:'short', timeZone:'Asia/Ho_Chi_Minh'})` |

## 8. Gợi ý ánh xạ sang Flutter (Material 3)

| Token web | Giá trị | `ThemeData` |
|---|---|---|
| `primary-600 / 700` | `#2563EB / #1D4ED8` | `colorScheme.primary` (seed `0xFF2563EB`) / hover |
| `primary-50 / 100`, chữ `primary-700` | `#EFF6FF / #DBEAFE`, `#1D4ED8` | `primaryContainer` / `onPrimaryContainer` |
| nền, viền thẻ, kẻ trong thẻ | `#FFFFFF`, `#E5E7EB`, `#F3F4F6` | `surface`, `outlineVariant`, `dividerColor` |
| chữ chính / tiêu đề / phụ | `#1F2937 / #111827 / #6B7280` | `onSurface`, `titleLarge`, `onSurfaceVariant` |
| 5 tông (nền↔chữ, bản badge) | success `#ECFDF5↔#047857`, warning `#FFFBEB↔#92400E`, danger `#FEF2F2↔#B91C1C`, info `#EFF6FF↔#1D4ED8`, neutral `#F3F4F6↔#374151`; bản enum đậm: `#D1FAE5↔#065F46`, `#FEF3C7↔#92400E`, `#FEE2E2↔#991B1B`, `#DBEAFE↔#1E40AF`, purple `#F3E8FF↔#6B21A8` | `ThemeExtension<StatusColors>` |
| bo góc | 8 (nút, ô nhập, mục) · 12 (thẻ, dialog, menu) · pill | `RoundedRectangleBorder` 8/12, `StadiumBorder` |
| chiều cao | topbar 56; nút 32/36/40; giờ lịch 56 | `AppBar toolbarHeight 56`; `minimumSize` |
| cỡ chữ | 10/11/12/14/15/16/18/20/24 | `labelSmall 11`, `bodySmall 12`, `bodyMedium 14`, `titleMedium 16`, `titleLarge 20`, `headlineSmall 24` |
| font / nền mờ | Inter; `#111827` 20–60 % | `GoogleFonts.inter()`; `barrierColor 0x99111827` |

| Web | Widget gợi ý |
|---|---|
| Thanh trên, launcher, chuông | `AppBar`; launcher = `MenuAnchor`/bottom sheet lưới 2 cột; `Badge` đỏ `#DC2626` |
| Sidebar v2 | điện thoại `NavigationDrawer` (nhóm = header `labelSmall` uppercase); tablet `NavigationRail` 64 ↔ 240 px |
| `page-header` / `card` / `section-heading` | `Column(titleLarge, bodySmall, Wrap(actions))`; `Card.outlined` bo 12 không bóng |
| `button` | `FilledButton` / `OutlinedButton` / `TextButton` / `FilledButton` đỏ / `TextButton` xanh |
| `badge`, `statusbar` | `Container` pill `8×2` `labelSmall w500` màu theo 3.2; `Wrap(ChoiceChip)` |
| `alert` | `MaterialBanner` hoặc hộp viền 1 px + icon 20 px |
| `critical-dialog` | `AlertDialog`: `OutlinedButton` «Quay lại kiểm tra» (focus trước) + `FilledButton` đỏ; **không** dùng confirm hệ điều hành; chỉ hiện khi có quyền |
| `smart-buttons` | `Wrap` `OutlinedButton.icon` «Tên: N» (`tabularFigures`); không mở được → `Chip` xám + tooltip |
| Control Panel | `SearchBar` + `FilterChip` chế độ xem + `ExpansionTile` «Bộ lọc và sắp xếp» (checkbox, `DropdownMenu`, `showDateRangePicker`) + `ExpansionTile` «Bộ lọc đã lưu» |
| `table` + `pager` | `DataTable` cuộn ngang hoặc `ListTile` dày; pager hàng «‹ Trước … Sau ›» |
| `tabs` | `TabBar` indicator 2 px `#2563EB`, label `#1D4ED8`, nghỉ `#6B7280` |
| Kanban | `ListView(horizontal)` cột 288 px nền `#F9FAFB`; thẻ `InkWell` → chi tiết hồ sơ |
| Lịch làm việc | lưới giờ tự vẽ 56 px/giờ với vạch đỏ, hoặc `syncfusion_flutter_calendar`/`table_calendar`; `SegmentedButton` Ngày/Tuần/Tháng/Danh sách; màu nguồn 5.4 |
| `stat` | `Card.outlined` padding 20: label `bodySmall`, số `headlineSmall w600 tabular`, tone |
| `empty-state` | `CircleAvatar 44` xám + `Icon 22`, `titleSmall`, `bodySmall`, `Wrap(actions)` |
| `input`/`select`/`money-input` | `TextField(OutlineInputBorder 8, viền #D1D5DB, focus #3B82F6, lỗi #F87171)`, `DropdownMenu`; tiền: `TextInputFormatter` chèn chấm, canh phải, gửi số nguyên |
| `modal` / drawer / bottom sheet | `showDialog` (512/672/896 px) / `Drawer` 288 px / `showModalBottomSheet` bo trên 16 px |
| `date` / `money` | `DateFormat('dd/MM/yyyy', 'vi')`; `formatVnd` tự viết theo 7.2 — **không** dùng `NumberFormat.currency` mặc định (in «₫») |
| Icon | gói `heroicons` (outline, stroke 1.5) hoặc 44 path SVG qua `flutter_svg` |
