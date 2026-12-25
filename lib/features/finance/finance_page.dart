import '../../core/app_config.dart';
import '../../core/flutter_ui.dart';
import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_directory_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

class FinancePage extends StatefulWidget {
  const FinancePage({super.key, required this.repository, required this.onWeb});

  final HubRepository repository;
  final ValueChanged<String> onWeb;

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  late Future<DebtOverview> _future = widget.repository.debts();

  @override
  Widget build(BuildContext context) => SunDirectoryContent(
        future: _future,
        onRetry: () => setState(() {
          _future = widget.repository.debts();
        }),
        webPath: HubPaths.debt,
        onWeb: widget.onWeb,
        children: (data) => [
          Row(spacing: 11, children: [
            Expanded(
                child: _TotalCard(
                    label: 'Tổng còn nợ', amount: data.totalRemaining)),
            Expanded(
                child: _TotalCard(
                    label: 'Quá hạn',
                    amount: data.totalOverdue,
                    overdue: true)),
          ]),
          const SunSectionHeader(title: 'Công nợ theo hồ sơ'),
          SunListCard(children: [
            if (data.items.isEmpty)
              const SunEmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Chưa có dữ liệu công nợ.'),
            for (final item in data.items)
              SunListRow(
                title: item.caseCode,
                subtitle: item.customerName,
                leading: SunAvatar(
                  icon: Icons.account_balance_wallet_outlined,
                  tone: item.overdue > 0
                      ? SunTone.danger
                      : item.remaining > 0
                          ? SunTone.warning
                          : SunTone.success,
                  radius: 12,
                ),
                trailing: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatVnd(item.remaining),
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: item.overdue > 0
                                ? SunColors.danger
                                : SunColors.ink)),
                    if (item.overdue > 0)
                      const SunStatusBadge(
                          label: 'Quá hạn', tone: SunTone.danger),
                  ],
                ),
              ),
          ]),
        ],
      );
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.amount,
    this.overdue = false,
  });

  final String label;
  final int amount;
  final bool overdue;

  @override
  Widget build(BuildContext context) => SunCard(
        padding: const EdgeInsets.all(12),
        color: overdue ? SunColors.dangerSoft : SunColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              formatVnd(amount),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: overdue ? SunColors.danger : SunColors.ink,
                  fontSize: 18),
            ),
          ],
        ),
      );
}
