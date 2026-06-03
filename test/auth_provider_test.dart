import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shepherd/models/app_role.dart';
import 'package:shepherd/providers/auth_provider.dart';
import 'package:shepherd/providers/app_mode_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthNotifier Auto Login Tests', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('Should start with AppRole.none when no auto login is configured', () async {
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final role = container.read(authProvider);
      expect(role, AppRole.none);
    });

    test('Should auto login as Admin when old auto_login_admin is true', () async {
      await prefs.setBool('auto_login_admin', true);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final role = container.read(authProvider);
      expect(role, AppRole.admin);
    });

    test('Should auto login as Staff when auto_login_role is staff', () async {
      await prefs.setString('auto_login_role', 'staff');

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final role = container.read(authProvider);
      expect(role, AppRole.staff);
    });

    test('Should auto login as Viewer when auto_login_role is viewer', () async {
      await prefs.setString('auto_login_role', 'viewer');

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final role = container.read(authProvider);
      expect(role, AppRole.viewer);
    });

    test('Should save correct role in SharedPreferences when setAutoLogin(true) is called', () async {
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);
      
      // スタッフでログイン
      await notifier.selectRole(AppRole.staff);
      expect(container.read(authProvider), AppRole.staff);

      // 自動ログイン有効化
      await notifier.setAutoLogin(true);

      expect(prefs.getString('auto_login_role'), 'staff');
      expect(prefs.getBool('auto_login_admin'), false);
    });

    test('Should clear auto login in SharedPreferences when setAutoLogin(false) is called', () async {
      await prefs.setString('auto_login_role', 'staff');

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);
      expect(container.read(authProvider), AppRole.staff);

      // 自動ログイン無効化
      await notifier.setAutoLogin(false);

      expect(prefs.getString('auto_login_role'), 'none');
      expect(prefs.getBool('auto_login_admin'), false);
    });
  });
}
