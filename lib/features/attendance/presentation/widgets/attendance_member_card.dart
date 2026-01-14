import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../database/app_database.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../models/member_category.dart';
import '../../../../models/attendance_method.dart';

class AttendanceMemberCard extends StatelessWidget {
  final Member member;
  final AttendanceMethod? currentMethod;
  final bool isRegular;
  final ValueChanged<AttendanceMethod?> onMethodChanged;
  final VoidCallback onToggleRegular;

  const AttendanceMemberCard({
    super.key,
    required this.member,
    required this.currentMethod,
    this.isRegular = false,
    required this.onMethodChanged,
    required this.onToggleRegular,
  });

  @override
  Widget build(BuildContext context) {
    final isAttended = currentMethod != null;
    final borderColor = isAttended ? (currentMethod?.color ?? AppColors.success) : AppColors.outline;
    final backgroundColor = isAttended ? (currentMethod?.color ?? AppColors.success).withOpacity(0.05) : AppColors.surface;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: borderColor.withOpacity(0.5),
          width: isAttended ? 1.5 : 1,
        ),
      ),
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Header: Avatar & Name
            Row(
              children: [
                _buildAvatar(member),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (member.furigana != null && member.furigana!.isNotEmpty)
                        Text(
                          member.furigana!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (member.category != null)
                  _buildCategoryBadge(context, member.category!),
              ],
            ),
            
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 4),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Flexible(child: _buildMethodButton(context, AttendanceMethod.inPerson)),
                      Flexible(child: _buildMethodButton(context, AttendanceMethod.youtube)),
                      Flexible(child: _buildMethodButton(context, AttendanceMethod.meet)),
                    ],
                  ),
                ),
                // Regular Star Button
                IconButton(
                  onPressed: onToggleRegular,
                  icon: Icon(
                    isRegular ? PhosphorIconsFill.star : PhosphorIconsRegular.star,
                    color: isRegular ? Colors.orange : AppColors.textTertiary,
                  ),
                  tooltip: isRegular ? '常連メンバーから外す' : '常連メンバーに追加',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodButton(BuildContext context, AttendanceMethod method) {
    final isSelected = currentMethod == method;
    final color = method.color;

    return InkWell(
      onTap: () {
        // 同じものをタップしたら解除、違うものなら切り替え
        if (isSelected) {
          onMethodChanged(null);
        } else {
          onMethodChanged(method);
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(
              method.icon,
              size: 20,
              color: isSelected ? color : AppColors.textTertiary,
            ),
            const SizedBox(height: 4),
            Text(
              method.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : AppColors.textTertiary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(Member member) {
    if (member.photoUrl != null && member.photoUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: 16,
        backgroundImage: NetworkImage(member.photoUrl!),
        backgroundColor: AppColors.outline,
      );
    }
    return CircleAvatar(
      radius: 16,
      backgroundColor: AppColors.primaryLight.withOpacity(0.2),
      child: Icon(
        PhosphorIconsRegular.user,
        color: AppColors.primary,
        size: 16,
      ),
    );
  }

  Widget _buildCategoryBadge(BuildContext context, MemberCategory category) {
    Color badgeColor = AppColors.primary;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: badgeColor.withOpacity(0.2)),
      ),
      child: Text(
        category.label.substring(0, 1), // 頭文字のみ表示 (スペース節約)
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: badgeColor,
        ),
      ),
    );
  }
}
