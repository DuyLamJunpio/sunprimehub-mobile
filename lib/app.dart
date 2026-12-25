import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_config.dart';
import 'core/preferences.dart';
import 'features/lock/biometric_gate.dart';
import 'features/shell/hub_web_view.dart';

/// Màu nhận diện SunPrime (xanh), khớp Design System V2 của bản web.
const Color kSunPrimeBlue = Color(0xFF1D4ED8);

class SunPrimeHubApp extends StatelessWidget {
  const SunPrimeHubApp({super.key, required this.preferences});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: kSunPrimeBlue);

    return MaterialApp(
      title: 'SunPrimeHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
        ),
      ),
      locale: const Locale('vi', 'VN'),
      supportedLocales: const [Locale('vi', 'VN'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ListenableBuilder(
        listenable: preferences,
        builder: (context, _) {
          final environment = AppEnvironment.byKey(preferences.environmentKey);
          return BiometricGate(
            enabled: preferences.biometricLockEnabled,
            child: HubWebView(
              key: ValueKey<String>(environment.key),
              environment: environment,
              preferences: preferences,
            ),
          );
        },
      ),
    );
  }
}
