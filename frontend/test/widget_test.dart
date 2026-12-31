import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fundora/config/api_config.dart';
import 'package:fundora/main.dart';
import 'package:fundora/services/auth_service.dart';
import 'package:fundora/services/fundora_api_client.dart';
import 'package:fundora/services/session_storage.dart';
import 'package:fundora/theme/fundora_theme.dart';
import 'package:fundora/utils/currency_formatter.dart';
import 'package:fundora/utils/india_locale.dart';
import 'package:fundora/utils/input_validators.dart';
import 'package:fundora/utils/report_exporter.dart';
import 'package:fundora/widgets/fundora_sidebar.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Valid persisted session restores dashboard and logout clears it', (WidgetTester tester) async {
    final storage = SessionStorage();
    await storage.saveSession(
      SessionData(
        token: 'persisted_token',
        email: 'member@fundora.app',
        phone: '+919876543210',
        name: 'Asha Rao',
        expiresAt: DateTime.now().add(const Duration(days: 2)),
      ),
    );

    await tester.pumpWidget(
      FundoraApp(authService: AuthService(sessionStorage: storage)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total Pooled Savings'), findsOneWidget);

    // Open confirmation dialog and cancel -> stays logged in
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out of Fundora?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Total Pooled Savings'), findsOneWidget);
    expect(await storage.loadValidSession(), isNotNull);

    // Open confirmation dialog and confirm -> clears session and returns to login
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Fundora'), findsOneWidget);
    expect(await storage.loadValidSession(), isNull);
  });

  testWidgets('Expired persisted session forces login and clears storage', (WidgetTester tester) async {
    final storage = SessionStorage();
    await storage.saveSession(
      SessionData(
        token: 'expired_token',
        email: 'member@fundora.app',
        phone: '+919876543210',
        name: 'Asha Rao',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    );

    await tester.pumpWidget(
      FundoraApp(authService: AuthService(sessionStorage: storage)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Fundora'), findsOneWidget);
    expect(await storage.loadValidSession(), isNull);
  });
  testWidgets('LoginScreen shows email, +91 phone, password toggle, forgot password, and connects to backend', (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['email'], 'member@fundora.app');
        expect(body['phone'], '+919876543210');
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'message': 'Login successful',
            'token': 'test_token',
          }),
          200,
        );
      }
      if (request.url.path == '/api/auth/forgot-password') {
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'message': 'Password reset link sent',
          }),
          200,
        );
      }
      return http.Response('{"status":"error"}', 404);
    });

    await tester.pumpWidget(
      FundoraApp(
        authService: AuthService(
          baseUrl: 'http://127.0.0.1:8080',
          client: mockClient,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Fundora'), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    // Toggle show/hide password
    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    // Fill fields and sign in
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'member@fundora.app');
    await tester.enterText(fields.at(1), '9876543210');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Transitions to authenticated shell
    expect(find.text('Total Pooled Savings'), findsOneWidget);
  });

  testWidgets('RegisterScreen validates fields and submits registration to backend', (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path == '/api/auth/register') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['name'], 'Asha Rao');
        expect(body['phone'], '+919876543210');
        expect(body['community_name'], 'Sunrise Savings Circle');
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'message': 'Registration successful',
            'token': 'reg_token',
          }),
          201,
        );
      }
      return http.Response('{"status":"error"}', 404);
    });

    await tester.pumpWidget(
      FundoraApp(
        authService: AuthService(
          baseUrl: 'http://127.0.0.1:8080',
          client: mockClient,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('New to Fundora? Create Account'));
    await tester.tap(find.text('New to Fundora? Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Join Fundora'), findsOneWidget);
    expect(find.text('COMMUNITY DETAILS'), findsOneWidget);

    // Trigger validation errors with empty form
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pump();
    expect(find.text('Enter a valid full name (2-80 characters)'), findsOneWidget);

    // Fill valid values
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Asha Rao');
    await tester.enterText(fields.at(1), 'asha@fundora.app');
    await tester.enterText(fields.at(2), '9876543210');
    await tester.enterText(fields.at(3), 'secret123');
    await tester.enterText(fields.at(4), 'secret123');
    await tester.enterText(fields.at(5), 'Sunrise Savings Circle');

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Total Pooled Savings'), findsOneWidget);
  });

  testWidgets('FundoraApp applies brand palette and renders mobile NavigationBar + drawer', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));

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

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));

    final sidebar = tester.widget<FundoraSidebar>(find.byType(FundoraSidebar));
    expect(sidebar.collapsed, isTrue);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Tablet'), findsOneWidget);
  });

  testWidgets('FundoraApp renders expanded left sidebar with all items and working navigation', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));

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
      expect(
        find.descendant(
          of: find.byType(FundoraSidebar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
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

    await tester.pumpWidget(
      const FundoraApp(forcePreviewFrame: true, startAuthenticated: true),
    );

    expect(find.text('Fundora Browser Preview'), findsOneWidget);
    expect(find.text('9:41'), findsOneWidget);

    await tester.tap(find.text('Tablet'));
    await tester.pumpAndSettle();
    expect(find.text('Tablet'), findsWidgets);

    await tester.tap(find.text('Desktop'));
    await tester.pumpAndSettle();
    expect(find.byType(FundoraSidebar), findsOneWidget);
  });

  testWidgets('Dashboard displays INR KPIs, charts, and filterable recent activities', (WidgetTester tester) async {
    expect(formatInr(148500), '₹1,48,500');
    expect(formatInr(-8500, showSign: true), '-₹8,500');
    expect(formatInr(5000, showSign: true), '+₹5,000');

    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    expect(find.text('Total Funds'), findsOneWidget);
    expect(find.text('Available Balance'), findsWidgets);
    expect(find.text('Contributions vs Expenses (INR)'), findsOneWidget);
    expect(find.text('Fund Allocation'), findsOneWidget);
    expect(find.text('Recent Activities'), findsOneWidget);
    expect(find.text('₹1,48,500'), findsWidgets);
    expect(find.text('₹1,76,900'), findsOneWidget);
    expect(find.text('₹28,400'), findsOneWidget);
    expect(find.text('₹1,20,100'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Expenses'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Expenses'));
    await tester.pumpAndSettle();

    expect(find.text('Community Hall Booking'), findsOneWidget);
    expect(find.text('Neighborhood Chit Contribution'), findsNothing);
  });

  testWidgets('Community management supports create, join, member profiles, and roles', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Community via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Community'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Community Management'), findsOneWidget);
    expect(find.text('Neighborhood Chit'), findsOneWidget);

    // Open Neighborhood Chit member list & verify roles
    await tester.tap(find.text('Neighborhood Chit'));
    await tester.pumpAndSettle();
    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Rohan Kulkarni'), findsOneWidget);
    expect(find.text('Administrator'), findsWidgets);
    expect(find.text('Treasurer'), findsWidgets);
    expect(find.text('Member'), findsWidgets);

    // Open member profile sheet
    await tester.tap(find.text('Rohan Kulkarni'));
    await tester.pumpAndSettle();
    expect(find.text('Role Permissions'), findsOneWidget);
    expect(find.text('rohan.k@fundora.app'), findsOneWidget);

    // Dismiss sheet and return to directory
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Communities'));
    await tester.pumpAndSettle();

    // Create a new community
    await tester.tap(find.widgetWithText(FilledButton, 'Create Community'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Tech Savers Club');
    await tester.enterText(fields.at(1), 'Hyderabad');
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();

    expect(find.text('Tech Savers Club'), findsOneWidget);
    expect(find.text('Administrator'), findsWidgets);
  });

  testWidgets('Fund management supports creation, balance, allocation, and transaction history', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Funds via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Funds'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fund Management'), findsOneWidget);
    expect(find.text('Pool Allocation Overview'), findsOneWidget);
    expect(find.text('Neighborhood Chit Pool'), findsWidgets);

    // Create a new fund
    await tester.tap(find.widgetWithText(FilledButton, 'Create Fund'));
    await tester.pumpAndSettle();
    final createFields = find.byType(TextFormField);
    await tester.enterText(createFields.at(0), 'Solar Roof Reserve');
    await tester.enterText(createFields.at(1), '80000');
    await tester.enterText(createFields.at(2), '20000');
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();

    // Detail view opens automatically with opening deposit transaction
    expect(find.text('Solar Roof Reserve'), findsOneWidget);
    expect(find.text('Opening Balance Deposit'), findsOneWidget);
    expect(find.text('₹20,000'), findsWidgets);

    // Allocate funds from the new fund
    await tester.tap(find.widgetWithText(FilledButton, 'Allocate Funds'));
    await tester.pumpAndSettle();
    final allocFields = find.byType(TextFormField);
    await tester.enterText(allocFields.at(0), 'Inverter Deposit');
    await tester.enterText(allocFields.at(1), '8000');
    await tester.tap(find.widgetWithText(FilledButton, 'Allocate'));
    await tester.pumpAndSettle();

    expect(find.text('Inverter Deposit'), findsOneWidget);
    expect(find.text('₹8,000'), findsWidgets);
    expect(find.text('40% of current balance allocated'), findsOneWidget);
  });

  testWidgets('Contribution tracking supports recording, receipts, and verification status', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Contributions via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Contributions'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contribution Tracking'), findsOneWidget);
    expect(find.text('Asha Rao'), findsOneWidget);

    // Record a new contribution
    await tester.tap(find.widgetWithText(FilledButton, 'Record Contribution'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Meera Nair');
    await tester.enterText(fields.at(1), '7500');
    await tester.enterText(fields.at(2), '31 Dec 2026');
    await tester.enterText(fields.at(3), 'UPI-5500112233');
    await tester.enterText(fields.at(4), 'receipt_meera.pdf');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Meera Nair'), findsOneWidget);
    expect(find.text('receipt_meera.pdf'), findsOneWidget);

    // Open receipt bottom sheet and mark Verified
    await tester.tap(find.text('Meera Nair'));
    await tester.pumpAndSettle();
    expect(find.text('Contribution Receipt'), findsOneWidget);
    expect(find.text('UPI-5500112233'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.widgetWithText(ChoiceChip, 'Verified'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Verified'),
      ),
      findsWidgets,
    );
  });

  testWidgets('Expense management supports adding, receipt upload, filtering, and history', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Expenses via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Expenses'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expense Management'), findsOneWidget);
    expect(find.text('Community Hall Booking for annual meetup'), findsOneWidget);

    // Add a new expense with attached receipt
    await tester.tap(find.widgetWithText(FilledButton, 'Add Expense'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '3200');
    await tester.enterText(fields.at(1), '31 Dec 2026');
    await tester.enterText(fields.at(2), 'Sound system rental');
    await tester.tap(find.text('Attach Receipt'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Sound system rental'), findsOneWidget);
    expect(find.text('receipt_exp_105.pdf'), findsOneWidget);

    // Open expense detail sheet
    await tester.tap(find.text('Sound system rental'));
    await tester.pumpAndSettle();
    expect(find.text('Expense Details & Receipt'), findsOneWidget);
    expect(find.text('Replace Receipt'), findsOneWidget);
  });

  testWidgets('Analytics displays utilisation, comparison table, and role-based access', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Analytics via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Analytics'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Collected Money'), findsOneWidget);
    expect(find.text('Remaining Balance'), findsOneWidget);
    expect(find.text('Fund Utilisation'), findsOneWidget);
    expect(find.text('₹1,76,900'), findsOneWidget);
    expect(find.text('₹28,400'), findsOneWidget);
    expect(find.text('₹1,48,500'), findsOneWidget);
    expect(find.text('16.1%'), findsOneWidget);
    expect(find.text('Compare Community Financial Records'), findsOneWidget);
    expect(find.text('Community Comparison Table'), findsOneWidget);

    // Switch viewing role to Member -> comparison restricted
    await tester.tap(find.text('Administrator'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Member').last);
    await tester.pumpAndSettle();

    expect(find.text('Restricted Comparison Records'), findsOneWidget);
    expect(find.text('Community Comparison Table'), findsNothing);
  });

  testWidgets('Expense approval system allows authorized reviewers to approve/reject with reasons', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Expenses via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Expenses'),
      ),
    );
    await tester.pumpAndSettle();

    // Open pending Medical Aid Payout request
    await tester.tap(find.text('Medical Aid Payout for member emergency'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Approve'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Reject'), findsOneWidget);

    // Approve with reason
    await tester.tap(find.widgetWithText(FilledButton, 'Approve'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Verified hospital receipt.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Approve'));
    await tester.pumpAndSettle();

    expect(find.text('Verified hospital receipt.'), findsOneWidget);

    // Dismiss sheet and switch to Member role
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Administrator'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Member').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Medical Aid Payout for member emergency'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Approve'), findsNothing);
    expect(
      find.text(
        'Only Administrators and Treasurers can approve or reject expense requests.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Interactive charts inspect monthly contributions, expenses, balances, and performance', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Dashboard interactive CashFlowBarChart & FundAllocationDonutChart
    expect(find.text('Tap a month to inspect'), findsOneWidget);
    await tester.tap(find.text('Reserve Pool'));
    await tester.pumpAndSettle();
    expect(find.text('Reserve Pool'), findsWidgets);

    // Navigate to Analytics for FundBalanceLineChart and CommunityPerformanceChart
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Analytics'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Monthly Fund Balance Trend (INR)'), findsOneWidget);
    expect(find.text('Dec Balance: ₹1,48,500'), findsOneWidget);
    expect(find.text('Community Financial Performance'), findsOneWidget);

    await tester.ensureVisible(find.text('Festival Savings Circle').last);
    await tester.tap(find.text('Festival Savings Circle').last);
    await tester.pumpAndSettle();

    expect(find.text('Collected: ₹38,500'), findsOneWidget);
    expect(find.text('Remaining: ₹32,500'), findsOneWidget);
  });

  testWidgets('Financial reports generate monthly/yearly contribution & expense reports with PDF and CSV export', (WidgetTester tester) async {
    final pdfBytes = buildPdfReport(
      title: 'Fundora Test Report',
      subtitle: 'Period: December 2026',
      headers: const ['Date', 'Amount'],
      rows: const [
        ['31 Dec 2026', '₹5,000'],
      ],
      summaryPairs: const [('Total', '₹5,000')],
    );
    expect(String.fromCharCodes(pdfBytes.take(8)), '%PDF-1.4');

    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Reports via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Reports'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Financial Reports'), findsOneWidget);
    expect(find.text('Contribution Report · December 2026 (3 entries)'), findsOneWidget);
    expect(find.text('UPI-4361982014'), findsOneWidget);

    // Switch to Expense Report
    await tester.tap(find.widgetWithText(ChoiceChip, 'Expense Report'));
    await tester.pumpAndSettle();
    expect(find.text('Expense Report · December 2026 (2 entries)'), findsOneWidget);
    expect(find.text('Community Hall Booking'), findsOneWidget);

    // Switch to Yearly period
    await tester.tap(find.text('Yearly'));
    await tester.pumpAndSettle();
    expect(find.text('Expense Report · Annual FY 2026 (4 entries)'), findsOneWidget);

    // Export CSV
    await tester.tap(find.widgetWithText(OutlinedButton, 'Export CSV'));
    await tester.pumpAndSettle();
    expect(find.textContaining('CSV Export Ready'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Export PDF
    await tester.tap(find.widgetWithText(FilledButton, 'Export PDF'));
    await tester.pumpAndSettle();
    expect(find.text('PDF Report Generated'), findsOneWidget);
    expect(find.text('Download PDF'), findsOneWidget);
  });

  testWidgets('Notifications display contributions, expenses, approvals, rejections, and announcements with read/unread status', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Notifications via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Notifications'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Contribution Recorded'), findsOneWidget);
    expect(find.text('New Expense Request Submitted'), findsOneWidget);
    expect(find.text('Expense Request Approved'), findsOneWidget);
    expect(find.text('Expense Request Rejected'), findsOneWidget);
    expect(find.text('Community Announcement: Annual Meetup'), findsOneWidget);

    // Filter Unread Only -> hides read announcement
    await tester.tap(find.widgetWithText(FilterChip, 'Unread Only'));
    await tester.pumpAndSettle();
    expect(find.text('Community Announcement: Annual Meetup'), findsNothing);
    expect(find.text('New Contribution Recorded'), findsOneWidget);

    // Mark all as read -> unread filter list becomes empty
    await tester.tap(find.widgetWithText(FilledButton, 'Mark all as read'));
    await tester.pumpAndSettle();
    expect(find.text('No notifications match this filter.'), findsOneWidget);
  });

  testWidgets('Global search filters communities, members, funds, contributions, and expenses by date, amount, and category', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Open Global Search from AppBar
    await tester.tap(find.byTooltip('Global search'));
    await tester.pumpAndSettle();

    expect(find.text('Global Search & Filters'), findsOneWidget);
    expect(find.text('Results (15)'), findsOneWidget);

    // Filter by Expenses scope
    await tester.tap(find.widgetWithText(ChoiceChip, 'Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Results (3)'), findsOneWidget);

    // Filter by Category: Venue
    await tester.tap(find.text('All Categories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Venue').last);
    await tester.pumpAndSettle();
    expect(find.text('Results (1)'), findsOneWidget);
    expect(find.text('Community Hall Booking for annual meetup'), findsOneWidget);

    // Filter by Amount Range: Under ₹5,000 -> 0 results for Venue (₹8,500)
    await tester.tap(find.text('All Amounts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Under ₹5,000').last);
    await tester.pumpAndSettle();
    expect(find.text('Results (0)'), findsOneWidget);

    // Reset filters -> back to 15 results
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Results (15)'), findsOneWidget);

    // Search by keyword and tap result to navigate to Expenses
    await tester.enterText(
      find.byType(TextField).first,
      'Community Hall Booking',
    );
    await tester.pumpAndSettle();
    expect(find.text('Results (1)'), findsOneWidget);
    await tester.tap(find.text('Community Hall Booking for annual meetup'));
    await tester.pumpAndSettle();

    expect(find.text('Fundora · Expenses'), findsOneWidget);
  });

  testWidgets('User profile supports photo picker, editing details, community info, password, and privacy options', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Profile via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('asha.rao@fundora.app'), findsOneWidget);
    expect(find.text('+91 98765 43210'), findsOneWidget);
    expect(find.text('Community Details'), findsOneWidget);
    expect(find.text('Password & Security'), findsOneWidget);
    expect(find.text('Privacy Options'), findsOneWidget);

    // Change photo style
    await tester.tap(find.widgetWithText(OutlinedButton, 'Change Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coral'));
    await tester.pumpAndSettle();
    expect(find.text('Profile photo updated (Coral)'), findsOneWidget);

    // Edit profile name
    await tester.tap(find.widgetWithText(FilledButton, 'Edit Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Asha Devi');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Asha Devi'), findsOneWidget);

    // Change password
    await tester.tap(find.widgetWithText(OutlinedButton, 'Change Password'));
    await tester.pumpAndSettle();
    final pwFields = find.byType(TextFormField);
    await tester.enterText(pwFields.at(0), 'oldpass123');
    await tester.enterText(pwFields.at(1), 'newpass123');
    await tester.enterText(pwFields.at(2), 'newpass123');
    await tester.tap(find.widgetWithText(FilledButton, 'Update'));
    await tester.pumpAndSettle();
    expect(find.text('Updated just now'), findsOneWidget);

    // Toggle privacy option
    await tester.ensureVisible(find.text('Show Email in Directory'));
    await tester.tap(find.text('Show Email in Directory'));
    await tester.pumpAndSettle();
  });

  testWidgets('Activity history records fund creation, contributions, expenses, approvals, and account changes with timestamps and user details', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Activity History via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Activity History'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Activity History'), findsWidgets);
    expect(find.text('Created Fund: Neighborhood Chit Pool'), findsOneWidget);
    expect(find.text('Recorded Contribution via UPI'), findsOneWidget);
    expect(find.text('Submitted Expense: Medical Aid Payout'), findsOneWidget);
    expect(find.text('Approved Expense: Community Hall Booking'), findsOneWidget);
    expect(find.text('Updated Account Password & Privacy'), findsOneWidget);

    // Filter by Approvals
    await tester.tap(find.widgetWithText(ChoiceChip, 'Approvals'));
    await tester.pumpAndSettle();
    expect(find.text('Approved Expense: Community Hall Booking'), findsOneWidget);
    expect(find.text('Created Fund: Neighborhood Chit Pool'), findsNothing);

    // Open audit detail sheet for user details & timestamp
    await tester.tap(find.text('Approved Expense: Community Hall Booking'));
    await tester.pumpAndSettle();
    expect(find.text('User Details'), findsOneWidget);
    expect(find.text('rohan.k@fundora.app'), findsOneWidget);
    expect(find.text('+91 98450 11223'), findsOneWidget);
    expect(find.text('30 Dec 2026 · 16:05 IST'), findsOneWidget);
  });

  testWidgets('India configuration supports INR, +91 mobile, DD-MM-YYYY, Asia/Kolkata, and English/Tamil languages', (WidgetTester tester) async {
    final utcSample = DateTime.utc(2026, 12, 31, 9, 53);
    expect(formatDdMmYyyy(utcSample), '31-12-2026');
    expect(formatIstTimestamp(utcSample), '31-12-2026 · 15:23 IST');
    expect(formatIndianMobile('9876543210'), '+91 98765 43210');
    expect(formatInr(1250000), '₹12,50,000');

    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(startAuthenticated: true));
    await tester.pumpAndSettle();

    // Navigate to Settings via sidebar
    await tester.tap(
      find.descendant(
        of: find.byType(FundoraSidebar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings & India Locale'), findsOneWidget);
    expect(find.text('₹ (INR)'), findsOneWidget);
    expect(find.text('+91 98765 43210'), findsOneWidget);
    expect(find.text('31-12-2026'), findsOneWidget);
    expect(find.text('Asia/Kolkata · IST (UTC+05:30)'), findsOneWidget);
    expect(find.text('₹1,48,500 · ₹12,50,000'), findsOneWidget);

    // Switch language to Tamil
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(find.text('அமைப்புகள் & இந்தியா பகுதி'), findsOneWidget);
    expect(find.text('டாஷ்போர்டு'), findsOneWidget);
  });

  test('InputValidators and protected financial records enforce strong passwords and RBAC', () async {
    expect(InputValidators.validateStrongPassword('abcdef'), isNotNull);
    expect(InputValidators.validateStrongPassword('123456'), isNotNull);
    expect(InputValidators.validateStrongPassword('Fundora123'), isNull);
    expect(InputValidators.validateIndianMobile('1234567890'), isNotNull);
    expect(InputValidators.validateIndianMobile('9876543210'), isNull);
    expect(InputValidators.validatePositiveAmount('-50'), isNotNull);
    expect(InputValidators.validatePositiveAmount('5000'), isNull);

    final mockClient = MockClient((request) async {
      final auth = request.headers['Authorization'];
      if (request.url.path == '/api/finance/records') {
        if (auth == 'Bearer admin_tok') {
          return http.Response('{"status":"ok","records":[]}', 200);
        }
        return http.Response(
          '{"status":"error","message":"Access denied: Administrator or Treasurer role required"}',
          403,
        );
      }
      return http.Response('{"status":"error"}', 404);
    });

    final service = AuthService(
      baseUrl: 'http://127.0.0.1:8080',
      client: mockClient,
    );

    final memberRes = await service.fetchProtectedFinancialRecords(token: 'member_tok');
    expect(memberRes.success, isFalse);
    expect(memberRes.message, contains('Access denied'));

    final adminRes = await service.fetchProtectedFinancialRecords(token: 'admin_tok');
    expect(adminRes.success, isTrue);
  });

  test('FundoraApiClient connects to C++ REST endpoints for communities, funds, contributions, and expenses', () async {
    final mockClient = MockClient((request) async {
      if (request.method == 'GET' && request.url.path == '/api/communities') {
        return http.Response(
          '{"status":"ok","communities":[{"id":"c1","name":"Neighborhood Chit"}]}',
          200,
        );
      }
      if (request.method == 'POST' && request.url.path == '/api/funds') {
        return http.Response('{"status":"ok","id":"f-new"}', 201);
      }
      return http.Response('{"status":"error"}', 404);
    });

    final api = FundoraApiClient(
      baseUrl: 'http://127.0.0.1:8080',
      client: mockClient,
    );

    final communities = await api.getList('/api/communities', 'communities');
    expect(communities, isNotNull);
    expect(communities!.first['name'], 'Neighborhood Chit');

    final createdFund = await api.postJson('/api/funds', {
      'id': 'f-new',
      'name': 'Solar Fund',
      'target_amount': 50000,
    });
    expect(createdFund, isTrue);
  });

  test('ApiConfig and AuthService.checkHealth verify LAN backend connectivity', () async {
    expect(ApiConfig.lanHost, '10.220.44.7');
    expect(ApiConfig.port, 8080);
    expect(ApiConfig.windowsLocalhostUrl, 'http://127.0.0.1:8080');
    expect(ApiConfig.androidEmulatorUrl, 'http://10.0.2.2:8080');
    expect(ApiConfig.androidPhysicalUrl, 'http://10.220.44.7:8080');

    ApiConfig.selectTarget(BackendTarget.androidEmulator);
    expect(ApiConfig.baseUrl, 'http://10.0.2.2:8080');
    ApiConfig.selectTarget(BackendTarget.windowsLocalhost);
    expect(ApiConfig.baseUrl, 'http://127.0.0.1:8080');
    ApiConfig.setRuntimeBaseUrl(null);

    final mockClient = MockClient((request) async {
      if (request.url.path == '/api/health') {
        return http.Response(
          '{"status":"ok","database_connected":true}',
          200,
        );
      }
      return http.Response('{"status":"error"}', 500);
    });

    final auth = AuthService(
      baseUrl: 'http://10.220.44.7:8080',
      client: mockClient,
    );
    final res = await auth.checkHealth();
    expect(res.success, isTrue);
    expect(res.message, contains('10.220.44.7:8080'));
  });
}
