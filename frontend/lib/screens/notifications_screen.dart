import 'package:material_ui/material_ui.dart';

import '../models/notification_models.dart';
import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    this.onUnreadCountChanged,
  });

  final ValueChanged<int>? onUnreadCountChanged;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<FundoraNotification> _items = _seedNotifications();
  FundoraNotificationType? _typeFilter;
  bool _unreadOnly = false;

  static List<FundoraNotification> _seedNotifications() {
    return [
      const FundoraNotification(
        id: 'n1',
        type: FundoraNotificationType.contribution,
        title: 'New Contribution Recorded',
        message: 'Asha Rao contributed ₹5,000 via UPI-4361982014.',
        timestamp: '10 mins ago',
        communityName: 'Neighborhood Chit',
        amountInr: '+₹5,000',
        isRead: false,
      ),
      const FundoraNotification(
        id: 'n2',
        type: FundoraNotificationType.expense,
        title: 'New Expense Request Submitted',
        message: 'Medical Aid Payout for member emergency is awaiting review.',
        timestamp: '45 mins ago',
        communityName: 'Emergency Reserve Fund',
        amountInr: '-₹7,500',
        isRead: false,
      ),
      const FundoraNotification(
        id: 'n3',
        type: FundoraNotificationType.approval,
        title: 'Expense Request Approved',
        message: 'Community Hall Booking (₹8,500) was approved by Administrator.',
        timestamp: '2 hours ago',
        communityName: 'Neighborhood Chit',
        amountInr: '₹8,500',
        isRead: false,
      ),
      const FundoraNotification(
        id: 'n4',
        type: FundoraNotificationType.rejection,
        title: 'Expense Request Rejected',
        message: 'Festival circle refreshments rejected: Missing itemized vendor receipt.',
        timestamp: 'Yesterday',
        communityName: 'Festival Savings Circle',
        amountInr: '₹4,200',
        isRead: true,
      ),
      const FundoraNotification(
        id: 'n5',
        type: FundoraNotificationType.announcement,
        title: 'Community Announcement: Annual Meetup',
        message: 'Cycle #12 payout & annual audit review will be held on 14 Jan at 6:00 PM.',
        timestamp: '2 days ago',
        communityName: 'Neighborhood Chit',
        isRead: true,
      ),
    ];
  }

  int get _unreadCount => _items.where((n) => !n.isRead).length;

  void _notifyCount() {
    widget.onUnreadCountChanged?.call(_unreadCount);
  }

  void _toggleRead(String id) {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    setState(() {
      _items[idx] = _items[idx].copyWith(isRead: !_items[idx].isRead);
    });
    _notifyCount();
  }

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    });
    _notifyCount();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unread = _unreadCount;
    final readCount = _items.length - unread;

    final filtered = _items.where((item) {
      final matchesUnread = !_unreadOnly || !item.isRead;
      final matchesType = _typeFilter == null || item.type == _typeFilter;
      return matchesUnread && matchesType;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final isDesktop = constraints.maxWidth >= ResponsiveBreakpoints.desktop;
        final cols = isDesktop ? 3 : (isTablet ? 3 : 1);
        final innerW = constraints.maxWidth - 32;
        final kpiW = cols == 1 ? double.infinity : (innerW - (cols - 1) * 12) / cols;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Contributions, expenses, approvals, rejections, and announcements.',
                      style: TextStyle(color: FundoraColors.textMuted),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: unread > 0 ? _markAllRead : null,
                  icon: const Icon(Icons.done_all, size: 18),
                  label: const Text('Mark all as read'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _NotifKpiCard(
                  width: kpiW,
                  label: 'Unread',
                  value: '$unread',
                  color: FundoraColors.coral,
                ),
                _NotifKpiCard(
                  width: kpiW,
                  label: 'Read',
                  value: '$readCount',
                  color: FundoraColors.royalPurple,
                ),
                _NotifKpiCard(
                  width: kpiW,
                  label: 'Total Alerts',
                  value: '${_items.length}',
                  color: FundoraColors.lavender,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Unread Only'),
                  selected: _unreadOnly,
                  onSelected: (val) => setState(() => _unreadOnly = val),
                ),
                ChoiceChip(
                  label: const Text('All Types'),
                  selected: _typeFilter == null,
                  onSelected: (_) => setState(() => _typeFilter = null),
                ),
                for (final type in FundoraNotificationType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _typeFilter == type,
                    onSelected: (_) => setState(() => _typeFilter = type),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < filtered.length; i++) ...[
                    ListTile(
                      tileColor: filtered[i].isRead
                          ? Colors.transparent
                          : FundoraColors.lavenderTint.withValues(alpha: 0.45),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                filtered[i].type.color.withValues(alpha: 0.14),
                            child: Icon(
                              filtered[i].type.icon,
                              color: filtered[i].type.color,
                              size: 20,
                            ),
                          ),
                          if (!filtered[i].isRead)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: FundoraColors.coral,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              filtered[i].title,
                              style: TextStyle(
                                fontWeight: filtered[i].isRead
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: FundoraColors.royalPurple,
                              ),
                            ),
                          ),
                          if (filtered[i].amountInr != null)
                            Text(
                              filtered[i].amountInr!,
                              style: TextStyle(
                                color: filtered[i].type ==
                                            FundoraNotificationType.expense ||
                                        filtered[i].type ==
                                            FundoraNotificationType.rejection
                                    ? FundoraColors.coral
                                    : FundoraColors.royalPurple,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              filtered[i].message,
                              style: const TextStyle(
                                color: FundoraColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${filtered[i].communityName} · ${filtered[i].timestamp}',
                                  style: const TextStyle(
                                    color: FundoraColors.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                                Text(
                                  filtered[i].isRead ? 'Read' : 'Unread',
                                  style: TextStyle(
                                    color: filtered[i].isRead
                                        ? FundoraColors.textMuted
                                        : FundoraColors.coral,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: filtered[i].isRead
                            ? 'Mark as unread'
                            : 'Mark as read',
                        icon: Icon(
                          filtered[i].isRead
                              ? Icons.mark_email_unread_outlined
                              : Icons.mark_email_read_outlined,
                          color: FundoraColors.royalPurple,
                          size: 20,
                        ),
                        onPressed: () => _toggleRead(filtered[i].id),
                      ),
                      onTap: () => _toggleRead(filtered[i].id),
                    ),
                    if (i < filtered.length - 1) const Divider(height: 1),
                  ],
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No notifications match this filter.',
                        style: TextStyle(color: FundoraColors.textMuted),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NotifKpiCard extends StatelessWidget {
  const _NotifKpiCard({
    required this.width,
    required this.label,
    required this.value,
    required this.color,
  });

  final double width;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: FundoraColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
