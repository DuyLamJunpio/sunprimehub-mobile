import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tuỳ chọn người dùng lưu cục bộ. Chỉ gồm lựa chọn giao diện/bảo mật của
/// ứng dụng, không lưu dữ liệu nghiệp vụ hay thông tin đăng nhập.
class AppPreferences extends ChangeNotifier {
  AppPreferences._(this._store);

  static const String _keyEnvironment = 'moi_truong';
  static const String _keyBiometric = 'khoa_sinh_trac';

  final SharedPreferences _store;

  static Future<AppPreferences> load() async {
    final store = await SharedPreferences.getInstance();
    return AppPreferences._(store);
  }

  String get environmentKey =>
      _store.getString(_keyEnvironment) ?? 'production';

  bool get biometricLockEnabled => _store.getBool(_keyBiometric) ?? false;

  Future<void> setEnvironment(String key) async {
    if (key == environmentKey) {
      return;
    }
    await _store.setString(_keyEnvironment, key);
    notifyListeners();
  }

  Future<void> setBiometricLock(bool enabled) async {
    if (enabled == biometricLockEnabled) {
      return;
    }
    await _store.setBool(_keyBiometric, enabled);
    notifyListeners();
  }
}
