import 'package:flutter/foundation.dart';

import '../../core/flutter_ui.dart';

import '../../core/app_config.dart';
import '../../core/connectivity_banner.dart';
import '../../core/preferences.dart';
import '../../data/hub_repository.dart';
import '../../core/widgets/sun_profile_portrait.dart';
import '../cases/my_cases_page.dart';
import '../cases/case_flow_page.dart';
import '../../core/widgets/sun_widgets.dart';
import '../approvals/approvals_page.dart';
import '../customers/customers_page.dart';
import '../dashboard/dashboard_page.dart';
import '../finance/finance_page.dart';
import '../notifications/notifications_page.dart';
import '../inbox/ai_page.dart';
import '../inbox/inbox_page.dart';
import '../schedule/schedule_page.dart';
import '../settings/more_page.dart';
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

  Route<void> _route(Widget page) => defaultTargetPlatform == TargetPlatform.iOS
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

  void _showTabRoot(HubTab tab) {
    if (tab != _tab) {
      _navigators[tab]!.currentState?.popUntil((route) => route.isFirst);
    }
    _switchTab(tab);
  }

  void _openCases() => _openSubpage(
        'Hồ sơ dịch vụ',
        MyCasesPage(
            repository: widget.repository, onCase: _openCase, onWeb: _openWeb),
      );

  void _openCustomers() => _openSubpage(
        'Khách hàng',
        CustomersPage(repository: widget.repository, onWeb: _openWeb),
      );

  void _openApprovals() => _openSubpage(
        'Đề nghị duyệt',
        ApprovalsPage(repository: widget.repository, onWeb: _openWeb),
      );

  void _openDebt() => _openSubpage(
        'Công nợ',
        FinancePage(repository: widget.repository, onWeb: _openWeb),
      );

  void _openModule(HubModule module) => switch (module) {
        HubModule.cases => _openCases(),
        HubModule.customers => _openCustomers(),
        HubModule.approvals => _openApprovals(),
        HubModule.debt => _openDebt(),
        HubModule.crm => _openWeb('/co-hoi'),
        HubModule.quotes => _openWeb('/bao-gia'),
        HubModule.contracts => _openWeb('/hop-dong'),
        HubModule.documents => _openWeb(HubPaths.cases),
      };

  Future<void> _clearSession() async {
    // Đóng các màn web để tránh quay lại nội dung của phiên cũ.
    for (final navigator in _navigators.values) {
      navigator.currentState?.popUntil((route) => route.isFirst);
    }
    await HubWebView.clearStoredSession();
  }

  void _openCase(CaseSummary item) => _openCaseCode(item.code);

  void _openCaseCode(String code) => _openSubpage('Chi tiết hồ sơ',
      CaseFlowPage(repository: widget.repository, code: code));

  void _openTask(TaskItem task) {
    if (task.caseCode.isNotEmpty) {
      _openCaseCode(task.caseCode);
    } else {
      SunBottomSheet.show<void>(_navigators[_tab]!.currentContext!,
          title: task.title, child: Text(task.status.label));
    }
  }

  void _openSubpage(String title, Widget body, {bool showAlerts = true}) =>
      _open(Builder(
        builder: (context) => Scaffold(
          appBar: HubTopBar(
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            onBack: () => Navigator.of(context).pop(),
            onAI: () => _openAI(
                body is CaseFlowPage ? AiContext.caseFile : AiContext.overview),
            onAlerts: showAlerts ? _openAlerts : null,
          ),
          body: body,
        ),
      ));

  void _openAI([AiContext scope = AiContext.overview]) {
    Navigator.of(context, rootNavigator: true)
        .push(_route(AiPage(initialScope: scope)));
  }

  void _openAlerts() => _openSubpage(
        'Thông báo',
        NotificationsPage(
            repository: widget.repository, onOpenPath: _openNotificationTarget),
        showAlerts: false,
      );

  void _openNotificationTarget(String path) {
    final uri = Uri.parse(path);
    if (uri.pathSegments case ['ho-so', final code]) {
      _openCaseCode(code);
    } else if (uri.path == '/thoi-gian-bieu') {
      _showTabRoot(HubTab.calendar);
    } else {
      _openWeb(path);
    }
  }

  Widget _tabPage(HubTab tab) => switch (tab) {
        HubTab.dashboard => DashboardPage(
            repository: widget.repository,
            onWork: () => _showTabRoot(HubTab.work),
            onCalendar: () => _showTabRoot(HubTab.calendar),
            onCases: _openCases,
            onCase: _openCase,
            onTask: _openTask,
            onApprovals: _openApprovals,
            onDebt: _openDebt,
          ),
        HubTab.work => MyTasksPage(
            repository: widget.repository,
            onTask: _openTask,
            onCase: _openCase,
            onCases: _openCases,
            onApprovals: _openApprovals,
          ),
        HubTab.calendar => SchedulePage(repository: widget.repository),
        HubTab.inbox => InboxPage(onAI: _openAI),
        HubTab.more => MorePage(
            repository: widget.repository,
            preferences: widget.preferences,
            onModule: _openModule,
            onClearSession: _clearSession,
          ),
      };

  Widget _root(HubTab tab) => Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(62),
          child: ValueListenableBuilder<int>(
            valueListenable: widget.repository.unreadCount,
            builder: (_, unread, __) => HubTopBar(
              leading:
                  tab == HubTab.dashboard ? const SunProfilePortrait() : null,
              title: tab == HubTab.dashboard
                  ? _Greeting(repository: widget.repository)
                  : Text(tab == HubTab.calendar ? 'Lịch làm việc' : tab.label,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
              onAI: _openAI,
              onAlerts: _openAlerts,
              unread: unread,
            ),
          ),
        ),
        body: ListenableBuilder(
          listenable: widget.repository.pendingApprovalCount,
          builder: (_, __) => _tabPage(tab),
        ),
      );

  @override
  Widget build(BuildContext context) => HubScope(
        repository: widget.repository,
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: ConnectivityBanner(
              child: IndexedStack(index: _tab.index, children: [
                for (final tab in HubTab.values)
                  TickerMode(
                    enabled: _tab == tab,
                    child: NavigatorPopHandler<Object?>(
                      enabled: _tab == tab,
                      onPopWithResult: (result) {
                        if (_tab == tab) {
                          _navigators[tab]!.currentState!.maybePop(result);
                        }
                      },
                      child: Navigator(
                          key: _navigators[tab],
                          onGenerateRoute: (_) => _route(_root(tab))),
                    ),
                  ),
              ]),
            ),
          ),
          bottomNavigationBar: ValueListenableBuilder<int>(
            valueListenable: widget.repository.unreadMessageCount,
            builder: (_, unread, __) =>
                HubBottomBar(tab: _tab, select: _switchTab, unread: unread),
          ),
        ),
      );
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.repository});
  final HubRepository repository;

  @override
  Widget build(BuildContext context) {
    final date = repository.now;
    const weekdays = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật'
    ];
    final profile = repository.profile;
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(profile == null ? 'Tổng quan' : 'Chào, ${profile.shortName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, letterSpacing: -.55)),
          Text('${weekdays[date.weekday - 1]}, ${date.day} tháng ${date.month}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall),
        ]);
  }
}
