import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../database/app_database.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';
import '../../../../models/gender.dart';

class MemberCard extends StatelessWidget {
  final Member member;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const MemberCard({
    super.key,
    required this.member,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Hero(
                    tag: 'member_avatar_${member.id}',
                    child: _buildAvatar(radius: 24),
                  ),
                  const SizedBox(width: 12),
                  
                  // Name and Gender
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                member.name,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (member.gender != null) ...[
                              const SizedBox(width: 4),
                              _buildGenderIcon(member.gender!),
                            ],
                            const SizedBox(width: 4),
                            // Move Edit Action here to save bottom space
                            InkWell(
                              onTap: onEdit,
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  PhosphorIconsRegular.pencilSimple,
                                  size: 16,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (member.furigana != null && member.furigana!.isNotEmpty)
                          Text(
                            member.furigana!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Badges (Using Wrap to save vertical space)
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (member.category != null)
                    _buildCategoryBadge(context, member.category!),
                  if (member.ministryGroup != null)
                    _buildMinistryGroupBadge(context, member.ministryGroup!),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar({double radius = 32}) {
    if (member.photoUrl != null && member.photoUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(member.photoUrl!),
        backgroundColor: AppColors.outline,
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primaryLight.withOpacity(0.2),
      child: Icon(
        PhosphorIconsRegular.user,
        color: AppColors.primary,
        size: radius,
      ),
    );
  }

  Widget _buildGenderIcon(Gender gender) {
    IconData iconData;
    Color color;
    switch (gender) {
      case Gender.male:
        iconData = PhosphorIconsFill.genderMale;
        color = Colors.blue;
        break;
      case Gender.female:
        iconData = PhosphorIconsFill.genderFemale;
        color = Colors.pink;
        break;
      case Gender.other:
        iconData = PhosphorIconsFill.genderNeuter;
        color = Colors.grey;
        break;
    }
    return Icon(iconData, size: 14, color: color);
  }

  Widget _buildCategoryBadge(BuildContext context, MemberCategory category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        category.label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildMinistryGroupBadge(BuildContext context, MinistryGroup group) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: group.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: group.color.withOpacity(0.3)),
      ),
      child: Text(
        group.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: group.color,
        ),
      ),
    );
  }
}
