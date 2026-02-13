import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../database/app_database.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';
import '../../../../models/gender.dart';
import '../../../../widgets/member_avatar.dart';

class MemberCard extends StatelessWidget {
  final Member member;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback? onToggleSeparateList;

  const MemberCard({
    super.key,
    required this.member,
    required this.onTap,
    required this.onEdit,
    this.onToggleSeparateList,
  });

  @override
  Widget build(BuildContext context) {
    final isSeparate = member.isInSeparateList;
    final isDeceased = member.deathDate != null;
    
    return Card(
      elevation: 0,
      color: isDeceased ? const Color(0xFFF5F5F5) : (isSeparate ? Colors.grey.shade100 : null),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDeceased ? Colors.black45 : (isSeparate ? Colors.grey.shade400 : AppColors.outline),
          width: isDeceased ? 1.5 : 1.0,
        ),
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
                            // Menu for Quick Actions
                            PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              icon: Icon(
                                PhosphorIconsRegular.dotsThreeVertical,
                                size: 16,
                                color: AppColors.textTertiary,
                              ),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  onEdit();
                                } else if (value == 'separate_list') {
                                  if (onToggleSeparateList != null) {
                                    onToggleSeparateList!();
                                  }
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  height: 32,
                                  child: Text('編集', style: TextStyle(fontSize: 13)),
                                ),
                                PopupMenuItem(
                                  value: 'separate_list',
                                  height: 32,
                                  child: Text(
                                    member.isInSeparateList ? '別帳簿から戻す' : '別帳簿へ移動',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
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
              
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (member.deathDate != null)
                    _buildDeceasedBadge(context),
                  if (member.isInSeparateList)
                    _buildSeparateBadge(context),
                  if (member.category != null)
                    _buildCategoryBadge(context, member.category!),
                  if (member.ministryGroup != null)
                    _buildMinistryGroupBadge(context, member.ministryGroup!),
                ],
              ),

              if (member.notes != null && member.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  member.notes!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar({double radius = 32}) {
    return MemberAvatar(
      photoUrl: member.photoUrl,
      name: member.name,
      radius: radius,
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

  Widget _buildSeparateBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade600,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        '別帳簿',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDeceasedBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        '召天',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
