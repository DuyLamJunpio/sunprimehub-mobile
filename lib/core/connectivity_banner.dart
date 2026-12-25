import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'flutter_ui.dart';
import 'theme/sun_theme.dart';

/// Dải thông báo «Mất kết nối» phía trên nội dung. Tự ẩn khi mạng trở lại.
class ConnectivityBanner extends StatefulWidget {
  const ConnectivityBanner({super.key, required this.child});

  final Widget child;

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    final connectivity = Connectivity();
    unawaited(connectivity.checkConnectivity().then(_apply));
    _subscription = connectivity.onConnectivityChanged.listen(_apply);
  }

  void _apply(List<ConnectivityResult> results) {
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (offline != _offline && mounted) {
      setState(() => _offline = offline);
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_offline)
          Material(
            color: SunColors.dangerSoft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, size: 18, color: SunColors.danger),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Mất kết nối mạng. Dữ liệu đang hiển thị có thể đã cũ.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: SunColors.danger, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
