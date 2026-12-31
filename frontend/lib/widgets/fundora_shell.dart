import 'package:material_ui/material_ui.dart';

import '../l10n/fundora_strings.dart';
import '../screens/activity_history_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/contributions_screen.dart';
import '../screens/expenses_screen.dart';
import '../screens/funds_screen.dart';
import '../screens/global_search_screen.dart';
import '../screens/groups_screen.dart';
import '../screens/home_screen.dart';
import '../screens/module_overview_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/settings_screen.dart';
import '../theme/fundora_theme.dart';
import 'fundora_sidebar.dart';
import 'responsive_layout.dart';

class FundoraShell extends StatefulWidget {
  const FundoraShell({super.key, this.onLogout});

  final VoidCallback? onLogout;

  @override
  State<FundoraShell> createState() => _FundoraShellState();
}

class _FundoraShellState extends State<FundoraShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool _sidebarCollapsed = false;
  int _unreadNotificationsCount = 3;
  AppLanguage _language = AppLanguage.english;

  Future<void> _confirmAndLogout() async {
    final callback = widget.onLogout;
    if (callback == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: FundoraColors.warmIvory,
        title: const Text(
          'Log out of Fundora?',
          style: TextStyle(
            color: FundoraColors.royalPurple,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Your saved session on this device will be cleared and you will need to sign in again.',
          style: TextStyle(color: FundoraColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
        if (mounted) Navigator.of(context).pop();
      }
      callback();
    }
  }

  void _selectIndex(int index, {bool closeDrawer = false}) {
    setState(() => _selectedIndex = index);
    if (closeDrawer && (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
      Navigator.of(context).pop();
    }
  }

  List<Widget> _buildScreens() {
    return [
      // 0: Dashboard
      HomeScreen(onQuickContribute: () => _selectIndex(3)),
      // 1: Community
      const GroupsScreen(),
      // 2: Funds
      const FundsScreen(),
      // 3: Contributions
      const ContributionsScreen(),
      // 4: Expenses
      const ExpensesScreen(),
      // 5: Analytics
      const AnalyticsScreen(),
      // 6: Reports
      const ReportsScreen(),
      // 7: Notifications
      NotificationsScreen(
        onUnreadCountChanged: (count) =>
            setState(() => _unreadNotificationsCount = count),
      ),
      // 8: Settings
      SettingsScreen(
        language: _language,
        onLanguageChanged: (lang) => setState(() => _language = lang),
      ),
      // 9: Profile
      ProfileScreen(onLogout: widget.onLogout == null ? null : _confirmAndLogout),
      // 10: Layouts
      const ModuleOverviewScreen(
        title: 'Layouts',
        subtitle: 'Adaptive breakpoints across Mobile, Tablet, and Desktop.',
        icon: Icons.view_quilt_outlined,
        metrics: [
          ('Mobile', '< 600 px'),
          ('Tablet', '600–1023 px'),
          ('Desktop', '≥ 1024 px'),
        ],
        items: [
          ('Mobile Layout', 'Bottom navigation + slide-out drawer', 'Active'),
          ('Tablet Layout', 'Compact collapsible left sidebar + 2-col grids', 'Active'),
          ('Desktop Layout', 'Full left sidebar + 3-col grids', 'Active'),
        ],
      ),
      // 11: Activity History
      const ActivityHistoryScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screens = _buildScreens();
    final activeItem = kFundoraNavItems[_selectedIndex];

    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = ResponsiveBreakpoints.classify(constraints.maxWidth);
        final isMobile = sizeClass == ScreenSizeClass.mobile;
        final isTablet = sizeClass == ScreenSizeClass.tablet;

        final sidebarCollapsed = isTablet ? true : _sidebarCollapsed;

        return Scaffold(
          key: _scaffoldKey,
          drawer: isMobile
              ? Drawer(
                  width: 268,
                  backgroundColor: FundoraColors.royalPurple,
                  child: FundoraSidebar(
                    selectedIndex: _selectedIndex,
                    onSelect: (index) => _selectIndex(index, closeDrawer: true),
                    onLogout: widget.onLogout == null ? null : _confirmAndLogout,
                    unreadNotificationsCount: _unreadNotificationsCount,
                    language: _language,
                  ),
                )
              : null,
          appBar: AppBar(
            leading: isMobile
                ? IconButton(
                    icon: const Icon(Icons.menu),
                    tooltip: 'Open navigation menu',
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  )
                : (sidebarCollapsed
                    ? IconButton(
                        icon: const Icon(Icons.menu),
                        tooltip: 'Expand sidebar',
                        onPressed: () => setState(() => _sidebarCollapsed = false),
                      )
                    : null),
            title: Text(
              activeItem.label == 'Dashboard'
                  ? AppStrings.of(_language).appName
                  : '${AppStrings.of(_language).appName} · ${AppStrings.of(_language).navLabel(activeItem.label)}',
              style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _language = _language == AppLanguage.english
                        ? AppLanguage.tamil
                        : AppLanguage.english;
                  });
                },
                icon: const Icon(
                  Icons.translate,
                  size: 16,
                  color: FundoraColors.lavender,
                ),
                label: Text(
                  _language.shortLabel,
                  style: const TextStyle(
                    color: FundoraColors.warmIvory,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Global search',
                icon: const Icon(Icons.search),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GlobalSearchScreen(
                        onNavigateToSection: _selectIndex,
                      ),
                    ),
                  );
                },
              ),
              if (widget.onLogout != null)
                IconButton(
                  tooltip: 'Log out',
                  icon: const Icon(Icons.logout),
                  onPressed: _confirmAndLogout,
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  avatar: const Icon(
                    Icons.devices,
                    size: 16,
                    color: FundoraColors.royalPurple,
                  ),
                  label: Text(
                    switch (sizeClass) {
                      ScreenSizeClass.mobile => 'Mobile',
                      ScreenSizeClass.tablet => 'Tablet',
                      ScreenSizeClass.desktop => 'Desktop',
                    },
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (!isMobile)
                FundoraSidebar(
                  selectedIndex: _selectedIndex,
                  collapsed: sidebarCollapsed,
                  onSelect: _selectIndex,
                  onToggleCollapse: isTablet
                      ? null
                      : () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                  onLogout: widget.onLogout == null ? null : _confirmAndLogout,
                  unreadNotificationsCount: _unreadNotificationsCount,
                  language: _language,
                ),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: screens,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _selectIndex(3),
            tooltip: 'Quick Add',
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: isMobile
              ? NavigationBar(
                  selectedIndex: _selectedIndex < 4 ? _selectedIndex : 0,
                  onDestinationSelected: _selectIndex,
                  destinations: const [
                    NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
                    NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Community'),
                    NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'Funds'),
                    NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'Goals'),
                  ],
                )
              : null,
        );
      },
    );
  }
}
