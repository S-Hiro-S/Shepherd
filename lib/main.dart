import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'router/router.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabaseの初期化 (後ほど実際のURLとキーに差し替える必要があります)
  await Supabase.initialize(
    url: 'https://placeholder.supabase.co',
    anonKey: 'placeholder-anon-key',
  );

  // 日本語ロケールを初期化
  await initializeDateFormatting('ja_JP', null);

  // ウィンドウマネージャーの初期化
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(1280, 800),
    minimumSize: Size(900, 600),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
  );
  
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(
    const ProviderScope(
      child: ShepherdApp(),
    ),
  );
}

// Assuming AppTheme and routerProvider are defined elsewhere, e.g., in 'app.dart'
// and ShepherdApp was previously defined in 'app.dart' or not defined at all.
// This new definition replaces or adds the ShepherdApp class.
class ShepherdApp extends ConsumerWidget {
  const ShepherdApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Assuming routerProvider is defined and provides a GoRouter instance
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Shepherd',
      // Assuming AppTheme.light is defined
      theme: AppTheme.light,
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ja', 'JP'),
      ],
      debugShowCheckedModeBanner: false,
    );
  }
}
