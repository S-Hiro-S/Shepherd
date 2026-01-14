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

void main() {
  testWidgets('App launch smoke test', (WidgetTester tester) async {
    // ロケール初期化
    await initializeDateFormatting('ja_JP', null);

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: ShepherdApp(),
      ),
    );

    // Verify that the app title "Shepherd" is present by checking for related widgets or just successful pump.
    await tester.pumpAndSettle();
    
    // 基本的な起動確認として、何もクラッシュしないことを確認できればOK
    // 例えば、サイドバーの「Shepherd」というテキストが表示されているか確認
    expect(find.text('Shepherd'), findsOneWidget);
  });
}
