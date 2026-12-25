import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/app_config.dart';
import '../../core/preferences.dart';
import '../../data/hub_repository.dart';
import '../cases/my_cases_page.dart';
import '../notifications/notifications_page.dart';
import '../schedule/schedule_page.dart';
import '../tasks/my_tasks_page.dart';
import 'hub_web_view.dart';
import 'shell_chrome.dart';

class AppShell extends StatefulWidget {
  const AppShell(
      {super.key,
      required this.environment,
      required this.preferences,
      required this.repository});
  final AppEnvironment environment;
  final AppPreferences preferences;
  final HubRepository repository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  HubTab _tab = HubTab.dashboard;
  final _navigators = {
    for (final tab in HubTab.values) tab: GlobalKey<NavigatorState>()
  };

  Route<void> _route(Widget page) => Platform.isIOS
      ? CupertinoPageRoute<void>(builder: (_) => page)
      : MaterialPageRoute<void>(builder: (_) => page);

  void _open(Widget page) {
    _navigators[_tab]!.currentState!.push(_route(page));
  }

  void _openWeb(String path) {
    _open(HubWebView(
      environment: widget.environment,
      preferences: widget.preferences,
      initialUri: widget.environment.startUri.resolve(path),
    ));
  }

  void _switchTab(HubTab tab) {
    if (_tab == tab) {
      _navigators[tab]!.currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() => _tab = tab);
    }
  }

  void _openAI() =>
      _open(Scaffold(appBar: AppBar(title: const Text('Trợ lý AI'))));

  void _openAlerts() => _open(NotificationsPage(onOpenPath: _openWeb));

  Widget _tabPage(HubTab tab) => switch (tab) {
        HubTab.dashboard => const SizedBox.expand(),
        HubTab.work => MyTasksPage(onOpenPath: _openWeb),
        HubTab.calendar => SchedulePage(onOpenPath: _openWeb),
        HubTab.inbox => const SizedBox.expand(),
        HubTab.more => MyCasesPage(onOpenPath: _openWeb),
      };

  Widget _root(HubTab tab) => Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(62),
          child: ValueListenableBuilder<int>(
            valueListenable: widget.repository.unreadCount,
            builder: (_, unread, __) => HubTopBar(
              title: Text(tab == HubTab.calendar ? 'Lịch làm việc' : tab.label,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              onAI: _openAI,
              onAlerts: _openAlerts,
              unread: unread,
            ),
          ),
        ),
        body: _tabPage(tab),
      );

  @override
  Widget build(BuildContext context) => HubScope(
        repository: widget.repository,
        child: Scaffold(
          body: IndexedStack(index: _tab.index, children: [
            for (final tab in HubTab.values)
              TickerMode(
                enabled: _tab == tab,
                child: NavigatorPopHandler<Object?>(
                  enabled: _tab == tab,
                  onPopWithResult: (result) =>
                      _navigators[tab]!.currentState!.pop(result),
                  child: Navigator(
                      key: _navigators[tab],
                      onGenerateRoute: (_) => _route(_root(tab))),
                ),
              ),
          ]),
          bottomNavigationBar: ValueListenableBuilder<int>(
            valueListenable: widget.repository.unreadMessageCount,
            builder: (_, unread, __) =>
                HubBottomBar(tab: _tab, select: _switchTab, unread: unread),
          ),
        ),
      );
}
