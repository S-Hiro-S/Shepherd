import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../database/app_database.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/member_category.dart';
import '../../../../models/attendance_method.dart';
import '../../../../widgets/member_avatar.dart';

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

  void _handleToggle() {
    if (currentMethod == null) {
      onMethodChanged(AttendanceMethod.inPerson);
    } else if (currentMethod == AttendanceMethod.inPerson) {
      onMethodChanged(AttendanceMethod.youtube);
    } else if (currentMethod == AttendanceMethod.youtube) {
      onMethodChanged(AttendanceMethod.meet);
    } else {
      onMethodChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAttended = currentMethod != null;
    final color = isAttended ? (currentMethod?.color ?? AppColors.primary) : AppColors.outline;
    
    // Old UI Style Logic
    final theme = Theme.of(context);
    final bgColor = isAttended ? color : theme.cardColor;
    final textColor = isAttended ? Colors.white : theme.textTheme.bodyMedium?.color ?? AppColors.textSecondary;
    final borderColor = isAttended ? color : theme.dividerColor;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(8),
      elevation: isAttended ? 2 : 0,
      child: InkWell(
        onTap: _handleToggle,
        onLongPress: () => _showMethodMenu(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: isAttended ? 0 : 1),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isRegular)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.star,
                    size: 14,
                    color: isAttended ? Colors.white.withOpacity(0.8) : Colors.orange,
                  ),
                ),
              Flexible(
                child: Text(
                  member.name,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isAttended ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMethodMenu(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${member.name} の出席方法'),
        children: [
          // Add Toggle Regular Option to Menu since we removed the button
          SimpleDialogOption(
            onPressed: () {
              onToggleRegular();
              Navigator.pop(context);
            },
            child: Row(
              children: [
                Icon(isRegular ? Icons.star : Icons.star_border, color: Colors.orange, size: 20),
                const SizedBox(width: 12),
                Text(isRegular ? 'スターを解除' : 'スターに登録'),
              ],
            ),
          ),
          const Divider(),
          ...AttendanceMethod.values.map((method) => SimpleDialogOption(
            onPressed: () {
              onMethodChanged(method);
              Navigator.pop(context);
            },
            child: Row(
              children: [
                Icon(method.icon, color: method.color, size: 20),
                const SizedBox(width: 12),
                Text(method.label),
              ],
            ),
          )),
          SimpleDialogOption(
            onPressed: () {
              onMethodChanged(null);
              Navigator.pop(context);
            },
            child: const Row(
              children: [
                Icon(Icons.close, color: Colors.grey, size: 20),
                const SizedBox(width: 12),
                Text('欠席 / 取消'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
