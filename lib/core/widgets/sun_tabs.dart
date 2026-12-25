import '../flutter_ui.dart';

import '../theme/sun_theme.dart';

class SunTabs extends StatelessWidget {
  const SunTabs(
      {super.key,
      required this.labels,
      required this.selected,
      required this.onSelect});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return Container(
      padding: ios ? const EdgeInsets.all(4) : EdgeInsets.zero,
      decoration: ios
          ? BoxDecoration(
              color: const Color(0xFFE9EEF5),
              borderRadius: BorderRadius.circular(11))
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: SunColors.line))),
      child: Row(children: [
        for (final (index, label) in labels.indexed)
          Expanded(
            child: Semantics(
              selected: index == selected,
              button: true,
              child: InkWell(
                onTap: () => onSelect(index),
                child: Container(
                  alignment: Alignment.center,
                  constraints: BoxConstraints(minHeight: ios ? 33 : 43),
                  decoration: BoxDecoration(
                    color: ios && index == selected ? Colors.white : null,
                    borderRadius: ios ? BorderRadius.circular(8) : null,
                    border: !ios && index == selected
                        ? const Border(
                            bottom:
                                BorderSide(color: SunColors.primary, width: 3))
                        : null,
                  ),
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: index == selected
                            ? SunColors.primary
                            : SunColors.inkMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      )),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
