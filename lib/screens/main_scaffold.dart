import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../theme/app_colors.dart';

class MainScaffold extends StatefulWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/attendance/history')) {
      return 1;
    }
    if (location.startsWith('/attendance')) {
      return 0;
    }
    if (location.startsWith('/members')) {
      return 2;
    }
    if (location.startsWith('/stats')) {
      return 3;
    }
    if (location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/attendance');
        break;
      case 1:
        context.go('/attendance/history');
        break;
      case 2:
        context.go('/members');
        break;
      case 3:
        context.go('/stats');
        break;
      case 4:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    
    // MediaQueryを使用（LayoutBuilderの代わり）
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWideScreen = screenWidth >= 600;
    final isExtended = screenWidth >= 900;

    // デスティネーション定義
    final destinations = [
      const NavigationDestination(
        icon: Icon(PhosphorIconsRegular.calendarCheck),
        selectedIcon: Icon(PhosphorIconsFill.calendarCheck),
        label: '出席管理',
      ),
      const NavigationDestination(
        icon: Icon(PhosphorIconsRegular.clockCounterClockwise),
        selectedIcon: Icon(PhosphorIconsFill.clockCounterClockwise),
        label: '出席履歴',
      ),
      const NavigationDestination(
        icon: Icon(PhosphorIconsRegular.users),
        selectedIcon: Icon(PhosphorIconsFill.users),
        label: 'メンバー管理',
      ),
      const NavigationDestination(
        icon: Icon(PhosphorIconsRegular.chartLineUp),
        selectedIcon: Icon(PhosphorIconsFill.chartLineUp),
        label: '統計',
      ),
      const NavigationDestination(
        icon: Icon(PhosphorIconsRegular.gear),
        selectedIcon: Icon(PhosphorIconsFill.gear),
        label: '設定',
      ),
    ];

    // NavigationRail用
    final railDestinations = [
      const NavigationRailDestination(
        icon: Icon(PhosphorIconsRegular.calendarCheck),
        selectedIcon: Icon(PhosphorIconsFill.calendarCheck),
        label: Text('出席管理'),
      ),
      const NavigationRailDestination(
        icon: Icon(PhosphorIconsRegular.clockCounterClockwise),
        selectedIcon: Icon(PhosphorIconsFill.clockCounterClockwise),
        label: Text('出席履歴'),
      ),
      const NavigationRailDestination(
        icon: Icon(PhosphorIconsRegular.users),
        selectedIcon: Icon(PhosphorIconsFill.users),
        label: Text('メンバー管理'),
      ),
      const NavigationRailDestination(
        icon: Icon(PhosphorIconsRegular.chartLineUp),
        selectedIcon: Icon(PhosphorIconsFill.chartLineUp),
        label: Text('統計'),
      ),
      const NavigationRailDestination(
        icon: Icon(PhosphorIconsRegular.gear),
        selectedIcon: Icon(PhosphorIconsFill.gear),
        label: Text('設定'),
      ),
    ];

    // 幅が600px以上ならサイドバーを表示 (Desktop/Tablet)
    if (isWideScreen) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) => _onItemTapped(index, context),
              labelType: isExtended 
                  ? NavigationRailLabelType.none 
                  : NavigationRailLabelType.all,
              destinations: railDestinations,
              extended: isExtended,
              minExtendedWidth: 200,
              backgroundColor: AppColors.surface,
            ),
            const VerticalDivider(thickness: 1, width: 1, color: AppColors.outline),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    // 幅が600px未満ならボトムナビゲーション (Mobile)
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: destinations,
        backgroundColor: AppColors.surface,
        elevation: 8,
        shadowColor: AppColors.shadow,
      ),
    );
  }
}
