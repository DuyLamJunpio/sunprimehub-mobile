import '../flutter_ui.dart';
import '../theme/sun_theme.dart';

class SunFilterStrip extends StatelessWidget {
  const SunFilterStrip({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: 7, children: [
          for (final (index, label) in labels.indexed)
            ChoiceChip(
              label: Text(label),
              selected: selected == index,
              showCheckmark: false,
              selectedColor: SunColors.primary,
              backgroundColor: SunColors.surface,
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: selected == index ? Colors.white : SunColors.ink,
                  fontSize: 13),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              shape: const StadiumBorder(),
              side: BorderSide(
                  color:
                      selected == index ? SunColors.primary : SunColors.line),
              onSelected: (_) => onSelect(index),
            ),
        ]),
      );
}
