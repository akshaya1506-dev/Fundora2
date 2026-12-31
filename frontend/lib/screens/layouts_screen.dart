import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class LayoutsScreen extends StatelessWidget {
  const LayoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = ResponsiveBreakpoints.classify(constraints.maxWidth);
        final gridCols = ResponsiveBreakpoints.gridColumns(constraints.maxWidth);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Responsive Layouts',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Live adaptive layout configuration across Mobile, Tablet, and Desktop.',
              style: TextStyle(color: FundoraColors.textMuted),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    _LayoutStat(
                      'Active Breakpoint',
                      switch (sizeClass) {
                        ScreenSizeClass.mobile => 'Mobile (< 600 px)',
                        ScreenSizeClass.tablet => 'Tablet (600–1023 px)',
                        ScreenSizeClass.desktop => 'Desktop (≥ 1024 px)',
                      },
                    ),
                    _LayoutStat(
                      'Viewport Width',
                      '${constraints.maxWidth.round()} px',
                    ),
                    _LayoutStat('Grid Columns', '$gridCols'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.phone_iphone, color: FundoraColors.royalPurple),
                    title: Text('Mobile Layout (< 600 px)'),
                    subtitle: Text('Bottom NavigationBar + slide-out drawer + realistic iPhone preview in browser'),
                    trailing: Chip(label: Text('1 Col')),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.tablet_mac, color: FundoraColors.coral),
                    title: Text('Tablet Layout (600–1023 px)'),
                    subtitle: Text('Compact icon-rail left sidebar + 2-column responsive cards'),
                    trailing: Chip(label: Text('2 Cols')),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.desktop_windows, color: FundoraColors.lavender),
                    title: Text('Desktop Layout (≥ 1024 px)'),
                    subtitle: Text('Full collapsible left sidebar + 3–4 column KPI and chart grids'),
                    trailing: Chip(label: Text('3–4 Cols')),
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

class _LayoutStat extends StatelessWidget {
  const _LayoutStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: FundoraColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: FundoraColors.royalPurple,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
