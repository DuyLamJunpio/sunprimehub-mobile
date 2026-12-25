import 'package:flutter/material.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';
import '../tasks/my_tasks_page.dart' show OpenWebPath;

/// «Hồ sơ của tôi»: thẻ hồ sơ với tiến độ thu tiền và Smart Buttons
/// (Công việc, Công nợ) mở đúng trang web tương ứng.
class MyCasesPage extends StatefulWidget {
  const MyCasesPage({super.key, required this.onOpenPath});

  final OpenWebPath onOpenPath;

  @override
  State<MyCasesPage> createState() => _MyCasesPageState();
}

class _MyCasesPageState extends State<MyCasesPage> {
  late Future<List<CaseSummary>> _future;
  bool _hideDone = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = Future.value(const <CaseSummary>[]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future = HubScope.of(context).myCases();
  }

  Future<void> _refresh() async {
    final next = HubScope.of(context).myCases();
    setState(() => _future = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ của tôi'),
        actions: [
          IconButton(
            tooltip: _hideDone ? 'Hiện hồ sơ đã xong' : 'Ẩn hồ sơ đã xong',
            icon: Icon(_hideDone
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined),
            onPressed: () => setState(() => _hideDone = !_hideDone),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SunSpacing.lg,
              0,
              SunSpacing.lg,
              SunSpacing.sm,
            ),
            child: SearchBar(
              hintText: 'Tìm mã hồ sơ, khách hàng…',
              leading: const Icon(Icons.search),
              elevation: WidgetStateProperty.all(0),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<CaseSummary>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return SunEmptyState(
              icon: Icons.error_outline,
              title: 'Không tải được hồ sơ',
              message: snapshot.error.toString(),
              action: FilledButton(
                  onPressed: _refresh, child: const Text('Thử lại')),
            );
          }
          final cases = (snapshot.data ?? const <CaseSummary>[])
              .where((c) => !_hideDone || c.status != 'Hoàn thành')
              .where(
                (c) =>
                    _query.isEmpty ||
                    c.code.toLowerCase().contains(_query) ||
                    c.customerName.toLowerCase().contains(_query),
              )
              .toList();
          if (cases.isEmpty) {
            return SunEmptyState(
              icon: Icons.folder_open_outlined,
              title: _query.isEmpty ? 'Chưa có hồ sơ' : 'Không khớp «$_query»',
              message: _query.isEmpty
                  ? 'Hồ sơ bạn phụ trách sẽ hiện ở đây.'
                  : 'Thử mã hồ sơ hoặc tên khách khác.',
              action: OutlinedButton(
                onPressed: () => widget.onOpenPath('/ho-so'),
                child: const Text('Mở danh sách trên web'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(SunSpacing.lg),
              itemCount: cases.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: SunSpacing.md),
              itemBuilder: (context, i) =>
                  _CaseCard(item: cases[i], onOpen: widget.onOpenPath),
            ),
          );
        },
      ),
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.item, required this.onOpen});

  final CaseSummary item;
  final OpenWebPath onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = switch (item.status) {
      'Hoàn thành' => SunTone.success,
      'Chờ khách' => SunTone.info,
      'Mới' => SunTone.neutral,
      _ => SunTone.primary,
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(SunRadius.md),
        onTap: () => onOpen(item.webPath),
        child: Padding(
          padding: const EdgeInsets.all(SunSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    item.code,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  SunStatusChip(label: item.status, tone: tone),
                ],
              ),
              const SizedBox(height: SunSpacing.xs),
              Text(
                item.customerName,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(item.serviceName, style: theme.textTheme.bodySmall),
              const SizedBox(height: SunSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: item.paidRatio,
                  minHeight: 6,
                  backgroundColor: SunColors.neutralSoft,
                  color: item.remaining == 0
                      ? SunColors.success
                      : SunColors.primary,
                ),
              ),
              const SizedBox(height: SunSpacing.xs),
              Row(
                children: [
                  Text(
                    'Đã thu ${formatVnd(item.paidValue)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    item.remaining == 0
                        ? 'Đủ ${formatVnd(item.totalValue)}'
                        : 'Còn ${formatVnd(item.remaining)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: item.remaining == 0
                          ? SunColors.success
                          : SunColors.warning,
                    ),
                  ),
                ],
              ),
              const Divider(height: SunSpacing.lg),
              Row(
                children: [
                  _SmartButton(
                    icon: Icons.checklist_outlined,
                    label: 'Công việc',
                    count: item.openTasks,
                    onTap: () => onOpen(item.tasksPath),
                  ),
                  const SizedBox(width: SunSpacing.sm),
                  _SmartButton(
                    icon: Icons.receipt_long_outlined,
                    label: 'Công nợ',
                    count: item.debtCount,
                    tone:
                        item.debtCount > 0 ? SunTone.warning : SunTone.neutral,
                    onTap: () => onOpen(item.debtPath),
                  ),
                  const Spacer(),
                  if (item.nextDeadline != null)
                    Text(
                      'Hạn ${formatShort(item.nextDeadline!).split(' ').first}',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nút liên kết nhanh sang đối tượng liên quan, tương đương `<x-ui.smart-buttons>`.
class _SmartButton extends StatelessWidget {
  const _SmartButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
    this.tone = SunTone.neutral,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;
  final SunTone tone;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tone.bg,
      borderRadius: BorderRadius.circular(SunRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(SunRadius.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: tone.fg),
              const SizedBox(width: 6),
              Text(
                '$label $count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: tone.fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
