import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_config.dart';
import '../../core/preferences.dart';
import '../../core/widgets/sun_widgets.dart';

/// Bảng cài đặt của ứng dụng (không phải «Cài đặt» của ERP, phần đó ở web).
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({
    super.key,
    required this.preferences,
    required this.onClearSession,
  });

  final AppPreferences preferences;
  final Future<void> Function() onClearSession;

  static Future<void> show(
    BuildContext context, {
    required AppPreferences preferences,
    required Future<void> Function() onClearSession,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(
        preferences: preferences,
        onClearSession: onClearSession,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final environments = AppEnvironment.available;
    return ListenableBuilder(
      listenable: preferences,
      builder: (context, _) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text('Ứng dụng', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (environments.length > 1) ...[
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Máy chủ'),
                  subtitle: Text(
                      'Đổi máy chủ sẽ tải lại trang và cần đăng nhập lại.'),
                ),
                SegmentedButton<String>(
                  segments: [
                    for (final env in environments)
                      ButtonSegment<String>(
                        value: env.key,
                        label: Text(env.label),
                      ),
                  ],
                  selected: {preferences.environmentKey},
                  onSelectionChanged: (selection) =>
                      preferences.setEnvironment(selection.first),
                ),
                const Divider(height: 24),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Khoá bằng vân tay / Face ID'),
                subtitle: const Text(
                  'Yêu cầu mở khoá khi quay lại ứng dụng sau 2 phút.',
                ),
                value: preferences.biometricLockEnabled,
                onChanged: preferences.setBiometricLock,
              ),
              const Divider(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout),
                title: const Text('Đăng xuất và xoá phiên trên máy'),
                subtitle:
                    const Text('Xoá cookie đăng nhập đã lưu trong ứng dụng.'),
                onTap: () async {
                  final cleared =
                      await confirmClearSession(context, onClearSession);
                  if (cleared && context.mounted) Navigator.pop(context);
                },
              ),
              const Divider(height: 24),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  final info = snapshot.data;
                  final version = info == null
                      ? '…'
                      : '${info.version} (${info.buildNumber})';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline),
                    title: const Text('SunPrimeHub Mobile'),
                    subtitle: Text('Phiên bản $version'),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> showServer(
          BuildContext context, AppPreferences preferences) =>
      SunBottomSheet.show<void>(
        context,
        title: 'Đổi máy chủ',
        child: Builder(
            builder: (context) => Column(children: [
                  const Text(
                      'Đổi máy chủ sẽ tải lại trang và cần đăng nhập lại.'),
                  for (final env in AppEnvironment.available)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(env.label),
                      trailing: preferences.environmentKey == env.key
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () {
                        Navigator.of(context).pop();
                        preferences.setEnvironment(env.key);
                      },
                    ),
                ])),
      );

  static Future<bool> confirmClearSession(
    BuildContext context,
    Future<void> Function() clearSession,
  ) async {
    final confirmed = await SunConfirmDialog.show(
      context,
      title: 'Đăng xuất?',
      message: 'Bạn sẽ cần đăng nhập lại SunPrimeHub trên thiết bị này.',
      confirmLabel: 'Đăng xuất',
    );
    if (!confirmed || !context.mounted) return false;
    try {
      await clearSession();
      return true;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Không xoá được phiên. Vui lòng thử lại.')),
        );
      }
      return false;
    }
  }
}
