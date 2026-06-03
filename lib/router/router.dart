import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/attendance/presentation/attendance_history_screen.dart';
import '../features/attendance/presentation/attendance_selection_screen.dart';
import '../features/attendance/presentation/attendance_screen.dart';
import '../features/stats/presentation/stats_screen.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/members/presentation/members_screen.dart';
import '../features/members/presentation/member_detail_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/auth/presentation/role_selection_screen.dart';
import '../features/auth/presentation/setup_screen.dart';
import '../features/auth/presentation/welcome_sync_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../models/app_role.dart';
import '../models/app_mode.dart';
import '../providers/app_mode_provider.dart';
import '../providers/sync_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/attendance_provider.dart';
import '../screens/main_scaffold.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final routerNotifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/stats',
    refreshListenable: routerNotifier,
    redirect: (context, state) => routerNotifier.redirect(context, state),
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/welcome-sync',
        builder: (context, state) => const WelcomeSyncScreen(),
      ),
      GoRoute(
        path: '/initial-setup',
        builder: (context, state) => const SetupScreen(),
      ),
      GoRoute(
        path: '/role-selection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/attendance',
            builder: (context, state) => const AttendanceSelectionScreen(),
            routes: [
              GoRoute(
                path: 'manage',
                builder: (context, state) => const AttendanceScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const AttendanceHistoryScreen(),
            routes: [
              GoRoute(
                path: 'checkin/:meetingTypeId/:dateStr',
                builder: (context, state) {
                  final meetingTypeId = int.parse(state.pathParameters['meetingTypeId']!);
                  final dateStr = state.pathParameters['dateStr']!;
                  final specialEventName = state.uri.queryParameters['specialEventName'];
                  return AttendanceScreen(
                    initialMeetingTypeId: meetingTypeId,
                    initialDate: DateTime.parse(dateStr),
                    initialSpecialEventName: specialEventName,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/members',
            builder: (context, state) => const MembersScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  return MemberDetailScreen(memberIdStr: state.pathParameters['id']!);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/stats',
            builder: (context, state) => const StatsScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    // 依存するプロバイダーの変更を監視して通知
    _ref.listen(authProvider, (_, __) => notifyListeners());
    _ref.listen(isSetupRequiredProvider, (_, __) => notifyListeners());
    _ref.listen(appModeProvider, (_, __) => notifyListeners());
    _ref.listen(syncNotifierProvider.select((s) => s.isAuthenticated), (_, __) => notifyListeners());
    _ref.listen(syncNotifierProvider.select((s) => s.isLoading), (_, __) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final role = _ref.read(authProvider);
    final isSetupRequired = _ref.read(isSetupRequiredProvider);
    final appMode = _ref.read(appModeProvider);
    final syncState = _ref.read(syncNotifierProvider);

    final isSelectingRole = state.uri.path == '/role-selection';
    final isSetup = state.uri.path == '/initial-setup';
    final isWelcome = state.uri.path == '/welcome-sync';

    // --- セットアップガード ---

    // 0. 初回起動（モード未選択）ならWelcomeへ
    if (appMode == null) {
      return isWelcome ? null : '/welcome-sync';
    }

    // 2. Google Drive同期モードなのに未ログインなら、Welcome画面へ（再ログインを促す）
    // ただし、起動直後の読み込み中（isLoading=true）は勝手に飛ばさない（race condition対策）
    if (appMode == AppMode.googleDriveSync && !syncState.isAuthenticated && !syncState.isLoading) {
      return isWelcome ? null : '/welcome-sync';
    }

    // 3. 同期中（初回ダウンロードなど）はWelcome画面で待機
    if (appMode == AppMode.googleDriveSync && syncState.isLoading && isWelcome) {
      return null;
    }

    // 4. すでに設定済みでWelcomeに居たら次に進ませる
    if (isWelcome) {
      // 読み込み中ならそのまま
      if (appMode == AppMode.googleDriveSync && syncState.isLoading) return null;
      return isSetupRequired ? '/initial-setup' : '/role-selection';
    }

    // --- セットアップガード ---
    if (isSetupRequired) {
      return isSetup ? null : '/initial-setup';
    }
    if (isSetup) {
      return '/role-selection';
    }

    // 役割が未選択なら、必ず選択画面へ
    if (role == AppRole.none) {
      return isSelectingRole ? null : '/role-selection';
    }

    // 役割が選択済みで、また選択画面に行こうとしたら統計へ
    if (isSelectingRole) {
      return '/stats';
    }

    // --- 権限ガード ---
    final path = state.uri.path;

    // 閲覧専用の場合: 統計と履歴以外はアクセス不可
    if (role == AppRole.viewer) {
      if (!path.startsWith('/stats') && !path.startsWith('/history') && !path.startsWith('/analytics')) {
        return '/stats';
      }
    }

    return null;
  }
}
