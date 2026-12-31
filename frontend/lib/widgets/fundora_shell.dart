import 'package:material_ui/material_ui.dart';

import '../screens/goals_screen.dart';
import '../screens/groups_screen.dart';
import '../screens/home_screen.dart';
import '../screens/module_overview_screen.dart';
import '../screens/profile_screen.dart';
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
      const ModuleOverviewScreen(
        title: 'Funds',
        subtitle: 'Manage shared pools, reserve balances, and payout queues.',
        icon: Icons.account_balance_wallet_outlined,
        metrics: [
          ('Total Pool', '₹1,48,500'),
          ('Available', '₹92,300'),
          ('Reserved', '₹56,200'),
        ],
        items: [
          ('Neighborhood Chit Pool', 'Active · 12 members', '₹96,000'),
          ('Emergency Reserve Fund', 'Locked · 6 members', '₹32,500'),
          ('Festival Savings Pool', 'Open · 8 members', '₹20,000'),
        ],
      ),
      // 3: Contributions
      const GoalsScreen(),
      // 4: Expenses
      const ModuleOverviewScreen(
        title: 'Expenses',
        subtitle: 'Track approved disbursements and recurring group costs.',
        icon: Icons.receipt_long_outlined,
        metrics: [
          ('This Month', '₹18,400'),
          ('Pending Approval', '2'),
          ('Cleared', '14'),
        ],
        items: [
          ('Community Hall Booking', 'Approved by 8 members', '₹8,500'),
          ('Audit & Record Fee', 'Recurring · Quarterly', '₹2,400'),
          ('Medical Aid Payout', 'Disbursed · 28 Dec', '₹7,500'),
        ],
      ),
      // 5: Analytics
      const ModuleOverviewScreen(
        title: 'Analytics',
        subtitle: 'Insights on contribution velocity and group growth.',
        icon: Icons.analytics_outlined,
        metrics: [
          ('Growth Rate', '+12.4%'),
          ('On-Time Ratio', '98%'),
          ('Avg Contribution', '₹3,250'),
        ],
        items: [
          ('Monthly Contribution Trend', 'Up 8% vs November', '+₹11,200'),
          ('Top Performing Circle', 'Neighborhood Chit', '100%'),
          ('Projected Q1 Pool', 'Based on current cadence', '₹1,84,000'),
        ],
      ),
      // 6: Reports
      const ModuleOverviewScreen(
        title: 'Reports',
        subtitle: 'Downloadable statements and transparent circle summaries.',
        icon: Icons.assessment_outlined,
        metrics: [
          ('Statements Ready', '6'),
          ('Last Generated', '30 Dec'),
          ('Format', 'PDF / CSV'),
        ],
        items: [
          ('December Pool Ledger', 'All transactions verified', 'Ready'),
          ('Annual Member Summary', 'FY 2026–27 preview', 'Ready'),
          ('Payout Schedule Sheet', 'Next 6 cycles', 'Ready'),
        ],
      ),
      // 7: Notifications
      const ModuleOverviewScreen(
        title: 'Notifications',
        subtitle: 'Stay updated on payouts, approvals, and reminders.',
        icon: Icons.notifications_outlined,
        metrics: [
          ('Unread', '3'),
          ('Reminders', '2'),
          ('Approvals', '1'),
        ],
        items: [
          ('Contribution Due Tomorrow', 'Neighborhood Chit cycle #12', '₹5,000'),
          ('Payout Scheduled', 'Festival Circle · 14 Jan', 'Approved'),
          ('New Member Joined', 'College Alumni Fund', 'Info'),
        ],
      ),
      // 8: Settings
      const ModuleOverviewScreen(
        title: 'Settings',
        subtitle: 'Configure notifications, storage, and theme preferences.',
        icon: Icons.settings_outlined,
        metrics: [
          ('Theme', 'Brand Light'),
          ('Database', 'SQLite3'),
          ('Backend', 'C++20 API'),
        ],
        items: [
          ('Color Palette', 'Royal Purple · Lavender · Coral · Warm Ivory', 'Active'),
          ('Offline Sync', 'Local SQLite caching enabled', 'On'),
          ('Push Alerts', 'Cycle reminders 24h before due date', 'On'),
        ],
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
                  ? 'Fundora'
                  : 'Fundora · ${activeItem.label}',
              style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
            ),
            actions: [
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
