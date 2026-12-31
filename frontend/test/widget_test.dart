import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fundora/main.dart';
import 'package:fundora/theme/fundora_theme.dart';

void main() {
  testWidgets('FundoraApp applies brand palette and renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FundoraApp());

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.colorScheme.primary, FundoraColors.royalPurple);
    expect(materialApp.theme?.colorScheme.secondary, FundoraColors.lavender);
    expect(materialApp.theme?.colorScheme.tertiary, FundoraColors.coral);
    expect(materialApp.theme?.scaffoldBackgroundColor, FundoraColors.warmIvory);

    expect(find.text('Fundora'), findsOneWidget);
    expect(find.text('Community Finance'), findsOneWidget);
    expect(find.text('New Contribution'), findsOneWidget);
  });
}
