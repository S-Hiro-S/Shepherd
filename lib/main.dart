import 'dart:io';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'router/router.dart';
import 'theme/app_theme.dart';
import 'providers/app_mode_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/sync_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 同期処理で複数のAppDatabaseインスタンスを作成するため、警告を抑制
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final prefs = await SharedPreferences.getInstance();

  // Supabaseの初期化 (後ほど実際のURLとキーに差し替える必要があります)
  await Supabase.initialize(
    url: 'https://placeholder.supabase.co',
    anonKey: 'placeholder-anon-key',
  );

  // 日本語ロケールを初期化
  await initializeDateFormatting('ja_JP', null);

  // ウィンドウマネージャーの初期化（デスクトップ環境のみ）
  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    await windowManager.ensureInitialized();

    const windowOptions = WindowOptions(
      size: Size(1280, 800),
      minimumSize: Size(900, 600),
      center: true,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
    );
    
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setMinimumSize(const Size(900, 600));
      // 確実に標準タイトルバーを表示する
      await windowManager.setTitleBarStyle(TitleBarStyle.normal);
      // 終了時の割り込みを有効化
      await windowManager.setPreventClose(true);
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const ShepherdApp(),
    ),
  );
}

class ShepherdApp extends ConsumerStatefulWidget {
  const ShepherdApp({super.key});

  @override
  ConsumerState<ShepherdApp> createState() => _ShepherdAppState();
}

class _ShepherdAppState extends ConsumerState<ShepherdApp> with WindowListener {
  @override
  void initState() {
    super.initState();
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      windowManager.addListener(this);
    }
  }

  @override
  void dispose() {
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      windowManager.removeListener(this);
    }
    super.dispose();
  }

  @override
  void onWindowClose() async {
    final bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      // 1. ユーザーを待たせないよう、即座にウィンドウを非表示にする
      await windowManager.hide();

      // 2. 裏側でロックを解放（Google Drive同期モードの場合）
      try {
        // 同期サービスが準備できており、かつ認証済みの場合のみ実行
        final syncState = ref.read(syncNotifierProvider);
        if (syncState.isAuthenticated && syncState.currentLockMode != null) {
          // 解放を試みる
          await ref.read(syncNotifierProvider.notifier).releaseLock().timeout(
            const Duration(seconds: 5),
            onTimeout: () => print('Lock release timed out during exit.'),
          );
        }
      } catch (e) {
        print('Error releasing lock during exit: $e');
      }
      
      // 3. 最後にアプリを実際に終了
      await windowManager.destroy();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeNotifierProvider);

    return MaterialApp.router(
      title: 'Shepherd',
      theme: AppTheme.getTheme(themeMode),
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
