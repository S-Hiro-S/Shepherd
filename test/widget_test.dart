// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shepherd/main.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shepherd/providers/app_mode_provider.dart';

void main() {
  testWidgets('App launch smoke test', (WidgetTester tester) async {
    // ロケール初期化
    await initializeDateFormatting('ja_JP', null);

    // SharedPreferencesのモック
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const ShepherdApp(),
      ),
    );

    // Verify that the app title "Shepherd" is present by checking for related widgets or just successful pump.
    await tester.pumpAndSettle();
    
    // 基本的な起動確認として、何もクラッシュしないことを確認できればOK
    // 初期画面のタイトルが表示されているか確認
    expect(find.text('Shepherdへようこそ'), findsOneWidget);
  });
}
