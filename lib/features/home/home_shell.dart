import 'package:flutter/material.dart';

import '../../core/app_config.dart';
import '../../core/preferences.dart';
import '../../data/hub_repository.dart';
import '../cases/my_cases_page.dart';
import '../notifications/notifications_page.dart';
import '../schedule/schedule_page.dart';
import '../shell/hub_web_view.dart';
import '../tasks/my_tasks_page.dart';

/// Khung năm tab: Việc · Lịch · Hub (web) · Hồ sơ · Thông báo.
///
/// Các tab gốc đọc qua [HubRepository]; khi cần thao tác đầy đủ chúng gọi
/// `onOpenPath`, khung chuyển sang tab Hub và nạp đúng trang web.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.environment,
    required this.preferences,
    required this.repository,
  });

  final AppEnvironment environment;
  final AppPreferences preferences;
  final HubRepository repository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const int _hubIndex = 2;

  int _index = _hubIndex;
  final ValueNotifier<Uri?> _openRequests = ValueNotifier<Uri?>(null);

  void _openPath(String path) {
    final base = widget.environment.startUri;
    final fragmentSplit = path.split('#');
    final queryAndPath = fragmentSplit.first.split('?');
    _openRequests.value = base.replace(
      path: queryAndPath.first,
      query: queryAndPath.length > 1 ? queryAndPath[1] : null,
      fragment: fragmentSplit.length > 1 ? fragmentSplit[1] : null,
    );
    setState(() => _index = _hubIndex);
  }

  @override
  void dispose() {
    _openRequests.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HubScope(
      repository: widget.repository,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            MyTasksPage(onOpenPath: _openPath),
            SchedulePage(onOpenPath: _openPath),
            HubWebView(
              environment: widget.environment,
              preferences: widget.preferences,
              openRequests: _openRequests,
            ),
            MyCasesPage(onOpenPath: _openPath),
            NotificationsPage(onOpenPath: _openPath),
          ],
        ),
        bottomNavigationBar: ValueListenableBuilder<int>(
          valueListenable: widget.repository.unreadCount,
          builder: (context, unread, _) => NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist),
                label: 'Việc',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(Icons.calendar_today),
                label: 'Lịch',
              ),
              const NavigationDestination(
                icon: Icon(Icons.hub_outlined),
                selectedIcon: Icon(Icons.hub),
                label: 'Hub',
              ),
              const NavigationDestination(
                icon: Icon(Icons.folder_outlined),
                selectedIcon: Icon(Icons.folder),
                label: 'Hồ sơ',
              ),
              NavigationDestination(
                icon: Badge.count(
                  count: unread,
                  isLabelVisible: unread > 0,
                  child: const Icon(Icons.notifications_outlined),
                ),
                selectedIcon: Badge.count(
                  count: unread,
                  isLabelVisible: unread > 0,
                  child: const Icon(Icons.notifications),
                ),
                label: 'Thông báo',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
