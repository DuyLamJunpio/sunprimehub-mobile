import '../../core/flutter_ui.dart';

import '../../core/app_config.dart';
import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_directory_content.dart';
import '../../core/widgets/sun_filter_strip.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

class MyCasesPage extends StatefulWidget {
  const MyCasesPage(
      {super.key,
      required this.repository,
      required this.onCase,
      required this.onWeb});
  final HubRepository repository;
  final ValueChanged<CaseSummary> onCase;
  final ValueChanged<String> onWeb;

  @override
  State<MyCasesPage> createState() => _MyCasesPageState();
}

class _MyCasesPageState extends State<MyCasesPage> {
  late Future<List<CaseSummary>> _future = widget.repository.myCases();
  String _query = '';
  String? _status;

  String _label(CaseSummary item) => item.blocked ? 'Bị chặn' : item.status;

  @override
  Widget build(BuildContext context) => SunDirectoryContent(
        future: _future,
        webPath: HubPaths.cases,
        onWeb: widget.onWeb,
        onRetry: () => setState(() {
          _future = widget.repository.myCases();
        }),
        children: (items) {
          final statuses = <String?>[null, ...items.map(_label).toSet()];
          final selected = statuses.contains(_status) ? _status : null;
          final rows = items.where((item) =>
              (selected == null || selected == _label(item)) &&
              normalizeDirectoryQuery(
                      '${item.code} ${item.customerName} ${item.serviceName}')
                  .contains(_query));
          return [
            SunDirectorySearch(
              hint: 'Tìm mã hồ sơ, dịch vụ, khách hàng',
              onChanged: (text) =>
                  setState(() => _query = normalizeDirectoryQuery(text)),
            ),
            const SizedBox(height: 11),
            SunFilterStrip(
              labels: [for (final status in statuses) status ?? 'Tất cả'],
              selected: statuses.indexOf(selected),
              onSelect: (index) => setState(() => _status = statuses[index]),
            ),
            const SizedBox(height: 11),
            SunListCard(children: [
              if (rows.isEmpty)
                SunEmptyState(
                    icon: Icons.folder_open_outlined,
                    title: items.isEmpty
                        ? 'Chưa có hồ sơ.'
                        : 'Không có hồ sơ phù hợp.'),
              for (final item in rows)
                SunListRow(
                  title: item.serviceName,
                  subtitle: '${item.customerName}\n${item.code} · '
                      '${item.completedSteps}/${item.totalSteps} bước',
                  leading:
                      const SunAvatar(icon: Icons.folder_outlined, radius: 12),
                  trailing: SunStatusBadge(
                      label: _label(item),
                      tone: item.blocked ? SunTone.danger : SunTone.primary),
                  onTap: () => widget.onCase(item),
                ),
            ]),
          ];
        },
      );
}
