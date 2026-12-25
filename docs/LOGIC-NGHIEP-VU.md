# LOGIC NGHIỆP VỤ SUNPRIMEHUB ERP — tài liệu cho đội app mobile

> Nguồn: mã web SunPrimeHub ERP trên `main` `341e1f38` (26/12/2026), Laravel 12 / PHP 8.4. Đọc tại checkout chỉ đọc; không đọc `.env`.
> Mục đích: app Flutter «SunPrimeHub Mobile» giai đoạn 1 chỉ **đọc và mở trang web**, nên tài liệu tập trung vào **trạng thái, quy tắc hiển thị, phạm vi quyền**. Không mô tả cách ghi dữ liệu.
> Quy ước: đường dẫn tệp tính từ gốc repo web. Chỗ nào mã không nói rõ ghi «chưa xác định trong mã». Tài liệu nào lệch mã thì **mã thắng** và được ghi chú ở mục 10.

## 0. Mười điều phải nhớ trước khi vẽ màn hình

| # | Điều | Nguồn |
|---|---|---|
| 1 | `cases.status` chỉ là **bản chụp** do Workflow suy ra từ tập luồng (`flows`) của hồ sơ; không tự tính lại ở app, không coi là «trạng thái tài chính» hay «bàn giao». | `app/Services/Workflow/CaseProgress.php`, `docs/erp-2.0/ho-so/DAC-TA.md` 1.2 |
| 2 | Quyền = **vai trò là dữ liệu** (`roles`, `role_permissions`, `role_disabled_modules`) + **phạm vi** (`own/team/all`) + **công tắc module**. Không suy quyền từ tên vai trò. | `app/Enums/Permission.php`, `app/Models/User.php` |
| 3 | Phạm vi «Tất cả» không có nghĩa «thụ lý tất cả»: `visibleStaffIds()` trả `null` (xem hết) nhưng `handledStaffIds()` không bao giờ là «hết». | `app/Models/User.php` |
| 4 | Module bị tắt cho vai trò → mọi route của module trả **403**, kể cả người đang giữ bước (ngoại lệ duy nhất: «việc được giao», `AssignedWorkPass`). Trang chủ, thông báo, chat, đổi mật khẩu luôn mở. | `app/Services/Access/ModuleMap.php`, `tests/Feature/Erp2/Quyen/QuyenVaoModuleTest.php` |
| 5 | Số tài chính (`CASH_IN v1`…) luôn là **«Toàn công ty»** và cần `finance.report`; sổ công nợ `/thanh-toan` lại theo phạm vi `phu_trach_ho_so` (hẹp hơn quyền mở hồ sơ). Không cộng hai nguồn này với nhau. | `app/Services/Finance/Metrics/FinanceMetrics.php`, `app/Services/Payment/DebtLedger.php` |
| 6 | Lịch của người khác đánh dấu riêng tư chỉ hiện «Bận» (`masked = true`), không có tiêu đề, url, mã, số tiền và **không vào số tổng**. | `app/Services/Schedule/ScheduleCalendar.php` |
| 7 | Hạn chỉ có ngày thì hết hạn lúc `work.end_time` (mặc định 18:00) theo giờ Việt Nam; quá hạn so **theo ngày Việt Nam**; bước chờ khách/chờ cơ quan **tạm ngưng hạn**. | `app/Support/WorkHours.php`, `docs/trang-chu/TIEN-DO-CONG-VIEC.md` 3 |
| 8 | Thông báo trong app lọc theo module còn bật của người xem (`NoticeVisibility`) và theo quyền của loại thông báo (`NoticeType::requiredPermission()`); chỉ Workflow được gửi không qua cổng RR4. | `app/Services/Notify/*`, `app/Services/Access/NoticeAudience.php`, `NoticeVisibility.php` |
| 9 | Chat không có push: web dùng Reverb, dự phòng polling **10 giây**/cuộc đang mở và **30 giây**/badge chưa đọc. Hộp AI riêng (`assistant`) **không gửi được** với mọi người. | `resources/js/chat-engine.js`, `app/Services/Chat/AssistantConversations.php` |
| 10 | Phiên đăng nhập lưu CSDL, hết sau 120 phút không hoạt động; tài khoản khoá hoặc nhân sự đã nghỉ bị chặn ở middleware `account.active`; chưa đổi mật khẩu tạm bị ép về `/doi-mat-khau`. | `config/session.php`, `bootstrap/app.php` |

## 1. Mô hình dữ liệu cốt lõi

### 1.1 Quan hệ tổng quát

```
Customer ──< Opportunity ──< Quote ──< QuoteLine ──(chốt)──> CaseFile (1 dòng = 1 hồ sơ)
   │              │                                              │
   │              └──< Activity (CRM)              CaseFile ──< Flow ──< FlowStep
   ├──< Contact (qua bảng quan hệ)                    │      └──< FlowBranch ──< BranchTask
   ├──< CustomerCredit (số dư trả trước)              │      └──< FlowMilestone
   ├──< Contract ──< ContractLine (gắn QuoteLine)     ├──< CaseReceivable (khoản phải thu / đợt)
   └──< PaymentRequest (phiếu riêng)                  ├──< CasePayment (tiền thu)
                                                      ├──< CaseSubject (khối / đơn vị trong hồ sơ)
Staff ──1 User ; Staff >── Department (head_user_id)  ├──< CaseDelivery (bàn giao)
User ──< ScheduleItem ; User ──< Notification         ├──< ServicePeriod (hồ sơ định kỳ)
Conversation ──< Message ; Conversation ──< Member    ├──< Expense ; CommissionEntry
                                                      └──< ApprovalRequest (qua Flow)
```

Nguồn: `app/Models/*.php` (khối `@property` và quan hệ), `database/migrations/*`.

### 1.2 Khách hàng và người liên hệ

| Thực thể | Bảng | Khoá / trường chính | Trạng thái | Nguồn |
|---|---|---|---|---|
| Khách hàng | `customers` | `code`, `name`, `customer_type` (`ca_nhan` «Cá nhân», `to_chuc` «Tổ chức»), `tax_code`, `phone_normalized`, `handler_staff_id` (người thụ lý), `owner_customer_id`, `merged_into_id`, `is_provisional` (khách tạm), `is_hidden`, `industries[]`, `profile{}` | `EntityStatus` **suy ra**: `active` «Đang hoạt động», `inactive` «Ngừng theo dõi» (từ `is_hidden`), `merged` «Đã gộp» (từ `merged_into_id`). Không có cột `status`. | `app/Models/Customer.php`, `app/Enums/CustomerType.php`, `app/Enums/EntityStatus.php` |
| Người liên hệ | `contacts` | `code`, `full_name`, `phone_normalized`, `email`, `identity_number`, `handler_staff_id`, `merged_into_id` | `ContactStatus`: `active`, `inactive`, `merged` | `app/Models/Contact.php`, `app/Enums/ContactStatus.php` |
| Quan hệ khách ↔ người liên hệ | bảng quan hệ (chức danh, chính/phụ) | `RelationshipStatus`: `active`, `inactive` | | `app/Enums/RelationshipStatus.php` |

Quy tắc hiển thị: danh bạ (`danh_ba`) hiện **mọi khách** cho mọi nhân viên để tránh tạo trùng; mở trang chi tiết mới xét `xem_khach` (xem mục 5.4). Lọc trạng thái mặc định của màn là «không ẩn». Nguồn: `app/Services/Access/Visibility/CustomerVisibility.php`.

### 1.3 Cơ hội và hoạt động (CRM)

| Thực thể | Bảng | Trường chính | Trạng thái và nhãn | Nguồn |
|---|---|---|---|---|
| Cơ hội | `opportunities` | `code`, `title`, `customer_id`, `contact_id`, `owner_staff_id`, `service_group_id`, `expected_amount` (trước VAT), `probability`, `expected_close_on`, `won_at`, `lost_at`, `lost_reason_id` | `OpportunityStage`: `moi` 10 %, `du_dieu_kien` 30 %, `de_xuat` 60 %, `thang` 100 %, `mat` 0 %. Nhãn tiếng Việt theo `label()` của enum. | `app/Models/Opportunity.php`, `app/Enums/OpportunityStage.php`, bảng `opportunity_stage_changes`, `opportunity_lost_reasons` |
| Hoạt động | `activities` | `subject_type/subject_id` (đa hình), `customer_id`, `contact_id`, `kind`, `title`, `owner_staff_id`, `due_on`, `starts_at`, `ends_at`, `done_at`, `cancelled_at`, `result` | `ActivityKind`: `goi`, `hen`, `tu_van`, `cham_soc`, `email`, `khac`. `ActivityStatus` suy ra: `dang_mo`, `xong` (`done_at`), `da_huy` (`cancelled_at`). | `app/Models/Activity.php`, `app/Enums/ActivityKind.php`, `app/Enums/ActivityStatus.php` |

### 1.4 Báo giá

| Mục | Giá trị | Nguồn |
|---|---|---|
| Bảng | `quotes`, `quote_lines`, `quote_terms` (đợt thu), `quote_acceptances` (bằng chứng chấp thuận), `quote_documents`, `quote_subjects` | migrations |
| Trạng thái `QuoteStatus` | `da_gui` «Đã lập», `da_chot_mot_phan` «Chốt một phần», `da_chot` «Đã chốt», `huy` «Đã huỷ». `isOpen()` = `da_gui` hoặc `da_chot_mot_phan`. | `app/Enums/QuoteStatus.php` |
| Dòng báo giá | `line_no`, `product_code`, `combo_code`, `qty`, `unit_price`, `vat_rate`, `base_amount`, `vat_line_amount`, `line_total`, `billing_type` (`mot_lan`/`dinh_ky`), `billing_cycle` (`thang`/`quy`/`nam`), `closed_at` (đã chốt), `declined_at` + `declined_reason` (khách không làm) | `app/Models/QuoteLine.php`, `app/Enums/BillingType.php`, `app/Enums/BillingCycle.php` |
| Hạn đợt thu | `TermDueKind`: `ngay`, `moc`, `chua_ro`; `TermDueSource`: `theo_bao_gia`, `nhap_khi_chot`, `theo_moc`, `theo_ky`, `nhap_tay`, `legacy` | `app/Enums/TermDueKind.php`, `app/Enums/TermDueSource.php` |
| Hiển thị cần lưu ý | Một báo giá có thể **chốt từng dòng** ở nhiều đợt; dòng 0 đ chốt nhưng không sinh hồ sơ; dòng `declined_at` khác dòng chưa chốt. | `app/Services/Quote/CloseQuoteAction.php` |

### 1.5 Hợp đồng

| Mục | Giá trị | Nguồn |
|---|---|---|
| Bảng | `contracts`, `contract_lines` (gắn `quote_line_id`), `contract_files` | migrations |
| `ContractStatus` | `nhap` «Nháp», `cho_ky` «Chờ ký», `hieu_luc` «Hiệu lực», `huy` «Đã huỷ». Chỉ `nhap` sửa được (`isEditable()`). | `app/Enums/ContractStatus.php` |
| Loại / nguồn | `ContractKind`: `hop_dong`, `phu_luc`; `ContractSource`: `nhap_tay`, `legacy` | `app/Enums/ContractKind.php`, `ContractSource.php` |
| Yêu cầu hợp đồng theo nhóm dịch vụ | `ContractRequirement`: `khong_can`, `canh_bao`, `bat_buoc`. Thoả khi hợp đồng `hieu_luc`, chưa hết hạn; mức `bat_buoc` không chấp nhận nguồn `legacy`. | `app/Enums/ContractRequirement.php`, `app/Services/Contract/ContractRequirements.php` |
| Lý do không kèm báo giá | `ContractNoQuoteReason`: `da_bao_gia_truoc`, `khach_quen`, `hop_dong_khung`, `khac` | `app/Enums/ContractNoQuoteReason.php` |
| Loại tệp | `ContractFileKind`: `ban_ky`, `ban_nhap`, `phu_luc`, `khac` | `app/Enums/ContractFileKind.php` |

### 1.6 Hồ sơ dịch vụ (case) và dòng dịch vụ

| Mục | Giá trị | Nguồn |
|---|---|---|
| Bảng | `cases` (model `CaseFile`), `case_items` (dòng), `case_subjects` (khối/đơn vị), `case_receivables`, `case_payments`, `case_invoices`, `case_deliveries`, `case_dossiers`, `service_periods` | `app/Models/CaseFile.php`, `CaseItem.php`, `CaseSubject.php` |
| Trường chính | `code`, `quote_id`, `quote_line_id`, `billing_type`, `billing_cycle`, `customer_id`, `issuer_id` (đơn vị phát hành), `handler_staff_id` (người thụ lý), `referrer_staff_id` (người giới thiệu), `subtotal`, `vat_amount`, `total_amount`, `contract_id`, `closed_at`, `periods_total`, `recurring_stopped_at` | `app/Models/CaseFile.php` |
| `cases.status` (bản chụp) | `bao_gia` «Hồ sơ cũ» (nhập hệ cũ), `da_chot` «Đã chốt, chưa có quy trình» (`CaseProgress::NO_FLOW`), và 5 giá trị `FlowStatus` suy từ tập luồng: `cho_thanh_toan` «Chờ thanh toán», `cho_luong_khac` «Chờ luồng khác», `dang_thuc_hien` «Đang thực hiện», `hoan_thanh` «Hoàn thành», `huy` «Đã huỷ». | `app/Services/Workflow/CaseProgress.php`, `app/Services/Reporting/Resources/HoSoResource.php` (ô lọc «Tiến độ») |
| Luật suy `CaseProgress` | `huy`: mọi luồng huỷ hoặc định kỳ đã ngừng và không còn luồng mở. `hoan_thanh`: mọi luồng đóng, ≥1 luồng xong, định kỳ không còn kỳ chờ. `dang_thuc_hien`: có luồng đang chạy, hoặc mọi luồng đóng nhưng còn kỳ chờ sinh. Còn lại: trạng thái chờ của luồng chờ đầu tiên (chờ thanh toán ưu tiên hơn chờ luồng khác). Không có luồng → giữ nguyên cột. | `CaseProgress.php` |
| Khối (`case_subjects`) | `seq`, `customer_id`, `label`, `invoice_to`: `cong_ty` «Xuất về công ty», `chu_phieu` «Xuất về chủ phiếu», `khong_xuat` «Không xuất (thu hộ)» | `app/Models/CaseSubject.php` |
| Kỳ dịch vụ định kỳ | `service_periods.status`: `cho`, `da_tao`, `huy` — mỗi kỳ `da_tao` sinh **một luồng riêng** | `app/Models/ServicePeriod.php` |
| Giao nhận (suy ra, không lưu cột) | `DeliveryState`: `chua_ban_giao`, `mot_phan`, `da_ban_giao`, `da_nghiem_thu`, `can_xu_ly` (khách từ chối chưa có lần thay thế — ưu tiên cao nhất), `chua_ghi_nhan` (hồ sơ xong trước mốc triển khai). Từng lần bàn giao: `DeliveryStatus` `da_ban_giao`, `da_nghiem_thu`, `khach_tu_choi`, `huy`; phạm vi `toan_bo`/`mot_phan`. | `app/Services/CaseFile/CaseDeliveryStatus.php`, `app/Enums/DeliveryState.php`, `DeliveryStatus.php`, `app/Models/CaseDelivery.php` |
| Hoá đơn | `CaseInvoice::STATUSES`: `da_xuat`, `dieu_chinh`, `huy` | `app/Models/CaseInvoice.php` |

**Lưu ý cho app:** «Tiến độ» (`cases.status`), «Giao nhận» (`DeliveryState`) và «Công nợ» (mục 4) là **ba trục độc lập**; một hồ sơ `hoan_thanh` vẫn có thể còn nợ và chưa nghiệm thu.

### 1.7 Workflow: luồng, bước, nhánh, mốc, đề nghị duyệt

| Thực thể | Bảng | Trường / trạng thái | Nhãn | Nguồn |
|---|---|---|---|---|
| Luồng | `flows` | `case_id`, `template_id`, `status` (`FlowStatus`), `service_period_id` | như bảng 1.6 | `app/Models/Flow.php`, `app/Enums/FlowStatus.php` |
| Bước | `flow_steps` | `flow_id`, `seq`, `name`, `department_id`, `status`, `responsible_user_id` (chịu trách nhiệm), `assignee_user_id` (thực hiện), `delegate_to_user_id` (nhờ làm hộ), `due_date`, `due_time`, `legal_due_date` (hạn pháp lý), `waiting_since`, `late_cause`, `late_reason`, `late_exempt` | `StepStatus`: `cho_toi_luot` «Chưa tới lượt», `cho_phan_cong` «Chờ phân công», `dang_lam` «Đang làm», `cho_khach` «Chờ khách», `cho_co_quan` «Chờ cơ quan», `xong` «Xong», `bo_qua` «Bỏ qua». Đang hoạt động = 4 giá trị giữa. | `app/Models/FlowStep.php`, `app/Enums/StepStatus.php` |
| Nhánh phát sinh | `flow_branches` | `kind` (`CardKind`: `phat_sinh`, `moc_thanh_toan`, `cong_doan_bo_sung`), `status` | `BranchStatus`: `mo`, `dong`, `huy` | `app/Enums/CardKind.php`, `BranchStatus.php` |
| Việc con của thẻ | `branch_tasks` | `status` | `mo`, `xong`, `huy` | `app/Models/BranchTask.php` |
| Mốc | `flow_milestones` | `kind` (`MilestoneKind`: `thanh_toan`, `cong_doan`), `status` | `MilestoneStatus`: `cho` «Chưa qua», `da_qua`, `huy` | `app/Enums/MilestoneKind.php`, `MilestoneStatus.php` |
| Đề nghị duyệt | `approval_requests` | `kind`, `status` | `ApprovalKind` (10): `bat_dau_chua_thanh_toan`, `bat_dau_chua_het_cho_luong`, `qua_moc_chua_thu`, `doi_moc_lui`, `huy_moc`, `chia_lai_dot`, `phi_phat_sinh`, `the_khong_tinh_phi`, `huy_luong`, `ngung_dinh_ky`. `ApprovalStatus`: `cho_duyet`, `da_duyet`, `tu_choi`, `rut`. | `app/Enums/ApprovalKind.php`, `ApprovalStatus.php` |
| Nhóm nguyên nhân trễ | `late_causes` | `CauseGroup`: `do_khach`, `do_co_quan`, `do_noi_bo`, `khac` | | `app/Enums/CauseGroup.php` |
| Chuyển việc tạm | `reassignments` | `kind`: `tam_thoi`, `han`; `status`: `dang`, `da_tra`, `giu` | | `app/Models/Reassignment.php` |
| Nhật ký luồng | `flow_events`, `flow_notes`, `flow_attachments` | `ScheduleEventKind`/`AuditAction` | | `app/Enums/AuditAction.php` |

### 1.8 Thanh toán, công nợ, đề nghị thanh toán, chi phí

| Thực thể | Bảng | Trạng thái / hằng | Nguồn |
|---|---|---|---|
| Khoản phải thu (đợt) | `case_receivables`, `receivable_adjustments` | `ReceivableStatus`: `mo` «Chưa thu», `da_thu`, `huy` | `app/Enums/ReceivableStatus.php` |
| Tiền thu | `case_payments` | `CasePayment::METHODS`: `chuyen_khoan`, `tien_mat`, `sepay`, `khac` | `app/Models/CasePayment.php` |
| Số dư trả trước / cọc | `customer_credits` | `KIND`: `chuyen_luong`, `thua`, `can_tru`, `hoan`, `hoan_tac`, `coc`, `phieu_rieng` | `app/Models/CustomerCredit.php` |
| Phiếu đề nghị thanh toán | `payment_requests`, `payment_request_lines`, `payment_request_templates` | trạng thái: chưa xác định trong mã đã đọc | migrations |
| Chi phí | `expenses`, `expense_files` | `ExpenseStatus`: `nhap`, `cho_duyet`, `da_duyet`, `tu_choi`, `huy`; `ExpenseKind`: `truc_tiep`, `gian_tiep`; `ExpenseCategory` 10 giá trị; `ExpensePaymentState`: `chua_chi`, `da_chi_mot_phan`, `da_chi` | `app/Enums/Expense*.php` |
| Tiền ra (ngân hàng) | `sepay_transactions` (`direction = out`), `cash_out_allocations` | `CashOutPurpose`: `chi_phi`, `hoan_khach`, `hoa_hong`, `chuyen_noi_bo`, `he_thong_khac`, `khac`; `CashOutSource`: `ngan_hang`, `tien_mat`, `khac`; `CashOutState`: `chua_phan_loai`, `phan_loai_mot_phan`, `da_phan_loai` | `app/Enums/CashOut*.php` |
| Giao dịch SePay | `sepay_transactions` | `STATUSES`: `chua_khop` «Chưa khớp», `da_khop` «Đã khớp», `bo_qua` «Bỏ qua», `tien_ra` «Tiền ra»; `SOURCES`: `webhook`, `poll`, `thu_cong`; kênh `SepayChannel`: `sph`, `ssp`, `chua_ro` | `app/Models/SepayTransaction.php`, `app/Services/Sepay/SepayChannel.php` |
| Kỳ tài chính | `finance_periods`, `finance_snapshots` | `mo`, `dang_khoa`, `khoa` — tháng đã khoá đọc từ bản chụp | `app/Models/FinancePeriod.php` |
| Hoa hồng | `commission_entries`, `commission_rates` | `du_kien`, `da_duyet`, `da_tra`, `huy`; vai trò mặc định `gioi_thieu`, `gt_chot`, `ho_tro`, `ctv_lam`, `khoan_az` (tỷ lệ một lần / dự án) | `app/Models/CommissionEntry.php`, `CommissionRate.php` |

### 1.9 Nhân sự, phòng ban, tài khoản

| Thực thể | Bảng | Trường / trạng thái | Nguồn |
|---|---|---|---|
| Nhân sự | `staff` | `code` (tiền tố `NV`/`CTV`), `type`: `nhan_vien`, `ctv` (slug `nhan-vien`, `cong-tac-vien`), `department_id`, `commission_role`, `is_active`, thông tin ngân hàng (chỉ hiện khi có quyền) | `app/Models/Staff.php` |
| Phòng ban | `departments` | `code`, `name`, `head_user_id`, `is_active`, `sort` | `app/Models/Department.php` |
| Tài khoản | `users` | `staff_id`, `role_id`, `is_active`, `must_change_password`, `ui_shell` (`UiShell`: `v1`, `v2`), `sso_subject` | `app/Models/User.php`, `app/Enums/UiShell.php` |
| Vai trò | `roles`, `role_permissions`, `role_disabled_modules` | `Role` mặc định: `admin`, `giam_doc`, `truong_bp`, `nhan_vien`; `RoleScope`: `own` «Chỉ việc của mình», `team` «Nhóm của mình», `all` «Tất cả» | `app/Enums/Role.php`, `RoleScope.php`, `app/Models/AccessRole.php` |

### 1.10 Lịch làm việc, thông báo, tin nhắn

| Thực thể | Bảng | Trạng thái / hằng | Nguồn |
|---|---|---|---|
| Mục lịch | `schedule_items` | `kind` (`ScheduleKind`: `viec`, `hop`, `cong_tac`, `khac`), `date`, `end_date` (nhiều ngày), `starts_at`, `ends_at`, `is_private`, `done_at`, `cancelled_at`; trạng thái suy ra `mo`/`xong`/`huy`; nhắc: `tgb_nhac`, `tgb_qua_han` | `app/Models/ScheduleItem.php`, `app/Enums/ScheduleKind.php` |
| Sự kiện lịch | `schedule_events` | `ScheduleEventKind` | `app/Enums/ScheduleEventKind.php` |
| Thông báo | `notifications` (bảng chuẩn Laravel) | `data` = `AttentionNotice` `{title, body, url, subject_type, subject_id, kind}`; `read_at` | `app/Notifications/AttentionNotice.php` |
| Cuộc trò chuyện | `conversations`, `conversation_members` | `TYPE`: `direct`, `group`, `department`, `subject` (theo hồ sơ), `assistant`; thành viên `owner`/`member`; `ai_enabled` | `app/Models/Conversation.php`, `ConversationMember.php` |
| Tin nhắn | `messages`, `message_attachments`, `message_mentions` | `KIND`: `text`, `file`, `system`, `ai_question`, `ai_answer`; `body` **mã hoá**; `edited_at`, `recalled_at`, `reply_to_id`, `flow_step_id` | `app/Models/Message.php` |

## 2. Vòng đời và quy tắc chuyển trạng thái

### 2.1 Chuỗi báo giá → hợp đồng → hồ sơ → công việc → thu tiền → chi phí → lợi nhuận

| Bước | Điều kiện / luật | Ai được làm (policy, quyền) | Nguồn |
|---|---|---|---|
| Lập báo giá | Trạng thái đầu `da_gui`. Giá khoá theo con số trên phiếu. | `QuotePolicy`; phạm vi `xem_bao_gia`/`thu_ly_bao_gia`; giao người thụ lý ngoài nhóm cần `quote.assign_handler` | `app/Policies/QuotePolicy.php`, `app/Services/Access/Visibility/QuoteVisibility.php` |
| Chốt báo giá | Chọn dòng → **mỗi dòng có tiền = một hồ sơ** với khoản phải thu, QR, hoa hồng dự kiến; dòng 0 đ không sinh hồ sơ; ghi `quote_acceptances`; cọc (`coc`) cấn vào đợt 1; kiểm yêu cầu hợp đồng của nhóm dịch vụ (`bat_buoc` chặn, `canh_bao` chỉ báo). Chốt hết dòng → `da_chot`, còn dòng → `da_chot_mot_phan`. | người thụ lý trong luật hẹp hoặc phạm vi Tất cả | `app/Services/Quote/CloseQuoteAction.php`, `app/Services/Contract/ContractRequirements.php` |
| Hợp đồng | `nhap` → `cho_ky` (gửi ký) → `hieu_luc` (xác nhận: có `signed_on` không ở tương lai, có người ký phía khách, ≥1 tệp `ban_ky`) ; `huy` từ mọi trạng thái; rút về `nhap` từ `cho_ky`. | tạo/sửa: `contract.manage`; xác nhận: `contract.confirm`; huỷ hợp đồng **đang hiệu lực**: thêm `contract.cancel_active`; xuất: `contract.export` | `app/Policies/ContractPolicy.php`, `app/Services/Contract/ConfirmContractAction.php`, `ContractRules.php` |
| Tạo luồng | Khi chốt (và mỗi kỳ định kỳ) nếu nhóm dịch vụ có quy trình (`workflow_templates`); không có → hồ sơ `da_chot`. | hệ thống | `app/Services/Workflow/CreateFlowAction.php` |
| Bắt đầu luồng | Tiền về đủ điều kiện (mốc thanh toán) hoặc luồng phụ thuộc xong; bắt đầu sớm phải qua đề nghị `bat_dau_chua_thanh_toan` / `bat_dau_chua_het_cho_luong`. | `flow.exception`, duyệt theo `Approvers` | `FlowStarter.php`, `StartFlowAction.php`, `Approvals/Approvers.php` |
| Làm bước | `cho_phan_cong` → `dang_lam` → (`cho_khach`/`cho_co_quan`) → `xong` hoặc `bo_qua`; bước sau chuyển `cho_toi_luot` → `cho_phan_cong`. Luồng đóng khi mọi bước xong, không nhánh mở, không mốc chờ. | người thực hiện / chịu trách nhiệm / được nhờ; giao người ngoài tầm: `work.assign_any`; giám sát mọi hồ sơ: `flow.supervise` | `StepTransitions.php`, `StepBlockers.php` |
| Thu tiền | Ghi `case_payments` vào đợt; đối soát SePay khớp giao dịch với hồ sơ. | `payment.record`; sửa khoản: `receivable.manage` (phạm vi Tất cả); đối soát: `reconcile.manage` | `app/Services/Payment/*`, `app/Services/Sepay/*` |
| Chi phí | `nhap` → `cho_duyet` → `da_duyet`/`tu_choi`; `huy`. Gửi chi/khớp tiền ra có trần. | nhóm quyền `expense.*` | `app/Services/Expense/*` |
| Hoa hồng | `du_kien` khi chốt → `da_duyet` → `da_tra`; thay đổi cơ sở tính sinh thông báo `commission_base_changed`. | `commission.view_all` để xem toàn bộ | `app/Services/Commission/*` |
| Lợi nhuận | `PROFIT_MGMT v1` tính toàn công ty theo tháng, biên tối đa 36 tháng; tháng đã khoá đọc bản chụp. | `finance.report` | `app/Services/Finance/Metrics/FinanceMetrics.php` |

### 2.2 Đề nghị duyệt — ai duyệt

Người duyệt giữ `approval.decide`, **không phải người đề nghị**, và có phạm vi Tất cả; hoặc khi bật `approval.heads_can_approve` thì trưởng bộ phận mà phạm vi chứa hồ sơ. Phạm vi `own` không bao giờ duyệt. Khi chỉ còn một người giữ `approval.decide` phạm vi Tất cả thì người đó tự quyết và được ghi nhật ký. Nguồn: `app/Services/Workflow/Approvals/Approvers.php`, `docs/WORKFLOW.md` 9.3.

### 2.3 Hạn, quá hạn, lý do trễ, giờ hạn

| Quy tắc | Chi tiết | Nguồn |
|---|---|---|
| Quá hạn (`qua-han`) | Bước `dang_lam` hoặc `cho_phan_cong` có `due_date` đã qua, so **theo ngày Việt Nam** (`FlowStep::isOverdue`). Bước `cho_khach`/`cho_co_quan`: hạn **tạm ngưng**, chỉ quá hạn nếu đã qua trước `waiting_since`. Hạn pháp lý (`legal_due_date`) **không** tạm ngưng. | `app/Models/FlowStep.php`, `docs/trang-chu/TIEN-DO-CONG-VIEC.md` 3 |
| Sắp hạn (`sap-han`) | Còn ≤ `remind.due_soon_days` (mặc định 1) ngày làm việc tới hạn nội bộ, hoặc ≤ `remind.legal_days` (3) tới hạn pháp lý. | `app/Services/Workflow/ReminderSweep.php` |
| Giờ hạn | Khoá `workflow.step_due_time_enabled` (mặc định **tắt**). Tắt: `due_time` không hiện; hạn chỉ ngày hết hạn lúc `work.end_time` (18:00). Bật: `due_time` dạng `HH:MM` giờ Việt Nam. | `app/Services/Workflow/StepDueTime.php`, `app/Support/WorkHours.php` |
| Lý do trễ | Khoá `workflow.late_reason_required` (mặc định **tắt**). Bật: tích xong/bỏ qua bước quá hạn và tích xong công đoạn bổ sung quá hạn phải chọn `late_cause` + `late_reason`. Miễn trừ (`late_exempt`) khi huỷ luồng / huỷ công đoạn / hệ thống / huỷ việc con / huỷ nhánh. | `app/Services/Workflow/StepLateness.php`, `docs/WORKFLOW.md` 9.x |
| Ngày làm việc | Thứ Bảy theo `work.saturday` (mặc định `0` = nghỉ), ngày nghỉ trong `holidays`. | `app/Services/Calendar/WorkCalendar.php` |

### 2.4 Công đoạn bổ sung, «Việc của tôi», Kanban, rà soát tuần, bản tin sáng

| Màn / cơ chế | Luật hiển thị | Quyền | Nguồn |
|---|---|---|---|
| Công đoạn bổ sung | Thẻ `cong_doan_bo_sung` trên luồng, có mốc `cong_doan`; luồng dừng ở mốc chưa qua → cảnh báo `dang-cho`. | `flow.exception` để giao/huỷ; kiểm quyền dưới khoá còn là việc mở | `app/Services/Workflow/*`, `docs/erp-2.0/VIEC-DE-SAU.md` |
| «Việc của tôi» `/cong-viec` | Bước **đang hoạt động** mà người xem là người thực hiện **hoặc** chịu trách nhiệm (hai nhóm hiển thị tách: «đang làm» vs «chịu trách nhiệm»), cộng việc được nhờ làm hộ (`reassignments`). | mọi người có `staff_id`; module `cong_viec` | `app/Http/Controllers/WorkController.php` |
| Kanban `/cong-viec/kanban` | Cột = tên bước của quy trình, thẻ = hồ sơ; theo từng phòng ban; không phải sếp thì chỉ phòng mình; tối đa 50 thẻ/cột. | `KanbanBuilder` | `app/Services/Reporting/KanbanBuilder.php` |
| Khối «Tiến độ công việc» trang chủ | Ba nhóm `dang-mo` / `chuan-bi` / `sap-mo` (không cộng lẫn); cảnh báo `qua-han`, `sap-han`, `phat-sinh`, `dang-cho`. Chỉ bật khi `sunprime.dashboard_blocks = true`. | `dashboard.manager` | `app/Services/Dashboard/WorkProgressBoard.php`, `docs/trang-chu/TIEN-DO-CONG-VIEC.md` |
| Rà soát tuần | `GET /bao-cao/cong-viec/ra-soat-tuan` (JSON) gom theo người chịu trách nhiệm; giao diện web chưa có. | `report.view` | `app/Services/Workflow/Reports/WeeklyLateReview.php`, `docs/WORKFLOW.md` 9.x |
| Bản tin sáng | Khoá `digest.morning_enabled` (mặc định **tắt**); thông báo `kind` = `tong_hop_sang` (cá nhân) / `tong_hop_sang_phong` (trưởng phòng); gửi theo cron. | | `app/Services/Digest/MorningDigest.php` |
| Nhắc việc (`ReminderSweep`) | Loại: `loi_nho`, `loi_nho_phong`, `cho_phan_cong`, `cho_phan_cong_sep`, `cho_khach`, `cho_duyet`, `sap_den_han`, `qua_han`, `han_phap_ly`, `qua_cam_ket`, `het_han_chuyen_tam`; ngưỡng theo `remind.*` (mục 8). Tránh nhắc lặp theo `reminder_logs`. | | `app/Services/Workflow/ReminderSweep.php` |

## 3. Lịch làm việc (Thời gian biểu)

Nguồn: `app/Services/Schedule/ScheduleCalendar.php`, `SchedulePage.php`, `ScheduleReach.php`, `app/Http/Controllers/ScheduleController.php`, `app/Policies/ScheduleItemPolicy.php`, `docs/erp-2.0/thoi-gian-bieu/DAC-TA.md`.

### 3.1 Bảy nguồn mục lịch

| Mã nguồn | Nhãn | Lấy từ | Ghi chú hiển thị |
|---|---|---|---|
| `lich` | Lịch làm việc | `schedule_items` | Có `kind` `viec/hop/cong_tac/khac`, có thể riêng tư, nhiều ngày |
| `hoat_dong` | Hoạt động CRM | `activities` | theo `due_on`/`starts_at` |
| `buoc` | Công việc hồ sơ | `flow_steps` có hạn | kiểu `thuc_hien` (mình làm) / `chiu_trach_nhiem` |
| `viec_con` | Việc con thẻ phát sinh | `branch_tasks` | |
| `han_thu` | Hạn thanh toán | `case_receivables` có hạn | chỉ người thấy nợ |
| `ban_giao` | Bàn giao hồ sơ | `case_deliveries` | |
| `hop_dong` | Hợp đồng hết hạn | `contracts` | **nguồn thứ 7**, tài liệu cũ còn ghi «sáu nguồn» — mã thắng |

### 3.2 Cờ và trường của một mục

| Trường | Ý nghĩa |
|---|---|
| `masked` | `true` khi mục riêng tư của người khác: tiêu đề thay bằng «Bận» (`kind = ban`), không `url`, không mã, không số tiền, `status = null`, **không tính vào `summary`**. Danh sách tiêu đề che nằm ở `ScheduleCalendar::MASKED_TITLES`. |
| `private` | Mục `is_private` của chính mình (vẫn xem đầy đủ). |
| `read_only` | Người xem không có quyền sửa (nguồn không phải `lich`, hoặc ngoài tầm). App chỉ đọc nên luôn coi là chỉ đọc. |
| `date`, `end_date` | Mục nhiều ngày trả **một mục** cho mọi khoảng chạm vào nó, từ `date` tới `end_date`; app phải trải sang từng ngày khi vẽ. |
| `due_time` | `HH:MM` giờ Việt Nam; mốc thời gian ISO 8601 có `+07:00`. |
| `summary` | `{tong, qua_han, hom_nay, sap_toi}`; nhóm `hom_nay / sap_toi / qua_khu`. |

### 3.3 Phạm vi và giới hạn

| Quy tắc | Giá trị | Nguồn |
|---|---|---|
| Chế độ | `che_do = cua_toi` (của tôi) hoặc `duoi_quyen` (người dưới quyền); `kieu = ngay / tuan / thang / danh_sach`; tham số `nguoi`, `ngay`, `tu`, `den`, `kem_huy` | `SchedulePage.php` |
| Giới hạn khoảng | Một người: tối đa **92 ngày**; nhóm: **45 ngày**; danh sách mặc định −30/+60 ngày (nhóm −14/+30); tối đa **2000 mục** (cắt bớt). | `SchedulePage::MAX_DAYS`, `MAX_DAYS_GROUP`, `ScheduleCalendar::MAX_ENTRIES` |
| Ai thấy ai | Theo tầm nhìn nhân sự `User::visibleStaffIds()` (`own` → chỉ mình; `team` → cấp dưới đệ quy; `all` → mọi người). Xem **nội dung** mục của người khác qua `ScheduleItemPolicy::view`; mục riêng tư chỉ chủ mục. | `ScheduleReach.php`, `ScheduleItemPolicy.php` |
| Quyền tạo | `can.create` = người xem có `staff_id`; tạo cho người khác `can.assign` = quyền `schedule.assign`; đổi người thực hiện/chịu trách nhiệm qua `ScheduleReach::canChangePerformer/Responsible`. Thông điệp lỗi: `MSG_NO_STAFF`, `MSG_NO_ASSIGN`, `MSG_OUT_OF_REACH`, `MSG_NOT_EMPLOYEE`. | `ScheduleReach.php`, `SchedulePage.php` |
| Trả lỗi | 403 ngoài tầm; 422 sai tham số (ngày, khoảng quá dài). | `docs/erp-2.0/thoi-gian-bieu/DAC-TA.md` 7 |
| Giờ làm việc trả kèm | `options.work_hours` từ `work.*` để vẽ lưới ngày | `SchedulePage.php` |

## 4. Tài chính

### 4.1 Mã đo (KPI) — `app/Services/Reporting/Resources/FinanceKpis.php`, `ReceivableKpis.php`

| Mã | Phiên bản / thẻ | Nghĩa ngắn |
|---|---|---|
| `CASH_IN` | v1 → «CASH_IN v1» | Tiền vào ngân hàng trong kỳ (toàn công ty) |
| `CASH_OUT` | v1 | Tiền ra ngân hàng |
| `CASH_OUT_OFFBANK` | v1 | Chi ngoài ngân hàng (tiền mặt, khác) |
| `CASH_NET`, `CASH_ALLOCATED`, `CASH_UNALLOCATED` | v1 | Ròng; đã gán hồ sơ; chưa gán |
| `CREDIT_BALANCE`, `DEPOSIT_HELD`, `CREDIT_FREE` | v1 | Số dư trả trước; cọc đang giữ; số dư tự do |
| `COMMISSION_PAYABLE`, `COMMISSION_PAID`, `COMMISSION_COMMITTED`, `COMMISSION_PROJECTED`, `COMMISSION_APPROVED` | v1 | Hoa hồng phải trả / đã trả / cam kết / dự kiến / đã duyệt |
| `EXPENSE_DIRECT`, `EXPENSE_INDIRECT` | v1 | Chi phí trực tiếp / gián tiếp |
| `MARGIN_COMMITTED_EST` | v1 | Biên ước tính theo cam kết |
| `PROFIT_MGMT` | v1 | Lợi nhuận quản trị theo tháng |
| `CASH_IN_SSP` | v1 | Tiền vào kênh SSP |
| `AR_OPEN` | «Còn phải thu» | = `AR_OVERDUE_TERM` + `AR_DUE_TODAY` + `AR_NOT_DUE` + `AR_UNDATED` (đẳng thức bắt buộc) |
| `AR_RECEIVABLE`, `AR_PAID`, `AR_OVERPAID` | | Tổng phải thu; Đã thu vào hồ sơ; Trả dư |
| `CRM_*` (`ACT_DUE`, `ACT_OVERDUE`, `FUNNEL`, `LOST`, `NEW`, `OPEN`, `WEIGHTED`, `WIN_RATE`, `WON`, `WON_VALUE` v2) | | Phễu CRM |
| `QUOTE_CREATED`, `QUOTE_ISSUED`, `SALES_COMMITTED_GROSS`, `SALES_COMMITTED_LIVE`, `SALES_LEGACY_UNLINKED`, `SALES_LINES_ACCEPTED`, `SALES_LINE_CLOSE_RATE`, `SERVICE_ACCEPTED`, `SERVICE_DELIVERED` | | Kinh doanh / giao nhận |

Cấm cộng: `AR_OPEN` với `CREDIT_BALANCE`, `SALES_COMMITTED_*` hoặc `CASH_IN` (khác bản chất). Mọi mã có `version`; app hiển thị kèm thẻ «v1» như web.

### 4.2 «Toàn công ty» vs dữ liệu đang lọc

| Nguồn số | Phạm vi | Quyền | Ghi chú |
|---|---|---|---|
| `FinanceMetrics` (`/tai-chinh*`, các `CASH_*`, `PROFIT_MGMT`…) | **Luôn toàn công ty**, nhãn «Toàn công ty» | `finance.report` | Không theo người xem; tháng khoá đọc `finance_snapshots`; biên tối đa 36 tháng (`MARGIN_MAX_MONTHS`) |
| Sổ công nợ `/thanh-toan` và bốn phép đo `AR_*` trên trang | Phạm vi `phu_trach_ho_so` (người thụ lý trong tầm nhìn; Tất cả thấy hết) — **hẹp hơn** quyền mở hồ sơ, kèm nhãn phạm vi `ScopeLabel::forCaseScope` | `CaseFilePolicy::viewAny`; xuất Excel: `debt.export` | `app/Services/Payment/DebtLedger.php`, `app/Services/Access/Visibility/ScopeLabel.php` |
| Trang chủ | Khối theo quyền (`DashboardViewModel`); số nợ cũ (`debt`) sắp bỏ, thay bằng `AR_OPEN` | | `app/Http/Controllers/DashboardController.php` |

### 4.3 Công nợ theo hồ sơ

| Mục | Giá trị | Nguồn |
|---|---|---|
| Tham số URL `/thanh-toan` | `q` (tìm), `trang_thai` ∈ `con_no`, `qua_han`, `den_han_hom_nay`, `chua_xac_dinh_han`, `da_thu_du`, `thieu_hoa_don`, `tat_ca`; 25 dòng/trang. **Không có tham số `ho_so`** trong `PaymentController::index` — lọc theo hồ sơ dùng `q` hoặc mở trang hồ sơ `/ho-so/{case}` (thẻ công nợ). | `app/Http/Controllers/PaymentController.php`, `DebtLedger::STATUSES` |
| Nợ của hồ sơ | `RECEIVABLE_EXPR` (tổng phải thu còn hiệu lực = khoản chưa huỷ + điều chỉnh; không có khoản → `total_amount`) trừ `PAID_SUBQUERY` (cộng từ sổ), không âm. | `DebtLedger.php`, `CaseFile::outstanding()` |
| Nhóm hạn | `qua_han`, `den_han_hom_nay`, `chua_den_han`, `chua_xac_dinh_han` (chia con: chờ mốc, chưa có căn cứ, hồ sơ cũ không đợt, chưa phân loại) từ một lượt `DebtMeasures`; ngày xét là hôm nay giờ Việt Nam. | `app/Services/Payment/DebtMeasures.php` |
| Hoá đơn trên sổ nợ | So phần **xuất được** với đã xuất; khối `khong_xuat` là thu hộ. | `PaymentController::invoiceState` |
| Số dư hồ sơ (`so_du_ho_so`) | Cờ `sunprime.so_du_ho_so` (mặc định `false`) bật bảng số dư đồng bộ; app không phụ thuộc. | `config/sunprime.php` |

### 4.4 Trần chi và SePay (mức khái niệm)

| Mục | Luật | Nguồn |
|---|---|---|
| Trần chi ngoài ngân hàng | `cashout.offbank_max_khac`, `cashout.offbank_max_chuyen_noi_bo` (trống = không giới hạn) đặt ở Cài đặt hệ thống; hoàn theo hồ sơ có trần bằng tiền đã thu. | `app/Services/Settings/SystemSettingRegistry.php`, `VIEC-DE-SAU.md` |
| SePay | Webhook `/webhook/sepay*` và quét định kỳ `/cron/*` ghi `sepay_transactions`; đối soát `/doi-soat*` khớp giao dịch vào hồ sơ (`da_khop`), bỏ qua, hoặc đánh dấu tiền ra để phân loại ở `/tien-ra*`. Kênh `sph`/`ssp` nhận diện theo tiền tố nội dung chuyển khoản. | `routes/web.php`, `app/Services/Sepay/*`, `app/Services/Reconcile/*` |
| Kỳ khoá | Tháng `khoa` không ghi được; `sunprime.finance_period.enforce` mặc định bật. | `config/sunprime.php` |

## 5. Phân quyền

### 5.1 Mô hình

| Thành phần | Nội dung | Nguồn |
|---|---|---|
| Vai trò là dữ liệu | Bảng `roles` (admin cố định `AccessRole::ADMIN = 'admin'`), `role_permissions` (khoá `Permission`), `role_disabled_modules`. Vai trò mặc định `admin`, `giam_doc`, `truong_bp`, `nhan_vien` chỉ là **bộ seed**. | `app/Models/AccessRole.php`, `RoleDisabledModule.php` |
| Quyền | Enum `Permission` **60 khoá**, chia 8 module `PermissionGroup`: `tong_quan`, `khach_hang_crm`, `kinh_doanh`, `ho_so`, `cong_viec`, `tai_chinh`, `nhan_su`, `thiet_lap`. `kinh_doanh`, `ho_so`, `tai_chinh` yêu cầu `khach_hang_crm` bật. | `app/Enums/Permission.php`, `PermissionGroup.php` |
| Phạm vi | `RoleScope` `own/team/all`; `canHeadDepartment()` = khác `own`. Một số quyền chỉ có nghĩa với phạm vi Tất cả (`needsAllScope()`): `receivable.manage`, `payment_request.issue`, `customer.edit_any`, `quote.assign_handler`, `flow.supervise`, `work.assign_any`, `crm.assign_owner`. | `app/Enums/Permission.php`, `RoleScope.php` |
| Admin | `User::isAdmin()` luôn đủ quyền và đủ module **trừ** chat 1-1/nhóm (`ConversationPolicy` từ chối admin không phải thành viên). `/cai-dat/he-thong*` trả **404** cho người không phải admin. | `app/Models/User.php`, `app/Http/Middleware/EnsureAdminOrNotFound.php`, `docs/nhan-tin/KE-HOACH.md` 6 |
| Tầm nhìn | `visibleStaffIds()`: `all` → `null` (không lọc), `team` → mình + cấp dưới đệ quy, `own` → mình. `handledStaffIds()`: tập người mình được «thụ lý thay», không bao giờ là toàn bộ. `hasWidePermission(p)` = có quyền `p` và phạm vi Tất cả. | `app/Models/User.php`, `app/Services/Access/Visibility/StaffReach.php` |

### 5.2 Quyền module và middleware

| Cơ chế | Luật | Nguồn |
|---|---|---|
| Nhóm middleware auth | `['auth', 'auth.session', 'account.active', 'password.changed', 'module.access']` | `routes/web.php`, `bootstrap/app.php` |
| `module.access` (`EnsureModuleEnabled`) | Tra `ModuleMap` route → module; module tắt cho vai trò → 403. Route ngoài module (`OUTSIDE`): `dashboard`, `logout`, `notification.*`, `chat.*`, `saved-view.*`, `password.*`, `telegram.*`, `shell.session`, `api.fields`, `api.industries`, `system-setting.*`, `ai.*` → luôn qua. | `app/Services/Access/ModuleMap.php`, `ModuleGate.php` |
| Route chéo module | `case.receivable*`, `customer.credit*`, `customer.*-request*` → `tai_chinh`; `ai.case.*` → `ho_so`; `ai.document.*` → `khach_hang_crm`; `dashboard.progress.*` → `tong_quan` | `ModuleMap::CROSS` |
| Ngoại lệ việc được giao | `AssignedWorkPass`: người đứng tên bước vẫn mở được bước/hồ sơ dù module `ho_so` tắt (QVM-03/04). | `app/Services/Access/AssignedWorkPass.php`, `QuyenVaoModuleTest` |
| Test hợp đồng | `tests/Feature/Erp2/Quyen/QuyenVaoModuleTest.php`: mọi route đều có module hoặc nằm `OUTSIDE`; admin luôn đủ; trang chủ/thông báo/chat mở với mọi vai. | |

### 5.3 Các quyền quan trọng với app chỉ đọc

| Khoá | Ảnh hưởng hiển thị |
|---|---|
| `dashboard.manager` | Khối Tiến độ công việc, số liệu quản lý trên trang chủ |
| `report.view` | `/bao-cao/*`, rà soát tuần |
| `finance.report` | Toàn bộ `/tai-chinh*` và mọi `CASH_*`/`PROFIT_*` |
| `payment.record`, `receivable.manage`, `debt.export` | Nút thu tiền; sửa khoản; xuất Excel nợ |
| `contract.manage`, `contract.confirm`, `contract.cancel_active`, `contract.export` | Nút tạo/sửa; «Xác nhận hiệu lực»; «Huỷ» với hợp đồng hiệu lực; xuất |
| `flow.supervise`, `flow.exception`, `approval.decide`, `work.assign_any`, `workload.reassign` | Thao tác trên luồng, đề nghị, giao việc, chuyển việc |
| `schedule.assign` | Tạo lịch cho người khác |
| `commission.view_all`, `credit.manage`, `reconcile.manage`, `expense.*` | Hoa hồng toàn công ty; cấn trừ số dư; đối soát; chi phí |
| `staff.manage`, `customer.edit_any`, `quote.assign_handler`, `crm.assign_owner` | Nhân sự; sửa mọi khách; giao người thụ lý ngoài nhóm |

Giao diện web ẩn/hiện theo `can()`/`@can` và theo `User::canEnterModule()`; JSON của các màn (`app/Services/Finance/Screens/DebtScreenJson.php`, `SchedulePage`) trả cờ `can.*` — **app nên dựa vào cờ máy chủ trả về, không tự suy từ vai trò**.

### 5.4 Phạm vi có tên (Visibility) — `app/Services/Access/Visibility/*`

| Đối tượng | Phạm vi đọc | Phạm vi ghi / hẹp |
|---|---|---|
| Hồ sơ (`CaseVisibility`) | `xem_ho_so`: người thụ lý trong tầm nhìn, **hoặc** mình đứng tên một bước (mọi trạng thái), **hoặc** trưởng phòng có bước. `phu_trach_ho_so`: chỉ vế đầu — dùng cho sổ công nợ, thẻ nợ, Excel nợ, «hồ sơ gần đây». | `thu_ly_ho_so`: thụ lý trong luật hẹp, hoặc Tất cả + `flow.supervise` |
| Báo giá (`QuoteVisibility`) | `xem_bao_gia`: người thụ lý trong tầm nhìn; **không** có vế «người giữ bước»; báo giá chưa giao chỉ Tất cả thấy | `thu_ly_bao_gia` (mặc định quyền `payment_request.issue`) |
| Khách (`CustomerVisibility`) | `danh_ba`: mọi khách (PV-N1). `xem_khach`: Tất cả; thụ lý khách; có hồ sơ dính khách trong `xem_ho_so`; khách có hồ sơ/báo giá vô chủ; khách «trần». `tien_khach`: tiền của khách không có hồ sơ (phiếu riêng, số dư) — hẹp hơn `xem_khach`. | `thu_ly_khach`: Tất cả + `customer.edit_any`, hoặc thụ lý khách/hồ sơ; `phat_hanh_phieu_rieng` |

### 5.5 Cổng thông báo RR4

`InAppNotifier::send/sendMany/toStaff` gửi **không kiểm** — chỉ mã Workflow được dùng. Mã ngoài Workflow phải đi `sendAbout/toStaffAbout` qua `NoticeAudience` (RR4): người nhận phải xem được đối tượng (policy) và có quyền của loại thông báo; quyền «toàn công ty» (`dashboard.manager`, `finance.report`, `commission.view_all`, `reconcile.manage`, `expense.*`, `staff.manage`) mở rộng tập nhận. Test: `tests/Feature/Erp2/Quyen/ThongBaoTest.php` ca «ma ngoai Workflow chi gui tin trong ung dung qua cua RR4 (sendAbout, toStaffAbout)». Telegram không gửi cho tài khoản khoá hoặc nhân sự đã nghỉ. Nguồn: `app/Services/Notify/InAppNotifier.php`, `app/Services/Access/NoticeAudience.php`.

### 5.6 Phiên đăng nhập và đăng nhập chung

| Mục | Giá trị | Nguồn |
|---|---|---|
| Phiên | driver `database`, `SESSION_LIFETIME` mặc định 120 phút, không hết khi đóng trình duyệt; `auth.session` vô hiệu phiên khác khi đổi mật khẩu | `config/session.php` |
| Khoá đăng nhập | 5 lần sai trong 15 phút → khoá 15 phút, tăng dần tới 30 phút; bậc khoá nhớ 24 giờ | `app/Services/Auth/LoginThrottle.php` |
| Chặn | `account.active`: `users.is_active = false` hoặc nhân sự nghỉ → đăng xuất; `password.changed`: `must_change_password` → ép `/doi-mat-khau` | `bootstrap/app.php` |
| SSO | `/dang-nhap/chung` (OIDC qua Socialite, dịch vụ Authentik). Bật chỉ khi `SSO_ENABLED` **và** đủ địa chỉ, mã ứng dụng, khoá. Khớp theo `users.sso_subject`; lần đầu khớp email **đã xác thực**; không tự tạo tài khoản; tài khoản khoá bị từ chối. Đăng xuất web không đăng xuất SSO; `must_change_password` vẫn áp. | `app/Services/Sso/SsoSettings.php`, `docs/dang-nhap-chung/BAN-GIAO.md` 2, 7 |
| Ảnh hưởng app | App chưa có API token riêng; đăng nhập qua WebView dùng cookie phiên web (chưa xác định trong mã có endpoint cấp token). | — |

## 6. Thông báo và tin nhắn

### 6.1 Thông báo «Cần chú ý» `/can-chu-y`

| Mục | Giá trị | Nguồn |
|---|---|---|
| Loại `NoticeType` (11) | `waiting_assignment`, `legal_deadline`, `promise_overdue`, `reassignment_expired`, `reassignment_kept`, `period_backlog`, `period_unpaid`, `commission_base_changed`, `quote_deposit`, `staff_left_with_work`, `receivable_due_conflict` | `app/Enums/NoticeType.php` |
| Quyền theo loại | `promise_overdue`, `receivable_due_conflict` → `payment.record`; `reassignment_*` → `workload.reassign`; `period_unpaid` → `flow.exception`; `commission_base_changed` → `commission.view_all`; `quote_deposit` → `credit.manage`; `staff_left_with_work` → `staff.manage`; còn lại không cần | `NoticeType::requiredPermission()` |
| Nhắc Workflow | `kind` khác do `ReminderSweep`/`MorningDigest` ghi (mục 2.4), vẫn ở bảng `notifications` | |
| Lọc khi đọc | `User::visibleNotifications()` qua `NoticeVisibility`: ẩn thông báo thuộc module đã tắt; `unreadNoticeCount()` | `app/Services/Access/NoticeVisibility.php` |
| Trang | 30 dòng/trang; `POST /can-chu-y/{notification}/da-doc`, `POST /can-chu-y/da-doc-het` | `app/Http/Controllers/NotificationController.php` |
| Kênh | Trong app (bảng `notifications`); Telegram cá nhân (`TelegramChannel`, timeout 3 s, ngắt mạch 5 phút khi lỗi); Telegram nhóm (`TelegramNotifier`, 5 s). Liên kết Telegram tại `/tai-khoan/telegram`. **Không có push mobile.** | `app/Services/Notify/TelegramChannel.php`, `TelegramNotifier.php` |

### 6.2 Tin nhắn `/tin-nhan`

| Mục | Giá trị | Nguồn |
|---|---|---|
| Quyền vào cuộc | `direct`: đúng 2 thành viên; `group`: thành viên chưa `left_at`; `department`: nhân sự phòng hoặc người được xem phòng; `subject`: `CaseFilePolicy::view`; `assistant`: chỉ chủ hộp, **không ai gửi được**. Admin không được vào `direct/group` nếu không là thành viên. | `app/Policies/ConversationPolicy.php`, `docs/nhan-tin/KE-HOACH.md` 6 |
| Thời gian thực | Reverb (WebSocket); lỗi → dự phòng polling: cuộc đang mở `GET /tin-nhan/{conversation}/moi` mỗi **10 s** (tham số `sau` = id cuối, `tu` = mốc ISO máy chủ cấp); badge `GET /tin-nhan/chua-doc` mỗi **30 s** (route `session.readonly`, không ghi phiên); mất mạng dung sai 10 s; `Broadcaster` ngắt mạch 60 s. | `resources/js/chat-engine.js` (`POLL_UNREAD_MS`), `docs/nhan-tin/PHIEN-CHI-DOC-POLLING.md` |
| Tải tin | 50 tin/trang, cuộn lên tải cũ hơn (`GET /tin-nhan/{conversation}/tin?before=`) | `config/sunprime.php` `chat.page_size`, `MessageFeed::page` |
| Đã đọc | `POST /tin-nhan/{conversation}/da-doc` đặt `last_read_message_id` (chỉ tiến) và xoá `notified_at`. Chưa đọc = tin có `id >` mốc, không do mình gửi, không thu hồi, không tin hệ thống. | `app/Services/Chat/MarkReadAction.php`, `ConversationInbox.php` |
| Nhắc chưa đọc | Cron 5 phút: tin 1-1 hoặc nhắc tên chưa đọc sau **3 phút** (trong cửa sổ 60 phút) → thông báo trong app, **không kèm nội dung**; tắt được theo cuộc (`/tat-thong-bao`). | `app/Services/Chat/ChatUnreadNotifier.php` |
| Giới hạn | Sửa tin trong 15 phút; 4000 ký tự; nhóm tối đa 50 người; 5 tệp/tin, 10 MB/tệp, tệp hết hạn 90 ngày (cảnh báo từ ngày 83); ảnh thu về 1600 px WebP, thumbnail 320 px. | `config/sunprime.php` `chat.*` |
| Ảnh hưởng app | Nội dung tin mã hoá tại CSDL, chỉ đọc được qua API web có phiên. Không có push; app muốn badge phải poll `/tin-nhan/chua-doc` (nhẹ, không ghi phiên) với chu kỳ ≥ 30 s. | |

## 7. Trợ lý AI

Nguồn: `app/Services/Ai/*`, `config/ai.php`, `routes/web.php`, migration `2026_12_29_100100_nhat_ky_luot_goi_ai.php`, `docs/tro-ly-ai/KE-HOACH.md` (bảng «Điều chỉnh phạm vi 2026-12-16» thắng phần còn lại).

### 7.1 Đã có trên `main`

| Hạng mục | Chi tiết |
|---|---|
| Cài đặt admin `/cai-dat/he-thong/tro-ly-ai` | GET/PUT cài đặt; PUT/DELETE `khoa-api` (khoá API lưu mã hoá, chỉ lưu `ai.api_key_set_at` để hiển thị «đã đặt lúc»); POST `thu-ket-noi`; POST `goi-y`; GET `chi-phi`; GET/PUT `nguoi-dung`, PUT `nguoi-dung/{user}` (giới hạn theo người). Chỉ admin (404 với người khác). |
| Khoá cài đặt (`AiSettings`, `AiUserLimits`) | `ai.enabled`, `ai.api_key`, `ai.api_key_set_at`, `ai.monthly_cap_usd` (mặc định cấu hình 80 USD, trần tối đa 2000), `ai.daily_calls_per_user` (mặc định 60, tối đa 500), `ai.user_limits`, `ai.user_monthly_cap_usd` |
| Tính năng `AiFeature` | `tom_tat_ho_so` (module `ho_so`), `soan_nhap` (`ho_so`), `doc_giay_to` (`khach_hang_crm`, **tắt mặc định** `default_on = false`), `goi_y_cai_dat`, `thu_ket_noi` (admin). Mô hình mặc định một dòng Opus, chỉnh `effort` `low/medium/high`; `thu_ket_noi` dùng Haiku. |
| Endpoint người dùng | `POST /ho-so/{case}/tro-ly/tom-tat` (`ai.case.summarize`), `POST /ho-so/{case}/tro-ly/soan-nhap` (`ai.case.draft`), `POST /tro-ly/doc-giay-to` (`ai.document.read`), `GET /tro-ly/tinh-trang` (`ai.status`), `POST /tro-ly/luot/{log}/danh-gia` (`ai.log.rate`); throttle 20/phút. |
| Cổng `AiGateway` | Thứ tự kiểm: công tắc tổng → có khoá → công tắc tính năng → giá mô hình → người dùng không bị chặn và vào được module → trần tháng công ty → trần tháng người → số lượt/ngày. **Luôn ghi một dòng `ai_usage_logs`** dù từ chối. |
| Mức ngân sách `AiBudget` | `binh_thuong`, `canh_bao` (≥ 70 %), `chi_viec_thiet_yeu` (≥ 90 %, chỉ tính năng `essential`), `het_tran` |
| Trạng thái lượt `AiCallStatus` | `ok`, `refused`, `truncated`, `invalid`, `error` |
| Bảng `ai_usage_logs` | `user_id`, `feature`, `subject_type/id`, `model`, `effort`, `status`, `stop_reason`, `provider_message_id`, token vào/ra/cache, `cost_micro_usd`, `duration_ms`, `output_text` (mã hoá, chỉ khi `store_output`), `error_code`, `kept`, `kept_at` |
| Nhật ký | `AuditAction::ai.settings_changed`, `ai.api_key_changed` |

### 7.2 Chưa có

| Hạng mục | Tình trạng |
|---|---|
| Hộp AI riêng trả lời thật (`assistant`), `@AI` trong cuộc (`ai_question/ai_answer`) | Chỉ chừa kiểu dữ liệu; `ConversationPolicy::send` luôn từ chối. Hoãn tới khi ERP 2.0 ổn định. |
| Ra lệnh / giao việc cho AI, chạy nền theo lịch, tạo file | Hoãn hoặc bỏ (giai đoạn 3–6). |
| Gợi ý theo thói quen, AI bảo trì mã nguồn, cổng dùng chung | Bỏ (quyết định 2026-12-16). |
| `doc_giay_to` bật thật | Chờ xong việc pháp lý về gửi CCCD ra nước ngoài. |

App mobile giai đoạn 1: chỉ cần hiển thị kết quả tóm tắt nếu mở trang hồ sơ web; không gọi endpoint AI trực tiếp.

## 8. Cờ cấu hình ảnh hưởng hiển thị

### 8.1 Cài đặt hệ thống (`app_settings`, sửa tại `/cai-dat/he-thong`, admin) — `app/Services/Settings/SystemSettingRegistry.php`, `app/Models/AppSetting.php`

| Khoá | Mặc định | Ảnh hưởng |
|---|---|---|
| `work.start_time` / `work.lunch_start` / `work.lunch_end` / `work.end_time` | 09:00 / 12:00 / 13:00 / 18:00 | Lưới giờ lịch; hạn chỉ ngày hết lúc `work.end_time` |
| `work.saturday` | `0` | Thứ Bảy có là ngày làm việc (tính «ngày làm việc» cho nhắc hạn) |
| `remind.overdue_time` | 09:00 | Giờ quét nhắc quá hạn |
| `digest.morning_enabled` | `false` | Bản tin sáng |
| `workflow.late_reason_required` | `false` | Bắt buộc lý do trễ |
| `workflow.step_due_time_enabled` | `false` | Hiện/ẩn giờ hạn bước |
| `cashout.offbank_max_khac`, `cashout.offbank_max_chuyen_noi_bo` | trống | Trần chi ngoài ngân hàng |
| `approval.heads_can_approve` | `0` | Trưởng bộ phận được duyệt đề nghị |
| `close.auto_dossier` | `1` | Tự sinh bộ hồ sơ khi chốt |
| `quote.rounding_step` | chưa xác định trong mã đã đọc | Bước làm tròn báo giá |
| `remind.delegation_days` / `unassigned_days` / `unassigned_boss_days` / `waiting_customer_days` / `approval_days` / `due_soon_days` / `legal_days` / `receivable_due_days` | 1 / 1 / 2 / 3 / 1 / 1 / 3 / 3 (ngày làm việc) | Ngưỡng nhắc việc |
| `remind.nhac_lai_moi_ngay` | 3 (ngày lịch) | Nhắc lại tối đa |
| `ai.*` | xem 7.1 | Trợ lý AI |

### 8.2 `config/sunprime.php` (không sửa được từ giao diện)

| Khoá | Mặc định | Ảnh hưởng |
|---|---|---|
| `display_timezone` | `Asia/Ho_Chi_Minh` | Mọi ngày giờ hiển thị |
| `dashboard_blocks` | `false` | Bật khối trang chủ mới (Tiến độ công việc…) |
| `dashboard_cache`, `dashboard_cache_ttl` | `false`, 60 s | Bộ đệm trang chủ |
| `so_du_ho_so`, `so_du_ho_so_dong_bo` | `false` | Bảng số dư hồ sơ |
| `finance_period.enforce` | `true` | Khoá kỳ tài chính |
| `vat_rates`, `default_vat_rate` | `[0,5,8,10]`, 8 | Thuế suất |
| `chat.*` | xem 6.2 | Giới hạn chat |
| `case_seq_start` | 10 | Số thứ tự hồ sơ trong ngày bắt đầu từ 10 |
| `brand.hotline`, `brand.name` | — | Chân trang, email |
| `ui_shell` theo tài khoản (`users.ui_shell`, `/nhan-su/tai-khoan/{user}/giao-dien`) | `v1`/`v2` | Khung giao diện web; WebView phải chấp nhận cả hai |

## 9. Việc còn mở ảnh hưởng tới mobile (từ `docs/erp-2.0/VIEC-DE-SAU.md`)

| Việc | Ảnh hưởng tới app |
|---|---|
| Ba khoá Workflow (`late_reason_required`, `step_due_time_enabled`, `digest.morning_enabled`) backend xong, **chưa bật** | App không được giả định có `due_time`; đọc cờ từ máy chủ |
| Rà soát tuần chỉ có JSON, chưa có giao diện web | Không có trang để mở; app chỉ đọc JSON nếu có `report.view` |
| Giao diện v2 chưa trải lịch nhiều ngày theo `end_date`; `ScheduleDigest` chưa gồm lịch đang diễn ra | App tự trải `date → end_date`; bản tin có thể thiếu mục |
| Lọc lịch nhiều ngày quét cả quá khứ (chưa có chỉ mục `ends_at`) | Có thể chậm với khoảng dài; giữ khoảng ngắn |
| Trang chủ: khối mới chờ bật cờ trên staging; số nợ cũ sắp bỏ, thay `AR_OPEN` | Dùng `AR_OPEN`, không bám `debt` |
| Phân trang khối tiến độ làm rơi `ky/tu/den/so_sanh` | Khi mở link từ app, truyền lại bộ lọc |
| `chat.poll` 10 s làm mất lỗi biểu mẫu (`_previous.url`) | Không ảnh hưởng app đọc; tránh gọi POST trong WebView song song |
| Chế độ xem đã lưu còn 403 ở `dong_bao_gia`, `so_du_khach`, `tien_ra_muc_dich` | App không mở sâu các màn này bằng saved view |
| Cảnh báo quyền quan trọng ở màn Vai trò; luật «người gửi ký không tự xác nhận» | Chưa có; đừng vẽ trước |
| Gói A/B hợp đồng (gửi ký không kèm báo giá; báo giá ghi nhanh) | Backend A có, giao diện chưa; B chưa làm |
| CI GitHub bị chặn, kiểm trên Mac mini | Không ảnh hưởng app |

## 10. Mâu thuẫn tài liệu ↔ mã (mã thắng)

| Tài liệu | Nói gì | Mã |
|---|---|---|
| `docs/phan-quyen/BAN-GIAO.md` | 43 quyền, 10 nhóm | `Permission` 60 khoá, 8 `PermissionGroup` |
| `docs/WORKFLOW.md` (đầu tệp) | «sếp = admin/giam_doc», `canEditMoney` | Thay bằng quyền theo vai trò dữ liệu (`approval.decide`, `flow.exception`, `payment.record`…) |
| `docs/erp-2.0/thoi-gian-bieu/DAC-TA.md` | «sáu nguồn» | `ScheduleCalendar::SOURCES` có 7 (thêm `hop_dong`) |
| `docs/WORKFLOW.md` 2 (công nợ) | Bộ lọc nợ cũ | Nay `DebtLedger::STATUSES` + `AR_*` KPI |
| `docs/erp-2.0/finance-core/HOP-DONG.md` | `thanh-toan?trang_thai=chua_den_han` | `DebtLedger::STATUSES` không có `chua_den_han` ở ô `trang_thai` (chỉ có trong nhóm đo) |
| Yêu cầu tài liệu này | `/thanh-toan?ho_so=` | `PaymentController::index` chỉ nhận `q`, `trang_thai` |
| `docs/nhan-tin/KE-HOACH.md` 11 | `@AI`, hộp AI trả lời | Chưa làm; `send` bị khoá ở kiểu `assistant` |
| Bản mẫu và MASTER-PROMPT ghi đường dẫn Đề nghị duyệt | `/de-nghi-thanh-toan` | `approval.index` là GET `/de-nghi` tại SHA web `341e1f38`. `/de-nghi-thanh-toan/{paymentRequest}` mở tệp phiếu đã phát hành. |
| Mục «Tài liệu» trong tab Thêm | Trang danh sách riêng | Web đặt tài liệu trong `/ho-so/{case}?tab=tai-lieu`. M1-UI mở danh sách `/ho-so` để chọn hồ sơ trên web. |

## 11. Bảng tra nhanh đường dẫn web để app mở

| Màn | URL | Module / quyền |
|---|---|---|
| Trang chủ | `/` | mở với mọi vai |
| Cần chú ý | `/can-chu-y` | mở với mọi vai |
| Việc của tôi / Kanban | `/cong-viec`, `/cong-viec/kanban` | `cong_viec` |
| Thời gian biểu | `/thoi-gian-bieu?kieu=&ngay=&che_do=&nguoi=` | `cong_viec` (route `schedule.*`) |
| Hồ sơ | `/ho-so`, `/ho-so/{case}` | `ho_so` (+ `AssignedWorkPass`) |
| Đề nghị duyệt | `/de-nghi` | Workflow, theo quyền của `ApprovalController` |
| Tài liệu | `/ho-so/{case}?tab=tai-lieu` | `CaseFilePolicy::view`. Vào từ danh sách `/ho-so` khi chưa chọn hồ sơ |
| Báo giá, Dịch vụ đã chốt | `/bao-gia`, `/dich-vu-da-chot` | `kinh_doanh` |
| Hợp đồng | `/hop-dong`, `/hop-dong/{contract}` | `kinh_doanh` |
| Khách, người liên hệ, cơ hội, hoạt động | `/khach-hang`, `/nguoi-lien-he`, `/co-hoi`, `/hoat-dong` | `khach_hang_crm` |
| Công nợ | `/thanh-toan?trang_thai=` | `tai_chinh` |
| Tài chính | `/tai-chinh`, `/tai-chinh/dong-tien`, `/tai-chinh/bien-loi-nhuan` | `tai_chinh` + `finance.report` |
| Chi phí, tiền ra, đối soát | `/chi-phi`, `/tien-ra`, `/doi-soat` | `tai_chinh` |
| Nhân sự, hoa hồng | `/nhan-su/*`, `/hoa-hong` | `nhan_su` |
| Tin nhắn | `/tin-nhan`, `/tin-nhan/{conversation}` | mở với mọi vai (policy theo cuộc) |
| Telegram cá nhân, đổi mật khẩu | `/tai-khoan/telegram`, `/doi-mat-khau` | mở |
| Cài đặt hệ thống, Trợ lý AI | `/cai-dat/he-thong`, `/cai-dat/he-thong/tro-ly-ai` | admin (404 với người khác) |

Nguồn: `routes/web.php`, `app/Services/Access/ModuleMap.php`.
