import 'package:material_ui/material_ui.dart';

import '../screens/goals_screen.dart';
import '../screens/groups_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../theme/fundora_theme.dart';
import 'responsive_layout.dart';

class FundoraShell extends StatefulWidget {
  const FundoraShell({super.key});

  @override
  State<FundoraShell> createState() => _FundoraShellState();
}

class _FundoraShellState extends State<FundoraShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    ('Home', Icons.home_outlined, Icons.home),
    ('Groups', Icons.groups_outlined, Icons.groups),
    ('Goals', Icons.savings_outlined, Icons.savings),
    ('Profile', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onQuickContribute: () => setState(() => _selectedIndex = 1)),
      const GroupsScreen(),
      const GoalsScreen(),
      const ProfileScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = ResponsiveBreakpoints.classify(constraints.maxWidth);
        final isMobile = sizeClass == ScreenSizeClass.mobile;
        final isDesktop = sizeClass == ScreenSizeClass.desktop;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Fundora',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
            ),
            actions: [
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
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  extended: isDesktop,
                  onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                  backgroundColor: FundoraColors.ivoryContainer,
                  indicatorColor: FundoraColors.lavender.withValues(alpha: 0.35),
                  destinations: [
                    for (final d in _destinations)
                      NavigationRailDestination(
                        icon: Icon(d.$2),
                        selectedIcon: Icon(d.$3),
                        label: Text(d.$1),
                      ),
                  ],
                ),
              if (!isMobile) const VerticalDivider(width: 1),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: screens,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {},
            tooltip: 'Quick Add',
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: isMobile
              ? NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                  destinations: [
                    for (final d in _destinations)
                      NavigationDestination(
                        icon: Icon(d.$2),
                        selectedIcon: Icon(d.$3),
                        label: d.$1,
                      ),
                  ],
                )
              : null,
        );
      },
    );
  }
}
