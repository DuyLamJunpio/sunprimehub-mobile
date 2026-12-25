import '../flutter_ui.dart';
import '../theme/sun_theme.dart';
import 'sun_content.dart';

class SunDirectoryContent<T> extends StatelessWidget {
  const SunDirectoryContent({
    super.key,
    required this.future,
    required this.onRetry,
    required this.webPath,
    required this.onWeb,
    required this.children,
  });

  final Future<T> future;
  final VoidCallback onRetry;
  final String webPath;
  final ValueChanged<String> onWeb;
  final List<Widget> Function(T) children;

  @override
  Widget build(BuildContext context) => Column(children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextButton.icon(
              onPressed: () => onWeb(webPath),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Mở trên web'),
            ),
          ),
        ),
        Expanded(
          child: SunAsyncContent(
            future: future,
            onRetry: onRetry,
            builder: (_, data) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 1, 16, 20),
              children: children(data),
            ),
          ),
        ),
      ]);
}

class SunDirectorySearch extends StatelessWidget {
  const SunDirectorySearch({
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search, size: 20),
          filled: true,
          fillColor: SunColors.surface,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SunColors.line),
          ),
        ),
      );
}

String normalizeDirectoryQuery(String text) {
  var query = text.trim().toLowerCase();
  for (final (letters, base) in const [
    ('àáảãạăằắẳẵặâầấẩẫậ', 'a'),
    ('èéẻẽẹêềếểễệ', 'e'),
    ('ìíỉĩị', 'i'),
    ('òóỏõọôồốổỗộơờớởỡợ', 'o'),
    ('ùúủũụưừứửữự', 'u'),
    ('ỳýỷỹỵ', 'y'),
    ('đ', 'd'),
  ]) {
    query = query.replaceAll(RegExp('[$letters]'), base);
  }
  return query.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
}
