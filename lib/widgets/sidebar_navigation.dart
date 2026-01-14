import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/constants.dart';

/// 現在選択中の画面インデックス
final selectedNavIndexProvider = StateProvider<int>((ref) => 0);

/// サイドバーナビゲーション
class SidebarNavigation extends ConsumerWidget {
  final Widget child;

  const SidebarNavigation({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedNavIndexProvider);

    return Row(
      children: [
        // サイドバー
        Container(
          width: AppSizes.sidebarWidth,
          color: AppColors.surface,
          child: Column(
            children: [
              // アプリロゴ・タイトル
              Container(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: const Icon(
                        Icons.pets,
                        color: AppColors.primary,
                        size: AppSizes.iconSizeLg,
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    const Text(
                      'Shepherd',
                      style: TextStyle(
                        fontSize: AppSizes.fontLg,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // ナビゲーション項目
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md,
                    vertical: AppSizes.md,
                  ),
                  child: Column(
                    children: [
                      _NavItem(
                        icon: Icons.how_to_reg,
                        label: '出席記録',
                        isSelected: selectedIndex == 0,
                        onTap: () {
                          ref.read(selectedNavIndexProvider.notifier).state = 0;
                        },
                      ),
                      const SizedBox(height: AppSizes.sm),
                      _NavItem(
                        icon: Icons.people,
                        label: 'メンバー',
                        isSelected: selectedIndex == 1,
                        onTap: () {
                          ref.read(selectedNavIndexProvider.notifier).state = 1;
                        },
                      ),
                      const SizedBox(height: AppSizes.sm),
                      _NavItem(
                        icon: Icons.analytics,
                        label: '統計',
                        isSelected: selectedIndex == 2,
                        onTap: () {
                          ref.read(selectedNavIndexProvider.notifier).state = 2;
                        },
                      ),
                      const Spacer(),
                      const Divider(),
                      const SizedBox(height: AppSizes.sm),
                      _NavItem(
                        icon: Icons.settings,
                        label: '設定',
                        isSelected: selectedIndex == 3,
                        onTap: () {
                          ref.read(selectedNavIndexProvider.notifier).state = 3;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // 統計サマリー
              const _StatsSummary(),
            ],
          ),
        ),

        // 区切り線
        const VerticalDivider(width: 1, thickness: 1),

        // メインコンテンツ
        Expanded(child: child),
      ],
    );
  }
}

/// ナビゲーション項目
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.md,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: AppSizes.iconSizeMd,
              ),
              const SizedBox(width: AppSizes.md),
              Text(
                label,
                style: TextStyle(
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
                  fontSize: AppSizes.fontMd,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 統計サマリー（サイドバー下部）
class _StatsSummary extends ConsumerWidget {
  const _StatsSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.all(AppSizes.md),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '今週の統計',
            style: TextStyle(
              fontSize: AppSizes.fontSm,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSizes.sm),
          Row(
            children: [
              Icon(
                Icons.people_alt,
                size: AppSizes.iconSizeSm,
                color: AppColors.primary,
              ),
              SizedBox(width: AppSizes.xs),
              Text(
                '登録メンバー: --',
                style: TextStyle(
                  fontSize: AppSizes.fontSm,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.xs),
          Row(
            children: [
              Icon(
                Icons.event_available,
                size: AppSizes.iconSizeSm,
                color: AppColors.success,
              ),
              SizedBox(width: AppSizes.xs),
              Text(
                '今週の出席: --',
                style: TextStyle(
                  fontSize: AppSizes.fontSm,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
