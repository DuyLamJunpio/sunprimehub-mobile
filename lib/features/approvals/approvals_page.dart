import '../../core/app_config.dart';
import '../../core/flutter_ui.dart';
import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_directory_content.dart';
import '../../core/widgets/sun_tabs.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

class ApprovalsPage extends StatefulWidget {
  const ApprovalsPage(
      {super.key, required this.repository, required this.onWeb});

  final HubRepository repository;
  final ValueChanged<String> onWeb;

  @override
  State<ApprovalsPage> createState() => _ApprovalsPageState();
}

class _ApprovalsPageState extends State<ApprovalsPage> {
  late Future<List<ApprovalSummary>> _future = widget.repository.approvals();
  ApprovalStatus _status = ApprovalStatus.pending;
  bool _acting = false;

  void _reload() => setState(() {
        _future = widget.repository.approvals();
      });

  Future<void> _decide(ApprovalSummary item, ApprovalDecision decision) async {
    if (_acting) return;
    setState(() => _acting = true);
    try {
      final confirmed = await SunConfirmDialog.show(
        context,
        title: '${decision.label} đề nghị?',
        message: '${formatVnd(item.amount)} · ${item.caseCode}',
        confirmLabel: decision.label,
      );
      if (!confirmed || !mounted) return;
      await widget.repository.decideApproval(item.id, decision);
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chờ backend')),
      );
    } catch (_) {
      if (mounted) {
        _reload();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không cập nhật được đề nghị.')),
        );
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  @override
  Widget build(BuildContext context) => SunDirectoryContent(
        future: _future,
        onRetry: _reload,
        webPath: HubPaths.approvals,
        onWeb: widget.onWeb,
        children: (items) {
          final rows = items.where((item) => item.status == _status);
          return [
            SunTabs(
              labels: [
                for (final status in ApprovalStatus.values) status.label
              ],
              selected: _status.index,
              onSelect: (index) =>
                  setState(() => _status = ApprovalStatus.values[index]),
            ),
            const SizedBox(height: 12),
            SunListCard(children: [
              if (rows.isEmpty)
                const SunEmptyState(
                    icon: Icons.fact_check_outlined,
                    title: 'Không có đề nghị trong nhóm này.'),
              for (final item in rows)
                _ApprovalRow(
                  item: item,
                  enabled: !_acting,
                  onDecision: (decision) => _decide(item, decision),
                ),
            ]),
          ];
        },
      );
}

class _ApprovalRow extends StatelessWidget {
  const _ApprovalRow({
    required this.item,
    required this.enabled,
    required this.onDecision,
  });

  final ApprovalSummary item;
  final bool enabled;
  final ValueChanged<ApprovalDecision> onDecision;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SunListRow(
            title: formatVnd(item.amount),
            subtitle: '${item.caseCode} · ${item.requester}',
            leading: SunAvatar(
                icon: Icons.fact_check_outlined,
                tone: switch (item.status) {
                  ApprovalStatus.pending => SunTone.warning,
                  ApprovalStatus.approved => SunTone.success,
                  ApprovalStatus.rejected => SunTone.danger,
                },
                radius: 12),
          ),
          if (item.canApprove || item.canReject)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 11),
              child: Wrap(spacing: 8, children: [
                if (item.canApprove)
                  FilledButton(
                    onPressed: enabled
                        ? () => onDecision(ApprovalDecision.approve)
                        : null,
                    child: const Text('Duyệt'),
                  ),
                if (item.canReject)
                  OutlinedButton(
                    onPressed: enabled
                        ? () => onDecision(ApprovalDecision.reject)
                        : null,
                    style: OutlinedButton.styleFrom(
                        foregroundColor: SunColors.danger),
                    child: const Text('Từ chối'),
                  ),
              ]),
            ),
        ],
      );
}
