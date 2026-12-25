import 'package:flutter/material.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

class CaseRow extends StatelessWidget {
  const CaseRow({super.key, required this.item, required this.onTap});
  final CaseSummary item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SunListRow(
        title: item.customerName,
        subtitle:
            '${item.code} · ${item.completedSteps}/${item.totalSteps} bước',
        onTap: onTap,
        leading: SunAvatar(
            icon: Icons.folder_outlined,
            radius: 12,
            tone: item.blocked ? SunTone.primary : SunTone.ai),
        trailing: item.blocked
            ? const SunStatusBadge(label: 'Bị chặn', tone: SunTone.danger)
            : null,
      );
}
