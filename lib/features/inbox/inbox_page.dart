import 'package:flutter/material.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_icon.dart';
import '../../core/widgets/sun_widgets.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key, required this.onAI});
  final VoidCallback onAI;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final showPin =
        'trợ lý ai tóm tắt hồ sơ, soạn tin cho khách'.contains(query);
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
        children: [
          TextField(
            onChanged: (text) => setState(() => _query = text),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Tìm cuộc trò chuyện',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: SunColors.line)),
            ),
          ),
          const SizedBox(height: 12),
          if (showPin)
            SunCard(
              padding: EdgeInsets.zero,
              color: SunColors.aiSoft,
              borderColor: const Color(0xFFDCDFFB),
              child: SunListRow(
                title: 'Trợ lý AI',
                subtitle: 'Tóm tắt hồ sơ, soạn tin cho khách',
                leading: const AiEmblem(size: 43),
                onTap: widget.onAI,
                trailing: const Icon(Icons.chevron_right,
                    color: SunColors.ai, size: 19),
              ),
            ),
          SunEmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'Tin nhắn nội bộ sẽ có ở đợt sau',
            message: showPin ? null : 'Không có kết quả phù hợp.',
          ),
        ]);
  }
}

class AiEmblem extends StatelessWidget {
  const AiEmblem({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .35),
          gradient:
              const LinearGradient(colors: [Color(0xFF3167EF), SunColors.ai]),
        ),
        child: SunIcon(SunGlyph.spark, color: Colors.white, size: size * .58),
      );
}
