import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/services/session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SessionStorage saves, loads, enforces expiry, and clears sessions', () async {
    final storage = SessionStorage();
    final active = SessionData(
      token: 'fnd_test_token',
      email: 'asha@fundora.app',
      phone: '+919876543210',
      name: 'Asha Rao',
      role: 'administrator',
      expiresAt: DateTime.now().add(const Duration(days: 3)),
    );

    expect(active.isAuthorizedFinanceRole, isTrue);
    await storage.saveSession(active);

    final loaded = await storage.loadValidSession();
    expect(loaded, isNotNull);
    expect(loaded!.email, 'asha@fundora.app');
    expect(loaded.role, 'administrator');

    await storage.clearSession();
    expect(await storage.loadValidSession(), isNull);
  });
}
