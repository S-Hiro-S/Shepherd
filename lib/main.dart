import 'dart:io';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'router/router.dart';
import 'theme/app_theme.dart';
import 'providers/app_mode_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/sync_provider.dart';
import 'providers/auth_provider.dart';
import 'services/update_service.dart';
import 'providers/debug_settings_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 同期処理で複数のAppDatabaseインスタンスを作成するため、警告を抑制
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final prefs = await SharedPreferences.getInstance();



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
    // 起動時に自動ログインを試みる
    Future.microtask(() {
      ref.read(authProvider.notifier).tryAutoLogin();
    });
    // 起動時に自動アップデートを確認する
    _checkAutoUpdate();
  }

  Future<void> _checkAutoUpdate() async {
    // テスト環境の場合はアップデート確認をスキップ
    if (Platform.environment.containsKey('FLUTTER_TEST')) return;

    // 起動直後のルーティングなどが落ち着くのを少し待つ
    await Future.delayed(const Duration(seconds: 1));
    final navContext = rootNavigatorKey.currentContext;
    if (navContext == null || !mounted) return;

    final updateService = ref.read(updateServiceProvider);
    final updateUrl = ref.read(updateCheckUrlProvider);
    final currentVersion = ref.read(currentAppVersionProvider);
    final checkResult = await updateService.checkUpdate(updateUrl, currentVersion: currentVersion);

    if (!checkResult.isSuccess || checkResult.updateInfo == null || !mounted) return;
    final updateInfo = checkResult.updateInfo!;

    // 最新バージョンがある場合、自動更新処理に入る
    if (!navContext.mounted) return;

    // アップデート確認ダイアログ（全プラットフォーム共通）
    showDialog(
      context: navContext,
      builder: (dialogContext) => AlertDialog(
        title: Text('新しいバージョン (v${updateInfo.latestVersion}) が利用可能です'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('アプリを最新バージョンに更新しますか？'),
            if (updateInfo.changelog.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('変更内容:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                constraints: const BoxConstraints(maxHeight: 150),
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(dialogContext).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SingleChildScrollView(
                  child: MarkdownBody(
                    data: updateInfo.changelog,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet(
                      p: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('後で'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // 確認ダイアログを閉じる
              
              if (Platform.isAndroid) {
                try {
                  final previewUrl = updateService.convertToPreviewLink(updateInfo.downloadUrl);
                  final uri = Uri.parse(previewUrl);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (e) {
                  if (navContext.mounted) {
                    ScaffoldMessenger.of(navContext).showSnackBar(
                      SnackBar(content: Text('ダウンロードページを開けませんでした: $e')),
                    );
                  }
                }
              } else {
                // Windows/その他のデスクトップの場合は進捗ダイアログを表示してダウンロード＆適用
                if (navContext.mounted) {
                  _showProgressDialogAndDownload(navContext, updateService, updateInfo);
                }
              }
            },
            child: const Text('今すぐ更新'),
          ),
        ],
      ),
    );
  }

  void _showProgressDialogAndDownload(
    BuildContext navContext,
    UpdateService updateService,
    UpdateInfo updateInfo,
  ) {
    final progressNotifier = ValueNotifier<double>(0.0);
    showDialog(
      context: navContext,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('更新プログラムを適用中'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('最新バージョンが見つかりました。\nアップデートファイルをダウンロードしています。しばらくお待ちください...'),
            const SizedBox(height: 16),
            ValueListenableBuilder<double>(
              valueListenable: progressNotifier,
              builder: (context, val, child) {
                final isIndeterminate = val < 0;
                return Column(
                  children: [
                    LinearProgressIndicator(value: isIndeterminate ? null : val),
                    const SizedBox(height: 16),
                    Text(
                      isIndeterminate
                          ? 'ダウンロード中...'
                          : '${(val * 100).toStringAsFixed(0)}% 完了',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );

    // ダウンロードと実行を開始
    Future<void> startDownload() async {
      try {
        await updateService.executeUpdate(updateInfo, (p) {
          progressNotifier.value = p;
        });
      } catch (e, stack) {
        debugPrint('Auto update error: $e\n$stack');
        if (navContext.mounted) {
          try {
            Navigator.of(navContext, rootNavigator: true).pop(); // 進捗ダイアログを閉じる
          } catch (popError) {
            debugPrint('Failed to pop progress dialog: $popError');
          }
          
          showDialog(
            context: navContext,
            builder: (errContext) => AlertDialog(
              title: const Text('自動アップデートエラー'),
              content: SingleChildScrollView(
                child: Text('アップデートの適用中にエラーが発生しました。\n\n詳細:\n$e'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(errContext),
                  child: const Text('閉じる'),
                ),
              ],
            ),
          );
        }
      }
    }

    startDownload();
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
