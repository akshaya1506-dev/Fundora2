import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fundora/main.dart';
import 'package:fundora/theme/fundora_theme.dart';
import 'package:fundora/widgets/fundora_sidebar.dart';

void main() {
  testWidgets('FundoraApp applies brand palette and renders mobile NavigationBar + drawer', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp());

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.colorScheme.primary, FundoraColors.royalPurple);
    expect(materialApp.theme?.colorScheme.secondary, FundoraColors.lavender);
    expect(materialApp.theme?.colorScheme.tertiary, FundoraColors.coral);
    expect(materialApp.theme?.scaffoldBackgroundColor, FundoraColors.warmIvory);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FundoraSidebar), findsNothing);
    expect(find.text('Mobile'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.byType(FundoraSidebar), findsOneWidget);
  });

  testWidgets('FundoraApp renders compact FundoraSidebar on tablet width', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(820, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp());

    final sidebar = tester.widget<FundoraSidebar>(find.byType(FundoraSidebar));
    expect(sidebar.collapsed, isTrue);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Tablet'), findsOneWidget);
  });

  testWidgets('FundoraApp renders expanded left sidebar with all items and working navigation', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp());

    final sidebar = tester.widget<FundoraSidebar>(find.byType(FundoraSidebar));
    expect(sidebar.collapsed, isFalse);
    expect(find.text('Desktop'), findsOneWidget);

    for (final label in [
      'Dashboard',
      'Community',
      'Funds',
      'Contributions',
      'Expenses',
      'Analytics',
      'Reports',
      'Notifications',
      'Settings',
      'Profile',
      'Layouts',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Fundora · Analytics'), findsOneWidget);

    await tester.tap(find.text('Layouts'));
    await tester.pumpAndSettle();
    expect(find.text('Fundora · Layouts'), findsOneWidget);
  });

  testWidgets('IphonePreviewFrame renders realistic preview toolbar and switches modes', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(forcePreviewFrame: true));

    expect(find.text('Fundora Browser Preview'), findsOneWidget);
    expect(find.text('9:41'), findsOneWidget);

    await tester.tap(find.text('Tablet'));
    await tester.pumpAndSettle();
    expect(find.text('Tablet'), findsWidgets);

    await tester.tap(find.text('Desktop'));
    await tester.pumpAndSettle();
    expect(find.byType(FundoraSidebar), findsOneWidget);
  });
}
