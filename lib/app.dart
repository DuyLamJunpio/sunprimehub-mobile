import 'core/flutter_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_config.dart';
import 'core/preferences.dart';
import 'core/theme/sun_theme.dart';
import 'data/hub_repository.dart';
import 'features/shell/app_shell.dart';
import 'features/lock/biometric_gate.dart';

class SunPrimeHubApp extends StatefulWidget {
  const SunPrimeHubApp({super.key, required this.preferences, this.repository});

  final AppPreferences preferences;

  /// Cổng dữ liệu cho các tab gốc; mặc định là bản giả lập (M0).
  final HubRepository? repository;

  @override
  State<SunPrimeHubApp> createState() => _SunPrimeHubAppState();
}

class _SunPrimeHubAppState extends State<SunPrimeHubApp> {
  late final HubRepository _repository =
      widget.repository ?? FakeHubRepository();

  AppPreferences get preferences => widget.preferences;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SunPrimeHub',
      debugShowCheckedModeBanner: false,
      theme: buildSunTheme(),
      locale: const Locale('vi', 'VN'),
      supportedLocales: const [Locale('vi', 'VN'), Locale('en', 'US')],
      localizationsDelegates: const [
        // ignore: deprecated_member_use
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        // ignore: deprecated_member_use
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ListenableBuilder(
        listenable: preferences,
        builder: (context, _) {
          final environment = AppEnvironment.byKey(preferences.environmentKey);
          return BiometricGate(
            enabled: preferences.biometricLockEnabled,
            child: AppShell(
              key: ValueKey<String>(environment.key),
              environment: environment,
              preferences: preferences,
              repository: _repository,
            ),
          );
        },
      ),
    );
  }
}
