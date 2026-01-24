/// 編集ロックのモードを表すenum
enum LockMode {
  /// 編集モード（他デバイスは閲覧のみ）
  edit,
  
  /// 閲覧モード（他デバイスも編集可能）
  view,
}

extension LockModeExtension on LockMode {
  String get label {
    switch (this) {
      case LockMode.edit:
        return '編集モード';
      case LockMode.view:
        return '閲覧モード';
    }
  }
  
  String get description {
    switch (this) {
      case LockMode.edit:
        return 'データを編集できます。他のデバイスは閲覧のみになります。';
      case LockMode.view:
        return 'データの閲覧のみ可能です。編集はできません。';
    }
  }
}
