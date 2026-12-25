import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../core/widgets/sun_widgets.dart';
import 'inbox_page.dart';

enum AiContext {
  overview('Tổng quan', Icons.dashboard_outlined),
  caseFile('Hồ sơ', Icons.folder_outlined),
  customer('Khách', Icons.person_outline);

  const AiContext(this.label, this.icon);
  final String label;
  final IconData icon;
}

const _overviewPrompts = [
  ('Hôm nay tôi cần làm gì?', Icons.assignment_outlined, SunTone.primary),
  ('Hồ sơ nào đang bị chặn?', Icons.alt_route, SunTone.danger),
  ('Xem lịch hẹn hôm nay', Icons.calendar_today_outlined, SunTone.success),
  (
    'Tổng hợp công nợ cần thu',
    Icons.account_balance_wallet_outlined,
    SunTone.warning
  ),
];

const _casePrompts = [
  ('Tóm tắt hồ sơ này', Icons.description_outlined, SunTone.primary),
  ('Bước tiếp theo cần làm gì?', Icons.alt_route, SunTone.success),
  ('Soạn tin báo tiến độ cho khách', Icons.edit_outlined, SunTone.ai),
  (
    'Soạn tin nhắc thanh toán',
    Icons.account_balance_wallet_outlined,
    SunTone.warning
  ),
];

class AiPage extends StatefulWidget {
  const AiPage({super.key, this.initialScope = AiContext.overview});
  final AiContext initialScope;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  late AiContext _scope = widget.initialScope;
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _chooseScope() async {
    final selected = await SunBottomSheet.show<AiContext>(
      context,
      title: 'Chọn ngữ cảnh',
      child: Builder(
          builder: (context) => Column(children: [
                for (final option in AiContext.values)
                  SunListRow(
                    title: option.label,
                    leading: SunAvatar(
                        icon: option.icon, tone: SunTone.ai, radius: 12),
                    trailing: _scope == option
                        ? const Icon(Icons.check, color: SunColors.ai)
                        : null,
                    onTap: () => Navigator.of(context).pop(option),
                  ),
              ])),
    );
    if (mounted && selected != null) setState(() => _scope = selected);
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          const SnackBar(content: Text('Trợ lý AI đang chờ backend')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7F8FD),
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(children: [
            const AiEmblem(size: 36),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Trợ lý AI',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  Text('SunPrimeHub',
                      style: Theme.of(context).textTheme.bodySmall),
                ])),
          ]),
        ),
        body: Column(children: [
          ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: SunCard(
                color: const Color(0xFFF8F7FF),
                borderColor: const Color(0xFFE4E5F8),
                padding: EdgeInsets.zero,
                child: SunListRow(
                  leading: Icon(_scope.icon, size: 17, color: SunColors.ai),
                  title: _scope.label,
                  subtitle: 'Ngữ cảnh',
                  trailing: const Icon(Icons.expand_more, color: SunColors.ai),
                  onTap: _chooseScope,
                ),
              ),
            ),
          ),
          Expanded(
              child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
                  children: [
                const Center(child: AiEmblem(size: 60)),
                const SizedBox(height: 20),
                const Text('Bạn cần tôi giúp gì?',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('Tóm tắt hồ sơ, xem việc cần làm và soạn tin cho khách.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                for (final (prompt, icon, tone) in _scope == AiContext.overview
                    ? _overviewPrompts
                    : _casePrompts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: SunCard(
                      padding: EdgeInsets.zero,
                      borderColor: const Color(0xFFE1E5F5),
                      child: SunListRow(
                        title: prompt,
                        leading: SunAvatar(
                            icon: icon, tone: tone, size: 34, radius: 11),
                        onTap: () {
                          _input.text = prompt;
                          _send(prompt);
                        },
                      ),
                    ),
                  ),
              ])),
          _AiComposer(input: _input, onSend: _send),
        ]),
      );
}

class _AiComposer extends StatelessWidget {
  const _AiComposer({required this.input, required this.onSend});
  final TextEditingController input;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Colors.white,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(13, 9, 13, 11),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FF),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFCED6EF)),
            ),
            padding: const EdgeInsets.fromLTRB(12, 3, 5, 3),
            child: Row(children: [
              Expanded(
                  child: TextField(
                controller: input,
                textInputAction: TextInputAction.send,
                minLines: 1,
                maxLines: 3,
                onSubmitted: onSend,
                decoration: const InputDecoration(
                    hintText: 'Hỏi Trợ lý AI…', border: InputBorder.none),
              )),
              IconButton.filled(
                tooltip: 'Gửi',
                onPressed: () => onSend(input.text),
                style: IconButton.styleFrom(backgroundColor: SunColors.ai),
                icon: Icon(
                    Theme.of(context).platform == TargetPlatform.iOS
                        ? Icons.arrow_upward
                        : Icons.send_outlined,
                    size: 18),
              ),
            ]),
          ),
        ),
      );
}
