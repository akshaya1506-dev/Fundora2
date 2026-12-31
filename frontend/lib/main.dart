import 'package:material_ui/material_ui.dart';

import 'theme/fundora_theme.dart';

void main() {
  runApp(const FundoraApp());
}

class FundoraApp extends StatelessWidget {
  const FundoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fundora',
      debugShowCheckedModeBanner: false,
      theme: FundoraTheme.light,
      darkTheme: FundoraTheme.dark,
      themeMode: ThemeMode.light,
      home: const FundoraHomePage(),
    );
  }
}

class FundoraHomePage extends StatefulWidget {
  const FundoraHomePage({super.key});

  @override
  State<FundoraHomePage> createState() => _FundoraHomePageState();
}

class _FundoraHomePageState extends State<FundoraHomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fundora',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: FundoraColors.royalPurple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Community Finance',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: FundoraColors.lavender,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Save together,\ngrow with confidence.',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: FundoraColors.warmIvory,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('New Contribution'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Brand Palette',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _SwatchChip(label: 'Royal Purple', hex: '#35205B', color: FundoraColors.royalPurple),
                        _SwatchChip(label: 'Lavender', hex: '#A78BFA', color: FundoraColors.lavender),
                        _SwatchChip(label: 'Coral', hex: '#FF8066', color: FundoraColors.coral),
                        _SwatchChip(label: 'Warm Ivory', hex: '#FFF9F2', color: FundoraColors.warmIvory),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Quick Add',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Groups'),
          NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'Goals'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _SwatchChip extends StatelessWidget {
  const _SwatchChip({
    required this.label,
    required this.hex,
    required this.color,
  });

  final String label;
  final String hex;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: FundoraColors.ivoryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FundoraColors.purpleOutline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: FundoraColors.royalPurple.withValues(alpha: 0.2)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$label $hex',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: FundoraColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
