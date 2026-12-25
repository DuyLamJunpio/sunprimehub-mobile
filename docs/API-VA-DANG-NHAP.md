# SunPrimeHub ERP — điểm cuối, đăng nhập và yêu cầu backend cho app Mobile (M1)

> Ngày lập: 26/12/2026. Nguồn: checkout chỉ đọc của repo web tại `main` `341e1f38` (Laravel 13, PHP ≥ 8.3) và mã app Flutter trên nhánh hiện tại (`lib/data/hub_repository.dart`, `lib/core/app_config.dart`, `docs/KE-HOACH.md`).
> Phạm vi: mô tả hiện trạng đúng như mã nguồn; phần «đề xuất» (mục 4, 5) là hợp đồng gợi ý để đội web làm, chưa có dòng mã nào. Không chép khoá, mật khẩu hay dữ liệu thật; không đọc `.env` (chỉ `.env.example`).

## 0. Kết luận ngắn

| Câu hỏi | Trả lời | Bằng chứng |
|---|---|---|
| Web có API cho mobile chưa? | **Chưa.** Không có `routes/api.php`, không có Sanctum / Passport / JWT, chỉ có guard `web` (session). | `composer.json`, `config/auth.php`, `routes/` chỉ có `web.php`, `channels.php`, `console.php` |
| Có điểm cuối JSON nào không? | Có, ≈ **95 route** trả JSON nhưng tất cả nằm trong nhóm `auth` của **web**, dùng cookie phiên + CSRF. 17 route mang tiền tố `/api/` là ô tra cứu của form. | `routes/web.php` (485 `Route::`), mục 2 |
| App M0 (WebView) đăng nhập được không? | Được: cookie phiên `Secure`, `HttpOnly`, `SameSite=Lax`, sống 120 phút không hoạt động; WebView giữ cookie là đủ. Đăng xuất phải là **POST** kèm CSRF. | `config/session.php`, `routes/web.php:1137` |
| M1 cần backend làm gì? | (1) Sanctum + `POST /api/v1/dang-nhap`; (2) 4 nhóm endpoint đọc + 2 lệnh ghi (đã đọc / đã đọc hết); (3) bảng `device_tokens` + móc vào `AttentionNotice`. | mục 4, 5 |

---

## 1. Đăng nhập và phiên làm việc

### 1.1 Các đường đăng nhập / đăng xuất

| Method | Đường dẫn | Tên route | Controller@method | Middleware | Ghi chú |
|---|---|---|---|---|---|
| GET | `/dang-nhap` | `login` | `Auth\LoginController@create` | `guest` | Trang Blade; hiện nút «tài khoản chung» khi `SsoSettings::enabled()` |
| POST | `/dang-nhap` | (không tên) | `Auth\LoginController@store` | `guest` + CSRF | Body `email`, `password`, `remember` (nullable boolean). Thành công: `session()->regenerate()`, ghi `users.last_login_at`, audit `auth.login_succeeded`, redirect `intended(route('dashboard'))`. Sai: 302 về `/dang-nhap` kèm lỗi theo trường `email` |
| POST | `/dang-xuat` | `logout` | `Auth\LoginController@destroy` | `auth` + CSRF | Invalidate phiên, regenerate token CSRF, redirect `/dang-nhap`. **Không có GET.** |
| GET | `/dang-nhap/chung` | `sso.redirect` | `Auth\SsoLoginController@redirect` | `guest`, `throttle:sso` (60/phút/IP) | 404 khi `SSO_ENABLED=false` (mặc định) |
| GET | `/dang-nhap/chung/ket-qua` | `sso.callback` | `Auth\SsoLoginController@callback` | `guest`, `throttle:sso` | Redirect URI phải khai với Authentik. Sau khi khớp tài khoản: `Auth::login($user)` rồi mở phiên như đăng nhập mật khẩu |
| GET/PUT | `/doi-mat-khau` | `password.edit` / `password.update` | `Auth\PasswordController` | nhóm `auth` | Bắt buộc khi `users.must_change_password = true` |

Nguồn: `routes/web.php:166-178`, `routes/web.php:1122-1123`, `routes/web.php:1137-1139`, `app/Http/Controllers/Auth/LoginController.php`, `app/Http/Controllers/Auth/SsoLoginController.php`, `app/Http/Requests/Auth/LoginRequest.php`.

### 1.2 Chuỗi middleware của mọi trang đã đăng nhập

`Route::middleware(['auth', 'auth.session', 'account.active', 'password.changed', 'module.access'])` (`routes/web.php:186`):

| Alias | Lớp | Tác dụng với app |
|---|---|---|
| `auth` | framework | Khách → 302 `route('login')` (`bootstrap/app.php` `redirectGuestsTo`). Với `Accept: application/json` → 401 JSON `{"message":"Unauthenticated."}` |
| `auth.session` | `AuthenticateSession` | Đổi / đặt lại mật khẩu → mọi phiên cũ và cookie «ghi nhớ» hết hiệu lực |
| `account.active` | `App\Http\Middleware\EnsureAccountIsActive` | Tài khoản `is_active=false` hoặc nhân sự đã nghỉ → đăng xuất ngay ở request kế tiếp; trả **401 JSON `{message}`** nếu `expectsJson()`, không thì 302 về `/dang-nhap` kèm lỗi. Nguồn luật: `App\Services\Account\AccountAccess` |
| `password.changed` | `EnsurePasswordIsChanged` | `must_change_password` → 302 `/doi-mat-khau` (trừ 3 route `password.edit`, `password.update`, `logout`) |
| `module.access` | `EnsureModuleEnabled` | Vai trò tắt module → 403. Bảng route → module ở `App\Services\Access\ModuleMap`; admin đi thẳng. Route chưa khai trong bảng bị coi là đóng |

Toàn cục cho mọi request web (`bootstrap/app.php`): `trustProxies('*')` (sau Cloudflare / Caddy), `DetectControlCharacters` → `RejectControlCharacters` (từ chối NUL… trong query/body), `RejectMalformedUtf8`, `AddStrictTransportSecurity` (HSTS), `AnnounceDownload` (cookie báo file đã về cho nút tải), `StartSession` thay bằng `StartSessionReadOnlyAware` (route gắn nhãn `session.readonly` không ghi phiên khi không đổi gì — hiện chỉ `GET /tin-nhan/chua-doc`).

### 1.3 Cookie phiên (`config/session.php`)

| Khoá | Giá trị mặc định | Production (suy từ `.env.example` / tài liệu) | Staging (`docker/staging/compose.yaml`) |
|---|---|---|---|
| `driver` | `database` | `database` (bảng `sessions`, CSDL PostgreSQL trên Mac mini) | `database` |
| `lifetime` | 120 phút (không hoạt động) | 120 — **cần xác nhận** `.env` thật | 480 |
| `expire_on_close` | `false` | | |
| `cookie` | `Str::slug(APP_NAME).'-session'` | tên phụ thuộc `APP_NAME` — **cần xác nhận** | `sunprime_staging_session` |
| `secure` | `APP_ENV === 'production'` | `true` → cookie **chỉ gửi qua HTTPS** | `false` (chạy trên `http://127.0.0.1:18300`) |
| `http_only` | `true` | | |
| `same_site` | `lax` | | |
| `domain` | `null` (host-only) | | |
| `encrypt` | `false` (payload ký, không mã hoá) | | |

«Ghi nhớ đăng nhập»: `LoginRequest` nhận `remember` và `Auth::attempt($credentials, remember)`, nhưng `resources/views/auth/login.blade.php` **không có ô ghi nhớ** (grep không thấy `remember`), nên trên web hiện nay cookie `remember_web_*` không được phát. App WebView có thể tự chèn `remember=1` vào form — nên hỏi chủ dự án trước vì nó kéo dài phiên tới mặc định 5 năm của framework.

### 1.4 CSRF, giới hạn tần suất, khoá tài khoản, 2FA

| Hạng mục | Hiện trạng | Nguồn |
|---|---|---|
| CSRF | Bật cho mọi POST/PUT/PATCH/DELETE trong nhóm `web` (kể cả 17 route `/api/*`). Miễn: `webhook/sepay`, `webhook/sepay/ipn`, 6 đường `cron/*`. Token qua `<meta name="csrf-token">` + header `X-CSRF-TOKEN`, hoặc cookie `XSRF-TOKEN` → header `X-XSRF-TOKEN` | `bootstrap/app.php` `validateCsrfTokens(except: [...])`; `routes/web.php:897-905` |
| Giới hạn đăng nhập theo (email, IP) | 8 lần sai / 600 giây, khoá theo `ClientAddress::peer()` (hop sát proxy, không tin `X-Forwarded-For`) | `LoginRequest::MAX_ATTEMPTS`, `DECAY_SECONDS` |
| Khoá theo tài khoản (độc lập IP) | 5 lần sai trong 15 phút → khoá 15 phút; lần khoá kế trong 24h → 30 phút; **trần 30 phút**; đếm cả email không tồn tại; lưu theo băm email. Admin gỡ bằng `PATCH /nhan-su/tai-khoan/{user}/mo-khoa-dang-nhap` hoặc lệnh `sunprime:mo-khoa-dang-nhap` | `app/Services/Auth/LoginThrottle.php` |
| Khoá tài khoản quản trị | `users.is_active` (`PATCH .../khoa`, `.../mo-khoa`), và nhân sự nghỉ việc (`staff.is_active`) | `AccountAccess::denialReason()` |
| Mật khẩu lần đầu | `users.must_change_password` → buộc đổi | `EnsurePasswordIsChanged` |
| 2FA / OTP | **Không có.** Không gói Fortify, không cột TOTP | `composer.json`, `app/Models/User.php` |
| Nhật ký | `auth.login_succeeded`, `auth.login_failed`, `auth.login_locked`, `account.locked/unlocked` kèm địa chỉ peer | `app/Enums/AuditAction.php:179-199` |
| Thông báo khoá | Chỉ gửi cho admin (`App\Services\Auth\RecordLoginLockout`) | ghi chú trong `app/Enums/NoticeType.php` |

### 1.5 Đăng nhập chung (SSO)

Tài liệu: `docs/dang-nhap-chung/KE-HOACH.md`, `docs/dang-nhap-chung/BAN-GIAO.md`. Chuẩn OpenID Connect (Authorization Code + PKCE) qua Laravel Socialite; dịch vụ thật đã dựng tại `https://id.sunprimehub.com` nhưng **hai công tắc còn TẮT** theo BAN-GIAO (19/11/2026). Cấu hình ở `config/services.php` khối `sso` (`SSO_ENABLED`, `SSO_ISSUER`, `SSO_CLIENT_ID`, `SSO_CLIENT_SECRET`, `SSO_LINK_BY_EMAIL`, `SSO_API_URL`, `SSO_API_TOKEN`). Khớp tài khoản: theo `users.sso_subject`, rồi theo email đã xác thực một lần; không tự tạo tài khoản; tài khoản khoá bị từ chối cùng câu như mật khẩu. Kết quả cuối vẫn là **một phiên cookie như đăng nhập mật khẩu** — với app không có gì khác biệt.

### 1.6 Kết luận cho WebView (M0) và cho M1

| Điều kiện | Yêu cầu | Lý do |
|---|---|---|
| Cookie sống | Dùng kho cookie bền của WebView (webview_flutter mặc định bền); **chỉ HTTPS** trên production vì `Secure`; cùng host (`SameSite=Lax`, `domain=null`) | `config/session.php` |
| Hết hạn | Sau 120 phút không hoạt động, mọi request 302 về `/dang-nhap` → app nên bắt URL `/dang-nhap` để hiện màn đăng nhập thay vì trang web lạc | `SESSION_LIFETIME` |
| Bị đăng xuất giữa chừng | Khoá tài khoản, nghỉ việc, admin đặt lại mật khẩu → 302 `/dang-nhap` kèm lỗi; app xoá cookie và trạng thái cục bộ | `account.active`, `auth.session` |
| Đăng xuất | `HubPaths.logout = '/dang-xuat'` **không mở được bằng GET** (405). Cách đúng: gọi form POST có `@csrf` trong trang (nút menu tài khoản), hoặc `WebViewCookieManager.clearCookies()` như hiện tại (`lib/features/shell/hub_web_view.dart:135`) — nhưng phiên phía máy chủ vẫn sống tới hết 120 phút | `routes/web.php:1137` |
| User-Agent | App nối hậu tố `SunPrimeHubMobile/0.1` (`AppEnvironment.userAgentSuffix`). **Backend hiện không đọc UA này ở đâu** (grep `SunPrimeHubMobile` / `User-Agent` trong `app/`, `resources/views` không có kết quả); mọi hành vi riêng cho app phải thêm mới | |
| Deep link | Mọi `data.url` trong thông báo, `urls.*` trong payload lịch, `url` trong danh sách hồ sơ đều là **URL tuyệt đối** sinh bởi `route()`; app so `AppEnvironment.owns(uri)` rồi mở trong WebView. Chưa có App Links / Universal Links khai ở backend (không có `/.well-known/assetlinks.json`) | `ScheduleItemPresenter::toArray()['urls']`, `AttentionNotice::toArray()['url']` |
| Tệp | Đường tải (`/ho-so/{case}/tai-lieu/{document}`, `/de-nghi-thanh-toan/{id}`, `/tin-nhan/tep/{id}`…) trả nhị phân, cần cookie; `HubPaths.isDownload` xét theo đuôi tệp nhưng các route này **không có đuôi** — nên xét theo header `Content-Disposition` hoặc theo tiền tố đường dẫn | `routes/web.php` |

---

## 2. Toàn bộ điểm cuối trả JSON hiện có

Thống kê `routes/web.php`: 188 GET, 197 POST, 44 PUT, 17 PATCH, 26 DELETE, 9 `match`. Không có `routes/api.php`. Dưới đây là mọi route trả JSON (luôn hoặc khi `Accept: application/json` / `X-Requested-With`), **tất cả đều đứng sau chuỗi middleware mục 1.2 trừ nhóm 2.8**. Quyền ghi trong cột «Quyền» là policy/gate mà controller hoặc FormRequest hỏi.

### 2.1 Ô tra cứu `/api/*` (17 route, viết tay trong nhóm `auth`, CSRF vẫn áp dụng)

| Method | Đường dẫn | Tên route | Controller@method | Quyền / throttle | Mục đích | JSON trả về |
|---|---|---|---|---|---|---|
| GET | `/api/khach-hang` | `api.customers.search` | `CustomerLookupController@search` | đăng nhập | Ô chọn khách trong màn báo giá | `{results:[CustomerSearch::payload…]}`; query `q`, `limit` ≤ 100 |
| POST | `/api/khach-hang/kiem-tra-trung` | `api.customers.duplicates` | `CustomerLookupController@phoneDuplicates` | `throttle:customer-duplicate-check` (30/phút) | Dò khách trùng SĐT (POST để số máy không vào query log) | `{results:[…]}` — cần xác nhận trường |
| GET | `/api/khach-hang/{customer}/cong-ty` | `api.customers.companies` | `CustomerLookupController@companies` | đăng nhập | Các công ty của một người | cần xác nhận |
| GET | `/api/nguoi-lien-he` | `api.contacts.search` | `ContactLookupController@search` | `throttle:contact-search` (120/phút) | Tìm người liên hệ | `{results:[…]}` |
| POST | `/api/nguoi-lien-he` | `contact.quick-store` | `ContactLookupController@store` | `StoreContactRequest` | Thêm nhanh người liên hệ | JSON bản ghi mới — cần xác nhận |
| POST | `/api/nguoi-lien-he/kiem-tra-trung` | `api.contacts.duplicates` | `ContactLookupController@duplicates` | `throttle:contact-duplicate-check` | Kiểm trùng theo SĐT / số giấy tờ | `{results:[…]}` |
| GET | `/api/vai-tro-lien-he` | `api.contact-roles.index` | `ContactRoleController@index` | đăng nhập | Danh mục vai trò liên hệ | `{roles:[{id,code,name,description}]}` |
| GET | `/api/crm/nhan-su` | `api.crm.staff.search` | `CrmStaffLookupController` | `throttle:120,1` | Ô chọn nhân sự CRM | query `muc_dich` (bắt buộc, trong `CrmStaffOptions::PURPOSES`), `q`, `limit`; `{results}` |
| GET | `/api/crm/khach-hang/{customer}/lien-he` | `api.crm.customer.contacts` | `CrmCustomerContactController` | `throttle:120,1`; `OpportunityRules` | Người liên hệ còn hiệu lực của khách | `{results}`; 403/422 `{message}` |
| GET | `/api/co-hoi/{opportunity}/bao-gia-gan-duoc` | `crm.opportunity.quote.candidates` | `OpportunityQuoteController@candidates` | `OpportunityPolicy` | Báo giá gắn được vào cơ hội | `{results:[…]}` |
| GET | `/api/hop-dong/pham-vi-ung-vien` | `api.contract.scope-candidates` | `ContractLookupController@scopeCandidates` | `throttle:120,1` | Dòng báo giá làm phạm vi hợp đồng | cần xác nhận |
| GET | `/api/hop-dong/{contract}/nguoi-ky` | `api.contract.signers` | `ContractLookupController@signers` | `throttle:120,1` | Người ký phía khách | `{rows:[…]}` |
| GET | `/api/tai-chinh/tra-cuu` | `api.finance.lookup` | `FinanceLookupController` | `throttle:120,1` | Tra hồ sơ / báo giá / phiếu / chi phí | `{results}`; 422 `{message, errors}` |
| GET | `/api/mau-van-ban/{template}/slots` | `api.template-slots.index` | `TemplateSlotController@index` | `TemplateSlotPolicy` | Ô điền của mẫu văn bản | cần xác nhận |
| PUT | `/api/mau-van-ban/{template}/slots` | `api.template-slots.update` | `TemplateSlotController@update` | `TemplateSlotPolicy` | Gán khoá ô điền | cần xác nhận |
| POST | `/api/truong-can` | `api.fields` | `CaseDocumentGenerationController@fields` | đăng nhập | Trường cần khai khi sinh hồ sơ | `RequiredFieldResolver::forServices()` — cần xác nhận |
| GET | `/api/nganh` | `api.industries` | `CaseDocumentGenerationController@industries` | đăng nhập | Tìm ngành nghề | cần xác nhận |

Cùng loại (JSON, không mang `/api/`): `POST /khach-hang` (`customer.quick-store`), `PUT /khach-hang/{customer}` (`customer.quick-update`), `POST /cong-tac-vien/them-nhanh` (`collaborator.quick-store`, `throttle:collaborator-quick-create` 10/giờ), `PUT /bao-gia/cai-dat/lam-tron` (`quote.setting.rounding` → `{rounding_step,label,message}`).

### 2.2 Trang chủ, hồ sơ, chế độ xem — «hai chế độ» (Blade hoặc JSON theo `Accept`)

| Method | Đường dẫn | Tên route | Controller@method | Quyền | JSON trả về |
|---|---|---|---|---|---|
| GET | `/` | `dashboard` | `DashboardController` | đăng nhập | `{dashboard: DashboardViewModel|null}` (null khi tắt `sunprime.dashboard_blocks`) |
| GET | `/trang-chu/tien-do/{loai}/{id}` | `dashboard.progress.detail` | `DashboardProgressController` | `dashboard.manager` (module `TongQuan`) | chi tiết một mục tiến độ; `loai ∈ luong, dong-bao-gia, ho-so` |
| GET | `/ho-so` | `case.index` | `CaseFileController@index` | `CaseFilePolicy::viewAny`; phạm vi `CaseVisibility::XEM_HO_SO` | `{list:{filters, handler_options, effective, sorts, quick, total, rows:[HoSoResource::toRow…], pager:{current_page,last_page,per_page,total}}}`; query `q`, `trang_thai`, `giao_nhan`, `nhan_su_da_nghi`, `loc[...]`, `sap_xep`, `so_dong`, `trang`, `xem` |
| GET | `/ho-so/{case}` | `case.show` | `CaseFileController@show` | `CaseFilePolicy::view` | `{case:{id,code,url}, contract_block, delivery_panel}` — chỉ hai khối, **không phải toàn bộ hồ sơ** |
| GET/POST/PUT/DELETE | `/che-do-xem…` (7 route) | `saved-view.*` | `SavedViewController` | `SavedViewPolicy` | `{views:[{id,name,resource,view_kind,visibility,is_default,is_mine,owner_name,url,can:{update,delete}}]}` / `{view}` |

Các controller lệnh của CRM, Hợp đồng, Chi phí, Tiền ra, Bàn giao, Đối soát (`app/Http/Controllers/Concerns/RespondsTo*Commands.php`, `CaseDeliveryController`, `ReconcileChannelController@history`, `QuoteReissuePreviewController`) cũng trả JSON khi `expectsJson()`; hình dạng theo từng lệnh — **cần xác nhận** từng cái khi app cần.

### 2.3 Thời gian biểu — `/thoi-gian-bieu*` (JSON khi `Accept: application/json`)

| Method | Đường dẫn | Tên route | Controller@method | Quyền | JSON |
|---|---|---|---|---|---|
| GET | `/thoi-gian-bieu` | `schedule.index` | `ScheduleController@index` | mọi người đăng nhập; tầm nhìn nhân sự quyết trong `SchedulePage` | `{view:{che_do,kieu,tu,den,hom_nay,nguoi}, entries:[…], summary:{tong,qua_han,hom_nay,sap_toi}, truncated, people, assignees, can:{create,assign,view_others,…}, options:{kinds,late_causes,work_hours,sources}, urls:{index,store}}`. Query (`ScheduleIndexRequest`): `che_do ∈ cua_toi,duoi_quyen`; `kieu ∈ ngay,tuan,thang,danh_sach`; `nguoi`; `ngay`; `tu`+`den` (Y-m-d); `kem_huy` |
| POST | `/thoi-gian-bieu/muc` | `schedule.item.store` | `ScheduleItemController@store` | `ScheduleItemPolicy`; `staff_id` khác null | 201 `{status, item}` |
| GET | `/thoi-gian-bieu/muc/{item}` | `schedule.item.show` | `@show` | `ScheduleItemPolicy::view` | `{item: ScheduleItemPresenter::toArray, events:[{kind,at,by,data}]}` |
| PUT | `/thoi-gian-bieu/muc/{item}` | `schedule.item.update` | `@update` | `::update` | `{status,item}`; 422 `errors[trường]` hoặc `errors.muc` |
| POST | `…/{item}/xong` | `schedule.item.complete` | `@complete` | `::complete` | như trên |
| POST | `…/{item}/huy` | `schedule.item.cancel` | `@cancel` | `::cancel` | như trên |
| POST | `…/{item}/doi-nguoi` | `schedule.item.reassign` | `@reassign` | `::reassign` | như trên |

Mỗi phần tử `entries[]` (`App\Services\Schedule\ScheduleCalendar`): `{source ∈ lich,hoat_dong,buoc,viec_con,han_thu,ban_giao,hop_dong, kind, kind_label, title, date, end_date, person:{staff_id,user_id,name}, is_overdue, status, status_label, is_private, masked, read_only, url, item, bucket}`; mục riêng tư của người khác được **che thành `{kind:'ban', title:'Bận', masked:true}`**. Đây đúng là nguồn cho `ScheduleEntry` của app.

### 2.4 Báo cáo

| Method | Đường dẫn | Tên route | Controller | Quyền | JSON |
|---|---|---|---|---|---|
| GET | `/bao-cao/cong-viec/ra-soat-tuan` | `report.workflow.weekly-review` | `WorkflowWeeklyReviewController` | `Gate viewReports` trên `Flow` (`report.view`); trưởng phòng bị khoanh phòng mình | `WeeklyLateReview::build()` + `{schedule: ScheduleLateReview, filters:{department_id, departments:[{id,name}], can_pick_all}}`; query `tu`, `den` (mặc định tuần này, tối đa 92 ngày), `phong_ban` |

### 2.5 Trợ lý AI (chỉ JSON; `AiGateway` kiểm công tắc, quyền `ai.*`, trần chi phí)

| Method | Đường dẫn | Tên route | Controller@method | Throttle | JSON |
|---|---|---|---|---|---|
| POST | `/ho-so/{case}/tro-ly/tom-tat` | `ai.case.summarize` | `Ai\AiCaseController@summarize` | `throttle:20,1,ai-goi` | `{log_id, tom_tat}` |
| POST | `/ho-so/{case}/tro-ly/soan-nhap` | `ai.case.draft` | `@draft` | 20/phút | bản nháp — cần xác nhận |
| POST | `/tro-ly/doc-giay-to` | `ai.document.read` | `Ai\AiDocumentController` | 20/phút | kết quả đọc CCCD; 422 `{message, ly_do}` |
| GET | `/tro-ly/tinh-trang` | `ai.status` | `Ai\AiUsageController@status` | | `{tinh_nang:{…}}` |
| POST | `/tro-ly/luot/{log}/danh-gia` | `ai.log.rate` | `@rate` | | `{log_id, giu}` |
| GET/PUT/DELETE/POST | `/cai-dat/he-thong/tro-ly-ai…` (10 route) | `ai.settings.*`, `ai.cost` | `Ai\AiSettingsController`, `AiUsageController@cost` | `EnsureAdminOrNotFound` (người không phải admin nhận 404) | cấu hình, chi phí tháng — ngoài phạm vi app |

### 2.6 Nhắn tin — `/tin-nhan/*` (JSON; quyền `ConversationPolicy` / `MessagePolicy`)

Tài liệu: `docs/nhan-tin/KE-HOACH.md` (mục 4.2 đường lùi polling, 5 dữ liệu, 6 quyền), `docs/nhan-tin/PHIEN-CHI-DOC-POLLING.md`.

| Method | Đường dẫn | Tên route | Controller@method | JSON |
|---|---|---|---|---|
| GET | `/tin-nhan/chua-doc` | `chat.unread` | `ChatController@unread` (`session.readonly`) | `{total, by_conversation:{id:n}}` — poll 30 giây |
| GET | `/tin-nhan/danh-ba` | `chat.directory` | `@directory` | `{people:[…], departments:[{id,name}]}`; query `q` |
| GET | `/tin-nhan/cuoc` | `chat.conversations` | `@conversations` | `{conversations:[{id,type,title,preview,last_at,last_message_id,unread,muted,member_count,can_manage,can_send,subject_url,other_user_id}], unread_total}` |
| POST | `/tin-nhan/cuoc/1-1` · `/nhom` · `/phong-ban/{department}` · `/ho-so/{case}` | `chat.direct.open`, `chat.group.store`, `chat.department.open`, `chat.case.open` | `ChatController` | `{conversation_id}` |
| GET | `/tin-nhan/{conversation}/chi-tiet` | `chat.detail` | `@detail` | `{conversation, members:[{id,name,role,active}], last_read_message_id, muted_until, …}` |
| GET | `/tin-nhan/{conversation}/tin` | `chat.messages` | `ChatMessageController@page` | `{messages:[MessagePresenter…], has_more}`; query `truoc` (id) |
| GET | `/tin-nhan/{conversation}/moi` | `chat.poll` | `@poll` | `{messages, updated, server_time}`; query `sau` (id), `tu` (ISO) — đường lùi 10 giây |
| POST | `/tin-nhan/{conversation}/gui` | `chat.send` | `@send` | 201/200 `{message}`; chống trùng bằng `client_uuid` |
| GET/PATCH/DELETE | `/tin-nhan/tin/{message}` | `chat.message.show/update/recall` | `ChatMessageController` | `{message}` |
| POST | `/tin-nhan/{conversation}/da-doc` · `/tat-thong-bao` | `chat.read`, `chat.mute` | `@markRead`, `@mute` | `{total, by_conversation}` / `{muted}` |
| GET | `/tin-nhan/{conversation}/tim` | `chat.search` | `ChatController@search` | kết quả tìm; query `q`, `nguoi`, `tu`, `den`, `tep`, `buoc` |
| POST | `/tin-nhan/{conversation}/tep` | `chat.file.upload` | `ChatFileController@upload` | tệp mã hoá bằng `APP_KEY`, có hạn dùng |
| PATCH/POST/DELETE | `/tin-nhan/{conversation}` · `/thanh-vien` · `/thanh-vien/{user}` · `/roi` | `chat.group.*`, `chat.member.*`, `chat.leave` | `ChatGroupController` | cần xác nhận |
| PATCH/DELETE/POST | `/tin-nhan/luu-tru/{savedFile}`, `/tin-nhan/tep/{attachment}/luu-tru` | `chat.archive.*`, `chat.file.save` | `ChatArchiveController`, `ChatFileController@save` | cần xác nhận |
| POST | `/tin-nhan/thu-ket-noi/phat` · `/dong-cau-dao` | `chat.test-connection.*` | `ChatConnectionTestController` | chỉ admin; trang thử giai đoạn 0 |

Mỗi `message` (`App\Services\Chat\MessagePresenter`): `{id, conversation_id, kind, user_id, sender_name, sender_active, body, recalled, edited, created_at, client_uuid, reply_to, mention_ids, attachments:[{id,name,mime,size,is_image,width,height,expired,expires_at,days_left,url,thumb_url,saved}], flow_step_id, flow_step_label, mine, can_edit, can_recall}`.

**Reverb / WebSocket.** `POST /broadcasting/auth` do framework đăng ký với middleware `['web','auth','auth.session','account.active']` (`bootstrap/app.php` `withBroadcasting`). Kênh (`routes/channels.php`): `private-cuoc-tro-chuyen.{id}` (hỏi `ConversationPolicy::view`), `private-App.Models.User.{id}` (huy hiệu / thông báo cá nhân), `presence-truc-tuyen`, `private-thu-ket-noi.{id}`. Trình duyệt nối `wss://sunprimehub.com/app/…` qua Cloudflare Tunnel → Caddy → container `reverb` (`config/reverb.php`, `.env.example` khối `REVERB_*`, `REVERB_ALLOWED_ORIGINS=https://sunprimehub.com`). Với app gốc, muốn dùng Reverb phải (a) gửi cookie phiên hoặc token Sanctum tới `/broadcasting/auth`, (b) đọc `REVERB_APP_KEY` công khai — hiện chỉ nhúng trong Blade, chưa có endpoint cấu hình; và (c) Origin của app không phải trình duyệt nên cần bàn với đội web về `allowed_origins`. **Khuyến nghị M1: dùng polling `/api/v1/thong-bao/chua-doc`, để Reverb cho M2.**

### 2.7 Máy gọi máy (không phiên, không CSRF)

| Method | Đường dẫn | Tên route | Controller | Cửa | JSON |
|---|---|---|---|---|---|
| POST | `/webhook/sepay` | `webhook.sepay` | `SepayWebhookController` | `VerifySepayWebhook`, `throttle:sepay-webhook` | `{success:true}` — chỉ ghi tồn tại |
| POST | `/webhook/sepay/ipn` | `webhook.sepay.ipn` | `SepayIpnController` | `VerifySepayIpn`, `throttle:sepay-ipn` | `{success:true}` |
| POST | `/cron/sepay-poll` | `cron.sepay-poll` | `SepayPollController` | `VerifyCronKey` (header `X-Cron-Key`), `throttle:sepay-cron` | tóm tắt lượt quét |
| POST | `/cron/nhac-viec` · `/cron/tin-nhan` · `/cron/tao-ky` · `/cron/nghiem-thu-mac-nhien` · `/cron/dong-bo-dang-nhap` | `cron.*` | `RemindCronController`, `ChatCronController`, `PeriodCronController`, `AcceptanceCronController`, `SsoSyncCronController` | `VerifyCronKey`, `throttle:workflow-cron` | `{success, output}`; 500 khi lệnh artisan lỗi |
| GET | `/up` | (health) | framework | công khai | 200 HTML/JSON «OK» — app có thể dùng để dò máy chủ sống |

### 2.8 Những thứ app cần mà **chưa có JSON**

| Nhu cầu của app | Hiện trạng web | Lớp có thể tái dùng |
|---|---|---|
| Việc của tôi (`TaskItem`) | `GET /cong-viec` (`work.index`) chỉ trả Blade: `doing`, `responsible`, `delegations` dựng ngay trong `WorkController@index` bằng truy vấn `FlowStep` (status active, `assignee_user_id` hoặc `responsible_user_id` = mình, sắp xếp `due_date` null cuối) | truy vấn trong `WorkController@index`; `App\Services\Workflow\StepBlockers` (nhánh chặn), `StepLateness`, `StepDueTime`, `StepText`, `FlowStepPolicy` |
| Hồ sơ của tôi (`CaseSummary`) | `GET /ho-so` JSON có `rows` theo `HoSoResource::toRow()` nhưng là hàng của bảng web; tiền thu / nợ / số việc mở phải cộng từ `CaseFile::paidTotal()`, `outstanding()`, `receivableTotal()`, `flow.steps` | `App\Services\Reporting\Resources\HoSoResource`, `CaseFile` scope `visibleTo`, `CaseVisibility`, `App\Services\Crm\CrmRelations` (nút liên kết có số đếm cho Khách/Cơ hội; mẫu `SmartRelation` dùng lại được cho hồ sơ), `CaseRelations` |
| Thông báo (`NotificationItem`) | `GET /can-chu-y` Blade phân trang 30; `POST /can-chu-y/{id}/da-doc` và `/da-doc-het` **redirect**, không JSON | `User::visibleNotifications()`, `User::unreadNoticeCount()` (qua `App\Services\Access\NoticeVisibility`), `App\Notifications\AttentionNotice::toArray()` → `data:{title,body,url,subject_type,subject_id,kind}` |
| Huy hiệu chưa đọc | Chỉ in trong Blade (`layouts/partials/navbar.blade.php`, `sidebar-nav.blade.php`) | `unreadNoticeCount()` |

---

## 3. Xác thực API — hiện trạng

| Kiểm tra | Kết quả |
|---|---|
| `composer.json` | không có `laravel/sanctum`, `laravel/passport`, `tymon/jwt-auth`, `laravel/fortify`; có `laravel/socialite` (SSO), `laravel/reverb` |
| `config/auth.php` | `guards` chỉ có `web` (`driver: session`, provider `users`); không có guard `api`; `providers.users` = Eloquent `App\Models\User` |
| `config/` | không có `sanctum.php`; `cors.php` không tồn tại (không cần vì không có API chéo nguồn) |
| `app/Models/User.php` | không dùng trait `HasApiTokens`; `$hidden` = `password, remember_token, telegram_chat_id, telegram_link_code` |
| Kết luận | **Mọi điểm cuối đều cần cookie phiên + CSRF.** App gốc muốn gọi JSON phải (a) đăng nhập qua WebView rồi chia sẻ cookie cho HTTP client và tự lấy CSRF — mong manh; hoặc (b) backend thêm Sanctum. Chọn (b). |

---

## 4. Đề xuất M1 cho backend (đội web thực hiện)

### 4.1 Nguyên tắc chung

| Hạng mục | Đề xuất |
|---|---|
| Gói | `composer require laravel/sanctum`; thêm `HasApiTokens` vào `User`; `routes/api.php` đăng ký qua `withRouting(api: …, apiPrefix: 'api/v1')` — tiền tố `api/v1` để **không đụng** 17 route `/api/*` hiện có của web |
| Guard | `auth:sanctum` (token Bearer); **không** bật stateful domains cho app (SPA mode không cần) |
| Middleware nhóm API | `['auth:sanctum', 'account.active', 'password.changed'*, 'module.access']` — `EnsureAccountIsActive` đã trả 401 JSON khi `expectsJson()`; `EnsurePasswordIsChanged` hiện redirect, cần nhánh JSON 423 `{message, must_change_password:true}`; `EnsureModuleEnabled` dùng `ModuleMap::for($route)` theo **tên route** nên route API mới phải được khai vào bảng (test quét route sẽ đỏ nếu quên) |
| Chuẩn phản hồi | Thành công: `{data:…, meta:{…}}`; lỗi: `{message, errors:{truong:[…]}}` (chuẩn 422 của Laravel), 401 chưa đăng nhập / token thu hồi, 403 ngoài quyền, 404 không thấy hoặc ngoài phạm vi (giữ lệ «ngoài phạm vi = 404» như `EnsureAdminOrNotFound`) |
| Thời gian | ISO-8601 có múi giờ (`toIso8601String()` như `ScheduleItemPresenter::iso()`); ngày thuần `Y-m-d`. App parse bằng `DateTime.parse` |
| Tiền | số nguyên VND (app `formatVnd(int)`) |
| Phân trang | `?trang=1&so_dong=30` (tên tham số sẵn có của `/ho-so`), trả `meta.pager:{current_page,last_page,per_page,total}`; trần `so_dong` 100 |
| Cache | Mọi GET danh sách trả `ETag` (sha1 của JSON) và `Last-Modified`; nhận `If-None-Match` / `If-Modified-Since` → 304 không body. Đủ cho poll 30–60 giây mà không tốn băng thông di động |
| Throttle | `throttle:api-mobile` 120/phút theo token; riêng đăng nhập 10/phút theo (email, peer IP) **ngoài** hai lớp `LoginRequest` + `LoginThrottle` đang có (tái dùng chúng nguyên vẹn) |
| Nhật ký | Mỗi lần phát / thu hồi token ghi `AuditAction` mới (`auth.token_issued`, `auth.token_revoked`) kèm tên thiết bị, peer IP — cùng `AuditLogger` |

### 4.2 Đăng nhập, phiên token

| Method | Path | Body / query | Trả về | Ghi chú |
|---|---|---|---|---|
| POST | `/api/v1/dang-nhap` | `{email, password, thiet_bi:"iPhone 15 của Lan", nen_tang:"ios|android", phien_ban_app:"0.2.0"}` | 200 `{data:{token:"1|…", nguoi_dung:{id,name,email,role,staff_id,department,must_change_password,ui_shell}, het_han:"2027-01-25T…"}}`; 422 `{message,errors.email}` (sai / bị khoá — **dùng đúng câu của `LoginRequest`, `LoginThrottle::message()`, `AccountAccess`**) | Tái dùng `LoginRequest::authenticate()` (đã gồm khoá theo tài khoản và theo IP, hash giả cho email lạ, audit); sau đó `createToken($thiet_bi, ['mobile'], now()->addDays(30))`. Mỗi thiết bị một token; đăng nhập lại cùng tên thiết bị → thu hồi token cũ |
| POST | `/api/v1/dang-xuat` | — | 204 | `currentAccessToken()->delete()`; audit |
| GET | `/api/v1/toi` | — | `{data:{id,name,email,role,staff_id,department:{id,name},permissions:[…],modules:[…],unread_notices:n}}` | Cho app dựng menu theo `canEnterModule()`; `permissions` lấy từ `User::hasPermission` (enum `App\Enums\Permission`, 59 quyền) |
| GET | `/api/v1/thiet-bi` · DELETE `/api/v1/thiet-bi/{tokenId}` | — | danh sách token của chính mình; thu hồi một thiết bị | Để màn Cài đặt «Thiết bị đã đăng nhập» |

Đổi mật khẩu, đặt lại mật khẩu bởi admin, khoá tài khoản: **thu hồi mọi token** của user (`$user->tokens()->delete()`) tại `PasswordController@update`, `AccountController@resetPassword`, `@lock`, `StaffDeactivation` — tương đương `auth.session` của web. SSO: không làm ở M1; app có thể mở `/dang-nhap/chung` trong WebView như hôm nay.

### 4.3 Nhóm 1 — Việc của tôi (`TaskItem`)

| Method | Path | Query | Quyền | Trả về |
|---|---|---|---|---|
| GET | `/api/v1/viec-cua-toi` | `vai ∈ thuc_hien (mặc định), chiu_trach_nhiem, duoc_nho`; `gom ∈ qua_han,hom_nay,sap_toi,cho_khach,chua_co_han`; `trang`, `so_dong` | người đăng nhập; chỉ bước mà mình là `assignee_user_id` / `responsible_user_id` / `delegate_to_user_id` (đúng truy vấn `WorkController@index`) — không cần policy thêm | xem schema dưới |
| GET | `/api/v1/viec-cua-toi/{step}` | — | `FlowStepPolicy::view` | một `TaskItem` đầy đủ + `events` gần nhất (`FlowEvents`), `notes` (`FlowNote`), `blockers` |
| POST | `/api/v1/viec-cua-toi/{step}/xong` | `{ghi_chu?}` | `FlowStepPolicy::complete`; nhánh chặn → 422 `errors.buoc` (`StepBlockers::assertNone`) | `{data: TaskItem}` — dùng `CompleteStepAction` |
| POST | `/api/v1/viec-cua-toi/{step}/ghi-chu` | `{noi_dung}` | như `FlowNoteController@store` | `{data:{id,body,at,by}}` |

Schema một phần tử (khớp `TaskItem` của Dart):

```json
{
  "id": 4821,
  "title": "Nộp hồ sơ tại Sở KH&ĐT",
  "seq": 3,
  "case_code": "HS-261126-10",
  "case_id": 917,
  "customer_name": "Công ty TNHH Ánh Dương",
  "status": "cho_khach",
  "status_label": "Chờ khách",
  "due_at": "2026-12-27T17:00:00+07:00",
  "legal_due_at": null,
  "is_overdue": false,
  "blocked_by": "Chờ khách ký uỷ quyền",
  "department": {"id": 2, "name": "Pháp lý"},
  "assignee": {"id": 7, "name": "Lan"},
  "responsible": {"id": 3, "name": "Trưởng phòng"},
  "can": {"complete": true, "wait": true, "resume": false},
  "url": "https://sunprimehub.com/ho-so/HS-261126-10#buoc-4821"
}
```

Ánh xạ trạng thái: `StepStatus` của web có 7 giá trị (`cho_toi_luot, cho_phan_cong, dang_lam, cho_khach, cho_co_quan, xong, bo_qua`, `app/Enums/StepStatus.php`); app chỉ có 5 (`choPhanCong, dangLam, choKhach, biChan, hoanThanh`). Đề xuất: trả `status` **nguyên giá trị web** + `status_label` + cờ `is_blocked` (có nhánh chặn mở) và để app ánh xạ `cho_co_quan → choKhach`, `xong/bo_qua → hoanThanh`, `is_blocked → biChan`. `due_at` = `due_date` + giờ của `StepDueTime` (nếu có), `legal_due_at` từ `legal_due_date`. `blocked_by` = tên nhánh chặn đầu tiên (`StepBlockers::open()`), hoặc lý do chờ khách.

### 4.4 Nhóm 2 — Lịch làm việc (`ScheduleEntry`)

| Method | Path | Query | Quyền | Trả về |
|---|---|---|---|---|
| GET | `/api/v1/lich` | `tu`, `den` (Y-m-d, ≤ 62 ngày), `che_do ∈ cua_toi, duoi_quyen`, `nguoi`, `kem_huy` — **cùng tên tham số `ScheduleIndexRequest`** | như `SchedulePage` (tầm nhìn nhân sự) | **tái dùng nguyên `SchedulePage::build()`**, chỉ bọc `{data:{entries,summary,truncated,view,can}, meta}` và bỏ `people/assignees/options/urls` nếu app chưa dùng |
| GET | `/api/v1/lich/{item}` | — | `ScheduleItemPolicy::view` | `ScheduleItemPresenter::toArray()` + `events` (y hệt `schedule.item.show`) |
| POST/PUT/… | `/api/v1/lich/muc…` | như web | như web | `ScheduleItemController` đã trả JSON khi `expectsJson()` — chỉ cần đăng ký lại dưới `auth:sanctum` (M1 có thể để sau) |

Ánh xạ sang Dart: `source` → `ScheduleKind` (`lich → lich`; `buoc, viec_con, hoat_dong → viec`; `han_thu, ban_giao, hop_dong → hanPhapLy`); `masked` → `masked`; `is_private` → `isPrivate`; `date`/`end_date` + `item.starts_at`/`ends_at` → `start`/`end` (mục cả ngày khi không có giờ); `item.note`/địa điểm — **web chưa có trường địa điểm** (`ScheduleItem` có `title, note`), app nên để `location = null` hoặc đọc từ `note`.

### 4.5 Nhóm 3 — Hồ sơ của tôi (`CaseSummary`)

| Method | Path | Query | Quyền | Trả về |
|---|---|---|---|---|
| GET | `/api/v1/ho-so-cua-toi` | `pham_vi ∈ thu_ly (mặc định: mình là `handler_staff_id`), xem_duoc (toàn bộ `CaseVisibility::XEM_HO_SO`)`; `trang_thai`; `q`; `trang`, `so_dong` | `CaseFilePolicy::viewAny` + scope `CaseFile::visibleTo()` | danh sách `CaseSummary` |
| GET | `/api/v1/ho-so/{code}` | — | `CaseFilePolicy::view` | `CaseSummary` + `steps` (dạng `TaskItem` rút gọn) + `terms` (khoản phải thu: `seq, amount, paid, due_on, status`) + `relations` (nút liên kết có số đếm theo mẫu `CrmRelations` / `CaseRelations`: báo giá, hợp đồng, bàn giao, tin nhắn hồ sơ) |

Schema một phần tử:

```json
{
  "id": 917,
  "code": "HS-261126-10",
  "customer_name": "Công ty TNHH Ánh Dương",
  "service_name": "Thành lập doanh nghiệp",
  "status": "dang_thuc_hien",
  "status_label": "Đang thực hiện",
  "total_value": 11000000,
  "paid_value": 0,
  "outstanding": 11000000,
  "open_tasks": 2,
  "debt_count": 2,
  "next_deadline": "2026-12-28",
  "handler": {"staff_id": 12, "name": "Lan"},
  "delivery_status": "chua_ban_giao",
  "url": "https://sunprimehub.com/ho-so/HS-261126-10"
}
```

Nguồn từng trường: `status` = `cases.status` (ảnh chụp do `App\Services\Workflow\CaseProgress` tính: `dang_thuc_hien, hoan_thanh, huy` hoặc trạng thái chờ); `total_value` = `total_amount`; `paid_value` = `CaseFile::paidTotal()`; `outstanding()`; `open_tasks` = đếm `flow.steps` có `status->isActive()`; `debt_count` = số `paymentTerms` chưa đủ (`coverageByTerm()`); `next_deadline` = min(`due_date`, `legal_due_date`) của bước mở; `service_name` từ `quoteLine`/`items`. Số liệu nợ là dữ liệu nhạy cảm: giữ đúng phạm vi `phu_trach_ho_so` khi app không phải người thụ lý (có thể trả `null` cho `paid_value/outstanding` và cờ `debt_hidden: true`, như cách `CrmRelations` chỉ trả `hidden_count`).

### 4.6 Nhóm 4 — Thông báo (`NotificationItem`) + đã đọc + đếm chưa đọc

| Method | Path | Query / body | Quyền | Trả về |
|---|---|---|---|---|
| GET | `/api/v1/thong-bao` | `chua_doc=1`, `trang`, `so_dong` (≤ 50); hỗ trợ `If-None-Match` | của chính mình qua `User::visibleNotifications()` (đã lọc module bởi `NoticeVisibility`) | `{data:[…], meta:{pager, unread:n}}` |
| GET | `/api/v1/thong-bao/chua-doc` | — | | `{data:{unread:n, latest_id:"uuid", server_time}}` — rất nhẹ, poll 60 giây; trả `ETag` |
| POST | `/api/v1/thong-bao/{id}/da-doc` | — | `visibleNotifications()->whereKey()` (404 nếu không phải của mình) | `{data:{id, read_at, unread:n}}` |
| POST | `/api/v1/thong-bao/da-doc-het` | — | | `{data:{unread:0}}` |

Schema:

```json
{
  "id": "9d3b3b0e-6d7f-4f1a-9a3c-1f2e3d4c5b6a",
  "title": "Việc quá hạn",
  "body": "«Soạn hồ sơ đăng ký kinh doanh» đã quá hạn 2 ngày.",
  "kind": "viec",
  "raw_kind": "warning",
  "subject_type": "App\\Models\\FlowStep",
  "subject_id": 4821,
  "url": "https://sunprimehub.com/ho-so/HS-261126-10#buoc-4821",
  "at": "2026-12-26T08:40:00+07:00",
  "read_at": null
}
```

Lưu ý quan trọng: `id` của bảng `notifications` là **UUID chuỗi** (migration `2026_11_12_000500_thong_bao_trong_app.php`), trong khi `NotificationItem.id` của Dart là `int` → **app phải đổi sang `String`**. `kind` hiện trong `data.kind` của `AttentionNotice` là nhãn hiển thị (`info`, …); để khớp `NotificationKind {viec, lich, congNo, heThong}` backend suy từ `subject_type` (`FlowStep/Flow/BranchTask → viec`, `ScheduleItem → lich`, `CasePaymentTerm/SepayTransaction/CasePayment → congNo`, còn lại `heThong`) và vẫn trả `raw_kind`.

### 4.7 Việc backend phải làm trước, theo thứ tự

1. Sanctum + `POST /api/v1/dang-nhap` / `dang-xuat` / `toi`, thu hồi token ở các điểm đổi mật khẩu / khoá; khai route API vào `ModuleMap`.
2. `GET /api/v1/thong-bao*` + hai lệnh đã đọc (nhỏ nhất, tái dùng 100% `visibleNotifications()`), rồi `GET /api/v1/lich` (bọc `SchedulePage`).
3. `GET /api/v1/viec-cua-toi` (tách truy vấn khỏi `WorkController@index` thành `App\Services\Workflow\MyWorkQuery`), rồi `GET /api/v1/ho-so-cua-toi`.

---

## 5. Push notification

### 5.1 Hiện trạng

| Kênh | Có không | Nguồn |
|---|---|---|
| Thông báo trong app (bảng `notifications`) | Có — `App\Notifications\AttentionNotice` (kênh `database`), `ScheduleNotice` | `app/Notifications/` |
| Telegram cá nhân | Có — kênh `telegram` khi `users.telegram_chat_id` có và tài khoản còn hoạt động (`AccountAccess::allows`) | `AttentionNotice::via()`, `App\Services\Notify\TelegramChannel`, `TelegramLinkController` |
| Email | Chỉ phiếu cho khách (`DocumentMail`), không phải thông báo nhân viên | `app/Services/DocumentMail` |
| Realtime | Reverb kênh `private-App.Models.User.{id}` cho huy hiệu / thông báo (giai đoạn 1 nhắn tin) | `routes/channels.php` |
| FCM / APNs | **Chưa có.** Không bảng device token, không gói firebase | `composer.json`, `database/migrations` |

Cổng gửi RR4: `App\Services\Notify\InAppNotifier` (`send`, `sendMany`, `sendAbout`, `toStaffAbout`, `toStaff`) là nơi mọi miền gọi để gửi `AttentionNotice`; `App\Services\Access\NoticeAudience` lọc người nhận theo quyền (mô tả trong `app/Enums/NoticeType.php`). Vòng nhắc việc chạy qua `POST /cron/nhac-viec` → `ReminderSweep`; nhắc lịch qua `ScheduleReminderSweep`/`ScheduleNotifier`.

### 5.2 Đề xuất

| Hạng mục | Đề xuất |
|---|---|
| Bảng `device_tokens` | `id`, `user_id` (FK users, cascade), `personal_access_token_id` (FK Sanctum, nullable — để thu hồi token đăng nhập kéo theo token đẩy), `platform ∈ ios,android`, `token` (text, unique), `app_version`, `last_seen_at`, `failed_at` (nullable, đặt khi FCM báo token chết), `created_at/updated_at`. Không lưu tên người hay nội dung |
| Endpoint | `PUT /api/v1/thiet-bi/push` `{token, platform, app_version}` (upsert theo `token`); `DELETE /api/v1/thiet-bi/push` khi đăng xuất |
| Điểm móc | Thêm kênh `push` vào `AttentionNotice::via()` **cùng điều kiện với Telegram** (`AccountAccess::allows`, có token sống) — nhờ vậy mọi tin đã qua cổng RR4 (`InAppNotifier`, `NoticeAudience`) tự động được đẩy, không phải sửa từng nơi gửi. Payload đẩy = `title`, `body` rút gọn, `data:{notification_id, url, kind}`; **không** đưa số tiền vào body đẩy (hiện Telegram có; chủ dự án quyết) |
| Gửi | Queue `database` (`QUEUE_CONNECTION=database` trong `.env.example`; staging dùng `sync`) — cần worker hoặc gửi đồng bộ như Telegram hiện nay (ghi chú «Chưa có worker nên 'telegram' gọi HTTP thẳng» trong `.env.example`) |
| Dọn | Token `failed_at` > 30 ngày hoặc `last_seen_at` > 90 ngày → xoá bởi lệnh `sunprime:don-thiet-bi` |
| Staging | Không có đường ra Internet (`docker/staging/compose.yaml` nguyên tắc 1) → FCM không gọi được; dùng driver `log` |

---

## 6. Môi trường

| | Production | Staging |
|---|---|---|
| URL | `https://sunprimehub.com` (`AppEnvironment.production.baseUrl`; `REVERB_HOST`, `REVERB_ALLOWED_ORIGINS` trong `.env.example`) | **chưa có URL công khai.** Project Compose `hososunprime-staging` chỉ công bố `127.0.0.1:18300` (web), `18325` (Mailpit), `18390` (đăng nhập giả) trên Mac mini; giả định G1 của `docs/erp-2.0/staging/PHUONG-AN.md`: «không công bố ra Internet, không qua Cloudflare». Theo `docker/staging/compose.yaml` còn «Chưa ai chạy lệnh trên» |
| Hạ tầng | Mac mini, Compose `hososunprime-macmini`, Cloudflare Tunnel → Caddy (`app:10000`) → PHP; PostgreSQL 17; tệp trong bảng `stored_files` (`docs/trien-khai-macmini/HUONG-DAN.md`, `compose.yaml`) | cùng máy, mạng `internal: true`, PostgreSQL riêng, `APP_ENV=staging`, `SESSION_SECURE_COOKIE=false`, cookie `sunprime_staging_session` |
| HTTPS | Bắt buộc: cookie `Secure`, HSTS (`AddStrictTransportSecurity`), WebSocket `wss://` | HTTP trên loopback; để app thử được cần SSH tunnel từ máy dev (`ssh -L 18300:127.0.0.1:18300`) rồi `--dart-define=SUNPRIME_STAGING_URL=http://127.0.0.1:18300` — **cookie `Secure=false` nên chạy được qua HTTP**; iOS cần ATS exception cho localhost |
| Cloudflare | Tunnel, WebSocket bật mặc định; app đi qua 443 như trình duyệt. Cloudflare có thể chèn trang thử thách bot với UA lạ — thử với UA `SunPrimeHubMobile/0.1` trước khi phát hành | không |
| App chọn máy chủ | `AppEnvironment.byKey()` trong `lib/core/app_config.dart`; «Staging» ẩn khi `SUNPRIME_STAGING_URL` rỗng. M1: lưu `baseUrl` kèm token (token của production không dùng được cho staging) | |
| Dò sống | `GET /up` | `GET http://127.0.0.1:18300/up` |

Đường cũ Render + Supabase (`render.yaml`, `DEPLOY.md`, `APP_URL=https://hoso.spcvn.site`) không còn là production (`SEPAY.md`, `PHUONG-AN.md` mục 1) — app **không** cấu hình tới đó.

---

## 7. Checklist bảo mật cho mobile

| # | Yêu cầu | Phía app | Phía backend |
|---|---|---|---|
| 1 | Không lưu mật khẩu | Chỉ gửi một lần trong `POST /api/v1/dang-nhap`; không log body; xoá khỏi bộ nhớ sau khi gửi | Không trả mật khẩu / hash trong bất kỳ payload nào (`User::$hidden` đã che `password`, `remember_token`, `telegram_*`) |
| 2 | Token trong secure storage | `flutter_secure_storage` (Keychain / Keystore), không `SharedPreferences` (đúng ràng buộc `docs/KE-HOACH.md` mục 5); xoá khi đăng xuất, khi nhận 401 | Token Sanctum có hạn 30 ngày, abilities `['mobile']`, một thiết bị một token |
| 3 | Thu hồi token | Màn «Thiết bị đã đăng nhập» gọi `DELETE /api/v1/thiet-bi/{id}` | Thu hồi tất cả khi đổi mật khẩu, admin đặt lại, khoá tài khoản, nghỉ việc; `account.active` trả 401 → app xoá token |
| 4 | Rate limit | Lùi theo cấp số nhân khi 429; hiển thị `Retry-After` | `throttle` theo token cho API, theo (email, peer IP) cho đăng nhập; giữ `LoginThrottle` (trần khoá 30 phút, chống liệt kê email) |
| 5 | HTTPS / pinning | Chỉ production HTTPS; cân nhắc pin chứng chỉ Cloudflare origin (đổi chứng chỉ thì phải phát hành lại app — chủ dự án quyết) | HSTS đã có |
| 6 | Log | Không in token, cookie, nội dung thông báo ra console release; mask email trong log lỗi | Audit `auth.token_issued/revoked` kèm tên thiết bị, peer IP; không ghi token thô (Sanctum chỉ lưu hash) |
| 7 | Khoá màn hình | Giữ `local_auth` (M0) trước khi hiện dữ liệu nợ / hồ sơ; tự khoá khi vào nền quá N phút | — |
| 8 | Dữ liệu nhạy cảm | Số tiền, nợ chỉ hiện khi API trả (`debt_hidden`); không cache đĩa dạng rõ | API tôn trọng `CaseVisibility::PHU_TRACH_HO_SO` cho số liệu nợ; `NoticeVisibility` cho thông báo |
| 9 | Push | Không hiển thị số tiền trong thông báo khoá màn hình trừ khi chủ dự án đồng ý | Payload đẩy tối thiểu; tra nội dung đầy đủ qua `GET /api/v1/thong-bao/{id}` |
| 10 | Cập nhật bắt buộc | Gửi `phien_ban_app` khi đăng nhập; xử lý 426 | Trả 426 `{message, min_version}` khi app quá cũ (cấu hình `sunprime.mobile.min_version`) |
| 11 | Môi trường | Không nhúng URL staging trong bản phát hành store (`--dart-define` chỉ khi build nội bộ) | Staging không có khoá thật (ba lớp cô lập trong `PHUONG-AN.md`) |
| 12 | CSRF | Chỉ áp dụng cho WebView (M0); API Bearer không dùng cookie nên không cần CSRF — **không** bật Sanctum stateful cho app | Giữ `validateCsrfTokens` nguyên cho nhóm web |

---

## Phụ lục A — Tệp nguồn đã đọc (repo web, `main` `341e1f38`)

`routes/web.php`, `routes/channels.php`, `bootstrap/app.php`, `composer.json`, `.env.example`, `config/session.php`, `config/auth.php`, `config/reverb.php`, `config/broadcasting.php`, `config/services.php` (khối `sso`), `config/sunprime.php`; `app/Http/Controllers/Auth/{LoginController,SsoLoginController}.php`, `app/Http/Requests/Auth/LoginRequest.php`, `app/Services/Auth/LoginThrottle.php`, `app/Services/Account/AccountAccess.php`, `app/Http/Middleware/{EnsureAccountIsActive,EnsurePasswordIsChanged,EnsureModuleEnabled,ReadOnlySession,VerifyCronKey}.php`, `app/Services/Access/{ModuleMap,NoticeVisibility}.php`, `app/Services/Access/Visibility/CaseVisibility.php`; `app/Http/Controllers/{NotificationController,ScheduleController,ScheduleItemController,WorkController,WorkflowWeeklyReviewController,ChatController,ChatMessageController,DashboardController,DashboardProgressController,CaseFileController,SavedViewController,CustomerLookupController,ContactLookupController,ContactRoleController,CrmStaffLookupController,CrmCustomerContactController,ContractLookupController,FinanceLookupController,OpportunityQuoteController,TemplateSlotController,CaseDocumentGenerationController,QuoteSettingController,CollaboratorLookupController,ReconcileChannelController,QuoteReissuePreviewController,TelegramLinkController}.php`, `app/Http/Controllers/Ai/*`, các `*CronController`, `Sepay*Controller`; `app/Services/Schedule/{SchedulePage,ScheduleCalendar,ScheduleItemPresenter}.php`, `app/Http/Requests/ScheduleIndexRequest.php`, `app/Services/Chat/{ConversationInbox,MessageFeed,MessagePresenter}.php`, `app/Services/Workflow/{StepBlockers,CaseProgress}.php`, `app/Services/Crm/CrmRelations.php`, `app/Services/Dashboard/WorkProgressBoard.php`, `app/Notifications/AttentionNotice.php`, `app/Models/{User,CaseFile,FlowStep}.php`, `app/Policies/{CaseFilePolicy,ScheduleItemPolicy}.php`, `app/Enums/{StepStatus,Permission,PermissionGroup,NoticeType,AuditAction}.php`, `database/migrations/2026_11_12_000500_thong_bao_trong_app.php`; `docs/dang-nhap-chung/BAN-GIAO.md`, `docs/nhan-tin/KE-HOACH.md`, `docs/erp-2.0/thoi-gian-bieu/DAC-TA.md`, `docs/erp-2.0/staging/PHUONG-AN.md`, `docs/trien-khai-macmini/HUONG-DAN.md`, `compose.yaml`, `docker/staging/compose.yaml`, `DEPLOY.md`.

## Phụ lục B — Điểm cần chủ dự án / đội web xác nhận

1. Tên cookie phiên và `SESSION_LIFETIME` thật trên production (chỉ suy từ `.env.example`).
2. Có mở ô «ghi nhớ đăng nhập» cho app WebView không (hiện form web không có).
3. Staging có được một URL qua Cloudflare (ví dụ `staging.sunprimehub.com` với Access) hay giữ loopback + SSH tunnel.
4. Số liệu nợ trong `CaseSummary` và trong push: hiện cho ai, che cho ai.
5. Thứ tự thực hiện và nhánh cho M1 (đề xuất `feat/api-mobile-m1` trên repo web, theo lệ `type(scope): mo ta khong dau`).
