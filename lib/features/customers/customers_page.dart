import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_config.dart';
import '../../core/flutter_ui.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_directory_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage(
      {super.key, required this.repository, required this.onWeb});

  final HubRepository repository;
  final ValueChanged<String> onWeb;

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  late Future<List<CustomerSummary>> _future = widget.repository.customers();
  String _query = '';

  Future<void> _call(String phone) async {
    try {
      if (await launchUrl(Uri(scheme: 'tel', path: phone),
          mode: LaunchMode.externalApplication)) {
        return;
      }
    } on PlatformException {
      // Mở trình gọi có thể thất bại nếu thiết bị không có trình xử lý.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không mở được ứng dụng gọi điện.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => SunDirectoryContent(
        future: _future,
        onRetry: () => setState(() {
          _future = widget.repository.customers();
        }),
        webPath: HubPaths.customers,
        onWeb: widget.onWeb,
        children: (items) {
          final rows = items.where((item) =>
              normalizeDirectoryQuery('${item.name} ${item.taxCode}')
                  .contains(_query));
          return [
            SunDirectorySearch(
              hint: 'Tìm tên hoặc mã số thuế',
              onChanged: (text) =>
                  setState(() => _query = normalizeDirectoryQuery(text)),
            ),
            const SizedBox(height: 12),
            SunListCard(children: [
              if (rows.isEmpty)
                SunEmptyState(
                  icon: Icons.people_outline,
                  title: items.isEmpty
                      ? 'Chưa có khách hàng.'
                      : 'Không có khách hàng phù hợp.',
                ),
              for (final item in rows)
                SunListRow(
                  title: item.name,
                  subtitle: 'MST ${item.taxCode} · ${item.caseCount} hồ sơ',
                  leading:
                      const SunAvatar(icon: Icons.people_outline, radius: 12),
                  trailing: item.phone != null
                      ? IconButton(
                          tooltip: 'Gọi ${item.name}',
                          icon: const Icon(Icons.call_outlined),
                          onPressed: () => _call(item.phone!),
                        )
                      : null,
                ),
            ]),
          ];
        },
      );
}
