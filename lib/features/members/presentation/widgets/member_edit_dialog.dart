import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../database/app_database.dart';
import '../../../../theme/app_colors.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';
import '../../../../models/gender.dart';
import '../../../../services/photo_storage_service.dart';
import '../../../../models/preset_avatar.dart';
import '../../../../widgets/member_avatar.dart';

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
  late final TextEditingController _urlInputController;
  late final TextEditingController _notesController;
  late final TextEditingController _favoriteHymnController;
  DateTime? _birthDate;
  bool _isBirthYearUnknown = false;
  bool _isBirthDayUnknown = false;
  DateTime? _baptismDate;
  bool _isBaptismYearUnknown = false;
  bool _isBaptismDayUnknown = false;
  DateTime? _deathDate;
  MemberCategory? _category;
  MinistryGroup? _ministryGroup;
  Gender? _gender;
  DateTime? _joinedAt;
  File? _selectedPhotoFile;
  bool _isPickingPhoto = false;
  bool _isInSeparateList = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member?.name ?? '');
    _furiganaController = TextEditingController(text: widget.member?.furigana ?? '');
    _phoneController = TextEditingController(text: widget.member?.phoneNumber ?? '');
    _emailController = TextEditingController(text: widget.member?.email ?? '');
    _addressController = TextEditingController(text: widget.member?.address ?? '');
    _photoUrlController = TextEditingController(text: widget.member?.photoUrl ?? '');
    _urlInputController = TextEditingController(
      text: (widget.member?.photoUrl?.startsWith('http') ?? false) ? widget.member!.photoUrl : '',
    );
    _notesController = TextEditingController(text: widget.member?.notes ?? '');
    _favoriteHymnController = TextEditingController(text: widget.member?.favoriteHymn ?? '');
    
    _birthDate = widget.member?.birthDate;
    _isBirthYearUnknown = widget.member?.isBirthYearUnknown ?? false;
    _isBirthDayUnknown = widget.member?.isBirthDayUnknown ?? false;
    _baptismDate = widget.member?.baptismDate;
    _isBaptismYearUnknown = widget.member?.isBaptismYearUnknown ?? false;
    _isBaptismDayUnknown = widget.member?.isBaptismDayUnknown ?? false;
    _deathDate = widget.member?.deathDate;

    _category = widget.member?.category;
    _ministryGroup = widget.member?.ministryGroup;
    _gender = widget.member?.gender;
    _joinedAt = widget.member?.joinedAt;
    
    _isInSeparateList = widget.member?.isInSeparateList ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _furiganaController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _photoUrlController.dispose();
    _urlInputController.dispose();
    _notesController.dispose();
    _favoriteHymnController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    setState(() => _isPickingPhoto = true);
    final file = await PhotoStorageService.pickImage();
    setState(() {
      _isPickingPhoto = false;
      if (file != null) {
        _selectedPhotoFile = file;
        _photoUrlController.text = ''; // ファイル選択時はURLをクリア
      }
    });
  }

  void _showPresetPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        height: 280,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('プリセットアバターを選択', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: presetAvatars.length,
                itemBuilder: (context, index) {
                  final preset = presetAvatars[index];
                  final isSelected = _photoUrlController.text == preset.dbValue && _selectedPhotoFile == null;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _photoUrlController.text = preset.dbValue;
                        _urlInputController.text = '';
                        _selectedPhotoFile = null;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? AppColors.primary : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundImage: AssetImage(preset.assetPath),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoPreview() {
    return MemberAvatar(
      photoUrl: _photoUrlController.text,
      name: _nameController.text,
      selectedFile: _selectedPhotoFile,
      radius: 32,
    );
  }

  void _showAgeInputCalcDialog() {
    final ageController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('現在の年齢から逆算'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '現在の年齢（満年齢）を入力してください。生まれ年を逆算して「月日不明」の誕生日として設定します。',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ageController,
              decoration: const InputDecoration(
                labelText: '現在の年齢（歳）',
                border: OutlineInputBorder(),
                suffixText: '歳',
              ),
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () {
              final age = int.tryParse(ageController.text);
              if (age != null && age >= 0) {
                setState(() {
                  final birthYear = DateTime.now().year - age;
                  _birthDate = DateTime(birthYear, 1, 1);
                  _isBirthDayUnknown = true;
                  _isBirthYearUnknown = false;
                });
                Navigator.pop(context);
              }
            },
            child: const Text('設定'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;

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
                
                // 写真選択セクション
                Text(
                  'プロフィール写真',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // プレビュー
                    _buildPhotoPreview(),
                    const SizedBox(width: 16),
                    // ボタン群
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _isPickingPhoto ? null : _pickPhoto,
                                  icon: _isPickingPhoto 
                                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                      : const Icon(Icons.photo_library, size: 16),
                                  label: const Text('写真を選択', style: TextStyle(fontSize: 12)),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _showPresetPicker,
                                  icon: const Icon(Icons.face, size: 16),
                                  label: const Text('プリセット', style: TextStyle(fontSize: 12)),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_selectedPhotoFile != null || _photoUrlController.text.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _selectedPhotoFile = null;
                                  _photoUrlController.text = '';
                                });
                              },
                              child: const Text('リセット', style: TextStyle(color: Colors.red, fontSize: 11)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // カラーアバターとURL入力をより控えめに
                ExpansionTile(
                  title: const Text('その他のオプション (カラー・URL)', style: TextStyle(fontSize: 12)),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 8),
                  children: [
                    const Text('カラーアバター', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Colors.red,
                        Colors.pink,
                        Colors.purple,
                        Colors.deepPurple,
                        Colors.indigo,
                        Colors.blue,
                        Colors.lightBlue,
                        Colors.cyan,
                        Colors.teal,
                        Colors.green,
                        Colors.lightGreen,
                        Colors.amber,
                        Colors.orange,
                        Colors.deepOrange,
                        Colors.brown,
                        Colors.grey,
                        Colors.blueGrey,
                      ].map((color) {
                        final colorHex = '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
                        final isSelected = _photoUrlController.text == colorHex && _selectedPhotoFile == null;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _photoUrlController.text = colorHex;
                              _urlInputController.text = ''; // URL入力をクリア
                              _selectedPhotoFile = null;
                            });
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? Colors.black : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white, size: 14)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _urlInputController,
                      decoration: const InputDecoration(
                        labelText: '画像のURLから指定',
                        hintText: 'https://...',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      ),
                      style: const TextStyle(fontSize: 12),
                      onChanged: (val) {
                        setState(() {
                          _photoUrlController.text = val;
                          _selectedPhotoFile = null;
                        });
                      },
                    ),
                  ],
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomDatePickerField(
                            labelText: '誕生日',
                            initialDate: _birthDate,
                            isYearUnknown: _isBirthYearUnknown,
                            isDayUnknown: _isBirthDayUnknown,
                            onDateChanged: (date) => setState(() => _birthDate = date),
                            onYearUnknownChanged: (value) => setState(() => _isBirthYearUnknown = value),
                            onDayUnknownChanged: (value) => setState(() => _isBirthDayUnknown = value),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _showAgeInputCalcDialog,
                              icon: const Icon(Icons.calculate, size: 14),
                              label: const Text(
                                '現在の年齢から逆算設定',
                                style: TextStyle(fontSize: 10, decoration: TextDecoration.underline),
                              ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomDatePickerField(
                        labelText: '受洗日',
                        initialDate: _baptismDate,
                        isYearUnknown: _isBaptismYearUnknown,
                        isDayUnknown: _isBaptismDayUnknown,
                        onDateChanged: (date) => setState(() => _baptismDate = date),
                        onYearUnknownChanged: (value) => setState(() => _isBaptismYearUnknown = value),
                        onDayUnknownChanged: (value) => setState(() => _isBaptismDayUnknown = value),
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

                const SizedBox(height: 16),

                // Separate List Toggle
                SwitchListTile(
                  title: const Text('別帳簿に移動'),
                  subtitle: const Text('出席管理の通常リストに表示されなくなります'),
                  value: _isInSeparateList,
                  onChanged: (val) => setState(() => _isInSeparateList = val),
                  secondary: const Icon(Icons.low_priority),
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
                'selectedPhotoFile': _selectedPhotoFile,
                'birthDate': _birthDate,
                'isBirthYearUnknown': _isBirthYearUnknown,
                'isBirthDayUnknown': _isBirthDayUnknown,
                'baptismDate': _baptismDate,
                'isBaptismYearUnknown': _isBaptismYearUnknown,
                'isBaptismDayUnknown': _isBaptismDayUnknown,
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
                'isInSeparateList': _isInSeparateList,
              });
            }
          },
          child: Text(isEditing ? '更新' : '追加'),
        ),
      ],
    );
  }
}
