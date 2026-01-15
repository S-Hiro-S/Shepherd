/// プリセットアバターの定義
class PresetAvatar {
  final String id;
  final String assetPath;
  final String label;
  final String category;

  const PresetAvatar({
    required this.id,
    required this.assetPath,
    required this.label,
    required this.category,
  });

  /// アセットパスの識別子
  String get dbValue => 'asset:$id';

  /// DBに保存された値がプリセットアバターかどうかを判定
  static bool isPresetAvatar(String? value) {
    return value != null && value.startsWith('asset:');
  }

  /// DBの値からプリセットアバターを取得
  static PresetAvatar? fromDbValue(String? value) {
    if (value == null || !isPresetAvatar(value)) return null;
    final id = value.substring(6); // 'asset:' を除去
    return presetAvatars.where((a) => a.id == id).firstOrNull;
  }
}

/// 利用可能なプリセットアバター一覧
const List<PresetAvatar> presetAvatars = [
  // 子供
  PresetAvatar(
    id: 'child_boy',
    assetPath: 'assets/avatars/child_boy.png',
    label: '男の子',
    category: '子供',
  ),
  PresetAvatar(
    id: 'child_girl',
    assetPath: 'assets/avatars/child_girl.png',
    label: '女の子',
    category: '子供',
  ),
  
  // ティーンエイジャー
  PresetAvatar(
    id: 'teen_boy',
    assetPath: 'assets/avatars/teen_boy.png',
    label: '男子学生',
    category: '若者',
  ),
  PresetAvatar(
    id: 'teen_girl',
    assetPath: 'assets/avatars/teen_girl.png',
    label: '女子学生',
    category: '若者',
  ),
  
  // 若い大人
  PresetAvatar(
    id: 'young_man_1',
    assetPath: 'assets/avatars/young_man_1.png',
    label: '青年1',
    category: '若者',
  ),
  PresetAvatar(
    id: 'young_man_2',
    assetPath: 'assets/avatars/young_man_2.png',
    label: '青年2',
    category: '若者',
  ),
  PresetAvatar(
    id: 'young_woman_1',
    assetPath: 'assets/avatars/young_woman_1.png',
    label: '女性1',
    category: '若者',
  ),
  PresetAvatar(
    id: 'young_woman_2',
    assetPath: 'assets/avatars/young_woman_2.png',
    label: '女性2',
    category: '若者',
  ),
  
  // 中年
  PresetAvatar(
    id: 'middle_man_1',
    assetPath: 'assets/avatars/middle_man_1.png',
    label: '男性',
    category: '壮年',
  ),
  PresetAvatar(
    id: 'middle_woman_1',
    assetPath: 'assets/avatars/middle_woman_1.png',
    label: '女性',
    category: '壮年',
  ),
  
  // 高齢者
  PresetAvatar(
    id: 'elder_man_1',
    assetPath: 'assets/avatars/elder_man_1.png',
    label: '男性',
    category: '年配',
  ),
  PresetAvatar(
    id: 'elder_woman_1',
    assetPath: 'assets/avatars/elder_woman_1.png',
    label: '女性',
    category: '年配',
  ),
];
