import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  static const _groups = [
    ('Neighborhood Chit', '12 members', '₹96,000 pooled', 0.78),
    ('Festival Savings Circle', '8 members', '₹32,500 pooled', 0.62),
    ('College Alumni Fund', '24 members', '₹20,000 pooled', 0.44),
    ('Family Emergency Pool', '6 members', '₹45,000 pooled', 0.90),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = ResponsiveBreakpoints.gridColumns(constraints.maxWidth);
        final cardWidth = (constraints.maxWidth - 32 - (cols - 1) * 14) / cols;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Savings Groups',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Track contributions and payouts across your trusted circles.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: FundoraColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final group in _groups)
                  SizedBox(
                    width: cols == 1 ? double.infinity : cardWidth,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: FundoraColors.royalPurple,
                                  foregroundColor: FundoraColors.warmIvory,
                                  child: const Icon(Icons.groups),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        group.$1,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        group.$2,
                                        style: const TextStyle(
                                          color: FundoraColors.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              group.$3,
                              style: const TextStyle(
                                color: FundoraColors.royalPurple,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: group.$4,
                                minHeight: 8,
                                backgroundColor: FundoraColors.lavenderTint,
                                color: FundoraColors.coral,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
