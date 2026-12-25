import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void mockConnectivity({bool offline = false}) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const commands = MethodChannel('dev.fluttercommunity.plus/connectivity');
  const events = MethodChannel('dev.fluttercommunity.plus/connectivity_status');
  messenger.setMockMethodCallHandler(
      commands, (_) async => [offline ? 'none' : 'wifi']);
  messenger.setMockMethodCallHandler(events, (_) async => null);
}
