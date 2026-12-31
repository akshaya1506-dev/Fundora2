import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fundora/main.dart';
import 'package:fundora/theme/fundora_theme.dart';

void main() {
  testWidgets('FundoraApp applies brand palette and renders mobile NavigationBar', (WidgetTester tester) async {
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
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Mobile'), findsOneWidget);
    expect(find.text('Total Pooled Savings'), findsOneWidget);
  });

  testWidgets('FundoraApp renders NavigationRail on tablet width', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(820, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Tablet'), findsOneWidget);
  });

  testWidgets('FundoraApp renders extended NavigationRail on desktop width', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp());

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(find.text('Desktop'), findsOneWidget);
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
    expect(find.byType(NavigationRail), findsOneWidget);
  });
}
