/// メンバー種別
enum MemberCategory {
  /// 現住陪餐会員
  activeCommunicant('現住陪餐会員'),

  /// 他住陪餐会員
  absentCommunicant('他住陪餐会員'),

  /// 現住未陪餐会員
  activeNonCommunicant('現住未陪餐会員'),

  /// 他住未陪餐会員
  absentNonCommunicant('他住未陪餐会員'),

  /// 客員（受洗済み）
  guestBaptized('客員（受洗済み）'),

  /// 求道者（未受洗）
  seeker('求道者（未受洗）'),

  /// 子ども
  child('子ども');

  final String label;
  const MemberCategory(this.label);
}
