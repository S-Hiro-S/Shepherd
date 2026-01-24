import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../theme/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/sync_provider.dart';
import '../models/sync_status.dart';
import '../models/lock_mode.dart';
import '../models/app_role.dart';

class _NavItem {
  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  const _NavItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

class MainScaffold extends ConsumerStatefulWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  List<_NavItem> _getNavItems(AppRole role) {
    final items = <_NavItem>[];
    
    // 統計
    items.add(const _NavItem(
      path: '/stats',
      label: '統計',
      icon: PhosphorIconsRegular.chartLineUp,
      selectedIcon: PhosphorIconsFill.chartLineUp,
    ));

    // 出席管理 (閲覧専用以外)
    if (role != AppRole.viewer) {
      items.add(const _NavItem(
        path: '/attendance',
        label: '出席管理',
        icon: PhosphorIconsRegular.calendarCheck,
        selectedIcon: PhosphorIconsFill.calendarCheck,
      ));
    }

    // 出席履歴
    items.add(const _NavItem(
      path: '/history',
      label: '出席履歴',
      icon: PhosphorIconsRegular.clockCounterClockwise,
      selectedIcon: PhosphorIconsFill.clockCounterClockwise,
    ));

    // メンバー管理
    if (role.canViewMembers) {
      items.add(const _NavItem(
        path: '/members',
        label: 'メンバー管理',
        icon: PhosphorIconsRegular.users,
        selectedIcon: PhosphorIconsFill.users,
      ));
    }

    // 設定
    if (role == AppRole.admin || role == AppRole.staff) {
      items.add(const _NavItem(
        path: '/settings',
        label: '設定',
        icon: PhosphorIconsRegular.gear,
        selectedIcon: PhosphorIconsFill.gear,
      ));
    }
    
    return items;
  }

  int _calculateSelectedIndex(BuildContext context, List<_NavItem> items) {
    final String location = GoRouterState.of(context).uri.path;
    for (int i = 0; i < items.length; i++) {
      if (location.startsWith(items[i].path)) {
        return i;
      }
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context, List<_NavItem> items) {
    if (index >= 0 && index < items.length) {
      context.go(items[index].path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appRole = ref.watch(authProvider);
    final navItems = _getNavItems(appRole);
    final selectedIndex = _calculateSelectedIndex(context, navItems);
    
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWideScreen = screenWidth >= 600;
    final isExtended = screenWidth >= 900;

    // デスティネーションの生成
    final destinations = navItems.map((item) => NavigationDestination(
      icon: Icon(item.icon),
      selectedIcon: Icon(item.selectedIcon),
      label: item.label,
    )).toList();

    final railDestinations = navItems.map((item) => NavigationRailDestination(
      icon: Icon(item.icon),
      selectedIcon: Icon(item.selectedIcon),
      label: Text(item.label),
    )).toList();

    Widget logoutButton = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: IconButton(
        icon: const Icon(Icons.logout, color: Colors.grey),
        tooltip: '役割の切り替え',
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('役割の切り替え'),
              content: const Text('現在の役割を終了し、役割選択画面に戻りますか？'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('切り替える')),
              ],
            ),
          );
          if (confirmed == true) {
            ref.read(authProvider.notifier).logout();
          }
        },
      ),
    );

    if (isWideScreen) {
      return Scaffold(
        body: Column(
          children: [
            const _SyncBanner(),
            Expanded(
              child: MouseBackListener(
                child: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: (index) => _onItemTapped(index, context, navItems),
                      labelType: isExtended 
                          ? NavigationRailLabelType.none 
                          : NavigationRailLabelType.all,
                      destinations: railDestinations,
                      extended: isExtended,
                      minExtendedWidth: 200,
                      backgroundColor: AppColors.surface,
                      leading: isExtended ? Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            const Icon(Icons.pets, color: AppColors.primary),
                            const SizedBox(width: 12),
                            const Text('Shepherd', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                      ) : const Icon(Icons.pets, color: AppColors.primary),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isExtended) Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    appRole == AppRole.admin ? '管理者' : (appRole == AppRole.staff ? '通常作業' : '閲覧専用'),
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                                  ),
                                ),
                                logoutButton,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const VerticalDivider(thickness: 1, width: 1, color: AppColors.outline),
                    Expanded(child: widget.child),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shepherd'),
        actions: [
          Center(
            child: Text(
              appRole == AppRole.admin ? '管理者' : (appRole == AppRole.staff ? '通常作業' : '閲覧専用'),
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ),
          logoutButton,
        ],
      ),
      body: Column(
        children: [
          const _SyncBanner(),
          Expanded(child: MouseBackListener(child: widget.child)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _onItemTapped(index, context, navItems),
        destinations: destinations,
        backgroundColor: AppColors.surface,
        elevation: 8,
        shadowColor: AppColors.shadow,
      ),
    );
  }
}

class _SyncBanner extends ConsumerWidget {
  const _SyncBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncNotifierProvider);
    final appRole = ref.watch(authProvider);

    // 管理者か通常作業員なのにロックが確保できていない（閲覧モード）場合
    final bool isStaleViewOnly = (appRole == AppRole.admin || appRole == AppRole.staff) 
        && syncState.currentLockMode == LockMode.view;
    
    // コンフリクト発生中
    final bool isConflict = syncState.status == SyncStatus.conflict;

    if (isConflict) {
      return Material(
        color: Colors.orange.shade800,
        child: InkWell(
          onTap: () {
            // 設定画面の同期設定（ダイアログ自動表示はここでは行わず案内）
            context.go('/settings');
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'データの競合（コンフリクト）が発生しています。解決するまで編集できません。タップして解決してください。',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white70),
              ],
            ),
          ),
        ),
      );
    }

    if (isStaleViewOnly) {
      return Material(
        color: Colors.red.shade700,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.lock_outline, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '他の端末が作業中のため、現在は「閲覧のみ」です。${syncState.error ?? ''}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => ref.read(syncNotifierProvider.notifier).acquireLock(LockMode.edit),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('再試行'),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class MouseBackListener extends StatelessWidget {
  final Widget? child;
  const MouseBackListener({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        // Mouse Back Button is usually button 8
        // print('[MouseBackListener] Event: buttons=${event.buttons}, kind=${event.kind}');
        if (event.kind ==  ui.PointerDeviceKind.mouse && event.buttons == 8) {
          // print('[MouseBackListener] Back button detected');
          if (context.canPop()) {
             // print('[MouseBackListener] Popping (GoRouter)');
             context.pop();
          } else {
             // print('[MouseBackListener] Cannot pop (GoRouter)');
          }
        }
      },
      child: child ?? const SizedBox(),
    );
  }
}
