import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import '../../data/hub_repository.dart';

class CaseTimeline extends StatelessWidget {
  const CaseTimeline({super.key, required this.steps});
  final List<CaseStep> steps;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return const SunEmptyState(
          icon: Icons.account_tree_outlined, title: 'Chưa có bước quy trình.');
    }
    return Column(children: [
      for (final (index, step) in steps.indexed)
        _TimelineStep(
            number: index + 1, step: step, last: index == steps.length - 1),
    ]);
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep(
      {required this.number, required this.step, required this.last});
  final int number;
  final CaseStep step;
  final bool last;

  void _open(BuildContext context, String title, String text) =>
      SunBottomSheet.show<void>(context, title: title, child: Text(text));

  @override
  Widget build(BuildContext context) {
    final done = step.state == CaseStepState.done;
    final current = step.state == CaseStepState.current;
    final blocker = step.blocker;
    final payment = step.paid;
    final stepText = step.subtitle;
    final row = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: Text(step.title,
                style: Theme.of(context).textTheme.titleSmall)),
        if (blocker != null)
          const SunStatusBadge(
              label: 'Bị chặn', tone: SunTone.danger, icon: Icons.flag_outlined)
        else if (current)
          const SunStatusBadge(label: 'Đang làm', tone: SunTone.primary)
        else if (done)
          const Text('Đã xong',
              style: TextStyle(color: SunColors.success, fontSize: 12))
        else
          const Icon(Icons.chevron_right, size: 18, color: SunColors.inkMuted),
      ]),
      const SizedBox(height: 4),
      Text(stepText, style: Theme.of(context).textTheme.bodySmall),
      if (current)
        TextButton.icon(
          onPressed: () => _open(context, step.title, stepText),
          style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          icon: const Icon(Icons.arrow_forward, size: 16),
          label: const Text('Xem chi tiết'),
        ),
    ]);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 41,
          child: Stack(children: [
            if (!last)
              Positioned(
                  top: 22,
                  bottom: 0,
                  left: 13,
                  width: 2,
                  child: ColoredBox(
                      color: done
                          ? const Color(0xFF69C8AA)
                          : const Color(0xFFD7E0EF))),
            Positioned(
                top: 9,
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? SunColors.success
                        : current
                            ? SunColors.primary
                            : SunColors.line,
                    border: Border.all(
                        color:
                            current ? SunColors.primarySoft : SunColors.canvas,
                        width: 2),
                  ),
                  child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 15)
                      : Text(
                          '$number',
                          style: TextStyle(
                              color:
                                  current ? Colors.white : SunColors.inkMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700),
                        ),
                )),
          ]),
        ),
        Expanded(
            child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (current)
              SunCard(
                  borderColor: const Color(0xFF8DB1FF),
                  padding: const EdgeInsets.all(12),
                  child: row)
            else
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: row),
            if (payment != null)
              SunCard(
                color: SunColors.successSoft,
                borderColor: SunColors.successSoft,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 9),
                child: Text(
                    'Đợt ${step.paymentSequence} · Đã thu ${formatVnd(payment)}',
                    style: const TextStyle(
                        color: SunColors.success, fontSize: 12)),
              ),
            if (blocker != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 14),
                child: SunCard(
                  color: const Color(0xFFFFF3F3),
                  borderColor: const Color(0xFFF7CED3),
                  padding: EdgeInsets.zero,
                  child: SunListRow(
                    title: blocker,
                    leading: const Icon(Icons.flag_outlined,
                        color: SunColors.danger, size: 17),
                    subtitle: 'Phát sinh chặn bước',
                    onTap: () => _open(context, 'Phát sinh chặn bước', blocker),
                  ),
                ),
              ),
          ]),
        )),
      ]),
    );
  }
}
