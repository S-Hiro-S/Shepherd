import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/main_scaffold.dart';
import '../features/attendance/presentation/meeting_selection_screen.dart';
import '../features/attendance/presentation/checkin_screen.dart';
import '../features/attendance/presentation/attendance_history_screen.dart';
import '../features/members/presentation/members_screen.dart';
import '../features/members/presentation/member_detail_screen.dart';
import '../features/stats/presentation/stats_screen.dart';
import '../features/settings/presentation/settings_screen.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);
  final isAuthenticated = ref.watch(isAuthenticatedProvider);

  return GoRouter(
    initialLocation: '/attendance',
    redirect: (context, state) {
      final isLoggingIn = state.uri.path == '/login';
      
      // まだ初期化中の場合はリダイレクトしない
      if (authState.isLoading) return null;

      if (!isAuthenticated) {
        // 未ログインならログイン画面へ
        return isLoggingIn ? null : '/login';
      }

      if (isLoggingIn) {
        // ログイン済みでログイン画面にいようとしたらホームへ
        return '/attendance';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/attendance',
            name: 'attendance',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MeetingSelectionScreen(),
            ),
            routes: [
              GoRoute(
                path: 'checkin/:meetingTypeId/:date',
                name: 'checkin',
                builder: (context, state) {
                  final meetingTypeId = int.parse(state.pathParameters['meetingTypeId']!);
                  final dateStr = state.pathParameters['date']!;
                  final date = DateTime.parse(dateStr);
                  final specialEventName = state.uri.queryParameters['specialEventName'];
                  return CheckinScreen(
                    meetingTypeId: meetingTypeId, 
                    date: date,
                    specialEventName: specialEventName,
                  );
                },
              ),
              GoRoute(
                path: 'history',
                name: 'attendance-history',
                builder: (context, state) => const AttendanceHistoryScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/members',
            name: 'members',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MembersScreen(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                name: 'member-detail',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return MemberDetailScreen(memberIdStr: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/stats',
            name: 'stats',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: StatsScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});
