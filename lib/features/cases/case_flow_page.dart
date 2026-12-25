import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_tabs.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import 'case_timeline.dart';

class CaseFlowPage extends StatefulWidget {
  const CaseFlowPage({super.key, required this.repository, required this.code});
  final HubRepository repository;
  final String code;

  @override
  State<CaseFlowPage> createState() => _CaseFlowPageState();
}

class _CaseFlowPageState extends State<CaseFlowPage> {
  late Future<CaseDetail?> _future = widget.repository.caseDetail(widget.code);
  int _tab = 0;

  @override
  Widget build(BuildContext context) => SunAsyncContent(
        future: _future,
        onRetry: () => setState(() {
          _future = widget.repository.caseDetail(widget.code);
        }),
        builder: (context, item) {
          if (item == null) {
            return const SunEmptyState(
                icon: Icons.folder_open_outlined,
                title: 'Chưa có chi tiết hồ sơ.');
          }
          return ListView(
              padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
              children: [
                _FlowHeader(summary: item.summary),
                const SizedBox(height: 12),
                SunTabs(
                    labels: const ['Quy trình', 'Lịch sử', 'Tài liệu'],
                    selected: _tab,
                    onSelect: (index) => setState(() => _tab = index)),
                const SizedBox(height: 12),
                switch (_tab) {
                  0 => CaseTimeline(steps: item.steps),
                  1 => SunListCard(children: [
                      if (item.history.isEmpty)
                        const SunEmptyState(
                            icon: Icons.history, title: 'Chưa có lịch sử.'),
                      for (final event in item.history)
                        SunListRow(
                          title: event,
                          leading: const SunAvatar(
                              icon: Icons.history,
                              tone: SunTone.success,
                              radius: 12),
                        ),
                    ]),
                  _ => SunListCard(children: [
                      if (item.documents.isEmpty)
                        const SunEmptyState(
                            icon: Icons.description_outlined,
                            title: 'Chưa có tài liệu.'),
                      for (final name in item.documents)
                        SunListRow(
                            title: name,
                            leading: const SunAvatar(
                                icon: Icons.description_outlined, radius: 12)),
                    ]),
                },
              ]);
        },
      );
}

class _FlowHeader extends StatelessWidget {
  const _FlowHeader({required this.summary});
  final CaseSummary summary;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    const emphasis = TextStyle(
        color: SunColors.primary, fontSize: 12, fontWeight: FontWeight.w700);
    return SunCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(summary.code, style: emphasis)),
          SunStatusBadge(label: summary.status, tone: SunTone.primary),
        ]),
        const SizedBox(height: 12),
        Text(summary.serviceName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        Text(summary.customerName, style: small),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text('Tiến độ hồ sơ', style: small)),
          Text('${summary.completedSteps}/${summary.totalSteps} bước',
              style: emphasis),
        ]),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          minHeight: 6,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: SunColors.line,
          value: summary.totalSteps == 0
              ? 0
              : summary.completedSteps / summary.totalSteps,
        ),
      ]),
    );
  }
}
