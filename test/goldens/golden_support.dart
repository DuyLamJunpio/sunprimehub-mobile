import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sunprimehub_mobile/app.dart';
import 'package:sunprimehub_mobile/core/flutter_ui.dart';
import 'package:sunprimehub_mobile/core/preferences.dart';
import 'package:sunprimehub_mobile/data/hub_repository.dart';
import 'package:sunprimehub_mobile/features/shell/shell_chrome.dart';

import '../support/connectivity_mock.dart';

const goldenDevices = {
  TargetPlatform.iOS: ('iphone', Size(390, 844)),
  TargetPlatform.android: ('android', Size(412, 915)),
};

final goldenPlatforms = TargetPlatformVariant(goldenDevices.keys.toSet());

Future<void> loadGoldenFonts() async {
  final config = File('.dart_tool/package_config.json').absolute;
  final packages = (jsonDecode(await config.readAsString())
      as Map<String, Object?>)['packages'] as List<Object?>;
  final flutter = packages
      .cast<Map<String, Object?>>()
      .singleWhere((p) => p['name'] == 'flutter');
  final flutterRoot =
      Directory.fromUri(config.uri.resolve(flutter['rootUri'] as String));
  final sdk = flutterRoot.uri.resolve('../../');
  final fonts = sdk.resolve('bin/cache/artifacts/material_fonts/');
  // Dùng Roboto có sẵn trong SDK để đọc được tiếng Việt trên ảnh cả hai cỡ.
  final regular = ByteData.sublistView(
      await File.fromUri(fonts.resolve('roboto-regular.ttf')).readAsBytes());
  final bold = ByteData.sublistView(
      await File.fromUri(fonts.resolve('roboto-bold.ttf')).readAsBytes());
  for (final family in [
    'Roboto',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
  ]) {
    await (FontLoader(family)
          ..addFont(Future.value(regular))
          ..addFont(Future.value(bold)))
        .load();
  }
  final icons = ByteData.sublistView(
      await File.fromUri(fonts.resolve('materialicons-regular.otf'))
          .readAsBytes());
  await (FontLoader('MaterialIcons')..addFont(Future.value(icons))).load();
}

Future<void> pumpGoldenApp(
  WidgetTester tester, {
  HubRepository? repository,
  bool offline = false,
}) async {
  final (_, size) = goldenDevices[defaultTargetPlatform]!;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  mockConnectivity(offline: offline);
  SharedPreferences.setMockInitialValues({});
  final preferences = await AppPreferences.load();
  await tester.pumpWidget(RepaintBoundary(
    key: const ValueKey('golden'),
    child: SunPrimeHubApp(
      preferences: preferences,
      repository: repository ?? FakeHubRepository(),
    ),
  ));
  await tester.pumpAndSettle();
}

Finder goldenTab(String label) =>
    find.descendant(of: find.byType(HubBottomBar), matching: find.text(label));

Future<void> goldenTap(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> captureGolden(String screen) {
  final (device, _) = goldenDevices[defaultTargetPlatform]!;
  return expectLater(
    find.byKey(const ValueKey('golden')),
    matchesGoldenFile('images/$device/$screen.png'),
  );
}
