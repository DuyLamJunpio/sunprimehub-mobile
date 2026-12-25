import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_config.dart';
import '../../core/preferences.dart';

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
                onTap: () => _confirmClearSession(context),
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

  Future<void> _confirmClearSession(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text(
          'Bạn sẽ cần đăng nhập lại SunPrimeHub trên thiết bị này.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await onClearSession();
    if (context.mounted) {
      Navigator.pop(context);
    }
  }
}
