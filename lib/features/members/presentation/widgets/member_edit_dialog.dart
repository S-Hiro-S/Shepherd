import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../database/app_database.dart';
import '../../../../theme/app_colors.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';
import '../../../../models/gender.dart';

class MemberEditDialog extends StatefulWidget {
  final Member? member;

  const MemberEditDialog({super.key, this.member});

  @override
  State<MemberEditDialog> createState() => _MemberEditDialogState();
}

class _MemberEditDialogState extends State<MemberEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _furiganaController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _photoUrlController;
  late final TextEditingController _notesController;
  late final TextEditingController _favoriteHymnController;
  DateTime? _birthDate;
  bool _isBirthYearUnknown = false;
  DateTime? _baptismDate;
  bool _isBaptismYearUnknown = false;
  DateTime? _deathDate;
  MemberCategory? _category;
  MinistryGroup? _ministryGroup;
  Gender? _gender;
  DateTime? _joinedAt;
  String _avatarStyle = 'avataaars';
  final List<Map<String, String>> _avatarStyles = [
    {'id': 'avataaars', 'label': '人間'},
    {'id': 'lorelei', 'label': 'ゆるキャラ'},
    {'id': 'croodles', 'label': '手描き'},
    {'id': 'adventurer', 'label': '冒険者'},
    {'id': 'bottts', 'label': 'ロボット'},
    {'id': 'set2', 'label': 'モンスター'},
    {'id': 'set4', 'label': 'ねこ'},
    {'id': 'pixel-art', 'label': 'ドット絵'},
    {'id': 'identicon', 'label': '抽象'},
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member?.name ?? '');
    _furiganaController = TextEditingController(text: widget.member?.furigana ?? '');
    _phoneController = TextEditingController(text: widget.member?.phoneNumber ?? '');
    _emailController = TextEditingController(text: widget.member?.email ?? '');
    _addressController = TextEditingController(text: widget.member?.address ?? '');
    _photoUrlController = TextEditingController(text: widget.member?.photoUrl ?? '');
    _notesController = TextEditingController(text: widget.member?.notes ?? '');
    _favoriteHymnController = TextEditingController(text: widget.member?.favoriteHymn ?? '');
    
    _birthDate = widget.member?.birthDate;
    _isBirthYearUnknown = widget.member?.isBirthYearUnknown ?? false;
    _baptismDate = widget.member?.baptismDate;
    _isBaptismYearUnknown = widget.member?.isBaptismYearUnknown ?? false;
    _deathDate = widget.member?.deathDate;

    _category = widget.member?.category;
    _ministryGroup = widget.member?.ministryGroup;
    _gender = widget.member?.gender;
    _joinedAt = widget.member?.joinedAt;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _furiganaController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _photoUrlController.dispose();
    _notesController.dispose();
    _favoriteHymnController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;
    final dateFormatter = DateFormat('yyyy/MM/dd');

    return AlertDialog(
      title: Text(isEditing ? 'メンバーを編集' : 'メンバーを追加'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & Furigana
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: '氏名 *',
                          hintText: '例: 山田 太郎',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '氏名は必須です';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _furiganaController,
                        decoration: const InputDecoration(
                          labelText: 'ふりがな',
                          hintText: '例: やまだ たろう',
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Photo URL & Preview
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _photoUrlController,
                        decoration: const InputDecoration(
                          labelText: '顔写真URL',
                          hintText: 'https://example.com/photo.jpg',
                          prefixIcon: Icon(Icons.image),
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 16),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.outline,
                      backgroundImage: _photoUrlController.text.isNotEmpty
                          ? NetworkImage(_photoUrlController.text)
                          : null,
                      child: (_photoUrlController.text.isEmpty)
                          ? const Icon(Icons.person, color: Colors.white)
                          : null,
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Avatar Selection Styles
                Wrap(
                  spacing: 6,
                  runSpacing: 0,
                  children: _avatarStyles.map((style) {
                    final isSelected = _avatarStyle == style['id'];
                    return ChoiceChip(
                      label: Text(style['label']!, style: const TextStyle(fontSize: 11)),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) setState(() => _avatarStyle = style['id']!);
                      },
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),
                
                // Avatar Selection Grid
                SizedBox(
                  height: 120,
                  child: GridView.builder(
                    scrollDirection: Axis.horizontal,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: 20,
                    itemBuilder: (context, index) {
                      final String url;
                      if (_avatarStyle == 'set2' || _avatarStyle == 'set4') {
                        // RoboHash API for monsters and cats
                        url = 'https://robohash.org/${_avatarStyle}_${index + 1}.png?set=$_avatarStyle';
                      } else {
                        // DiceBear API for others
                        url = 'https://api.dicebear.com/7.x/$_avatarStyle/png?seed=${index + 1}';
                      }
                      
                      final isSelected = _photoUrlController.text == url;
                      
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _photoUrlController.text = url;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.outline,
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              url,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                        : null,
                                    strokeWidth: 2,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 16),

                // Contact
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: '電話番号',
                          prefixIcon: Icon(Icons.phone),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'メールアドレス',
                          prefixIcon: Icon(Icons.email),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: '住所',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  maxLines: 2,
                ),
                
                const SizedBox(height: 16),
                
                // Dates
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomDatePickerField(
                        labelText: '誕生日',
                        initialDate: _birthDate,
                        isYearUnknown: _isBirthYearUnknown,
                        onDateChanged: (date) => setState(() => _birthDate = date),
                        onYearUnknownChanged: (value) => setState(() => _isBirthYearUnknown = value),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomDatePickerField(
                        labelText: '受洗日',
                        initialDate: _baptismDate,
                        isYearUnknown: _isBaptismYearUnknown,
                        onDateChanged: (date) => setState(() => _baptismDate = date),
                        onYearUnknownChanged: (value) => setState(() => _isBaptismYearUnknown = value),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                DropdownButtonFormField<MemberCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'メンバー種別',
                    prefixIcon: Icon(Icons.label),
                  ),
                  items: MemberCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _category = value;
                    });
                  },
                ),
                
                const SizedBox(height: 16),
                
                DropdownButtonFormField<Gender>(
                  initialValue: _gender,
                  decoration: const InputDecoration(
                    labelText: '性別',
                    prefixIcon: Icon(Icons.people_outline),
                  ),
                  items: Gender.values.map((gender) {
                    return DropdownMenuItem(
                      value: gender,
                      child: Text(gender.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _gender = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<MinistryGroup>(
                  initialValue: _ministryGroup,
                  decoration: const InputDecoration(
                    labelText: '区分',
                    prefixIcon: Icon(Icons.people),
                  ),
                  items: MinistryGroup.values.map((group) {
                    return DropdownMenuItem(
                      value: group,
                      child: Text(group.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _ministryGroup = value;
                    });
                  },
                ),

                const SizedBox(height: 16),
                
                // Favorite Hymn
                TextFormField(
                  controller: _favoriteHymnController,
                  decoration: const InputDecoration(
                    labelText: '好きな讃美歌',
                    prefixIcon: Icon(Icons.music_note),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                CustomDatePickerField(
                  labelText: '召天日',
                  initialDate: _deathDate,
                  onDateChanged: (date) => setState(() => _deathDate = date),
                ),

                const SizedBox(height: 16),

                // Joined At
                CustomDatePickerField(
                  labelText: '教会員になった日（入会/転入）',
                  initialDate: _joinedAt,
                  onDateChanged: (date) => setState(() => _joinedAt = date),
                ),

                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: '備考',
                    prefixIcon: Icon(Icons.note),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, {
                'name': _nameController.text.trim(),
                'furigana': _furiganaController.text.trim().isNotEmpty
                    ? _furiganaController.text.trim()
                    : null,
                'phoneNumber': _phoneController.text.trim().isNotEmpty
                    ? _phoneController.text.trim()
                    : null,
                'email': _emailController.text.trim().isNotEmpty
                    ? _emailController.text.trim()
                    : null,
                'address': _addressController.text.trim().isNotEmpty
                    ? _addressController.text.trim()
                    : null,
                'photoUrl': _photoUrlController.text.trim().isNotEmpty
                    ? _photoUrlController.text.trim()
                    : null,
                'birthDate': _birthDate,
                'isBirthYearUnknown': _isBirthYearUnknown,
                'baptismDate': _baptismDate,
                'isBaptismYearUnknown': _isBaptismYearUnknown,
                'category': _category,
                'ministryGroup': _ministryGroup,
                'favoriteHymn': _favoriteHymnController.text.trim().isNotEmpty
                    ? _favoriteHymnController.text.trim()
                    : null,
                'deathDate': _deathDate,
                'notes': _notesController.text.trim().isNotEmpty
                    ? _notesController.text.trim()
                    : null,
                'gender': _gender,
                'joinedAt': _joinedAt,
              });
            }
          },
          child: Text(isEditing ? '更新' : '追加'),
        ),
      ],
    );
  }
}
