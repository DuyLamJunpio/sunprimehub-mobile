import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/app_config.dart';
import '../../core/connectivity_banner.dart';
import '../../core/preferences.dart';
import '../settings/settings_sheet.dart';

/// Vỏ WebView hiển thị SunPrimeHub.
///
/// Phiên đăng nhập là cookie của máy chủ, WebView tự lưu giữa các lần mở.
/// Link ngoài máy chủ và tệp tải về mở bằng ứng dụng hệ thống.
class HubWebView extends StatefulWidget {
  const HubWebView({
    super.key,
    required this.environment,
    required this.preferences,
    this.initialUri,
  });

  final AppEnvironment environment;
  final AppPreferences preferences;

  final Uri? initialUri;

  static Future<void> clearStoredSession(
      [WebViewController? controller]) async {
    final session = controller ?? WebViewController();
    await WebViewCookieManager().clearCookies();
    await session.clearCache();
    await session.clearLocalStorage();
  }

  @override
  State<HubWebView> createState() => _HubWebViewState();
}

class _HubWebViewState extends State<HubWebView> {
  late final WebViewController _controller;

  int _progress = 0;
  bool _loadFailed = false;
  bool _hasWebHistory = false;
  String? _title;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (mounted) setState(() => _progress = value);
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _loadFailed = false);
          },
          onPageFinished: (_) async {
            final title = await _controller.getTitle();
            final hasHistory = await _controller.canGoBack();
            if (mounted) {
              setState(() {
                _title = title;
                _hasWebHistory = hasHistory;
              });
            }
          },
          onWebResourceError: (error) {
            // Chỉ coi là lỗi trang khi khung chính không tải được.
            if (mounted && (error.isForMainFrame ?? true)) {
              setState(() => _loadFailed = true);
            }
          },
          onNavigationRequest: _decideNavigation,
        ),
      );
    unawaited(_start());
  }

  Future<void> _start() async {
    // Giữ UA mặc định của nền tảng, nối thêm hậu tố để backend nhận diện app.
    final current = await _controller.getUserAgent() ?? '';
    await _controller.setUserAgent(
      '$current ${AppEnvironment.userAgentSuffix}'.trim(),
    );
    await _controller
        .loadRequest(widget.initialUri ?? widget.environment.startUri);
  }

  Future<NavigationDecision> _decideNavigation(
    NavigationRequest request,
  ) async {
    final uri = Uri.tryParse(request.url);
    if (uri == null) {
      return NavigationDecision.prevent;
    }
    final scheme = uri.scheme.toLowerCase();
    if (scheme == 'tel' || scheme == 'mailto' || scheme == 'sms') {
      await _openExternally(uri);
      return NavigationDecision.prevent;
    }
    if (scheme != 'http' && scheme != 'https') {
      return NavigationDecision.prevent;
    }
    if (!widget.environment.owns(uri) || HubPaths.isDownload(uri)) {
      await _openExternally(uri);
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  Future<void> _openExternally(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không mở được liên kết này trên thiết bị.'),
        ),
      );
    }
  }

  Future<void> _reload() => _controller.reload();

  Future<void> _goHome() => _controller.loadRequest(
        widget.environment.startUri.replace(path: HubPaths.home),
      );

  Future<void> _clearSession() async {
    await HubWebView.clearStoredSession(_controller);
    await _controller.loadRequest(
      widget.environment.startUri.replace(path: HubPaths.login),
    );
  }

  Future<void> _onBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    // Hết lịch sử web: trở về màn hình đã mở liên kết.
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = _title == null || _title!.isEmpty ? 'SunPrimeHub' : _title!;

    return PopScope(
      canPop: Platform.isIOS || !_hasWebHistory,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_onBack());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            IconButton(
              tooltip: 'Trang chủ',
              icon: const Icon(Icons.home_outlined),
              onPressed: _goHome,
            ),
            IconButton(
              tooltip: 'Tải lại',
              icon: const Icon(Icons.refresh),
              onPressed: _reload,
            ),
            IconButton(
              tooltip: 'Cài đặt ứng dụng',
              icon: const Icon(Icons.tune),
              onPressed: () => SettingsSheet.show(
                context,
                preferences: widget.preferences,
                onClearSession: _clearSession,
              ),
            ),
          ],
          bottom: _progress < 100
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(
                    value: _progress / 100,
                    minHeight: 2,
                    backgroundColor: scheme.surface,
                  ),
                )
              : null,
        ),
        body: ConnectivityBanner(
          child: _loadFailed
              ? _LoadFailed(onRetry: _reload, host: widget.environment.host)
              : WebViewWidget(controller: _controller),
        ),
      ),
    );
  }
}

/// Màn hình thay cho trang lỗi mặc định của WebView.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry, required this.host});

  final Future<void> Function() onRetry;
  final String host;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 56, color: scheme.outline),
            const SizedBox(height: 16),
            Text(
              'Không kết nối được tới $host',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Kiểm tra mạng rồi thử lại. Nếu vẫn lỗi, máy chủ có thể đang bảo trì.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }
}
