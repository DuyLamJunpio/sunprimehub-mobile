import '../flutter_ui.dart';

import '../theme/sun_theme.dart';
import 'sun_widgets.dart';

class SunAsyncContent<T> extends StatelessWidget {
  const SunAsyncContent(
      {super.key,
      required this.future,
      required this.onRetry,
      required this.builder});
  final Future<T> future;
  final VoidCallback onRetry;
  final Widget Function(BuildContext, T) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return SunEmptyState(
              icon: Icons.error_outline,
              title: 'Không tải được dữ liệu',
              action:
                  TextButton(onPressed: onRetry, child: const Text('Thử lại')),
            );
          }
          return builder(context, snapshot.data as T);
        },
      );
}

class SunListRow extends StatelessWidget {
  const SunListRow(
      {super.key,
      required this.title,
      this.subtitle,
      this.leading,
      this.trailing,
      this.minHeight = 61,
      this.titleDecoration,
      this.onTap});
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final double minHeight;
  final TextDecoration? titleDecoration;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              if (leading != null) ...[leading!, const SizedBox(width: 11)],
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            decoration: titleDecoration,
                            color: titleDecoration == null
                                ? null
                                : SunColors.inkMuted)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(subtitle!,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ])),
              if (trailing != null || onTap != null) ...[
                const SizedBox(width: 7),
                trailing ??
                    const Icon(Icons.chevron_right,
                        color: SunColors.inkMuted, size: 19),
              ],
            ]),
          ),
        ),
      );
}

class SunListCard extends StatelessWidget {
  const SunListCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SunCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            children[i],
          ],
        ]),
      );
}
