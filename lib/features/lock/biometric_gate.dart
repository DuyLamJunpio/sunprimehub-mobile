import 'dart:async';

import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

/// Khoá ứng dụng bằng vân tay/Face ID khi quay lại sau một khoảng nghỉ.
///
/// Không thay thế đăng nhập của SunPrimeHub (phiên web vẫn do máy chủ quản),
/// chỉ chặn người cầm máy mở nhanh ứng dụng đang đăng nhập sẵn.
class BiometricGate extends StatefulWidget {
  const BiometricGate({
    super.key,
    required this.enabled,
    required this.child,
    this.lockAfter = const Duration(minutes: 2),
  });

  final bool enabled;
  final Widget child;
  final Duration lockAfter;

  @override
  State<BiometricGate> createState() => _BiometricGateState();
}

class _BiometricGateState extends State<BiometricGate>
    with WidgetsBindingObserver {
  final LocalAuthentication _auth = LocalAuthentication();
  DateTime? _pausedAt;
  bool _locked = false;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.enabled) {
      _locked = true;
      unawaited(_unlock());
    }
  }

  @override
  void didUpdateWidget(covariant BiometricGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _locked) {
      setState(() => _locked = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.enabled) {
      return;
    }
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (pausedAt != null &&
          DateTime.now().difference(pausedAt) >= widget.lockAfter &&
          !_locked) {
        setState(() => _locked = true);
        unawaited(_unlock());
      }
    }
  }

  Future<void> _unlock() async {
    if (_authenticating) {
      return;
    }
    _authenticating = true;
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        // Máy không có khoá màn hình: không thể bảo vệ, mở luôn.
        if (mounted) {
          setState(() => _locked = false);
        }
        return;
      }
      final ok = await _auth.authenticate(
        localizedReason: 'Mở khoá SunPrimeHub',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (ok && mounted) {
        setState(() => _locked = false);
      }
    } on Exception {
      // Người dùng huỷ hoặc lỗi nền tảng: giữ khoá, cho bấm thử lại.
    } finally {
      _authenticating = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_locked) {
      return widget.child;
    }
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 56, color: scheme.primary),
            const SizedBox(height: 16),
            const Text('SunPrimeHub đang khoá', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _unlock,
              icon: const Icon(Icons.fingerprint),
              label: const Text('Mở khoá'),
            ),
          ],
        ),
      ),
    );
  }
}
