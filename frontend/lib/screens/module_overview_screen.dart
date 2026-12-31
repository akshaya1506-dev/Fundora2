import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class ModuleOverviewScreen extends StatelessWidget {
  const ModuleOverviewScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.metrics,
    required this.items,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<(String label, String value)> metrics;
  final List<(String title, String detail, String trailing)> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = ResponsiveBreakpoints.gridColumns(constraints.maxWidth);
        final metricWidth = (constraints.maxWidth - 32 - (cols - 1) * 12) / cols;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: FundoraColors.royalPurple,
                  foregroundColor: FundoraColors.warmIvory,
                  child: Icon(icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: FundoraColors.royalPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: FundoraColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final metric in metrics)
                  SizedBox(
                    width: cols == 1 ? double.infinity : metricWidth,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              metric.$1,
                              style: const TextStyle(
                                color: FundoraColors.textMuted,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              metric.$2,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: FundoraColors.royalPurple,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: FundoraColors.lavenderTint,
                          child: Icon(icon, color: FundoraColors.royalPurple, size: 18),
                        ),
                        title: Text(
                          items[i].$1,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(items[i].$2),
                        trailing: Text(
                          items[i].$3,
                          style: const TextStyle(
                            color: FundoraColors.coral,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (i < items.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
