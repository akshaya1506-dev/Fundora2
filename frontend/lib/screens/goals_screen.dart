import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  static const _goals = [
    ('Solar Community Roof', '₹64,000 / ₹1,00,000', 0.64, Icons.wb_sunny_outlined),
    ('Annual Health Reserve', '₹38,500 / ₹50,000', 0.77, Icons.health_and_safety_outlined),
    ('Education Scholarship', '₹22,000 / ₹60,000', 0.37, Icons.school_outlined),
    ('Emergency Buffer', '₹45,000 / ₹45,000', 1.0, Icons.shield_outlined),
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
              'Shared Goals',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final goal in _goals)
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
                                Icon(goal.$4, color: FundoraColors.coral),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    goal.$1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(goal.$3 * 100).round()}%',
                                  style: const TextStyle(
                                    color: FundoraColors.royalPurple,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: goal.$3,
                                minHeight: 8,
                                backgroundColor: FundoraColors.lavenderTint,
                                color: goal.$3 >= 1.0
                                    ? FundoraColors.royalPurple
                                    : FundoraColors.lavender,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              goal.$2,
                              style: const TextStyle(
                                color: FundoraColors.textMuted,
                                fontSize: 13,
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
