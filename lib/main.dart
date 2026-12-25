import 'package:flutter/material.dart';

import 'app.dart';
import 'core/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await AppPreferences.load();
  runApp(SunPrimeHubApp(preferences: preferences));
}
