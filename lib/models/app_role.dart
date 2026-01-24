/// アプリケーションのユーザー役割
enum AppRole {
  /// 管理者: 全ての機能、牧会ノート、設定の変更が可能
  admin,

  /// 通常作業者: 出席入力、メンバー閲覧、ゲスト登録が可能（牧会ノート不可）
  staff,

  /// 閲覧専用: 統計と出席履歴の参照のみ。ログイン時にダウンロード。
  viewer,

  /// 未ログイン
  none;

  bool get isAdmin => this == AppRole.admin;
  bool get isStaff => this == AppRole.staff || this == AppRole.admin;
  bool get isViewer => this == AppRole.viewer || this == AppRole.staff || this == AppRole.admin;
  
  /// 出席編集が可能か
  bool get canEditAttendance => this == AppRole.staff || this == AppRole.admin;
  
  /// メンバー一覧が見れるか
  bool get canViewMembers => this == AppRole.staff || this == AppRole.admin;

  /// メンバーの詳細（機密以外）が見れるか
  bool get canViewMemberDetail => this == AppRole.staff || this == AppRole.admin;
  
  /// 牧会ノート・奉仕履歴が見れるか
  bool get canViewSecretNotes => this == AppRole.admin;
  
  /// マスタ管理・設定が変更できるか
  bool get canManageSettings => this == AppRole.admin;

  /// Google Drive 同期のアップロードが可能か
  bool get canSyncUpload => this == AppRole.staff || this == AppRole.admin;
}
