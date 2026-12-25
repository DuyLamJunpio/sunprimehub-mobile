import '../../core/flutter_ui.dart';

import '../../core/app_config.dart';
import '../../core/preferences.dart';
import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_profile_portrait.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import 'settings_sheet.dart';

class MorePage extends StatefulWidget {
  const MorePage({
    super.key,
    required this.repository,
    required this.preferences,
    required this.onWeb,
    required this.onClearSession,
  });

  final HubRepository repository;
  final AppPreferences preferences;
  final ValueChanged<String> onWeb;

  final Future<void> Function() onClearSession;

  @override
  State<MorePage> createState() => _MorePageState();
}

typedef _MenuItem = (HubModule, String, String, IconData, SunTone);

const _commercial = <_MenuItem>[
  (
    HubModule.customers,
    'Khách hàng',
    '/khach-hang',
    Icons.people_outline,
    SunTone.primary
  ),
  (HubModule.crm, 'Cơ hội CRM', '/co-hoi', Icons.bar_chart, SunTone.ai),
  (
    HubModule.quotes,
    'Báo giá',
    '/bao-gia',
    Icons.description_outlined,
    SunTone.success
  ),
  (
    HubModule.contracts,
    'Hợp đồng',
    '/hop-dong',
    Icons.verified_outlined,
    SunTone.warning
  ),
];

const _operations = <_MenuItem>[
  (
    HubModule.cases,
    'Hồ sơ dịch vụ',
    '/ho-so',
    Icons.folder_outlined,
    SunTone.primary
  ),
  (
    HubModule.documents,
    'Tài liệu',
    '/ho-so',
    Icons.description_outlined,
    SunTone.ai
  ),
  (
    HubModule.approvals,
    'Đề nghị duyệt',
    HubPaths.approvals,
    Icons.check_circle_outline,
    SunTone.success
  ),
  (
    HubModule.debt,
    'Công nợ',
    '/thanh-toan',
    Icons.account_balance_wallet_outlined,
    SunTone.warning
  ),
];

class _MorePageState extends State<MorePage> {
  late Future<HubProfile?> _profile = widget.repository.loadProfile();

  List<Widget> _group(HubProfile profile, String title, List<_MenuItem> items) {
    final visible = items.where((item) => profile.modules.contains(item.$1));
    if (visible.isEmpty) return [];
    return [
      SunSectionHeader(title: title),
      SunListCard(children: [
        for (final (module, label, path, icon, tone) in visible)
          SunListRow(
            title: label,
            leading: SunAvatar(icon: icon, tone: tone, radius: 12),
            trailing: module == HubModule.approvals &&
                    widget.repository.pendingApprovals > 0
                ? SunStatusBadge(
                    label: '${widget.repository.pendingApprovals} đang chờ',
                    tone: SunTone.warning)
                : null,
            onTap: () => widget.onWeb(path),
          ),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) => SunAsyncContent(
        future: _profile,
        onRetry: () => setState(() {
          _profile = widget.repository.loadProfile();
        }),
        builder: (context, profile) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
            children: [
              if (profile == null)
                const SunListCard(children: [
                  SunEmptyState(
                      icon: Icons.person_outline,
                      title: 'Chưa có thông tin người dùng.')
                ])
              else ...[
                SunListCard(children: [
                  SunListRow(
                      title: profile.name,
                      subtitle: profile.role,
                      leading: const SunProfilePortrait())
                ]),
                ..._group(profile, 'Khách hàng & Kinh doanh', _commercial),
                ..._group(profile, 'Vận hành & Tài chính', _operations),
              ],
              const SizedBox(height: 16),
              SunListCard(children: [
                SunListRow(
                  title: 'Đổi máy chủ',
                  leading:
                      const SunAvatar(icon: Icons.dns_outlined, radius: 12),
                  onTap: () =>
                      SettingsSheet.showServer(context, widget.preferences),
                ),
                ListenableBuilder(
                  listenable: widget.preferences,
                  builder: (context, _) => SwitchListTile.adaptive(
                    title: const Text('Khoá bằng sinh trắc'),
                    secondary:
                        const SunAvatar(icon: Icons.fingerprint, radius: 12),
                    value: widget.preferences.biometricLockEnabled,
                    onChanged: widget.preferences.setBiometricLock,
                  ),
                ),
                SunListRow(
                  title: 'Đăng xuất',
                  leading: const SunAvatar(
                      icon: Icons.logout, tone: SunTone.danger, radius: 12),
                  onTap: () => SettingsSheet.confirmClearSession(
                      context, widget.onClearSession),
                ),
              ]),
            ]),
      );
}
