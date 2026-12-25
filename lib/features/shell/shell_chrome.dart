import 'dart:io';

import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_icon.dart';

enum HubTab {
  dashboard('Tổng quan', SunGlyph.home),
  work('Công việc', SunGlyph.work),
  calendar('Lịch', SunGlyph.calendar),
  inbox('Tin nhắn', SunGlyph.chat),
  more('Thêm', SunGlyph.more);

  const HubTab(this.label, this.glyph);
  final String label;
  final SunGlyph glyph;
}

class HubBottomBar extends StatelessWidget {
  const HubBottomBar(
      {super.key,
      required this.tab,
      required this.select,
      required this.unread});
  final HubTab tab;
  final ValueChanged<HubTab> select;
  final int unread;

  @override
  Widget build(BuildContext context) => Material(
        color: Platform.isIOS ? Colors.white : const Color(0xFFFBFCFF),
        child: DecoratedBox(
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: SunColors.line))),
          child: SafeArea(
            top: false,
            minimum: EdgeInsets.fromLTRB(
                4, Platform.isIOS ? 5 : 9, 4, Platform.isIOS ? 1 : 5),
            child: Row(children: [
              for (final item in HubTab.values)
                Expanded(
                    child: _TabButton(
                        tab: item,
                        selected: item == tab,
                        onTap: () => select(item),
                        unread: item == HubTab.inbox ? unread : 0)),
            ]),
          ),
        ),
      );
}

class _TabButton extends StatelessWidget {
  const _TabButton(
      {required this.tab,
      required this.selected,
      required this.onTap,
      required this.unread});
  final HubTab tab;
  final bool selected;
  final VoidCallback onTap;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final color = selected ? SunColors.primary : SunColors.inkMuted;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: Platform.isIOS ? 48 : 56,
                  height: Platform.isIOS ? 27 : 31,
                  decoration: BoxDecoration(
                    color: selected && !Platform.isIOS
                        ? const Color(0xFFDFEBFF)
                        : null,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Center(
                      child: Badge.count(
                    count: unread,
                    isLabelVisible: unread > 0,
                    backgroundColor: SunColors.danger,
                    child: SunIcon(tab.glyph, color: color, selected: selected),
                  )),
                ),
                const SizedBox(height: 4),
                Text(tab.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500)),
              ]),
        ),
      ),
    );
  }
}

class HubTopBar extends StatelessWidget implements PreferredSizeWidget {
  const HubTopBar(
      {super.key,
      required this.title,
      this.onAI,
      this.onAlerts,
      this.unread = 0,
      this.leading,
      this.onBack,
      this.trailing});
  final Widget title;
  final VoidCallback? onAI, onAlerts, onBack;
  final int unread;
  final Widget? leading, trailing;

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(children: [
            if (onBack != null)
              IconButton(
                  onPressed: onBack,
                  tooltip: 'Quay lại',
                  icon: Icon(
                      Platform.isIOS ? Icons.chevron_left : Icons.arrow_back)),
            if (leading != null) ...[leading!, const SizedBox(width: 9)],
            Expanded(
                child: DefaultTextStyle(
              style: const TextStyle(
                  color: SunColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 21),
              child: title,
            )),
            if (onAI != null)
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(Platform.isIOS ? 20 : 13),
                clipBehavior: Clip.antiAlias,
                child: Ink(
                  decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Color(0xFF3167EF), SunColors.ai])),
                  child: InkWell(
                    onTap: onAI,
                    child: const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      child: Row(children: [
                        SunIcon(SunGlyph.spark, color: Colors.white, size: 19),
                        SizedBox(width: 4),
                        Text('AI',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ),
              ),
            if (onAlerts != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: onAlerts,
                tooltip: 'Thông báo',
                style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: SunColors.line)),
                icon: Badge(
                    isLabelVisible: unread > 0,
                    backgroundColor: SunColors.danger,
                    child: const SunIcon(SunGlyph.bell,
                        color: SunColors.ink, size: 21)),
              ),
            ],
            if (trailing != null) trailing!,
          ]),
        ),
      );
}
