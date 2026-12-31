import 'package:material_ui/material_ui.dart';

import '../l10n/fundora_strings.dart';
import '../theme/fundora_theme.dart';

class FundoraNavItem {
  const FundoraNavItem({
    required this.label,
    required this.section,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount,
  });

  final String label;
  final String section;
  final IconData icon;
  final IconData selectedIcon;
  final int? badgeCount;
}

const List<FundoraNavItem> kFundoraNavItems = [
  FundoraNavItem(
    label: 'Dashboard',
    section: 'MAIN',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
  ),
  FundoraNavItem(
    label: 'Community',
    section: 'MAIN',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
  ),
  FundoraNavItem(
    label: 'Funds',
    section: 'MAIN',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet,
  ),
  FundoraNavItem(
    label: 'Contributions',
    section: 'MAIN',
    icon: Icons.savings_outlined,
    selectedIcon: Icons.savings,
  ),
  FundoraNavItem(
    label: 'Expenses',
    section: 'MAIN',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
  ),
  FundoraNavItem(
    label: 'Analytics',
    section: 'INSIGHTS',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics,
  ),
  FundoraNavItem(
    label: 'Reports',
    section: 'INSIGHTS',
    icon: Icons.assessment_outlined,
    selectedIcon: Icons.assessment,
  ),
  FundoraNavItem(
    label: 'Notifications',
    section: 'INSIGHTS',
    icon: Icons.notifications_outlined,
    selectedIcon: Icons.notifications,
    badgeCount: 3,
  ),
  FundoraNavItem(
    label: 'Settings',
    section: 'SYSTEM',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  ),
  FundoraNavItem(
    label: 'Profile',
    section: 'SYSTEM',
    icon: Icons.person_outline,
    selectedIcon: Icons.person,
  ),
  FundoraNavItem(
    label: 'Layouts',
    section: 'SYSTEM',
    icon: Icons.view_quilt_outlined,
    selectedIcon: Icons.view_quilt,
  ),
  FundoraNavItem(
    label: 'Activity History',
    section: 'SYSTEM',
    icon: Icons.history_outlined,
    selectedIcon: Icons.history,
  ),
];

class FundoraSidebar extends StatelessWidget {
  const FundoraSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.collapsed = false,
    this.onToggleCollapse,
    this.onLogout,
    this.unreadNotificationsCount,
    this.language = AppLanguage.english,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final VoidCallback? onToggleCollapse;
  final VoidCallback? onLogout;
  final int? unreadNotificationsCount;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final width = collapsed ? 76.0 : 252.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: width,
      color: FundoraColors.royalPurple,
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            _SidebarHeader(
              collapsed: collapsed,
              onToggleCollapse: onToggleCollapse,
            ),
            const Divider(color: Color(0xFF4A3670), height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                children: _buildGroupedItems(),
              ),
            ),
            const Divider(color: Color(0xFF4A3670), height: 1),
            if (onLogout != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onLogout,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 40,
                      padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
                      child: Row(
                        mainAxisAlignment:
                            collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                        children: [
                          const Icon(Icons.logout, color: FundoraColors.coral, size: 19),
                          if (!collapsed) ...[
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Log Out',
                                style: TextStyle(
                                  color: FundoraColors.coral,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            _SidebarFooter(collapsed: collapsed, onProfileTap: () => onSelect(9)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGroupedItems() {
    final widgets = <Widget>[];
    String? lastSection;

    for (var i = 0; i < kFundoraNavItems.length; i++) {
      final item = kFundoraNavItems[i];
      if (item.section != lastSection) {
        if (lastSection != null) {
          widgets.add(const SizedBox(height: 12));
        }
        if (!collapsed) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
              child: Text(
                item.section,
                style: const TextStyle(
                  color: FundoraColors.lavender,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          );
        }
        lastSection = item.section;
      }

      final effectiveBadge = item.label == 'Notifications' && unreadNotificationsCount != null
          ? (unreadNotificationsCount! > 0 ? unreadNotificationsCount : null)
          : item.badgeCount;

      widgets.add(
        _SidebarTile(
          item: item,
          labelOverride: AppStrings.of(language).navLabel(item.label),
          badgeOverride: effectiveBadge,
          selected: i == selectedIndex,
          collapsed: collapsed,
          onTap: () => onSelect(i),
        ),
      );
    }

    return widgets;
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({
    required this.collapsed,
    this.onToggleCollapse,
  });

  final bool collapsed;
  final VoidCallback? onToggleCollapse;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? 10 : 16,
        vertical: 16,
      ),
      child: Row(
        mainAxisAlignment:
            collapsed ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
        children: [
          if (collapsed)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: FundoraColors.lavender.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: FundoraColors.lavender.withValues(alpha: 0.5)),
              ),
              alignment: Alignment.center,
              child: const Text(
                'F',
                style: TextStyle(
                  color: FundoraColors.warmIvory,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: FundoraColors.lavender.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: FundoraColors.lavender.withValues(alpha: 0.5)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'F',
                      style: TextStyle(
                        color: FundoraColors.warmIvory,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fundora',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: FundoraColors.warmIvory,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          'Community Finance',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: FundoraColors.lavender,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (!collapsed && onToggleCollapse != null)
            IconButton(
              onPressed: onToggleCollapse,
              tooltip: 'Collapse sidebar',
              icon: const Icon(Icons.menu_open, color: FundoraColors.lavenderTint, size: 20),
            ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.collapsed,
    required this.onTap,
    this.badgeOverride,
    this.labelOverride,
  });

  final FundoraNavItem item;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;
  final int? badgeOverride;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? FundoraColors.lavender.withValues(alpha: 0.22)
        : Colors.transparent;
    final fgColor = selected ? FundoraColors.warmIvory : FundoraColors.lavenderTint;

    final tile = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: FundoraColors.lavender.withValues(alpha: 0.12),
        child: Container(
          height: 44,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? const Border(
                    left: BorderSide(color: FundoraColors.coral, width: 3.5),
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment:
                collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(
                selected ? item.selectedIcon : item.icon,
                color: selected ? FundoraColors.coral : fgColor,
                size: 20,
              ),
              if (!collapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    labelOverride ?? item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fgColor,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (badgeOverride != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: FundoraColors.coral,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeOverride',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    final wrapped = collapsed
        ? Tooltip(message: item.label, child: tile)
        : tile;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: wrapped,
    );
  }
}

class _SidebarFooter extends StatelessWidget {
  const _SidebarFooter({
    required this.collapsed,
    required this.onProfileTap,
  });

  final bool collapsed;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onProfileTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: collapsed ? 10 : 14,
          vertical: 14,
        ),
        child: Row(
          mainAxisAlignment:
              collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 17,
              backgroundColor: FundoraColors.coral,
              foregroundColor: Colors.white,
              child: Icon(Icons.person, size: 18),
            ),
            if (!collapsed) ...[
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fundora Member',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: FundoraColors.warmIvory,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Active Circle',
                      style: TextStyle(
                        color: FundoraColors.lavender,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: FundoraColors.lavender, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}
