enum AppMode {
  unconfigured, // 初期状態
  standaloneLocal,
  googleDriveSync,
  cloudSync,  // 将来のSupabase/Firebase用（予約）
}

extension AppModeExtension on AppMode {
  String get label {
    switch (this) {
      case AppMode.unconfigured:
        return '未設定';
      case AppMode.standaloneLocal:
        return 'スタンドアロン・ローカル';
      case AppMode.googleDriveSync:
        return 'Google Drive同期';
      case AppMode.cloudSync:
        return 'クラウド同期（開発中）';
    }
  }

  String get description {
    switch (this) {
      case AppMode.unconfigured:
        return '動作モードが選択されていません。';
      case AppMode.standaloneLocal:
        return 'データはデバイス内にのみ保存されます。完全にオフラインで動作し、アカウントは不要です。';
      case AppMode.googleDriveSync:
        return 'Google Driveを使用して、複数のデバイス間でデータを同期します。Googleアカウントが必要です。';
      case AppMode.cloudSync:
        return 'SupabaseとPowerSyncを使用して、複数のデバイス間でデータを同期します。バックアップと共有が可能です。（開発中）';
    }
  }
  
  /// このモードが同期機能を持つかどうか
  bool get hasSyncCapability {
    return this == AppMode.googleDriveSync || this == AppMode.cloudSync;
  }
}
