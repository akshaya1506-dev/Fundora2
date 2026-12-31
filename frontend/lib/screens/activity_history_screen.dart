import 'package:material_ui/material_ui.dart';

import '../models/activity_models.dart';
import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  final ActivityLogService _service = ActivityLogService.instance;
  ActivityCategory? _categoryFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _service.addListener(_onLogUpdated);
  }

  @override
  void dispose() {
    _service.removeListener(_onLogUpdated);
    super.dispose();
  }

  void _onLogUpdated() {
    if (mounted) setState(() {});
  }

  Future<void> _showEntryDetails(ActivityLogEntry entry) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FundoraColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: entry.category.color.withValues(alpha: 0.14),
                  child: Icon(entry.category.icon, color: entry.category.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.actionTitle,
                        style: const TextStyle(
                          color: FundoraColors.royalPurple,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        entry.category.label,
                        style: const TextStyle(
                          color: FundoraColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 22),
            _AuditRow('Timestamp', entry.timestamp),
            _AuditRow('Details', entry.details),
            if (entry.amountInr != null) _AuditRow('Amount', entry.amountInr!),
            const SizedBox(height: 10),
            const Text(
              'User Details',
              style: TextStyle(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            _AuditRow('Name', entry.actorName),
            _AuditRow('Role', entry.actorRole),
            _AuditRow('Email', entry.actorEmail),
            _AuditRow('Mobile', entry.actorPhone),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = _service.entries;
    final query = _searchQuery.trim().toLowerCase();

    final filtered = all.where((e) {
      final matchesCat = _categoryFilter == null || e.category == _categoryFilter;
      final matchesQuery = query.isEmpty ||
          e.actionTitle.toLowerCase().contains(query) ||
          e.actorName.toLowerCase().contains(query) ||
          e.details.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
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
            Text(
              'Activity History',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Audit trail of fund creation, contributions, expenses, approvals, and account changes.',
              style: TextStyle(color: FundoraColors.textMuted),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ActivityKpiCard(
                  width: kpiW,
                  label: 'Total Events',
                  value: '${all.length}',
                  color: FundoraColors.royalPurple,
                ),
                _ActivityKpiCard(
                  width: kpiW,
                  label: 'Approvals & Funds',
                  value:
                      '${all.where((e) => e.category == ActivityCategory.approval || e.category == ActivityCategory.fundCreation).length}',
                  color: FundoraColors.lavender,
                ),
                _ActivityKpiCard(
                  width: kpiW,
                  label: 'Account Changes',
                  value:
                      '${all.where((e) => e.category == ActivityCategory.accountChange).length}',
                  color: FundoraColors.coral,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search by user, action, or details...',
                prefixIcon: Icon(Icons.search, size: 20),
                isDense: true,
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _categoryFilter == null,
                  onSelected: (_) => setState(() => _categoryFilter = null),
                ),
                for (final cat in ActivityCategory.values)
                  ChoiceChip(
                    label: Text(cat.label),
                    selected: _categoryFilter == cat,
                    onSelected: (_) => setState(() => _categoryFilter = cat),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < filtered.length; i++) ...[
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            filtered[i].category.color.withValues(alpha: 0.14),
                        child: Icon(
                          filtered[i].category.icon,
                          color: filtered[i].category.color,
                          size: 20,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              filtered[i].actionTitle,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (filtered[i].amountInr != null)
                            Text(
                              filtered[i].amountInr!,
                              style: const TextStyle(
                                color: FundoraColors.royalPurple,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(filtered[i].details),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${filtered[i].actorName} (${filtered[i].actorRole}) · ${filtered[i].timestamp}',
                                  style: const TextStyle(
                                    color: FundoraColors.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FundoraColors.lavenderTint,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    filtered[i].category.label,
                                    style: const TextStyle(
                                      color: FundoraColors.royalPurple,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      onTap: () => _showEntryDetails(filtered[i]),
                    ),
                    if (i < filtered.length - 1) const Divider(height: 1),
                  ],
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No activity records match your filter.',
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

class _ActivityKpiCard extends StatelessWidget {
  const _ActivityKpiCard({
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

class _AuditRow extends StatelessWidget {
  const _AuditRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: FundoraColors.textMuted,
                fontSize: 12.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: FundoraColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
