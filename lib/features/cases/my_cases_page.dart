import '../../core/flutter_ui.dart';

import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import 'case_row.dart';

class MyCasesPage extends StatefulWidget {
  const MyCasesPage(
      {super.key, required this.repository, required this.onCase});
  final HubRepository repository;
  final ValueChanged<CaseSummary> onCase;

  @override
  State<MyCasesPage> createState() => _MyCasesPageState();
}

class _MyCasesPageState extends State<MyCasesPage> {
  late Future<List<CaseSummary>> _future = widget.repository.myCases();

  @override
  Widget build(BuildContext context) => SunAsyncContent(
        future: _future,
        onRetry: () => setState(() {
          _future = widget.repository.myCases();
        }),
        builder: (context, items) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
          children: [
            SunListCard(children: [
              if (items.isEmpty)
                const SunEmptyState(
                    icon: Icons.folder_open_outlined, title: 'Chưa có hồ sơ.'),
              for (final item in items)
                CaseRow(item: item, onTap: () => widget.onCase(item)),
            ]),
          ],
        ),
      );
}
